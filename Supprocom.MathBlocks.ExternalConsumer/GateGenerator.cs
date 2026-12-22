using System.Globalization;

namespace Supprocom.MathBlocks.ExternalConsumer;

// Builds the input sets of every operation, one class at a time. Each operation has its own random sequence, seeded from the
// run seed and the operation identity, so adding or dropping an operation changes no other operation's inputs.
internal sealed class GateGenerator
{
    public const string ClassRegression = "1 regression case";
    public const string ClassOrdinary = "2 ordinary values, several lengths";
    public const string ClassExtreme = "3 extreme values";
    public const string ClassInvalid = "4 invalid input values";
    public const string ClassEmpty = "5 empty vectors";
    public const string ClassMismatch = "6 mismatched lengths";
    public const string ClassParameter = "7 scalar parameters at the range edge";
    public const string ClassChain = "8 one result as the next input";
    public const string ClassCombination = "9 edge parameter with edge data";
    public const string ClassNonFinite = "10 NaN/infinity rows in a slot";

    private static readonly int[] Lengths = [1, 2, 3, 7, 32, 129];

    // Operations a chain needs that the CUDA contract list lacks; the gate fails on any.
    public static SortedSet<string> MissingChained { get; } = new(StringComparer.Ordinal);

    private readonly int seed;
    private readonly MathBlockCudaOperationContract contract;
    private readonly Dictionary<string, MathBlockCudaOperationContract> operations;
    private readonly List<GateCase> cases = [];
    private SeededRandom random = new(0);

    private GateGenerator(
        int seed,
        MathBlockCudaOperationContract contract,
        Dictionary<string, MathBlockCudaOperationContract> operations)
    {
        this.seed = seed;
        this.contract = contract;
        this.operations = operations;
    }

    public static GateCase[] Build(int seed, IReadOnlyList<MathBlockCudaOperationContract> contracts, string? only)
    {
        var byIdentity = contracts.ToDictionary(item => item.Identity, StringComparer.Ordinal);
        var result = new List<GateCase>();
        foreach (var item in contracts)
            if (only is null || item.Identity.Contains(only, StringComparison.Ordinal))
                result.AddRange(new GateGenerator(seed, item, byIdentity).Generate());
        return [.. result];
    }

    private static uint Fnv(string text)
    {
        var hash = 2166136261u;
        foreach (var character in text)
            hash = unchecked((hash ^ character) * 16777619u);
        return hash;
    }

    private List<GateCase> Generate()
    {
        random = new SeededRandom(unchecked((int)(Fnv(contract.Identity) ^ (uint)seed)));
        foreach (var regression in contract.RegressionCases)
        {
            var inputs = regression.Inputs.ToArray();
            Add(ClassRegression, regression.Name, inputs, inputs);
            AddOrdinary(inputs);
            AddExtremes(inputs);
            AddInvalid(inputs);
            AddEmpty(inputs);
            AddMismatch(inputs);
            AddParameters(inputs);
            AddChains(inputs);
            AddCombinations(inputs);
        }
        return cases;
    }

    private void Add(string group, string label, MathBlockValue[] inputs, MathBlockValue[] planInputs, ChainStage? chain = null)
    {
        var item = new GateCase
        {
            Group = group,
            Label = label,
            Contract = contract,
            Inputs = inputs,
            PlanInputs = planInputs,
            Chain = chain
        };
        Finish(item);
        cases.Add(item);
    }

