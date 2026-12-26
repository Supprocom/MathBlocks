using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks.Tests;

// GENERATED record of candidate implementations (the generator script is not kept: the file is the record). Every implementation of every bit-level function and
// precision that the choice table can name, as a struct with one static method over bit patterns, so a sweep or a timing loop that is generic over the struct
// is specialised and inlined by the JIT. The operand of Apply is the first operand's bits; b is the second operand's bits, or the exponent of a scaling.
// The result is the result's bits, an int's value, or 0 and 1 for a predicate.
#pragma warning disable CA1034, MA0048, CS1718
internal static class MathBlockBitsCandidates
{
    internal interface IOp32
    {
        static abstract uint Apply(uint a, uint b);
    }

    internal interface IOp64
    {
        static abstract ulong Apply(ulong a, ulong b);
    }

    internal readonly struct Abs32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Abs(x));
        }
    }

    internal readonly struct Abs32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x));
        }
    }

    internal readonly struct Abs32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.Abs(x));
        }
    }

    internal readonly struct Neg32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Negate(x));
        }
    }

    internal readonly struct Neg32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(-x);
        }
    }

    internal readonly struct Sign32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (uint)(MathBlockBits32.Sign(x));
        }
    }

    internal readonly struct Sign32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (uint)(MathBlockLegacySinglePrimitives.Sign(x));
        }
    }

    internal readonly struct Copysign32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.CopySign(x, y));
        }
    }

    internal readonly struct Copysign32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.CopySign(x, y));
        }
    }

    internal readonly struct Copysign32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathF.CopySign(x, y));
        }
    }

    internal readonly struct Min32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Min(x, y));
        }
    }

    internal readonly struct Min32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Min(x, y));
        }
    }

    internal readonly struct Min32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathF.Min(x, y));
        }
    }

    internal readonly struct Min32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits((float.IsNaN(x) || float.IsNaN(y)) ? BitConverter.UInt32BitsToSingle(MathBlockBits32.CanonicalNaNBits) : MathF.Min(x, y));
        }
    }

    internal readonly struct Max32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Max(x, y));
        }
    }

    internal readonly struct Max32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Max(x, y));
        }
    }

    internal readonly struct Max32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits(MathF.Max(x, y));
        }
    }

    internal readonly struct Max32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return BitConverter.SingleToUInt32Bits((float.IsNaN(x) || float.IsNaN(y)) ? BitConverter.UInt32BitsToSingle(MathBlockBits32.CanonicalNaNBits) : MathF.Max(x, y));
        }
    }

    internal readonly struct Trunc32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Truncate(x));
        }
    }

    internal readonly struct Trunc32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x));
        }
    }

    internal readonly struct Trunc32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.Truncate(x));
        }
    }

    internal readonly struct Trunc32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(float.IsNaN(x) ? x : MathF.Truncate(x));
        }
    }

    internal readonly struct Trunc32Intrinsic : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(Sse41.RoundToZeroScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Floor32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Floor(x));
        }
    }

    internal readonly struct Floor32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x));
        }
    }

    internal readonly struct Floor32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.Floor(x));
        }
    }

    internal readonly struct Floor32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(float.IsNaN(x) ? x : MathF.Floor(x));
        }
    }

    internal readonly struct Floor32Intrinsic : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(Sse41.RoundToNegativeInfinityScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Ceil32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Ceiling(x));
        }
    }

    internal readonly struct Ceil32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x));
        }
    }

    internal readonly struct Ceil32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.Ceiling(x));
        }
    }

    internal readonly struct Ceil32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(float.IsNaN(x) ? x : MathF.Ceiling(x));
        }
    }

    internal readonly struct Ceil32Intrinsic : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(Sse41.RoundToPositiveInfinityScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Round32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.Round(x));
        }
    }

    internal readonly struct Round32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x));
        }
    }

    internal readonly struct Round32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.Round(x, MidpointRounding.ToEven));
        }
    }

    internal readonly struct Round32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(float.IsNaN(x) ? x : MathF.Round(x, MidpointRounding.ToEven));
        }
    }

    internal readonly struct Round32Intrinsic : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(Sse41.RoundToNearestIntegerScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Ilogb32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (uint)(MathBlockBits32.ILogB(x));
        }
    }

    internal readonly struct Ilogb32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (uint)(MathBlockLegacySinglePrimitives.ILogB(x));
        }
    }

    internal readonly struct Ilogb32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (uint)(MathF.ILogB(x));
        }
    }

    internal readonly struct Scaleb32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var n = (int)b;
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.ScaleB(x, n));
        }
    }

    internal readonly struct Scaleb32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var n = (int)b;
            return BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.ScaleB(x, n));
        }
    }

    internal readonly struct Scaleb32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var n = (int)b;
            return BitConverter.SingleToUInt32Bits(MathF.ScaleB(x, n));
        }
    }

    internal readonly struct Scaleb32Hybrid : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var n = (int)b;
            return BitConverter.SingleToUInt32Bits(float.IsNaN(x) ? x : MathF.ScaleB(x, n));
        }
    }

    internal readonly struct Isfinite32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockBits32.IsFinite(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isfinite32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockLegacySinglePrimitives.IsFinite(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isfinite32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (float.IsFinite(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isnan32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockBits32.IsNaN(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isnan32Legacy : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockLegacySinglePrimitives.IsNaN(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isnan32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (float.IsNaN(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isnan32Selfcompare : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (x != x) ? 1u : 0u;
        }
    }

    internal readonly struct Nextup32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x));
        }
    }

    internal readonly struct Nextup32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x));
        }
    }

    internal readonly struct Nextdown32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x));
        }
    }

    internal readonly struct Nextdown32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x));
        }
    }

    internal readonly struct Isinfinity32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockBits32.IsInfinity(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isinfinity32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (float.IsInfinity(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Issubnormal32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockBits32.IsSubnormal(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Issubnormal32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (float.IsSubnormal(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Iszero32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockBits32.IsZero(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Iszero32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (x == 0f) ? 1u : 0u;
        }
    }

    internal readonly struct Isnegative32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (MathBlockBits32.IsNegative(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Isnegative32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            return (float.IsNegative(x)) ? 1u : 0u;
        }
    }

    internal readonly struct Equal32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return (MathBlockBits32.Equal(x, y)) ? 1u : 0u;
        }
    }

    internal readonly struct Equal32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return (x == y) ? 1u : 0u;
        }
    }

    internal readonly struct Less32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return (MathBlockBits32.Less(x, y)) ? 1u : 0u;
        }
    }

    internal readonly struct Less32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return (x < y) ? 1u : 0u;
        }
    }

    internal readonly struct Lessorequal32Bits : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return (MathBlockBits32.LessOrEqual(x, y)) ? 1u : 0u;
        }
    }

    internal readonly struct Lessorequal32Hardware : IOp32
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static uint Apply(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a); var y = BitConverter.UInt32BitsToSingle(b);
            return (x <= y) ? 1u : 0u;
        }
    }

    internal readonly struct Abs64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Abs(x));
        }
    }

    internal readonly struct Abs64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.Abs(x));
        }
    }

    internal readonly struct Neg64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Negate(x));
        }
    }

    internal readonly struct Neg64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(-x);
        }
    }

    internal readonly struct Sign64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (ulong)(long)(MathBlockBits64.Sign(x));
        }
    }

    internal readonly struct Sign64Arithmetic : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (ulong)(long)(x > 0 ? 1 : x < 0 ? -1 : 0);
        }
    }

    internal readonly struct Copysign64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.CopySign(x, y));
        }
    }

    internal readonly struct Copysign64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits(Math.CopySign(x, y));
        }
    }

    internal readonly struct Min64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Min(x, y));
        }
    }

    internal readonly struct Min64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits(Math.Min(x, y));
        }
    }

    internal readonly struct Min64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits((double.IsNaN(x) || double.IsNaN(y)) ? BitConverter.UInt64BitsToDouble(MathBlockBits64.CanonicalNaNBits) : Math.Min(x, y));
        }
    }

    internal readonly struct Max64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Max(x, y));
        }
    }

    internal readonly struct Max64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits(Math.Max(x, y));
        }
    }

    internal readonly struct Max64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return BitConverter.DoubleToUInt64Bits((double.IsNaN(x) || double.IsNaN(y)) ? BitConverter.UInt64BitsToDouble(MathBlockBits64.CanonicalNaNBits) : Math.Max(x, y));
        }
    }

    internal readonly struct Trunc64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Truncate(x));
        }
    }

    internal readonly struct Trunc64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.Truncate(x));
        }
    }

    internal readonly struct Trunc64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(double.IsNaN(x) ? x : Math.Truncate(x));
        }
    }

    internal readonly struct Trunc64Intrinsic : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Sse41.RoundToZeroScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Floor64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Floor(x));
        }
    }

    internal readonly struct Floor64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.Floor(x));
        }
    }

    internal readonly struct Floor64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(double.IsNaN(x) ? x : Math.Floor(x));
        }
    }

    internal readonly struct Floor64Intrinsic : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Sse41.RoundToNegativeInfinityScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Ceil64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Ceiling(x));
        }
    }

    internal readonly struct Ceil64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.Ceiling(x));
        }
    }

    internal readonly struct Ceil64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(double.IsNaN(x) ? x : Math.Ceiling(x));
        }
    }

    internal readonly struct Ceil64Intrinsic : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Sse41.RoundToPositiveInfinityScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Round64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.Round(x));
        }
    }

    internal readonly struct Round64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.Round(x, MidpointRounding.ToEven));
        }
    }

    internal readonly struct Round64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(double.IsNaN(x) ? x : Math.Round(x, MidpointRounding.ToEven));
        }
    }

    internal readonly struct Round64Intrinsic : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Sse41.RoundToNearestIntegerScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }
    }

    internal readonly struct Ilogb64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (ulong)(long)(MathBlockBits64.ILogB(x));
        }
    }

    internal readonly struct Ilogb64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (ulong)(long)(Math.ILogB(x));
        }
    }

    internal readonly struct Scaleb64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var n = (int)b;
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.ScaleB(x, n));
        }
    }

    internal readonly struct Scaleb64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var n = (int)b;
            return BitConverter.DoubleToUInt64Bits(Math.ScaleB(x, n));
        }
    }

    internal readonly struct Scaleb64Hybrid : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var n = (int)b;
            return BitConverter.DoubleToUInt64Bits(double.IsNaN(x) ? x : Math.ScaleB(x, n));
        }
    }

    internal readonly struct Isfinite64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (MathBlockBits64.IsFinite(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isfinite64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (double.IsFinite(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isnan64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (MathBlockBits64.IsNaN(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isnan64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (double.IsNaN(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isnan64Selfcompare : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (x != x) ? 1ul : 0ul;
        }
    }

    internal readonly struct Nextup64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x));
        }
    }

    internal readonly struct Nextup64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.BitIncrement(x));
        }
    }

    internal readonly struct Nextdown64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextDown(x));
        }
    }

    internal readonly struct Nextdown64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return BitConverter.DoubleToUInt64Bits(Math.BitDecrement(x));
        }
    }

    internal readonly struct Isinfinity64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (MathBlockBits64.IsInfinity(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isinfinity64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (double.IsInfinity(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Issubnormal64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (MathBlockBits64.IsSubnormal(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Issubnormal64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (double.IsSubnormal(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Iszero64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (MathBlockBits64.IsZero(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Iszero64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (x == 0.0) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isnegative64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (MathBlockBits64.IsNegative(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Isnegative64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            return (double.IsNegative(x)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Equal64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return (MathBlockBits64.Equal(x, y)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Equal64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return (x == y) ? 1ul : 0ul;
        }
    }

    internal readonly struct Less64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return (MathBlockBits64.Less(x, y)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Less64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return (x < y) ? 1ul : 0ul;
        }
    }

    internal readonly struct Lessorequal64Bits : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return (MathBlockBits64.LessOrEqual(x, y)) ? 1ul : 0ul;
        }
    }

    internal readonly struct Lessorequal64Hardware : IOp64
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static ulong Apply(ulong a, ulong b)
        {
            var x = BitConverter.UInt64BitsToDouble(a); var y = BitConverter.UInt64BitsToDouble(b);
            return (x <= y) ? 1ul : 0ul;
        }
    }
}
