using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compares the single-precision primitives of the library (MathBlockPrimitives, reached by function pointer) with the bit-level reference (MathBlockBits32) bit for bit,
/// NaN payloads included: every one of the 2^32 patterns of a one-operand function, and the pairs of the special values and 2^28 further pairs of a two-operand one.
/// A function whose library body is the reference itself also holds the reference to the base library.
/// </summary>
public sealed unsafe class MathBlockPrimitiveBitsTests
{
    private const int ChunkShift = 20;
    private const long Patterns = 1L << 32;
    private const long Pairs = 1L << 28;

    // A large odd step over the patterns: it meets every exponent of both signs with many mantissas.
    private const uint ShortStep = 4_099;

    // Zeros, the limits of the subnormal and of the normal values, one, 2^23 and 2^24 with their neighbours, infinity, and quiet and signalling NaNs with
    // payloads; each with both signs.
    private static readonly uint[] SpecialValues =
    [
        .. new uint[]
        {
            0x0000_0000u, 0x0000_0001u, 0x007f_ffffu, 0x0080_0000u, 0x7f7f_ffffu, 0x3f7f_ffffu, 0x3f80_0000u, 0x3f80_0001u,
            0x4aff_ffffu, 0x4b00_0000u, 0x4b00_0001u, 0x4b7f_ffffu, 0x4b80_0000u, 0x4b80_0001u, 0x7f80_0000u,
            0x7fc0_0000u, 0x7fc0_0001u, 0x7fe0_1234u, 0x7fff_ffffu, 0x7f80_0001u, 0x7f80_ffffu, 0x7fa0_0000u, 0x7fbf_ffffu
        }.SelectMany(bits => new[] { bits, bits | 0x8000_0000u })
    ];

    private static readonly Dictionary<string, Func<uint, string?>> OneOperandRows = new(StringComparer.Ordinal)
    {
        ["Abs"] = step => EveryPattern<Abs>("Abs", step, typeof(float)),
        ["Sign"] = step => EveryPattern<Sign>("Sign", step, typeof(float)),
        ["Truncate"] = step => EveryPattern<Truncate>("Truncate", step, typeof(float)),
        ["Floor"] = step => EveryPattern<Floor>("Floor", step, typeof(float)),
        ["Ceiling"] = step => EveryPattern<Ceiling>("Ceiling", step, typeof(float)),
        ["Round"] = step => EveryPattern<Round>("Round", step, typeof(float)),
        ["ILogB"] = step => EveryPattern<ILogB>("ILogB", step, typeof(float)),
        ["IsFinite"] = step => EveryPattern<IsFinite>("IsFinite", step, typeof(float)),
        ["IsNaN"] = step => EveryPattern<IsNaN>("IsNaN", step, typeof(float)),
        ["ToBits"] = step => EveryPattern<ToBits>("ToBits", step, typeof(float)),
        ["FromBits"] = step => EveryPattern<FromBits>("FromBits", step, typeof(uint))
    };

    private static readonly Dictionary<string, Func<string?>> TwoOperandRows = new(StringComparer.Ordinal)
    {
        ["CopySign"] = () => SpecialAndSpreadPairs<CopySign>("CopySign", typeof(float), typeof(float)),
        ["Min"] = () => SpecialAndSpreadPairs<Min>("Min", typeof(float), typeof(float)),
        ["Max"] = () => SpecialAndSpreadPairs<Max>("Max", typeof(float), typeof(float)),
        ["ScaleB"] = () => SpecialAndSpreadPairs<ScaleB>("ScaleB", typeof(float), typeof(int))
    };

    private static readonly Lazy<Dictionary<string, string?>> ExhaustiveOneOperand =
        new(RunAllOneOperandExhaustive, LazyThreadSafetyMode.ExecutionAndPublication);