    // Plans for the prototypes and evaluates on CoreCLR; a refusal of either is kept in the case.
    private static void Finish(GateCase item)
    {
        try
        {
            item.Plan1 = item.Contract.PlanCUDA(item.PlanInputs);
            if (item.Chain is { } chain)
            {
                var prototype = TryEvaluate(item.Contract, item.PlanInputs, out _);
                if (!prototype.IsValid)
                    prototype = item.Contract.EvaluateCoreCLR(chain.Fallback);
                item.Plan2 = chain.Contract.PlanCUDA(ChainInputs(chain, prototype));
            }
        }
        catch (Exception exception) when (exception is ArgumentException or InvalidOperationException or NotSupportedException
                                              or OverflowException or ArgumentOutOfRangeException)
        {
            item.PlanError = $"{exception.GetType().Name}: {exception.Message}";
        }

        item.Expected = TryEvaluate(item.Contract, item.Inputs, out var error);
        item.CoreClrError = error;
        if (item.Chain is { } stage && error is null)
        {
            item.Expected = TryEvaluate(stage.Contract, ChainInputs(stage, item.Expected), out error);
            item.CoreClrError = error;
        }
    }

    private static MathBlockValue[] ChainInputs(ChainStage chain, MathBlockValue previous) =>
        [.. chain.References.Select(reference => reference < 0 ? previous : chain.Extra[reference])];

    // CoreCLR's result; an exception becomes an invalid value and its text goes to error.
    private static MathBlockValue TryEvaluate(MathBlockCudaOperationContract item, MathBlockValue[] inputs, out string? error)
    {
        error = null;
        try
        {
            return item.EvaluateCoreCLR(inputs);
        }
        // Any exception CoreCLR throws for an input is recorded as that input's outcome.
#pragma warning disable CA1031
        catch (Exception exception)
#pragma warning restore CA1031
        {
            error = $"{exception.GetType().Name}: {exception.Message}";
            return MathBlockValue.Invalid(MathBlockType.Scalar(), "CoreCLR threw");
        }
    }

    // ---- class 2 ----

    private void AddOrdinary(MathBlockValue[] baseInputs)
    {
        var hasDimensions = baseInputs.Any(value => GateValues.Dims(value).First > 0);
        if (hasDimensions)
        {
            foreach (var length in Lengths)
            {
                var shifted = Remap(baseInputs, length);
                var inputs = shifted.Select((dims, index) => Ordinary(baseInputs[index], dims.First, dims.Second)).ToArray();
                Add(ClassOrdinary, $"length {length}", inputs, inputs);
            }
        }
        for (var draw = 0; draw < 2; draw++)
        {
            var inputs = baseInputs.Select(value => Ordinary(value, GateValues.Dims(value).First, GateValues.Dims(value).Second)).ToArray();
            Add(ClassOrdinary, $"regression shape, draw {draw}", inputs, inputs);
        }
    }

    // Every dimension d of the case becomes d - smallest + length, so equal dimensions stay equal and differences stay.
    private static (int First, int Second)[] Remap(MathBlockValue[] inputs, int length)
    {
        var smallest = inputs.SelectMany(value => new[] { GateValues.Dims(value).First, GateValues.Dims(value).Second })
            .Where(dimension => dimension > 0).DefaultIfEmpty(0).Min();
        int Map(int dimension) => dimension > 0 ? dimension - smallest + length : 0;
        return [.. inputs.Select(value => (Map(GateValues.Dims(value).First), Map(GateValues.Dims(value).Second)))];
    }

    // Ordinary values in the range of the regression values of the argument: integers when those are integers, in order
    // when those are in order, summing to one when those do.
    private MathBlockValue Ordinary(MathBlockValue template, int first, int second)
    {
        if (template.Type.Kind == MathBlockValueKind.RunSet)
            return template;
        var source = GateValues.Flat(template);
        var count = ElementCount(template, first, second);
        var draws = new float[count];
        var isBoolean = template.Type.Kind is MathBlockValueKind.Boolean or MathBlockValueKind.BooleanVector;
        if (isBoolean)
        {
            for (var index = 0; index < count; index++)
                draws[index] = random.Next(2);
            return GateValues.Build(template, first, second, index => draws[index]);
        }
        var low = source.Length == 0 ? 0f : source.Min();
        var high = source.Length == 0 ? 1f : source.Max();
        var integral = source.All(item => item == MathF.Floor(item));
        for (var index = 0; index < count; index++)
            draws[index] = Draw(low, high, integral);
        if (template.Type.Kind == MathBlockValueKind.Vector && source.Length >= 2)
        {
            if (source.Zip(source.Skip(1), (a, b) => a < b).All(flag => flag))
                Array.Sort(draws);
            else if (source.Zip(source.Skip(1), (a, b) => a > b).All(flag => flag))
                Array.Sort(draws, (a, b) => b.CompareTo(a));
            var total = source.Sum();
            if (source.All(item => item >= 0f) && MathF.Abs(total - 1f) < 1e-6f && draws.Sum() > 0f)
            {
                var sum = draws.Sum();
                for (var index = 0; index < count; index++)
                    draws[index] /= sum;
            }
        }
        return GateValues.Build(template, first, second, index => draws[index]);
    }

