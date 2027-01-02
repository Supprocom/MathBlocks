using System.Buffers;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// Row operations that follow each other, as steps over registers. The rows run block by block, every step on one block
// before the next block, and chunks of blocks run in parallel.
internal sealed class MathBlockRowProgram
{
    // The rows of one register: 2048 single-precision numbers (32 * 32 * 2 = 8 KB), so a chain stays in L1 cache with fewer block dispatches.
    private static readonly int BlockRows = Vector256<byte>.Count * Vector256<byte>.Count * MathBlockSampleSizes.Pair;

    // The rows of a chunk of a program that calls a function for each row: enough work to be worth a task.
    private const int EachRowChunkRows = 1024;

    // The fewest rows of a chunk of a program with a function that iterates: below it, a task costs more than its rows.
    private const int IteratingChunkRows = 64;

    private readonly List<Step> steps = [];
    private MathBlockRowWork heaviest = MathBlockRowWork.Block;
    private int numberRegisters;
    private int flagRegisters;

    // Adds one operation node. An elementwise form takes the fill as its last argument, writes its values to result
    // and, when asked for, whether each row is computed to computed.
    internal void Add(
        MathBlockFusedOperation operation,
        MathBlockElementwiseForm? lift,
        MathBlockRowValue[] arguments,
        MathBlockRowValue result,
        MathBlockRowValue? computed,
        MathBlockDomainContext domain)
    {
        if (operation.Work > heaviest)
            heaviest = operation.Work;
        var flagResult = operation.Result == MathBlockFusedKind.Flag;
        if (lift is null)
        {
            var kernel = operation.Kernel
                ?? throw new InvalidOperationException($"Row operation '{operation.Identity}' has no kernel.");
            AddStep(new Step(kernel, arguments, flagResult ? null : result, flagResult ? result : null, false, 0f, domain));
        }
        else if (flagResult)
        {
            AddStep(new Step(lift.Kernel, arguments, null, result, true, 0f, domain));
        }
        else
        {
            AddStep(new Step(lift.Kernel, arguments[..^1], result, computed, true, arguments[^1].Number, domain));
        }
    }

    // Adds the step that joins two columns of row validity.
    internal void AddAnd(MathBlockRowValue first, MathBlockRowValue second, MathBlockRowValue result) =>
        AddStep(new Step(MathBlockRowKernels.For("boolean.and@1"), [first, second], null, result, false, 0f, MathBlockDomainContext.Default));

    private void AddStep(Step step)
    {
        if (step.Numbers is { } numbers)
            numbers.Step = steps.Count;
        if (step.Flags is { } flags)
        {
            flags.Step = steps.Count;
            flags.IsFlag = true;
        }

        steps.Add(step);
    }

    // Runs the steps over the rows with unlimited concurrency.
    internal bool[] Run(int rows, int largestChunk) => Run(rows, largestChunk, maximumConcurrency: null);

    // Runs the steps over the rows and returns, for each step, whether it failed: its kernel did not compute every row.
    // An elementwise form never fails, because it writes its fill. The heaviest step sets the chunk: the largest chunk,
    // less where a function is called for each row, and IteratingChunkRows (or one chunk per concurrency slot when bounded)
    // where a function iterates. A null or non-positive maximum concurrency stands for no limit.
    internal bool[] Run(int rows, int largestChunk, int? maximumConcurrency)
    {
        var chunkRows = largestChunk;
        if (heaviest == MathBlockRowWork.EachRow)
        {
            if (chunkRows > EachRowChunkRows)
            {
                MathBlockTrace.RecordLimit(33, chunkRows, EachRowChunkRows);
                chunkRows = EachRowChunkRows;
            }
        }
        else if (heaviest == MathBlockRowWork.Iterating)
        {
            var iteratingChunk = maximumConcurrency is { } concurrency && concurrency > 0
                ? (int)(((long)rows + concurrency - 1) / concurrency)
                : 0;
            if (iteratingChunk < IteratingChunkRows)
            {
                MathBlockTrace.RecordLimit(34, iteratingChunk, IteratingChunkRows);
                iteratingChunk = IteratingChunkRows;
            }

            chunkRows = Math.Min(chunkRows, iteratingChunk);
        }

        AssignRegisters();
        var failed = new bool[steps.Count];
        var chunks = (int)(((long)rows + chunkRows - 1) / chunkRows);
        if (chunks <= 1 || maximumConcurrency == 1)
        {
            MathBlockTrace.RecordBranch(35);
            RunChunk(0, rows, failed);
        }
        else
        {
            var options = new ParallelOptions();
            if (maximumConcurrency is { } degree && degree > 0)
                options.MaxDegreeOfParallelism = degree;
            Parallel.For(
                0,
                chunks,
                options,
                chunk => RunChunk((int)((long)chunk * chunkRows), (int)Math.Min(rows, ((long)chunk + 1) * chunkRows), failed));
        }

        return failed;
    }