    // One function: its operands and result as bit patterns.
    private interface IFunction<TSelf>
        where TSelf : IFunction<TSelf>
    {
        static abstract uint Library(nint function, uint first, uint second);

        static abstract uint Reference(uint first, uint second);

        static virtual bool HasIndependent => false;

        // The base library's answer, where the library's body is the reference and so proves nothing about it.
        static virtual uint Independent(uint first, uint second) => TSelf.Reference(first, second);

        static virtual uint SecondOperand(uint first) => MathBlockBitsSweep.Second32(first);

        static virtual uint[] SecondSpecialValues() => SpecialValues;
    }

    /// <summary>Gets the names of the one-operand functions.</summary>
    public static TheoryData<string> OneOperand()
    {
        var names = new TheoryData<string>();
        foreach (var name in OneOperandRows.Keys)
            names.Add(name);
        return names;
    }

    /// <summary>Gets the names of the two-operand functions.</summary>
    public static TheoryData<string> TwoOperands()
    {
        var names = new TheoryData<string>();
        foreach (var name in TwoOperandRows.Keys)
            names.Add(name);
        return names;
    }

    /// <summary>Verifies a one-operand primitive has the reference's bits for every pattern.</summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [MemberData(nameof(OneOperand))]
    public void AOneOperandPrimitiveHasTheReferenceBitsForEveryPattern(string name)
    {
        var difference = ExhaustiveOneOperand.Value[name];
        Assert.True(difference is null, difference);
    }

    /// <summary>Verifies a one-operand primitive has the reference's bits for the special values and a sample of the patterns.</summary>
    [Theory]
    [MemberData(nameof(OneOperand))]
    public void AOneOperandPrimitiveHasTheReferenceBitsForASampleOfThePatterns(string name)
    {
        var difference = OneOperandRows[name](ShortStep);
        Assert.True(difference is null, difference);
    }

    /// <summary>Verifies a two-operand primitive has the reference's bits for the pairs of the special values and 2^28 further pairs.</summary>
    [Theory]
    [MemberData(nameof(TwoOperands))]
    public void ATwoOperandPrimitiveHasTheReferenceBits(string name)
    {
        var difference = TwoOperandRows[name]();
        Assert.True(difference is null, difference);
    }

    private static nint LibraryFunction(string name, Type[] parameters)
    {
        var primitives = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockPrimitives", throwOnError: true)!;
        var method = primitives.GetMethod(name, BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, parameters)!;
        RuntimeHelpers.PrepareMethod(method.MethodHandle);
        return method.MethodHandle.GetFunctionPointer();
    }

    // The special values, then the patterns 0, step, 2 * step and so on.
    private static string? EveryPattern<TFunction>(string name, uint step, params Type[] parameters)
        where TFunction : struct, IFunction<TFunction>
    {
        var function = LibraryFunction(name, parameters);
        string? difference = null;
        foreach (var operand in SpecialValues)
            Compare<TFunction>(name, function, operand, 0u, ref difference);
        var count = (Patterns + step - 1) / step;
        _ = Parallel.For(0, (int)((count + (1 << ChunkShift) - 1) >> ChunkShift), chunk =>
        {
            var end = Math.Min(count, (chunk + 1L) << ChunkShift);
            for (var index = (long)chunk << ChunkShift; index < end; index++)
                Compare<TFunction>(name, function, (uint)(index * step), 0u, ref difference);
        });
        return difference;
    }