    private float Draw(float low, float high, bool integral)
    {
        if (low == high)
        {
            if (integral)
                return Math.Max(low >= 0 ? 0 : float.MinValue, low + random.Next(-2, 3));
            return low == 0f ? random.NextSingle() : low * (0.5f + random.NextSingle());
        }
        if (integral && high - low < 1e9f)
            return random.NextInt64((long)low, (long)high + 1);
        return low + ((high - low) * random.NextSingle());
    }

    private static int ElementCount(MathBlockValue template, int first, int second) => template.Type.Kind switch
    {
        MathBlockValueKind.Scalar or MathBlockValueKind.Boolean => 1,
        MathBlockValueKind.Complex => 2,
        MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector => first,
        MathBlockValueKind.Matrix => first * second,
        MathBlockValueKind.ComplexVector or MathBlockValueKind.PointSet => first * 2,
        MathBlockValueKind.ComplexMatrix => first * second * 2,
        MathBlockValueKind.Graph => template.AsGraph().Count,
        _ => 0
    };

    // ---- class 3 ----

    private static readonly (string Name, Func<int, float> Pattern)[] ExtremePatterns = BuildPatterns();

    private static (string, Func<int, float>)[] BuildPatterns()
    {
        var smallestSubnormal = BitConverter.Int32BitsToSingle(1);
        var largestSubnormal = BitConverter.Int32BitsToSingle(0x007FFFFF);
        var smallestNormal = BitConverter.Int32BitsToSingle(0x00800000);
        var aboveOne = MathF.BitIncrement(1f);
        var belowOne = MathF.BitDecrement(1f);
        var fills = new (string, float)[]
        {
            ("+0", 0f), ("-0", -0f), ("smallest subnormal", smallestSubnormal), ("largest subnormal", largestSubnormal),
            ("smallest normal", smallestNormal), ("largest finite", float.MaxValue), ("-largest finite", -float.MaxValue),
            ("1", 1f), ("1+ulp", aboveOne), ("1-ulp", belowOne), ("1e30", 1e30f), ("1e-30", 1e-30f), ("2^64", 1.8446744e19f)
        };
        var alternates = new (string, float, float)[]
        {
            ("largest finite|smallest subnormal", float.MaxValue, smallestSubnormal),
            ("1e30|1e-30", 1e30f, 1e-30f),
            ("1e20|1e-20", 1e20f, 1e-20f),
            ("1|1+ulp", 1f, aboveOne),
            ("1|1-ulp", 1f, belowOne),
            ("largest finite|-largest finite", float.MaxValue, -float.MaxValue)
        };
        var result = new List<(string, Func<int, float>)>();
        foreach (var (name, value) in fills)
            result.Add(($"all {name}", _ => value));
        foreach (var (name, first, second) in alternates)
            result.Add(($"alternating {name}", index => index % 2 == 0 ? first : second));
        return [.. result];
    }

