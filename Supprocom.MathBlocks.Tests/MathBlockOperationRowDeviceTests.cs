using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Calls <c>mathblocks_operation_row</c> from a consumer-owned kernel in which every thread computes one row by itself, with the family and the
/// opcode of each operation's contract. The rows of the comparisons, the selection and the logic operations are compared bit for bit with what
/// a row is by its rule, and the rule with the processor: its operations on whole vectors, and the comparisons and logic of its row kernels.
/// The rows of the elementwise family are compared bit for bit with <c>mathblocks_elementwise_row</c>.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockOperationRowDeviceTests
{
    private const float Fill = -98_765.25f;
    private const int ElementwiseSourceCount = 53;
    private const int WideBase = 1024;
    private const int Block = 128;

    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    private const string Kernel = """
        // One thread computes one row and no thread waits for another: thread t takes row t, or the row that far from the end.
        extern "C" __global__ void operation_row_probe(
            int family, int opcode, float fill, int rows, int from_the_end, const float* a, const float* b, const float* c, float* values, int* valid)
        {
            int thread = blockIdx.x * blockDim.x + threadIdx.x;
            if (thread >= rows)
                return;
            int row = from_the_end ? rows - 1 - thread : thread;
            float value = 0.0f;
            valid[row] = mathblocks_operation_row(family, opcode, a[row], b[row], c[row], fill, &value) ? 1 : 0;
            values[row] = value;
        }

        // The same row of an elementwise source from mathblocks_elementwise_row.
        extern "C" __global__ void elementwise_row_probe(
            int opcode, float fill, int rows, const float* a, const float* b, const float* c, float* values, int* valid)
        {
            int row = blockIdx.x * blockDim.x + threadIdx.x;
            if (row >= rows)
                return;
            float value = 0.0f;
            valid[row] = mathblocks_elementwise_row(opcode, a[row], b[row], c[row], fill, &value) ? 1 : 0;
            values[row] = value;
        }
        """;
#pragma warning restore MA0136

    private static readonly string[] Operations =
    [
        "vector.equal@1",
        "vector.greater-than@1",
        "vector.less-than@1",
        "vector.select@1",
        "boolean-vector.not@1",
        "boolean-vector.and@1",
        "boolean-vector.or@1",
        "boolean-vector.xor@1"
    ];

    // Zeros of both signs, equal values, numbers that are no flag of 0 or 1, subnormal and huge numbers, both infinities and two NaN.
    private static readonly float[] Grid =
    [
        0f, -0f, 1f, -1f, 0.5f, -0.5f, 2f, 3f, 10f, -10f, 0.1f, 0.9f, 1.03e-37f, float.Epsilon, -float.Epsilon, 1e-10f, 1e10f, 3.16e37f, -3.16e37f,
        float.MaxValue, 0.25f, 100f, 7.5f, 1e5f, float.NaN, float.PositiveInfinity, float.NegativeInfinity, BitConverter.Int32BitsToSingle(unchecked((int)0xFFC00000u))
    ];

    // Rows with their result written out by hand.
    private static readonly NamedRow[] NamedRows =
    [
        new("a NaN on the left of a comparison is a valid 0", "vector.equal@1", float.NaN, 1f, 0f, true, 0f),
        new("a NaN on the right of a comparison is a valid 0", "vector.less-than@1", 1f, float.NaN, 0f, true, 0f),
        new("a NaN on the right of a comparison is a valid 0", "vector.greater-than@1", 1f, float.NaN, 0f, true, 0f),
        new("a NaN equals no NaN", "vector.equal@1", float.NaN, float.NaN, 0f, true, 0f),
        new("an infinity compares as the number it is", "vector.greater-than@1", float.PositiveInfinity, float.NegativeInfinity, 0f, true, 1f),
        new("an infinity equals itself", "vector.equal@1", float.NegativeInfinity, float.NegativeInfinity, 0f, true, 1f),
        new("+0 equals -0", "vector.equal@1", 0f, -0f, 0f, true, 1f),
        new("-0 is not less than +0", "vector.less-than@1", -0f, 0f, 0f, true, 0f),
        new("a NaN as the flag of the selection counts as set", "vector.select@1", float.NaN, 2f, 3f, true, 2f),
        new("-0 as the flag of the selection is not set", "vector.select@1", -0f, 2f, 3f, true, 3f),
        new("a number that is not 0 counts as set", "vector.select@1", 0.5f, 2f, 3f, true, 2f),
        new("a chosen infinity makes the row invalid", "vector.select@1", 1f, float.PositiveInfinity, 3f, false, Fill),
        new("a chosen NaN makes the row invalid", "vector.select@1", 0f, 2f, float.NaN, false, Fill),
        new("an infinity that is not chosen is not looked at", "vector.select@1", 0f, float.PositiveInfinity, 3f, true, 3f),
        new("a NaN that is not chosen is not looked at", "vector.select@1", 1f, 2f, float.NaN, true, 2f),
        new("the selection keeps the sign of a chosen zero", "vector.select@1", 1f, -0f, 3f, true, -0f),
        new("-0 as a flag is not set", "boolean-vector.not@1", -0f, 0f, 0f, true, 1f),
        new("a NaN as a flag counts as set", "boolean-vector.not@1", float.NaN, 0f, 0f, true, 0f),
        new("a NaN as a flag counts as set", "boolean-vector.and@1", float.NaN, 1f, 0f, true, 1f),
        new("-0 as a flag is not set", "boolean-vector.or@1", -0f, 0f, 0f, true, 0f),
        new("two set flags are not different", "boolean-vector.xor@1", 2f, float.NegativeInfinity, 0f, true, 0f),
        new("a set and an unset flag are different", "boolean-vector.xor@1", -0f, 1f, 0f, true, 1f)
    ];

    /// <summary>Verifies each of the eight operations gives, for every combination of the grid's values, the row its rule gives, whichever thread computes the row.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAOperationRowGivesTheRowsOfTheComparisonsTheSelectionAndTheLogic()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var rows = Rows.OfGrid(Grid);
        using var card = new Card(rows);
        var differences = new List<string>();
        foreach (var identity in Operations)
        {
            var operation = MathBlockCudaDeviceModule.GetOperation(identity);
            var expected = Expected(identity, rows);
            Compare(identity, "thread t takes row t", rows, expected, card.OperationRows((int)operation.Family, operation.Opcode, fromTheEnd: false, Block), differences);
            Compare(identity, "thread t takes the row t from the end", rows, expected, card.OperationRows((int)operation.Family, operation.Opcode, fromTheEnd: true, Block), differences);
            Compare(identity, "blocks of one thread", rows, expected, card.OperationRows((int)operation.Family, operation.Opcode, fromTheEnd: false, 1), differences);
        }

        Assert.True(differences.Count == 0, string.Join(Environment.NewLine, differences));
    }

    /// <summary>Verifies the rows whose result is written out by hand: NaN in a comparison, NaN and -0 as a flag, a chosen infinity.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAOperationRowGivesTheNamedRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var rows = new Rows(
            Array.ConvertAll(NamedRows, row => row.A),
            Array.ConvertAll(NamedRows, row => row.B),
            Array.ConvertAll(NamedRows, row => row.C));
        using var card = new Card(rows);
        var differences = new List<string>();
        for (var index = 0; index < NamedRows.Length; index++)
        {
            var named = NamedRows[index];
            var operation = MathBlockCudaDeviceModule.GetOperation(named.Identity);
            var (values, valid) = card.OperationRows((int)operation.Family, operation.Opcode, fromTheEnd: false, Block);
            var rule = Rule(named.Identity, named.A, named.B, named.C);
            if (valid[index] != (named.Valid ? 1 : 0) || values[index] != Bits(named.Value))
                differences.Add($"{named.Identity} ({named.A:R}, {named.B:R}, {named.C:R}), {named.Name}: the card gives {Text(values[index], valid[index])}");
            if (rule.Valid != named.Valid || Bits(rule.Value) != Bits(named.Value))
                differences.Add($"{named.Identity} ({named.A:R}, {named.B:R}, {named.C:R}), {named.Name}: the rule gives {Text(Bits(rule.Value), rule.Valid ? 1 : 0)}");
        }

        Assert.True(differences.Count == 0, string.Join(Environment.NewLine, differences));
    }

    /// <summary>Verifies the rule of the rows is the processor's: its eight operations on vectors of every finite combination, and the comparisons and logic of its row kernels on every value of the grid.</summary>
    [Fact]
    public void TheRuleOfTheRowsIsTheProcessors()
    {
        var differences = new List<string>();
        var finite = Array.FindAll(Grid, float.IsFinite);
        float[] flags = [0f, 1f];
        foreach (var identity in Operations)
        {
            var logic = identity.StartsWith("boolean-vector.", StringComparison.Ordinal);
            var selection = string.Equals(identity, "vector.select@1", StringComparison.Ordinal);
            var rows = Rows.OfGrids(logic || selection ? flags : finite, logic ? flags : finite, selection ? finite : [0f]);
            CompareWithTheOperation(identity, rows, differences);
            if (!selection)
                CompareWithTheRowKernel(identity, logic ? Rows.OfGrids(flags, flags, [0f]) : Rows.OfGrids(Grid, Grid, [0f]), differences);
        }

        Assert.True(differences.Count == 0, string.Join(Environment.NewLine, differences));
    }

    /// <summary>Verifies family 12 gives, for every elementwise source in both forms and both opcode encodings, the row of <c>mathblocks_elementwise_row</c>.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAOperationRowGivesTheElementwiseRowForTheElementwiseFamily()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var rows = Rows.OfGrid(Grid);
        using var card = new Card(rows);
        var family = (int)MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.add@1").Family;
        var differences = new List<string>();
        for (var form = 0; form < 2 * ElementwiseSourceCount; form++)
        {
            foreach (var opcode in (int[])[form, WideBase + form])
            {
                var (values, valid) = card.OperationRows(family, opcode, fromTheEnd: false, Block);
                var (oldValues, oldValid) = card.ElementwiseRows(opcode);
                for (var row = 0; row < rows.Count && differences.Count < 20; row++)
                {
                    if (values[row] != oldValues[row] || valid[row] != oldValid[row])
                        differences.Add($"opcode {opcode} ({rows.A[row]:R}, {rows.B[row]:R}, {rows.C[row]:R}): {Text(values[row], valid[row])}, mathblocks_elementwise_row gives {Text(oldValues[row], oldValid[row])}");
                }
            }
        }

        Assert.True(differences.Count == 0, string.Join(Environment.NewLine, differences));
    }

    /// <summary>Verifies another family, and an opcode of the Vector family that is none of the eight, writes the fill and returns false.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAOperationRowGivesTheFillForAFamilyOrAnOpcodeWithoutARow()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var rows = Rows.OfGrids(Grid, [0f, 1f, float.NaN], [2f]);
        using var card = new Card(rows);
        var vector = (int)MathBlockCudaDeviceModule.GetOperation("vector.equal@1").Family;
        var elementwise = (int)MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.add@1").Family;
        var taken = Array.ConvertAll(Operations, identity => MathBlockCudaDeviceModule.GetOperation(identity).Opcode);
        var differences = new List<string>();
        for (var family = -2; family <= 16; family++)
        {
            if (family == elementwise)
                continue;
            for (var opcode = -2; opcode <= 130; opcode++)
            {
                if (family == vector && Array.IndexOf(taken, opcode) >= 0)
                    continue;
                var (values, valid) = card.OperationRows(family, opcode, fromTheEnd: false, Block);
                for (var row = 0; row < rows.Count && differences.Count < 20; row++)
                {
                    if (valid[row] != 0 || values[row] != Bits(Fill))
                        differences.Add($"family {family} opcode {opcode} ({rows.A[row]:R}, {rows.B[row]:R}, {rows.C[row]:R}): {Text(values[row], valid[row])}");
                }
            }
        }

        Assert.True(differences.Count == 0, string.Join(Environment.NewLine, differences));
    }

    // What a row is: whether it is valid, and its value. A flag is 1 or 0 in a result, and an argument that is a flag is set when it is not 0.
    private static (bool Valid, float Value) Rule(string identity, float a, float b, float c) => identity switch
    {
        "vector.equal@1" => (true, a == b ? 1f : 0f),
        "vector.greater-than@1" => (true, a > b ? 1f : 0f),
        "vector.less-than@1" => (true, a < b ? 1f : 0f),
        "vector.select@1" => Chosen(a != 0f ? b : c),
        "boolean-vector.not@1" => (true, a != 0f ? 0f : 1f),
        "boolean-vector.and@1" => (true, a != 0f && b != 0f ? 1f : 0f),
        "boolean-vector.or@1" => (true, a != 0f || b != 0f ? 1f : 0f),
        "boolean-vector.xor@1" => (true, (a != 0f) != (b != 0f) ? 1f : 0f),
        _ => throw new ArgumentOutOfRangeException(nameof(identity), identity, "The operation is none of the eight.")
    };

    private static (bool Valid, float Value) Chosen(float value) => float.IsFinite(value) ? (true, value) : (false, Fill);

    private static (uint[] Values, int[] Valid) Expected(string identity, Rows rows)
    {
        var values = new uint[rows.Count];
        var valid = new int[rows.Count];
        for (var row = 0; row < rows.Count; row++)
        {
            var rule = Rule(identity, rows.A[row], rows.B[row], rows.C[row]);
            values[row] = Bits(rule.Value);
            valid[row] = rule.Valid ? 1 : 0;
        }

        return (values, valid);
    }

    private static void Compare(string identity, string order, Rows rows, (uint[] Values, int[] Valid) expected, (uint[] Values, int[] Valid) actual, List<string> differences)
    {
        for (var row = 0; row < rows.Count && differences.Count < 20; row++)
        {
            if (expected.Values[row] != actual.Values[row] || expected.Valid[row] != actual.Valid[row])
            {
                differences.Add(
                    $"{identity} ({rows.A[row]:R}, {rows.B[row]:R}, {rows.C[row]:R}), {order}: the card gives {Text(actual.Values[row], actual.Valid[row])}, " +
                    $"the rule {Text(expected.Values[row], expected.Valid[row])}");
            }
        }
    }

    // The processor's operation on whole vectors: every row is valid, and a flag of the result is the rule's 1 or 0.
    private static void CompareWithTheOperation(string identity, Rows rows, List<string> differences)
    {
        var operation = MathBlockCatalog.Standard.Get(identity[..identity.IndexOf('@', StringComparison.Ordinal)]);
        var logic = identity.StartsWith("boolean-vector.", StringComparison.Ordinal);
        var selection = string.Equals(identity, "vector.select@1", StringComparison.Ordinal);
        var first = logic || selection ? MathBlockValue.BooleanVector(rows.A.Select(flag => flag != 0f)) : MathBlockValue.Vector(rows.A);
        var second = logic ? MathBlockValue.BooleanVector(rows.B.Select(flag => flag != 0f)) : MathBlockValue.Vector(rows.B);
        var result = string.Equals(identity, "boolean-vector.not@1", StringComparison.Ordinal) ? operation.Evaluate([first])
            : selection ? operation.Evaluate([first, second, MathBlockValue.Vector(rows.C)])
            : operation.Evaluate([first, second]);
        Assert.True(result.IsValid, $"{identity}: {result.InvalidReason}");
        var values = selection ? result.AsVector().ToArray() : Array.ConvertAll(result.AsBooleanVector().ToArray(), flag => flag ? 1f : 0f);
        for (var row = 0; row < rows.Count && differences.Count < 20; row++)
        {
            var rule = Rule(identity, rows.A[row], rows.B[row], rows.C[row]);
            if (!rule.Valid || Bits(rule.Value) != Bits(values[row]))
            {
                differences.Add(
                    $"{identity} ({rows.A[row]:R}, {rows.B[row]:R}, {rows.C[row]:R}): the processor's operation gives {values[row]:R}, " +
                    $"the rule {Text(Bits(rule.Value), rule.Valid ? 1 : 0)}");
            }
        }
    }

    // The comparison or logic function of the processor's row kernel, which a row program calls for every row, NaN and infinities included.
    private static void CompareWithTheRowKernel(string identity, Rows rows, List<string> differences)
    {
        var name = identity switch
        {
            "vector.equal@1" => "EqualOp",
            "vector.greater-than@1" => "GreaterThanOp",
            "vector.less-than@1" => "LessThanOp",
            "boolean-vector.not@1" => "NotOp",
            "boolean-vector.and@1" => "AndOp",
            "boolean-vector.or@1" => "OrOp",
            _ => "XorOp"
        };
        var logic = identity.StartsWith("boolean-vector.", StringComparison.Ordinal);
        var function = typeof(MathBlockCatalog).Assembly.GetType($"Supprocom.MathBlocks.MathBlockSimd+{name}", throwOnError: true)!
            .GetMethod("ApplyScalar", BindingFlags.Static | BindingFlags.Public, logic ? [typeof(bool), typeof(bool)] : [typeof(float), typeof(float)])!;
        for (var row = 0; row < rows.Count && differences.Count < 20; row++)
        {
            object[] arguments = logic ? [rows.A[row] != 0f, rows.B[row] != 0f] : [rows.A[row], rows.B[row]];
            var flag = (bool)function.Invoke(null, arguments)!;
            var rule = Rule(identity, rows.A[row], rows.B[row], rows.C[row]);
            if (!rule.Valid || rule.Value != (flag ? 1f : 0f))
            {
                differences.Add(
                    $"{identity} ({rows.A[row]:R}, {rows.B[row]:R}): the processor's row kernel gives {flag}, the rule {Text(Bits(rule.Value), rule.Valid ? 1 : 0)}");
            }
        }
    }

    private static uint Bits(float value) => BitConverter.SingleToUInt32Bits(value);

    private static string Text(uint bits, int valid) =>
        string.Create(CultureInfo.InvariantCulture, $"{BitConverter.UInt32BitsToSingle(bits):R} (0x{bits:X8}), {(valid != 0 ? "valid" : "invalid")}");

    private sealed record NamedRow(string Name, string Identity, float A, float B, float C, bool Valid, float Value);

    // The three arguments of every row.
    private sealed record Rows(float[] A, float[] B, float[] C)
    {
        internal int Count => A.Length;

        // Every combination of the grid's values as the three arguments.
        internal static Rows OfGrid(float[] grid) => OfGrids(grid, grid, grid);

        internal static Rows OfGrids(float[] first, float[] second, float[] third)
        {
            var count = first.Length * second.Length * third.Length;
            var a = new float[count];
            var b = new float[count];
            var c = new float[count];
            for (var row = 0; row < count; row++)
            {
                a[row] = first[row % first.Length];
                b[row] = second[row / first.Length % second.Length];
                c[row] = third[row / (first.Length * second.Length)];
            }

            return new Rows(a, b, c);
        }
    }

    // The module with the probes, the rows on the card, and the device and host memory of one test.
    private sealed class Card : IDisposable
    {
        private readonly List<ulong> buffers = [];
        private readonly List<IntPtr> host = [];
        private readonly int rows;
        private readonly ulong a;
        private readonly ulong b;
        private readonly ulong c;
        private readonly ulong values;
        private readonly ulong valid;
        private IntPtr marks;
        private IntPtr module;

        public Card(Rows rows)
        {
            Driver.Initialize();
            Driver.Require(Driver.cuModuleLoadData(out module, MathBlockCudaTestPtx.Compile(Kernel, "operation-row.cu")), "cuModuleLoadData");
            this.rows = rows.Count;
            a = Upload(rows.A);
            b = Upload(rows.B);
            c = Upload(rows.C);
            values = Allocate(rows.Count * sizeof(float));
            valid = Allocate(rows.Count * sizeof(int));
            marks = Marshal.AllocHGlobal(rows.Count * sizeof(uint));
            var mark = new int[rows.Count];
            Array.Fill(mark, unchecked((int)0xDEADBEEFu));
            Marshal.Copy(mark, 0, marks, mark.Length);
        }

        // Every row from mathblocks_operation_row, in blocks of the given threads: the values as bits, and the validity.
        public (uint[] Values, int[] Valid) OperationRows(int family, int opcode, bool fromTheEnd, int block)
        {
            Launch(
                "operation_row_probe",
                block,
                [Box(family), Box(opcode), Box(Fill), Box(rows), Box(fromTheEnd ? 1 : 0), Box(a), Box(b), Box(c), Box(values), Box(valid)]);
            return (Download(values), Array.ConvertAll(Download(valid), value => unchecked((int)value)));
        }

        // Every row from mathblocks_elementwise_row.
        public (uint[] Values, int[] Valid) ElementwiseRows(int opcode)
        {
            Launch("elementwise_row_probe", Block, [Box(opcode), Box(Fill), Box(rows), Box(a), Box(b), Box(c), Box(values), Box(valid)]);
            return (Download(values), Array.ConvertAll(Download(valid), value => unchecked((int)value)));
        }

        public void Dispose()
        {
            Release();
            Marshal.FreeHGlobal(marks);
            marks = IntPtr.Zero;
            for (var index = 0; index < buffers.Count; index++)
                _ = Driver.cuMemFree(buffers[index]);
            buffers.Clear();
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
            module = IntPtr.Zero;
        }

        // The results are filled with a value that is neither a result nor the fill before every launch, so a row that no thread wrote shows.
        private void Launch(string entryPoint, int block, IntPtr[] arguments)
        {
            Driver.Require(Driver.cuMemcpyHtoD(values, marks, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyHtoD");
            Driver.Require(Driver.cuMemcpyHtoD(valid, marks, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyHtoD");
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, entryPoint), "cuModuleGetFunction");
            var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
            host.Add(parameterArray);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, arguments[index]);
            Driver.Require(
                Driver.cuLaunchKernel(function, (uint)((rows + block - 1) / block), 1, 1, (uint)block, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero),
                "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            Release();
        }

        private void Release()
        {
            for (var index = 0; index < host.Count; index++)
                Marshal.FreeHGlobal(host[index]);
            host.Clear();
        }

        private ulong Allocate(int bytes)
        {
            Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((uint)bytes)), "cuMemAlloc");
            buffers.Add(pointer);
            return pointer;
        }

        private ulong Upload(float[] numbers)
        {
            var bytes = numbers.Length * sizeof(float);
            var pointer = Allocate(bytes);
            var staging = Marshal.AllocHGlobal(bytes);
            try
            {
                Marshal.Copy(numbers, 0, staging, numbers.Length);
                Driver.Require(Driver.cuMemcpyHtoD(pointer, staging, new UIntPtr((uint)bytes)), "cuMemcpyHtoD");
            }
            finally
            {
                Marshal.FreeHGlobal(staging);
            }

            return pointer;
        }

        private IntPtr Box(int value) => LaunchMemory.Box(value, host);

        private IntPtr Box(float value) => LaunchMemory.Box(value, host);

        private IntPtr Box(ulong value) => LaunchMemory.Box(value, host);

        private uint[] Download(ulong device)
        {
            var staging = Marshal.AllocHGlobal(rows * sizeof(uint));
            try
            {
                Driver.Require(Driver.cuMemcpyDtoH(staging, device, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyDtoH");
                var bits = new int[rows];
                Marshal.Copy(staging, bits, 0, rows);
                return Array.ConvertAll(bits, value => unchecked((uint)value));
            }
            finally
            {
                Marshal.FreeHGlobal(staging);
            }
        }
    }
}