    private static string? SpecialAndSpreadPairs<TFunction>(string name, params Type[] parameters)
        where TFunction : struct, IFunction<TFunction>
    {
        var function = LibraryFunction(name, parameters);
        string? difference = null;
        foreach (var first in SpecialValues)
        {
            foreach (var second in TFunction.SecondSpecialValues())
                Compare<TFunction>(name, function, first, second, ref difference);
        }

        _ = Parallel.For(0, (int)(Pairs >> ChunkShift), chunk =>
        {
            var start = (uint)chunk << ChunkShift;
            for (var offset = 0u; offset < (1u << ChunkShift); offset++)
            {
                // The odd multiplier spreads the first operands over every exponent and gives no pattern twice.
                var first = (start + offset) * 0x9e37_79b1u;
                Compare<TFunction>(name, function, first, TFunction.SecondOperand(first), ref difference);
            }
        });
        return difference;
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly struct OneOperandFunctions(
        nint abs,
        nint sign,
        nint truncate,
        nint floor,
        nint ceiling,
        nint round,
        nint ilogb,
        nint isFinite,
        nint isNaN,
        nint toBits,
        nint fromBits)
    {
        public readonly nint Abs = abs;
        public readonly nint Sign = sign;
        public readonly nint Truncate = truncate;
        public readonly nint Floor = floor;
        public readonly nint Ceiling = ceiling;
        public readonly nint Round = round;
        public readonly nint ILogB = ilogb;
        public readonly nint IsFinite = isFinite;
        public readonly nint IsNaN = isNaN;
        public readonly nint ToBits = toBits;
        public readonly nint FromBits = fromBits;
    }

    // Fuses all 11 unary 2^32 sweeps into a single parallel branchless pass over 256 chunks of 2^24 bit patterns.
    private static Dictionary<string, string?> RunAllOneOperandExhaustive()
    {
        var fns = new OneOperandFunctions(
            LibraryFunction("Abs", [typeof(float)]),
            LibraryFunction("Sign", [typeof(float)]),
            LibraryFunction("Truncate", [typeof(float)]),
            LibraryFunction("Floor", [typeof(float)]),
            LibraryFunction("Ceiling", [typeof(float)]),
            LibraryFunction("Round", [typeof(float)]),
            LibraryFunction("ILogB", [typeof(float)]),
            LibraryFunction("IsFinite", [typeof(float)]),
            LibraryFunction("IsNaN", [typeof(float)]),
            LibraryFunction("ToBits", [typeof(float)]),
            LibraryFunction("FromBits", [typeof(uint)]));

        var results = new Dictionary<string, string?>(OneOperandRows.Count, StringComparer.Ordinal);
        foreach (var name in OneOperandRows.Keys)
            results[name] = null;

        var gate = new Lock();
        _ = Parallel.For(0, 256, hiByte =>
        {
            if (CheckOneOperandChunk(fns, hiByte) != 0u)
                DiagnoseOneOperandChunk(fns, hiByte, results, gate);
        });
        return results;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static uint CheckOneOperandChunk(OneOperandFunctions fns, int hiByte)
    {
        var fnAbs = (delegate*<float, float>)fns.Abs;
        var fnSign = (delegate*<float, int>)fns.Sign;
        var fnTruncate = (delegate*<float, float>)fns.Truncate;
        var fnFloor = (delegate*<float, float>)fns.Floor;
        var fnCeiling = (delegate*<float, float>)fns.Ceiling;
        var fnRound = (delegate*<float, float>)fns.Round;
        var fnILogB = (delegate*<float, int>)fns.ILogB;
        var fnIsFinite = (delegate*<float, bool>)fns.IsFinite;
        var fnIsNaN = (delegate*<float, bool>)fns.IsNaN;
        var fnToBits = (delegate*<float, uint>)fns.ToBits;
        var fnFromBits = (delegate*<uint, float>)fns.FromBits;

        var bits = (uint)hiByte << 24;
        uint diff = 0u;
        for (uint offset = 0u; offset < (1u << 24); offset++, bits++)
        {
            var x = Value(bits);
            var refAbs = Bits(MathBlockBits32.Abs(x));
            var refSign = (uint)MathBlockBits32.Sign(x);
            var refIsFinite = Flag(MathBlockBits32.IsFinite(x));
            diff |= (Bits(fnAbs(x)) ^ refAbs)
                | (Bits(MathF.Abs(x)) ^ refAbs)
                | ((uint)fnSign(x) ^ refSign)
                | ((uint)(x > 0f ? 1 : x < 0f ? -1 : 0) ^ refSign)
                | (Bits(fnTruncate(x)) ^ Bits(MathBlockBits32.Truncate(x)))
                | (Bits(fnFloor(x)) ^ Bits(MathBlockBits32.Floor(x)))
                | (Bits(fnCeiling(x)) ^ Bits(MathBlockBits32.Ceiling(x)))
                | (Bits(fnRound(x)) ^ Bits(MathBlockBits32.Round(x)))
                | ((uint)fnILogB(x) ^ (uint)MathBlockBits32.ILogB(x))
                | (Flag(fnIsFinite(x)) ^ refIsFinite)
                | (Flag(float.IsFinite(x)) ^ refIsFinite)
                | (Flag(fnIsNaN(x)) ^ Flag(MathBlockBits32.IsNaN(x)))
                | (fnToBits(x) ^ bits)
                | (Bits(fnFromBits(bits)) ^ bits);
        }

        return diff;
    }

    private static void DiagnoseOneOperandChunk(OneOperandFunctions fns, int hiByte, Dictionary<string, string?> results, Lock gate)
    {
        var start = (uint)hiByte << 24;
        DiagnoseFunction<Abs>("Abs", fns.Abs, start, results, gate);
        DiagnoseFunction<Sign>("Sign", fns.Sign, start, results, gate);
        DiagnoseFunction<Truncate>("Truncate", fns.Truncate, start, results, gate);
        DiagnoseFunction<Floor>("Floor", fns.Floor, start, results, gate);
        DiagnoseFunction<Ceiling>("Ceiling", fns.Ceiling, start, results, gate);
        DiagnoseFunction<Round>("Round", fns.Round, start, results, gate);
        DiagnoseFunction<ILogB>("ILogB", fns.ILogB, start, results, gate);
        DiagnoseFunction<IsFinite>("IsFinite", fns.IsFinite, start, results, gate);
        DiagnoseFunction<IsNaN>("IsNaN", fns.IsNaN, start, results, gate);
        DiagnoseFunction<ToBits>("ToBits", fns.ToBits, start, results, gate);
        DiagnoseFunction<FromBits>("FromBits", fns.FromBits, start, results, gate);
    }

    private static void DiagnoseFunction<TFunction>(string name, nint function, uint start, Dictionary<string, string?> results, Lock gate)
        where TFunction : struct, IFunction<TFunction>
    {
        string? difference = null;
        for (uint offset = 0u; offset < (1u << 24); offset++)
        {
            Compare<TFunction>(name, function, start + offset, 0u, ref difference);
            if (difference is not null)
                break;
        }

        if (difference is null)
            return;
        lock (gate)
            results[name] ??= difference;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void Compare<TFunction>(string name, nint function, uint first, uint second, ref string? difference)
        where TFunction : struct, IFunction<TFunction>
    {
        var expected = TFunction.Reference(first, second);
        var actual = TFunction.Library(function, first, second);
        var independent = TFunction.HasIndependent ? TFunction.Independent(first, second) : expected;
        if (actual != expected || independent != expected)
        {
            _ = Interlocked.CompareExchange(
                ref difference,
                $"{name}({first:x8}, {second:x8}): library {actual:x8}, reference {expected:x8}, base library {independent:x8}",
                null);
        }
    }

    private static float Value(uint bits) => MathBlockBits32.FromBits(bits);

    private static uint Bits(float value) => MathBlockBits32.ToBits(value);

    private static uint Flag(bool value) => value ? 1u : 0u;

    private static uint Unary(nint function, uint operand) => Bits(((delegate*<float, float>)function)(Value(operand)));

    private static uint Binary(nint function, uint first, uint second) => Bits(((delegate*<float, float, float>)function)(Value(first), Value(second)));

    private readonly struct Abs : IFunction<Abs>
    {
        public static bool HasIndependent => true;

        public static uint Library(nint function, uint first, uint second) => Unary(function, first);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Abs(Value(first)));

        public static uint Independent(uint first, uint second) => Bits(MathF.Abs(Value(first)));
    }

    private readonly struct Sign : IFunction<Sign>
    {
        public static bool HasIndependent => true;

        public static uint Library(nint function, uint first, uint second) => (uint)((delegate*<float, int>)function)(Value(first));

        public static uint Reference(uint first, uint second) => (uint)MathBlockBits32.Sign(Value(first));

        public static uint Independent(uint first, uint second) => (uint)(Value(first) > 0f ? 1 : Value(first) < 0f ? -1 : 0);
    }

    private readonly struct Truncate : IFunction<Truncate>
    {
        public static uint Library(nint function, uint first, uint second) => Unary(function, first);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Truncate(Value(first)));
    }

    private readonly struct Floor : IFunction<Floor>
    {
        public static uint Library(nint function, uint first, uint second) => Unary(function, first);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Floor(Value(first)));
    }