    private void AddExtremes(MathBlockValue[] baseInputs)
    {
        var hasVectors = baseInputs.Any(value => GateValues.IsVectorLike(value.Type.Kind) && GateValues.IsNumericKind(value.Type.Kind));
        var hasScalars = baseInputs.Any(value => value.Type.Kind is MathBlockValueKind.Scalar or MathBlockValueKind.Complex);
        foreach (var (name, pattern) in ExtremePatterns)
        {
            foreach (var withParameters in hasVectors && hasScalars ? new[] { true, false } : new[] { true })
            {
                var inputs = baseInputs.Select(value =>
                {
                    var isParameter = !GateValues.IsVectorLike(value.Type.Kind);
                    var skip = (isParameter && !withParameters) || value.Type.Kind == MathBlockValueKind.RunSet;
                    var isBoolean = value.Type.Kind is MathBlockValueKind.Boolean;
                    return skip || isBoolean
                        ? value
                        : GateValues.Build(value, GateValues.Dims(value).First, GateValues.Dims(value).Second, pattern);
                }).ToArray();
                var label = withParameters ? name : $"{name}, vectors only";
                Add(ClassExtreme, label, inputs, inputs);
            }
        }
    }

    // ---- class 4 ----

    private void AddInvalid(MathBlockValue[] baseInputs)
    {
        for (var index = 0; index < baseInputs.Length; index++)
        {
            var inputs = (MathBlockValue[])baseInputs.Clone();
            inputs[index] = InvalidLike(baseInputs[index]);
            Add(ClassInvalid, $"argument {index} invalid", inputs, baseInputs);
        }
        if (baseInputs.Length > 1)
            Add(ClassInvalid, "every argument invalid", [.. baseInputs.Select(InvalidLike)], baseInputs);
    }

    private static MathBlockValue InvalidLike(MathBlockValue value) =>
        MathBlockValue.Invalid(value.Type, "gate: invalid input value");

    // ---- class 5 ----

    private static MathBlockValue? EmptyLike(MathBlockValue value)
    {
        if (!GateValues.IsVectorLike(value.Type.Kind) || value.Type.Kind == MathBlockValueKind.RunSet)
            return null;
        try
        {
            return GateValues.Build(value, 0, 0, _ => 0f);
        }
        catch (ArgumentException)
        {
            return null;
        }
    }

    private void AddEmpty(MathBlockValue[] baseInputs)
    {
        var empties = baseInputs.Select(EmptyLike).ToArray();
        if (empties.All(item => item is null))
            return;
        Add(ClassEmpty, "every vector argument empty", [.. baseInputs.Select((value, index) => empties[index] ?? value)], baseInputs.Select((value, index) => empties[index] ?? value).ToArray());
        for (var index = 0; index < baseInputs.Length; index++)
        {
            // With a single vector argument "that one empty" is the case above.
            if (empties[index] is not { } empty || !empties.Where(item => item is not null).Skip(1).Any())
                continue;
            var inputs = (MathBlockValue[])baseInputs.Clone();
            inputs[index] = empty;
            Add(ClassEmpty, $"argument {index} empty, others as regression", inputs, inputs);
        }
    }

    // ---- class 6 ----

    private void AddMismatch(MathBlockValue[] baseInputs)
    {
        for (var index = 0; index < baseInputs.Length; index++)
        {
            var value = baseInputs[index];
            if (!GateValues.IsVectorLike(value.Type.Kind) || value.Type.Kind == MathBlockValueKind.RunSet)
                continue;
            var (first, second) = GateValues.Dims(value);
            var source = GateValues.Flat(value);
            var candidates = new List<(string Name, int First, int Second)>
            {
                ("longer by one", first + 1, second),
                ("shorter by one", first - 1, second)
            };
            if (second > 0)
            {
                candidates.Add(("one more column", first, second + 1));
                candidates.Add(("one fewer column", first, second - 1));
            }
            foreach (var (name, newFirst, newSecond) in candidates)
            {
                if (newFirst < 1 || (second > 0 && newSecond < 1))
                    continue;
                var inputs = (MathBlockValue[])baseInputs.Clone();
                try
                {
                    inputs[index] = GateValues.Build(value, newFirst, newSecond, k => source.Length == 0 ? 0.5f : source[k % source.Length]);
                }
                catch (ArgumentException)
                {
                    continue;
                }
                Add(ClassMismatch, $"argument {index} {name}", inputs, inputs);
            }
        }
    }