    // A register is given back once its last reader has run; a result that nobody reads keeps it for its own step.
    private void AssignRegisters()
    {
        var stepSpan = CollectionsMarshal.AsSpan(steps);
        for (var index = 0; index < stepSpan.Length; index++)
            foreach (var argument in stepSpan[index].Arguments)
                argument.LastReader = index;

        var freeNumbers = new Stack<int>();
        var freeFlags = new Stack<int>();
        for (var index = 0; index < stepSpan.Length; index++)
        {
            ref readonly var step = ref stepSpan[index];
            var numbers = step.Numbers is { NumberArray: null } ? step.Numbers : null;
            var flags = step.Flags is { FlagArray: null } ? step.Flags : null;
            if (numbers is not null)
                numbers.Register = freeNumbers.Count > 0 ? freeNumbers.Pop() : numberRegisters++;
            if (flags is not null)
                flags.Register = freeFlags.Count > 0 ? freeFlags.Pop() : flagRegisters++;

            foreach (var argument in step.Arguments)
            {
                if (argument.Register < 0 || argument.LastReader != index)
                    continue;
                (argument.IsFlag ? freeFlags : freeNumbers).Push(argument.Register);
                // A value that the step reads twice gives its register back once.
                argument.LastReader = -1;
            }

            if (numbers is { LastReader: < 0 })
                freeNumbers.Push(numbers.Register);
            if (flags is { LastReader: < 0 })
                freeFlags.Push(flags.Register);
        }

        for (var index = 0; index < stepSpan.Length; index++)
            stepSpan[index] = stepSpan[index].Resolve();
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private void RunChunk(int start, int end, bool[] failed)
    {
        var remaining = end - start;
        var registerRows = remaining;
        if (registerRows > BlockRows)
        {
            MathBlockTrace.RecordLimit(32, remaining, BlockRows);
            registerRows = BlockRows;
        }

        var rentNumbers = numberRegisters > 0 && registerRows > 0;
        var rentFlags = flagRegisters > 0 && registerRows > 0;
        var numbers = rentNumbers ? ArrayPool<float>.Shared.Rent(numberRegisters * registerRows) : [];
        var flags = rentFlags ? ArrayPool<bool>.Shared.Rent(flagRegisters * registerRows) : [];
        try
        {
            var stepSpan = CollectionsMarshal.AsSpan(steps);
            bool[]? failedInBlock = null;
            var anyFailedInBlock = false;
            while (start < end)
            {
                if (anyFailedInBlock && failedInBlock is not null)
                {
                    failedInBlock.AsSpan().Clear();
                    anyFailedInBlock = false;
                }

                var length = Math.Min(registerRows, end - start);
                for (var index = 0; index < stepSpan.Length; index++)
                {
                    ref readonly var step = ref stepSpan[index];
                    var mayFail = anyFailedInBlock && failedInBlock is not null && AnyArgumentFailed(step.Arguments, failedInBlock);
                    var block = new MathBlockRowBlock
                    {
                        First = Read(in step.First, start, length, numbers, flags, registerRows),
                        Second = step.HasSecond ? Read(in step.Second, start, length, numbers, flags, registerRows) : default,
                        Third = step.HasThird ? Read(in step.Third, start, length, numbers, flags, registerRows) : default,
                        IsForm = step.IsForm,
                        Fill = step.Fill,
                        ArgumentsMayFail = mayFail,
                        Numbers = step.OutputNumberRegister >= 0
                            ? numbers.AsSpan(step.OutputNumberRegister * registerRows, length)
                            : step.OutputNumberArray is { } numberArray
                                ? numberArray.AsSpan(start, length)
                                : default,
                        Flags = step.OutputFlagRegister >= 0
                            ? flags.AsSpan(step.OutputFlagRegister * registerRows, length)
                            : step.OutputFlagArray is { } flagArray
                                ? flagArray.AsSpan(start, length)
                                : default,
                        Domain = step.Domain
                    };
                    var computed = step.IsForm && mayFail ? RunTestedRows(step.Kernel, in block) : step.Kernel(in block);
                    if (!computed && !step.IsForm)
                    {
                        failedInBlock ??= new bool[stepSpan.Length];
                        failedInBlock[index] = true;
                        anyFailedInBlock = true;
                        failed[index] = true;
                    }
                }

                start += length;
            }
        }
        finally
        {
            if (rentNumbers)
                ArrayPool<float>.Shared.Return(numbers);
            if (rentFlags)
                ArrayPool<bool>.Shared.Return(flags);
        }
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static bool AnyArgumentFailed(MathBlockRowValue[] arguments, bool[] failedInBlock)
    {
        foreach (var argument in arguments)
            if (argument.Step >= 0 && failedInBlock[argument.Step])
                return true;
        return false;
    }

    // A form behind a failed step: a row with an argument that is not finite is not computed, without a call.
    private static bool RunTestedRows(MathBlockRowKernel kernel, in MathBlockRowBlock block)
    {
        var computed = true;
        for (var row = 0; row < block.Rows; row++)
        {
            if (Math.IsFinite(block.First[row]) && Math.IsFinite(block.Second[row]) && Math.IsFinite(block.Third[row]))
            {
                var one = block with
                {
                    First = block.First.Slice(row, MathBlockSampleSizes.Single),
                    Second = block.Second.Slice(row, MathBlockSampleSizes.Single),
                    Third = block.Third.Slice(row, MathBlockSampleSizes.Single),
                    Numbers = block.Numbers.IsEmpty ? default : block.Numbers.Slice(row, MathBlockSampleSizes.Single),
                    Flags = block.Flags.IsEmpty ? default : block.Flags.Slice(row, MathBlockSampleSizes.Single)
                };
                computed &= kernel(in one);
            }
            else
            {
                computed &= MathBlockSimd.WriteRow(float.NaN, row, true, block.Fill, block.Numbers, block.Flags);
            }
        }

        return computed;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static MathBlockRowArgument Read(in ArgumentSource source, int start, int length, float[] numbers, bool[] flags, int registerRows)
    {
        return source.Kind switch
        {
            ArgumentKind.NumberRegister => new MathBlockRowArgument((ReadOnlySpan<float>)numbers.AsSpan(source.Offset * registerRows, length)),
            ArgumentKind.NumberArray => source.NumberArray is { } numberArray
                ? new MathBlockRowArgument((ReadOnlySpan<float>)numberArray.AsSpan(source.Offset + start, length))
                : default,
            ArgumentKind.Scalar => new MathBlockRowArgument(source.Number),
            ArgumentKind.FlagRegister => new MathBlockRowArgument((ReadOnlySpan<bool>)flags.AsSpan(source.Offset * registerRows, length)),
            ArgumentKind.FlagArray => source.FlagArray is { } flagArray
                ? new MathBlockRowArgument((ReadOnlySpan<bool>)flagArray.AsSpan(source.Offset + start, length))
                : default,
            ArgumentKind.NumberColumn => source.Value is { } numberValue
                ? new MathBlockRowArgument(numberValue.NumberColumn.Span.Slice(start, length))
                : default,
            ArgumentKind.FlagColumn => source.Value is { } flagValue
                ? new MathBlockRowArgument(flagValue.FlagColumn.Span.Slice(start, length))
                : default,
            _ => default,
        };
    }

    private static ArgumentSource ResolveArgument(MathBlockRowValue value)
    {
        if (value.IsFlag)
        {
            if (value.Register >= 0)
                return ArgumentSource.ForFlagRegister(value.Register);
            if (value.FlagArray is { } flagArray)
                return ArgumentSource.ForFlagArray(flagArray, 0);
            if (MemoryMarshal.TryGetArray(value.FlagColumn, out var flagSegment) && flagSegment.Array is { } backingFlags)
                return ArgumentSource.ForFlagArray(backingFlags, flagSegment.Offset);
            return ArgumentSource.ForFlagColumn(value);
        }

        if (value.Register >= 0)
            return ArgumentSource.ForNumberRegister(value.Register);
        if (value.NumberArray is { } numberArray)
            return ArgumentSource.ForNumberArray(numberArray, 0);
        if (value.NumberColumn.IsEmpty)
            return ArgumentSource.ForScalar(value.Number);
        if (MemoryMarshal.TryGetArray(value.NumberColumn, out var numberSegment) && numberSegment.Array is { } backingNumbers)
            return ArgumentSource.ForNumberArray(backingNumbers, numberSegment.Offset);
        return ArgumentSource.ForNumberColumn(value);
    }

    private enum ArgumentKind : byte
    {
        None,
        Scalar,
        NumberRegister,
        NumberArray,
        NumberColumn,
        FlagRegister,
        FlagArray,
        FlagColumn,
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly struct ArgumentSource
    {
        internal readonly ArgumentKind Kind;
        internal readonly float Number;
        internal readonly int Offset;
        internal readonly float[]? NumberArray;
        internal readonly bool[]? FlagArray;
        internal readonly MathBlockRowValue? Value;

        private ArgumentSource(
            ArgumentKind kind,
            float number,
            int offset,
            float[]? numberArray,
            bool[]? flagArray,
            MathBlockRowValue? value)
        {
            Kind = kind;
            Number = number;
            Offset = offset;
            NumberArray = numberArray;
            FlagArray = flagArray;
            Value = value;
        }

        internal static ArgumentSource Empty => new(ArgumentKind.None, 0f, 0, null, null, null);
        internal static ArgumentSource ForScalar(float number) => new(ArgumentKind.Scalar, number, 0, null, null, null);
        internal static ArgumentSource ForNumberRegister(int register) => new(ArgumentKind.NumberRegister, 0f, register, null, null, null);
        internal static ArgumentSource ForNumberArray(float[] array, int offset) => new(ArgumentKind.NumberArray, 0f, offset, array, null, null);
        internal static ArgumentSource ForNumberColumn(MathBlockRowValue value) => new(ArgumentKind.NumberColumn, 0f, 0, null, null, value);
        internal static ArgumentSource ForFlagRegister(int register) => new(ArgumentKind.FlagRegister, 0f, register, null, null, null);
        internal static ArgumentSource ForFlagArray(bool[] array, int offset) => new(ArgumentKind.FlagArray, 0f, offset, null, array, null);
        internal static ArgumentSource ForFlagColumn(MathBlockRowValue value) => new(ArgumentKind.FlagColumn, 0f, 0, null, null, value);
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly struct Step
    {
        internal readonly MathBlockRowKernel Kernel;
        internal readonly MathBlockRowValue[] Arguments;
        internal readonly MathBlockRowValue? Numbers;
        internal readonly MathBlockRowValue? Flags;
        internal readonly bool IsForm;
        internal readonly float Fill;
        internal readonly MathBlockDomainContext Domain;
        internal readonly ArgumentSource First;
        internal readonly ArgumentSource Second;
        internal readonly ArgumentSource Third;
        internal readonly bool HasSecond;
        internal readonly bool HasThird;
        internal readonly float[]? OutputNumberArray;
        internal readonly int OutputNumberRegister;
        internal readonly bool[]? OutputFlagArray;
        internal readonly int OutputFlagRegister;

        internal Step(
            MathBlockRowKernel kernel,
            MathBlockRowValue[] arguments,
            MathBlockRowValue? numbers,
            MathBlockRowValue? flags,
            bool isForm,
            float fill,
            MathBlockDomainContext domain)
        {
            Kernel = kernel;
            Arguments = arguments;
            Numbers = numbers;
            Flags = flags;
            IsForm = isForm;
            Fill = fill;
            Domain = domain;
            OutputNumberRegister = -1;
            OutputFlagRegister = -1;
        }

        private Step(
            in Step source,
            ArgumentSource first,
            ArgumentSource second,
            ArgumentSource third,
            bool hasSecond,
            bool hasThird,
            float[]? outputNumberArray,
            int outputNumberRegister,
            bool[]? outputFlagArray,
            int outputFlagRegister)
        {
            Kernel = source.Kernel;
            Arguments = source.Arguments;
            Numbers = source.Numbers;
            Flags = source.Flags;
            IsForm = source.IsForm;
            Fill = source.Fill;
            Domain = source.Domain;
            First = first;
            Second = second;
            Third = third;
            HasSecond = hasSecond;
            HasThird = hasThird;
            OutputNumberArray = outputNumberArray;
            OutputNumberRegister = outputNumberRegister;
            OutputFlagArray = outputFlagArray;
            OutputFlagRegister = outputFlagRegister;
        }

        internal Step Resolve()
        {
            var hasSecond = Arguments.Length > MathBlockSampleSizes.Single;
            var hasThird = Arguments.Length > MathBlockSampleSizes.Pair;
            return new Step(
                in this,
                Arguments.Length > 0 ? ResolveArgument(Arguments[0]) : ArgumentSource.Empty,
                hasSecond ? ResolveArgument(Arguments[MathBlockSampleSizes.Single]) : ArgumentSource.Empty,
                hasThird ? ResolveArgument(Arguments[MathBlockSampleSizes.Pair]) : ArgumentSource.Empty,
                hasSecond,
                hasThird,
                Numbers?.NumberArray,
                Numbers is { NumberArray: null } number ? number.Register : -1,
                Flags?.FlagArray,
                Flags is { FlagArray: null } flag ? flag.Register : -1);
        }
    }
}