    private readonly struct Ceiling : IFunction<Ceiling>
    {
        public static uint Library(nint function, uint first, uint second) => Unary(function, first);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Ceiling(Value(first)));
    }

    private readonly struct Round : IFunction<Round>
    {
        public static uint Library(nint function, uint first, uint second) => Unary(function, first);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Round(Value(first)));
    }

    private readonly struct ILogB : IFunction<ILogB>
    {
        public static uint Library(nint function, uint first, uint second) => (uint)((delegate*<float, int>)function)(Value(first));

        public static uint Reference(uint first, uint second) => (uint)MathBlockBits32.ILogB(Value(first));
    }

    private readonly struct IsFinite : IFunction<IsFinite>
    {
        public static bool HasIndependent => true;

        public static uint Library(nint function, uint first, uint second) => Flag(((delegate*<float, bool>)function)(Value(first)));

        public static uint Reference(uint first, uint second) => Flag(MathBlockBits32.IsFinite(Value(first)));

        public static uint Independent(uint first, uint second) => Flag(float.IsFinite(Value(first)));
    }

    private readonly struct IsNaN : IFunction<IsNaN>
    {
        public static uint Library(nint function, uint first, uint second) => Flag(((delegate*<float, bool>)function)(Value(first)));

        public static uint Reference(uint first, uint second) => Flag(MathBlockBits32.IsNaN(Value(first)));
    }

    private readonly struct ToBits : IFunction<ToBits>
    {
        public static uint Library(nint function, uint first, uint second) => ((delegate*<float, uint>)function)(Value(first));

        public static uint Reference(uint first, uint second) => Bits(Value(first));
    }

    private readonly struct FromBits : IFunction<FromBits>
    {
        public static uint Library(nint function, uint first, uint second) => Bits(((delegate*<uint, float>)function)(first));

        public static uint Reference(uint first, uint second) => Bits(Value(first));
    }

    private readonly struct CopySign : IFunction<CopySign>
    {
        public static uint Library(nint function, uint first, uint second) => Binary(function, first, second);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.CopySign(Value(first), Value(second)));
    }

    private readonly struct Min : IFunction<Min>
    {
        public static uint Library(nint function, uint first, uint second) => Binary(function, first, second);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Min(Value(first), Value(second)));
    }

    private readonly struct Max : IFunction<Max>
    {
        public static uint Library(nint function, uint first, uint second) => Binary(function, first, second);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Max(Value(first), Value(second)));
    }

    // The second operand is the exponent.
    private readonly struct ScaleB : IFunction<ScaleB>
    {
        public static bool HasIndependent => true;

        public static uint Library(nint function, uint first, uint second) => Bits(((delegate*<float, int, float>)function)(Value(first), (int)second));

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.ScaleB(Value(first), (int)second));

        // The hardware scaling quiets a signalling NaN, which the reference returns unchanged.
        public static uint Independent(uint first, uint second) => float.IsNaN(Value(first)) ? first : Bits(MathF.ScaleB(Value(first), (int)second));

        public static uint SecondOperand(uint first) => (uint)MathBlockBitsSweep.ScaleExponent32(first);

        public static uint[] SecondSpecialValues() =>
            [.. Enumerable.Range(-400, 801).Append(int.MinValue).Append(int.MaxValue).Select(exponent => (uint)exponent)];
    }
}