    // ---- class 7 ----

    private static readonly float[] ParameterGrid =
    [
        0f, -1f, 0.5f, 2f, 16777216f, 1e9f, 1e30f, float.MaxValue, -float.MaxValue, 1e-30f,
        BitConverter.Int32BitsToSingle(1)
    ];

    private void AddParameters(MathBlockValue[] baseInputs)
    {
        for (var index = 0; index < baseInputs.Length; index++)
        {
            if (baseInputs[index].Type.Kind != MathBlockValueKind.Scalar)
                continue;
            var unit = baseInputs[index].Type.Unit;
            var original = baseInputs[index].AsScalar();
            bool Accepts(float candidate)
            {
                var inputs = (MathBlockValue[])baseInputs.Clone();
                inputs[index] = MathBlockValue.Scalar(candidate, unit);
                var result = TryEvaluate(contract, inputs, out var error);
                return error is null && result.IsValid;
            }

            var grid = new SortedSet<float>(ParameterGrid) { original, -original };
            if (original == MathF.Floor(original))
            {
                grid.Add(original + 0.5f);
                grid.Add(original - 0.5f);
            }
            var edges = new SortedSet<float>();
            var states = grid.Select(point => (Point: point, Accepted: Accepts(point))).ToArray();
            var transitions = 0;
            for (var pair = 1; pair < states.Length && transitions < 6; pair++)
            {
                if (states[pair - 1].Accepted == states[pair].Accepted)
                    continue;
                transitions++;
                var (low, high) = Bisect(states[pair - 1].Point, states[pair].Point, states[pair - 1].Accepted, Accepts);
                foreach (var point in new[] { MathF.BitDecrement(low), low, high, MathF.BitIncrement(high) })
                    edges.Add(point);
            }
            foreach (var point in grid.Concat(edges))
            {
                if (!float.IsFinite(point))
                    continue;
                var inputs = (MathBlockValue[])baseInputs.Clone();
                inputs[index] = MathBlockValue.Scalar(point, unit);
                Add(ClassParameter, string.Create(CultureInfo.InvariantCulture, $"argument {index} = {GateValues.Hex(point)}"), inputs, inputs);
            }
        }
    }

    private static long Key(float value)
    {
        var bits = BitConverter.SingleToInt32Bits(value);
        return bits < 0 ? -(long)(bits & 0x7FFFFFFF) : bits;
    }

    private static float FromKey(long key) =>
        BitConverter.Int32BitsToSingle(key < 0 ? unchecked((int)(0x80000000u | (uint)(-key))) : (int)key);

    // The neighbouring floats where the answer of accepts changes between the two points.
    private static (float Last, float First) Bisect(float from, float to, bool fromState, Func<float, bool> accepts)
    {
        long low = Key(from), high = Key(to);
        while (high - low > 1)
        {
            var middle = low + ((high - low) / 2);
            if (accepts(FromKey(middle)) == fromState)
                low = middle;
            else
                high = middle;
        }
        return (FromKey(low), FromKey(high));
    }

    // ---- class 8 ----

