using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;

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

    // One function: its operands and result as bit patterns.
    private interface IFunction<TSelf>
        where TSelf : IFunction<TSelf>
    {
        static abstract uint Library(nint function, uint first, uint second);

        static abstract uint Reference(uint first, uint second);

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
        var difference = OneOperandRows[name](1);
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

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void Compare<TFunction>(string name, nint function, uint first, uint second, ref string? difference)
        where TFunction : struct, IFunction<TFunction>
    {
        var expected = TFunction.Reference(first, second);
        var actual = TFunction.Library(function, first, second);
        var independent = TFunction.Independent(first, second);
        if (actual != expected || independent != expected)
        {
            _ = Interlocked.CompareExchange(
                ref difference,
                string.Create(CultureInfo.InvariantCulture, $"{name}({first:x8}, {second:x8}): library {actual:x8}, reference {expected:x8}, base library {independent:x8}"),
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
        public static uint Library(nint function, uint first, uint second) => Unary(function, first);

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.Abs(Value(first)));

        public static uint Independent(uint first, uint second) => Bits(MathF.Abs(Value(first)));
    }

    private readonly struct Sign : IFunction<Sign>
    {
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
        public static uint Library(nint function, uint first, uint second) => Bits(((delegate*<float, int, float>)function)(Value(first), (int)second));

        public static uint Reference(uint first, uint second) => Bits(MathBlockBits32.ScaleB(Value(first), (int)second));

        // The hardware scaling quiets a signalling NaN, which the reference returns unchanged.
        public static uint Independent(uint first, uint second) => float.IsNaN(Value(first)) ? first : Bits(MathF.ScaleB(Value(first), (int)second));

        public static uint SecondOperand(uint first) => (uint)MathBlockBitsSweep.ScaleExponent32(first);

        public static uint[] SecondSpecialValues() =>
            [.. Enumerable.Range(-400, 801).Append(int.MinValue).Append(int.MaxValue).Select(exponent => (uint)exponent)];
    }
}