    private void AddChains(MathBlockValue[] baseInputs)
    {
        if (contract.Family != MathBlockCudaOperationFamily.Elementwise)
            return;
        MathBlockCudaOperationPlan regressionPlan;
        try
        {
            regressionPlan = contract.PlanCUDA(baseInputs);
        }
        catch (ArgumentException)
        {
            return;
        }
        var outputKind = regressionPlan.OutputType.Kind;
        var unit = regressionPlan.OutputType.Unit;
        var next = new List<(string Identity, int[] References, MathBlockValue[] Extra)>();
        if (outputKind == MathBlockValueKind.Vector)
        {
            next.Add(("vector.add@1", [-1, -1], []));
            next.Add(("vector.sum@1", [-1], []));
            next.Add(("elementwise.scalar.add@1", [-1, -1, 0], [MathBlockValue.Scalar(0f, unit)]));
        }
        else if (outputKind == MathBlockValueKind.BooleanVector)
        {
            next.Add(("boolean-vector.not@1", [-1], []));
            next.Add(("boolean-vector.true-count@1", [-1], []));
        }
        var variants = new List<(string Name, MathBlockValue[] Inputs, MathBlockValue[] Plan)>
        {
            ("regression result", baseInputs, baseInputs)
        };
        var empties = baseInputs.Select(EmptyLike).ToArray();
        if (empties.Any(item => item is not null))
        {
            var allEmpty = baseInputs.Select((value, index) => empties[index] ?? value).ToArray();
            variants.Add(("empty result", allEmpty, allEmpty));
            var firstEmpty = Array.FindIndex(empties, item => item is not null);
            var oneEmpty = (MathBlockValue[])baseInputs.Clone();
            oneEmpty[firstEmpty] = empties[firstEmpty]!.Value;
            variants.Add(("invalid result, first vector empty", oneEmpty, oneEmpty));
        }
        var firstInvalid = (MathBlockValue[])baseInputs.Clone();
        firstInvalid[0] = InvalidLike(baseInputs[0]);
        variants.Add(("invalid result, first argument invalid", firstInvalid, baseInputs));
        variants.Add(("invalid result, every argument invalid", [.. baseInputs.Select(InvalidLike)], baseInputs));
        foreach (var (identity, references, extra) in next)
        {
            if (!operations.TryGetValue(identity, out var second))
            {
                MissingChained.Add(identity);
                continue;
            }
            foreach (var (name, inputs, plan) in variants)
                Add(ClassChain, $"{name} -> {identity}", inputs, plan, new ChainStage(second, references, extra, baseInputs));
        }
    }

    // ---- classes 9 and 10 ----

    private static readonly (string Name, float Value)[] Poisons =
    [
        ("-0", -0f), ("smallest subnormal", BitConverter.Int32BitsToSingle(1)), ("largest finite", float.MaxValue)
    ];

    private static readonly (string Name, int Bits)[] NonFinite =
    [
        ("NaN", BitConverter.SingleToInt32Bits(float.NaN)), ("+Infinity", BitConverter.SingleToInt32Bits(float.PositiveInfinity)),
        ("-Infinity", BitConverter.SingleToInt32Bits(float.NegativeInfinity))
    ];

    private const int CombinationLength = 7;

    // Every edge of every scalar parameter (smallest allowed, 1, the length of the data, one more) with data that holds -0, a subnormal
    // or the largest finite value at the first, a middle and the last position; the fill of a window form at its own edges; for a window
    // form with width 1, NaN and infinity written into the slot (class 10).
    private void AddCombinations(MathBlockValue[] regressionInputs)
    {
        if (!regressionInputs.Any(value => value.Type.Kind == MathBlockValueKind.Vector))
            return;
        var dims = Remap(regressionInputs, CombinationLength);
        var data = dims.Select((shape, index) => Ordinary(regressionInputs[index], shape.First, shape.Second)).ToArray();
        var identity = contract.Identity;
        var isWindow = contract.Family == MathBlockCudaOperationFamily.Window;
        var validForm = identity.Contains("-valid.", StringComparison.Ordinal);
        var widthIndex = isWindow ? (validForm ? data.Length - 1 : data.Length - 2) : -1;
        var fillIndex = isWindow && !validForm ? data.Length - 1 : -1;
        for (var index = 0; index < data.Length; index++)
        {
            if (data[index].Type.Kind != MathBlockValueKind.Scalar)
                continue;
            foreach (var edge in index == fillIndex ? FillEdges() : ParameterEdges(data, index))
            {
                foreach (var (poisonName, poison) in Poisons)
                {
                    foreach (var position in new[] { "first", "middle", "last" })
                    {
                        var inputs = (MathBlockValue[])data.Clone();
                        inputs[index] = MathBlockValue.Scalar(edge, data[index].Type.Unit);
                        if (!TryPoison(inputs, poison, position))
                            continue;
                        Add(
                            ClassCombination,
                            string.Create(CultureInfo.InvariantCulture, $"argument {index} = {GateValues.Hex(edge)}, {poisonName} at the {position} row"),
                            inputs,
                            inputs);
                    }
                }
            }
        }
        if (widthIndex >= 0)
            AddNonFiniteRows(data, widthIndex);
    }

    private static IEnumerable<float> FillEdges() => [0f, -0f, BitConverter.Int32BitsToSingle(1), float.MaxValue, -float.MaxValue];

    private SortedSet<float> ParameterEdges(MathBlockValue[] data, int index)
    {
        var unit = data[index].Type.Unit;
        bool Accepts(float candidate)
        {
            var inputs = (MathBlockValue[])data.Clone();
            inputs[index] = MathBlockValue.Scalar(candidate, unit);
            var result = TryEvaluate(contract, inputs, out var error);
            return error is null && result.IsValid;
        }

        var smallest = new[] { -1f, 0f, 1f }.Cast<float?>().FirstOrDefault(candidate => Accepts(candidate!.Value)) ?? data[index].AsScalar();
        return new SortedSet<float> { smallest, 1f, CombinationLength, CombinationLength + 1f };
    }

    // Puts the value at one position of every vector input; false when the case has no vector to put it in.
    private static bool TryPoison(MathBlockValue[] inputs, float value, string position)
    {
        var any = false;
        for (var index = 0; index < inputs.Length; index++)
        {
            if (inputs[index].Type.Kind != MathBlockValueKind.Vector || GateValues.Dims(inputs[index]).First == 0)
                continue;
            var elements = GateValues.Flat(inputs[index]);
            elements[string.Equals(position, "first", StringComparison.Ordinal) ? 0 : string.Equals(position, "last", StringComparison.Ordinal) ? elements.Length - 1 : elements.Length / 2] = value;
            inputs[index] = GateValues.Build(inputs[index], elements.Length, 0, element => elements[element]);
            any = true;
        }
        return any;
    }

    // A slot whose payload holds NaN or infinity cannot come from a MathBlocksValue (the vector constructor refuses it); a consumer kernel that
    // wrote the slot could. CoreCLR has no input to compare with, so the case is refused there and CUDA's answer is recorded.
    private void AddNonFiniteRows(MathBlockValue[] data, int widthIndex)
    {
        var inputs = (MathBlockValue[])data.Clone();
        inputs[widthIndex] = MathBlockValue.Scalar(1f, data[widthIndex].Type.Unit);
        var length = GateValues.Dims(inputs[0]).First;
        if (inputs[0].Type.Kind != MathBlockValueKind.Vector || length == 0)
            return;
        foreach (var (name, bits) in NonFinite)
        {
            var refused = Refuse(name);
            foreach (var position in new[] { 0, length / 2, length - 1 })
            {
                var item = new GateCase
                {
                    Group = ClassNonFinite,
                    Label = $"width 1, {name} at row {position}",
                    Contract = contract,
                    Inputs = inputs,
                    PlanInputs = inputs,
                    Patches = [(0, position, bits)]
                };
                try
                {
                    item.Plan1 = contract.PlanCUDA(inputs);
                }
                catch (ArgumentException exception)
                {
                    item.PlanError = $"{exception.GetType().Name}: {exception.Message}";
                }
                item.CoreClrError = refused;
                item.Expected = MathBlockValue.Invalid(MathBlockType.Scalar(), "no CoreCLR input");
                cases.Add(item);
            }
        }
    }

    // What the public constructors do with the value, as text.
    private static string Refuse(string name)
    {
        try
        {
            _ = MathBlockValue.Vector([string.Equals(name, "NaN", StringComparison.Ordinal) ? float.NaN : string.Equals(name, "+Infinity", StringComparison.Ordinal) ? float.PositiveInfinity : float.NegativeInfinity]);
            return "none: a vector with this element was accepted";
        }
        catch (ArgumentException exception)
        {
            return $"{exception.GetType().Name}: {exception.Message} (a valid vector cannot hold {name})";
        }
    }
}
