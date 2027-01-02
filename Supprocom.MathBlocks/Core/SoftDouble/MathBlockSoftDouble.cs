#pragma warning disable CS0078, CS0649
// MA0051: the arithmetic is straight-line integer code written to transpile as it stands; splitting it would only add calls on the device.
#pragma warning disable MA0051

// Exact soft-double: IEEE 754 binary64 arithmetic on the 64-bit pattern, with integer and bit operations only, so the same
// statements run on CoreCLR and, transpiled by CSharp2CUDA, on a device without usable fp64 hardware. A value is the pattern itself
// (ulong). Every operation rounds to nearest, ties to even, with
// gradual underflow, signed zeros and infinities, and gives the same bits as the hardware instruction (SSE2/AVX on x64, __d*_rn in CUDA).
//
// Canonical NaN: every operation that returns NaN returns 0x7FF8000000000000, the positive quiet NaN, the double twin of
// MathBlockPrimitives.NaN (0x7fc00000, positive and quiet). The payload and sign of an input NaN never reach a result, so invalid
// rows match bit for bit on every route. (neg, abs and the rounding family return the canonical NaN for a NaN input too; copysign
// takes the sign of its second operand as given, even when that operand is NaN.)
//
// Out-of-range conversion to an integer follows .NET 9 and later on x64: it saturates, and NaN gives 0.
//
// Like TypeRuleUnit.cs this file carries no CSharp2CUDA type: Supprocom.MathBlocks compiles it, and a device entry point that carries
// the attributes lets the transpiler reach every helper (see MathBlockSoftDoubleTranspileTests). Cost never depends on the data:
// loops have fixed counts, and what is left of data-dependent control flow is selects over a bounded number of steps.
internal static class MathBlockSoftDouble
{
    private enum RoundMode
    {
        Floor,
        Ceiling,
        Truncate,
        HalfEven,
        HalfAway
    }

    // The layout of the 64-bit words and of the single format: the word width, its top bit, and the single exponent field with every bit set.
    private const int WordBits = 64, TopBit = 63, SingleExponentFieldMax = 0xFF;

    // Half of the last kept place before rounding to double and to single, and the leading bit of an aligned significand.
    private const ulong HalfPlace = 0x200UL, HalfPlaceSingle = 0x4000000000UL, LeadingBit = 0x4000000000000000UL;

    // A scale that no finite value survives in either direction.
    private const int ScaleLimit = 4200;

    // The IEEE 754 binary64 positive quiet NaN bit pattern returned by every invalid operation.
    public const ulong CanonicalNaN = 0x7FF8000000000000UL;
    // The IEEE double bits of +infinity.
    public const ulong PositiveInfinity = 0x7FF0000000000000UL;
    public const ulong SignMask = 0x8000000000000000UL;
    public const uint CanonicalNaNSingle = 0x7FC00000U;
    private const ulong
        LowHalfMask = 0xFFFFFFFFUL,
        DoubleMagnitudeMask = 0x7FFFFFFFFFFFFFFFUL,
        DoubleRoundingBits = 0x3FFUL,
        SingleRoundingBits = 0x7FFFFFFFFFUL,
        SingleFractionBits = 0x7FFFFFUL;
    // The fraction width of IEEE double.
    public const int FractionBits = 52;
    public const ulong FractionMask = 0x000FFFFFFFFFFFFFUL;
    // The exponent bias and the all-ones exponent field of IEEE double.
    public const int
        ExponentBias = 1023,
        ExponentFieldMax = 0x7FF;

    // ---------------------------------------------------------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------------------------------------------------------

    public static int Clz64(ulong x)
    {
        int n = 0;
        if ((x >> 32) == 0UL) { n += 32; x <<= 32; }
        if ((x >> 48) == 0UL) { n += 16; x <<= 16; }
        if ((x >> 56) == 0UL) { n += 8; x <<= 8; }
        if ((x >> 60) == 0UL) { n += 4; x <<= 4; }
        if ((x >> 62) == 0UL) { n += 2; x <<= 2; }
        if ((x >> 63) == 0UL) { n += 1; }
        return n;
    }

    // Shifts right by d bits and ORs everything shifted out into bit 0.
    public static ulong ShiftRightJam(ulong x, int d)
    {
        if (d <= 0) return x;
        if (d >= TopBit)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(229);
            return x != 0UL ? 1UL : 0UL;
        }
        ulong lost = x & ((1UL << d) - 1UL);
        return (x >> d) | (lost != 0UL ? 1UL : 0UL);
    }

    // The 128-bit form of the same, for fma.
    private static void ShiftRightJam128(ulong hi, ulong lo, int d, out ulong rhi, out ulong rlo)
    {
        if (d <= 0) { rhi = hi; rlo = lo; return; }
        if (d >= WordBits + WordBits)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(229);
            rhi = 0UL;
            rlo = (hi | lo) != 0UL ? 1UL : 0UL;
            return;
        }
        if (d >= WordBits)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(229);
            int k = d - WordBits;
            ulong lost = lo | (hi & ((1UL << k) - 1UL));
            rhi = 0UL;
            rlo = (hi >> k) | (lost != 0UL ? 1UL : 0UL);
            return;
        }
        ulong lost2 = lo & ((1UL << d) - 1UL);
        rhi = hi >> d;
        rlo = (lo >> d) | (hi << (WordBits - d)) | (lost2 != 0UL ? 1UL : 0UL);
    }

    // The high word of a 64x64 product, from 32-bit partial products.
    private static ulong MulHiOnly(ulong a, ulong b)
    {
        ulong a0 = a & LowHalfMask, a1 = a >> 32, b0 = b & LowHalfMask, b1 = b >> 32;
        ulong p00 = a0 * b0, p01 = a0 * b1, p10 = a1 * b0, p11 = a1 * b1;
        ulong mid = (p00 >> 32) + (p01 & LowHalfMask) + (p10 & LowHalfMask);
        return p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
    }

    // 64x64 -> 128: the high word, and in lo the low word.
    public static ulong MulHi(ulong a, ulong b, out ulong lo)
    {
        lo = a * b;
        return MulHiOnly(a, b);
    }

    // The same product with the four partial products as explicit 32x32 -> 64 multiplications of uint words
    // (a device multiplies those natively, where a 64-bit multiply is a few of them).
    public static ulong MulHiWords(ulong a, ulong b, out ulong lo)
    {
        uint a0 = (uint)a, a1 = (uint)(a >> 32), b0 = (uint)b, b1 = (uint)(b >> 32);
        ulong p00 = (ulong)a0 * b0, p01 = (ulong)a0 * b1, p10 = (ulong)a1 * b0, p11 = (ulong)a1 * b1;
        ulong mid = (p00 >> 32) + (uint)p01 + (uint)p10;
        lo = (mid << 32) | (uint)p00;
        return p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
    }

    public static bool IsNaN(ulong x) => (x & PositiveInfinity) == PositiveInfinity && (x & FractionMask) != 0UL;

    // value = sig * 2^(ex - 1023 - 62) with bit 62 of sig set; rounds to nearest even and packs, including gradual underflow and overflow.
    public static ulong RoundPack(ulong sign, int ex, ulong sig)
    {
        if (ex >= ExponentFieldMax)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(231);
            return sign | PositiveInfinity;
        }
        bool sub = ex <= 0;
        if (sub) { sig = ShiftRightJam(sig, 1 - ex); }
        ulong rb = sig & DoubleRoundingBits;
        sig = (sig + HalfPlace) >> 10;
        if (rb == HalfPlace) sig &= ~1UL;
        if (sub) return sign | sig;
        return sign | (((ulong)(ex - 1) << FractionBits) + sig);
    }

    // The single-precision twin: value = sig * 2^(ex - 127 - 62), bit 62 of sig set.
    private static uint RoundPackSingle(uint sign, int ex, ulong sig)
    {
        if (ex >= SingleExponentFieldMax)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(231);
            return sign | 0x7F800000U;
        }
        bool sub = ex <= 0;
        if (sub) { sig = ShiftRightJam(sig, 1 - ex); }
        ulong rb = sig & SingleRoundingBits;
        sig = (sig + HalfPlaceSingle) >> 39;
        if (rb == HalfPlaceSingle) sig &= ~1UL;
        if (sub) return sign | (uint)sig;
        return sign | (((uint)(ex - 1) << 23) + (uint)sig);
    }

    // ---------------------------------------------------------------------------------------------------------------------
    // Bit-level operations
    // ---------------------------------------------------------------------------------------------------------------------

    public static ulong Neg(ulong a)
    {
        if (IsNaN(a))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        return a ^ SignMask;
    }

    public static ulong Abs(ulong a)
    {
        if (IsNaN(a))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        return a & DoubleMagnitudeMask;
    }

    public static ulong CopySign(ulong magnitude, ulong sign)
    {
        if (IsNaN(magnitude))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        return (magnitude & DoubleMagnitudeMask) | (sign & SignMask);
    }

    public static bool IsInfinity(ulong a) => (a & DoubleMagnitudeMask) == PositiveInfinity;
    public static bool IsFinite(ulong a) => (a & 0x7FF0000000000000UL) != PositiveInfinity;
    public static bool IsZero(ulong a) => (a & DoubleMagnitudeMask) == 0UL;
    public static bool IsSubnormal(ulong a) => (a & 0x7FF0000000000000UL) == 0UL && (a & 0x000FFFFFFFFFFFFFUL) != 0UL;

    // ---- comparison (IEEE: any NaN operand is unordered and compares false, -0 == +0) ----

    public static bool Unordered(ulong a, ulong b) => IsNaN(a) || IsNaN(b);

    public static bool Equal(ulong a, ulong b)
    {
        if (IsNaN(a) || IsNaN(b)) return false;
        return a == b || ((a | b) & DoubleMagnitudeMask) == 0UL;
    }

    public static bool Less(ulong a, ulong b)
    {
        if (IsNaN(a) || IsNaN(b)) return false;
        if (((a | b) & DoubleMagnitudeMask) == 0UL) return false;
        return TotalOrderKey(a) < TotalOrderKey(b);
    }

    public static bool LessEqual(ulong a, ulong b)
    {
        if (IsNaN(a) || IsNaN(b)) return false;
        if (((a | b) & DoubleMagnitudeMask) == 0UL) return true;
        return TotalOrderKey(a) <= TotalOrderKey(b);
    }

    // The double twin of MathBlockWindowSelection.TotalOrderKey: a signed integer whose order is the IEEE 754 total order
    // (-inf < negatives < -0 < +0 < positives < +inf; a NaN sorts by its sign bit beyond the infinities, the canonical one above +inf).
    public static long TotalOrderKey(ulong a)
    {
        long bits = (long)a;
        return bits >= 0L ? bits : bits ^ long.MaxValue;
    }

    // ---- conversions ----

    // float -> double, exact.
    public static ulong FromSingle(uint f)
    {
        ulong sign = (ulong)(f & 0x80000000U) << 32;
        int e = (int)((f >> 23) & 0xFFU);
        ulong m = f & SingleFractionBits;
        if (e == SingleExponentFieldMax)
        {
            if (m == 0UL) return sign | PositiveInfinity;
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        if (e == 0)
        {
            if (m == 0UL) return sign;
            int lz = Clz64(m);                          // value = m * 2^-149, leading bit at 63 - lz
            return sign | ((ulong)(937 - lz) << FractionBits) | ((m << (lz - 11)) & FractionMask);
        }
        return sign | ((ulong)(e + 896) << FractionBits) | (m << 29);
    }

    // double -> float, correctly rounded (nearest even), with overflow to infinity and gradual underflow.
    public static uint ToSingle(ulong a)
    {
        uint sign = (uint)(a >> 32) & 0x80000000U;
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask;
        if (ea == ExponentFieldMax) return fa != 0UL ? CanonicalNaNSingle : sign | 0x7F800000U;
        if (ea == 0 && fa == 0UL) return sign;
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        return RoundPackSingle(sign, ea - 896, fa << 10);
    }

    // int64 -> double, correctly rounded.
    public static ulong FromInt64(long v)
    {
        if (v == 0L) return 0UL;
        ulong sign = v < 0L ? SignMask : 0UL;
        ulong m = v < 0L ? 0UL - (ulong)v : (ulong)v;   // magnitude, up to 2^63
        int lz = Clz64(m);
        ulong sig = lz != 0 ? m << (lz - 1) : (m >> 1) | (m & 1UL);
        return RoundPack(sign, ExponentBias + 63 - lz, sig);
    }

    public static ulong FromInt32(int v) => FromInt64(v);

    // double -> int64, truncating toward zero; NaN gives 0, and an out-of-range value saturates (.NET 9+ on x64).
    public static long ToInt64(ulong a)
    {
        if (IsNaN(a))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return 0L;
        }
        bool neg = (a & SignMask) != 0UL;
        int e = (int)((a >> FractionBits) & (ulong)ExponentFieldMax) - ExponentBias;
        if (e < 0)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(229);
            return 0L;
        }
        if (e >= TopBit)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordSaturation(229);
            return neg ? long.MinValue : long.MaxValue;
        }
        ulong m = (a & FractionMask) | 0x10000000000000UL;
        ulong mag;
        if (e >= FractionBits)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(229);
            mag = m << (e - FractionBits);
        }
        else
        {
            mag = m >> (FractionBits - e);
        }
        return neg ? -(long)mag : (long)mag;
    }

    public static int ToInt32(ulong a)
    {
        long v = ToInt64(a);
        if (v > int.MaxValue)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordSaturation(1);
            return int.MaxValue;
        }
        if (v < int.MinValue)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordSaturation(2);
            return int.MinValue;
        }
        return (int)v;
    }

    // ---- rounding to an integral value (all keep the sign of a zero result; NaN gives the canonical NaN) ----

    private static ulong RoundIntegral(ulong a, RoundMode mode)
    {
        ulong mag = a & DoubleMagnitudeMask;
        ulong sign = a & SignMask;
        if (IsNaN(a))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        int e = (int)(mag >> FractionBits) - ExponentBias;
        if (e >= FractionBits)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(230);
            return a;
        }
        if (e < 0)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(230);
            if (mag == 0UL) return a;
            bool upSmall = mode switch
            {
                RoundMode.Floor => sign != 0UL,
                RoundMode.Ceiling => sign == 0UL,
                RoundMode.HalfEven => e == -1 && (a & FractionMask) != 0UL,
                RoundMode.HalfAway => e == -1,
                _ => false
            };
            return upSmall ? sign | 0x3FF0000000000000UL : sign;
        }
        int fb = FractionBits - e;
        ulong mask = (1UL << fb) - 1UL;
        ulong frac = a & mask;
        if (frac == 0UL) return a;
        ulong whole = a & ~mask;
        ulong ulp = 1UL << fb;
        ulong halfUnit = ulp >> 1;
        bool up = mode switch
        {
            RoundMode.Floor => sign != 0UL,
            RoundMode.Ceiling => sign == 0UL,
            RoundMode.HalfEven => frac > halfUnit || (frac == halfUnit && (whole & ulp) != 0UL),
            RoundMode.HalfAway => frac >= halfUnit,
            _ => false
        };
        return up ? whole + ulp : whole;
    }

    public static ulong Floor(ulong a) => RoundIntegral(a, RoundMode.Floor);
    public static ulong Ceiling(ulong a) => RoundIntegral(a, RoundMode.Ceiling);
    public static ulong Truncate(ulong a) => RoundIntegral(a, RoundMode.Truncate);
    public static ulong RoundHalfEven(ulong a) => RoundIntegral(a, RoundMode.HalfEven);
    public static ulong RoundHalfAway(ulong a) => RoundIntegral(a, RoundMode.HalfAway);

    // ---- scaling and exponent extraction ----

    // a * 2^n rounded once (nearest even), including into the subnormals and out to infinity; zero and infinity are kept, NaN is canonical.
    public static ulong ScaleB(ulong a, int n)
    {
        if (IsNaN(a))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask;
        if (ea == ExponentFieldMax || (ea == 0 && fa == 0UL)) return a;
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        int k = n;
        if (k > ScaleLimit)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordLimit(228, n, ScaleLimit);
            k = ScaleLimit;
        }
        else if (k < -ScaleLimit)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordLimit(228, n, -ScaleLimit);
            k = -ScaleLimit;
        }
        return RoundPack(a & SignMask, ea + k, fa << 10);
    }

    // frexp: a = m * 2^e with |m| in [0.5, 1); for zero, infinity and NaN the result is a (NaN canonical) and e is 0.
    public static ulong FrExp(ulong a, out int e)
    {
        e = 0;
        if (IsNaN(a))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask;
        if (ea == ExponentFieldMax || (ea == 0 && fa == 0UL)) return a;
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        e = ea - 1022;
        return (a & SignMask) | (1022UL << FractionBits) | (fa & FractionMask);
    }

    // ilogb: the unbiased exponent as an int; zero gives int.MinValue, infinity and NaN int.MaxValue (as MathBlockPrimitives.ILogB).
    public static int ILogB(ulong a)
    {
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask;
        if (ea == ExponentFieldMax) return int.MaxValue;
        if (ea == 0)
        {
            if (fa == 0UL) return int.MinValue;
            return 1 - (Clz64(fa) - 11) - ExponentBias;
        }
        return ea - ExponentBias;
    }

    // ---------------------------------------------------------------------------------------------------------------------
    // Arithmetic, candidate (a): 64-bit integer words
    // ---------------------------------------------------------------------------------------------------------------------

    public static ulong Add(ulong a, ulong b)
    {
        ulong sa = a & SignMask, sb = b & SignMask;
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax), eb = (int)((b >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask, fb = b & FractionMask;
        if (ea == ExponentFieldMax || eb == ExponentFieldMax)
        {
            if (IsNaN(a) || IsNaN(b))
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            if (ea == ExponentFieldMax && eb == ExponentFieldMax)
            {
                if (sa == sb) return a;
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            return ea == ExponentFieldMax ? a : b;
        }
        if (ea == 0 && fa == 0UL && eb == 0 && fb == 0UL) return sa == sb ? sa : 0UL;
        if (ea == 0) ea = 1; else fa |= 0x10000000000000UL;
        if (eb == 0) eb = 1; else fb |= 0x10000000000000UL;
        ulong ma = fa << 10, mb = fb << 10;
        if (ea < eb || (ea == eb && ma < mb)) { ulong t = ma; ma = mb; mb = t; int te = ea; ea = eb; eb = te; ulong ts = sa; sa = sb; sb = ts; }
        mb = ShiftRightJam(mb, ea - eb);
        int xe = ea;
        ulong m;
        if (sa == sb)
        {
            m = ma + mb;
            if ((m >> 63) != 0UL) { m = ShiftRightJam(m, 1); xe += 1; }
        }
        else
        {
            m = ma - mb;
            if (m == 0UL) return 0UL;
        }
        if ((m & LeadingBit) == 0UL) { int lz = Clz64(m) - 1; m <<= lz; xe -= lz; }
        return RoundPack(sa, xe, m);
    }

    public static ulong Sub(ulong a, ulong b) => Add(a, b ^ SignMask);

    // The product with the partial products as uint-word multiplications.
    public static ulong Mul(ulong a, ulong b)
    {
        ulong s = (a ^ b) & SignMask;
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax), eb = (int)((b >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask, fb = b & FractionMask;
        if (ea == ExponentFieldMax || eb == ExponentFieldMax)
        {
            if (IsNaN(a) || IsNaN(b))
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            bool za = ea == 0 && fa == 0UL, zb = eb == 0 && fb == 0UL;
            if (za || zb)
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            return s | PositiveInfinity;
        }
        if ((ea == 0 && fa == 0UL) || (eb == 0 && fb == 0UL)) return s;
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        if (eb == 0) { int lz = Clz64(fb) - 11; fb <<= lz; eb = 1 - lz; } else fb |= 0x10000000000000UL;
        ulong lo;
        ulong hi = MulHiWords(fa << 10, fb << 11, out lo);
        int xe; ulong sig;
        if ((hi >> 62) != 0UL) { sig = hi | (lo != 0UL ? 1UL : 0UL); xe = ea + eb - 1022; }
        else { sig = (hi << 1) | (lo >> 63) | ((lo << 1) != 0UL ? 1UL : 0UL); xe = ea + eb - ExponentBias; }
        return RoundPack(s, xe, sig);
    }

    // Division: a Newton reciprocal from a linear seed (three 32-bit iterations and one 64-bit one), one multiplication
    // for the 56-bit quotient estimate, then the exact remainder (a wrapping 64-bit product is exact because the estimate is within a
    // few units) and a fixed number of selects that move the quotient to the correctly rounded one. The cost is the same for every input.
    public static ulong Div(ulong a, ulong b)
    {
        ulong s = (a ^ b) & SignMask;
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax), eb = (int)((b >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask, fb = b & FractionMask;
        bool za = ea == 0 && fa == 0UL, zb = eb == 0 && fb == 0UL;
        if (ea == ExponentFieldMax || eb == ExponentFieldMax)
        {
            if (IsNaN(a) || IsNaN(b))
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            if (ea == ExponentFieldMax && eb == ExponentFieldMax)
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            if (ea == ExponentFieldMax) return s | PositiveInfinity;
            return s;
        }
        if (zb)
        {
            if (za)
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            return s | PositiveInfinity;
        }
        if (za) return s;
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        if (eb == 0) { int lz = Clz64(fb) - 11; fb <<= lz; eb = 1 - lz; } else fb |= 0x10000000000000UL;
        int xe = ea - eb + ExponentBias;
        ulong qa = fa;
        if (qa < fb) { qa <<= 1; xe -= 1; }
        ulong sig = QuotientNewton(qa, fb);
        return RoundPack(s, xe, sig);
    }

    private static ulong ReciprocalStep(uint d, ulong x)
    {
        long e = (1L << 31) - (long)(((ulong)d * x) >> 32);           // 1 - d x, scale 2^31
        return (ulong)((long)x + (((long)x * e) >> 31));
    }

    private static void CorrectQuotientLow(ref ulong q, ref long rem, long bs)
    {
        bool low = rem < 0L;
        q -= low ? 1UL : 0UL;
        rem += low ? bs : 0L;
    }

    private static void CorrectQuotientHigh(ref ulong q, ref long rem, long bs)
    {
        bool high = rem >= bs;
        q += high ? 1UL : 0UL;
        rem -= high ? bs : 0L;
    }

    // sig of qa / b for 53-bit significands with b <= qa < 2b: the quotient to 56 bits, shifted to bit 62, with the sticky bit in bit 0.
    private static ulong QuotientNewton(ulong qa, ulong b)
    {
        uint d = (uint)(b >> 21);                                         // b / 2^53 in [0.5, 1) as 32-bit fraction
        ulong x = 6063483241UL - (((ulong)0xF0F0F0F1UL * d) >> 32);       // 48/17 - 32/17 d, scale 2^31
        x = ReciprocalStep(d, x);
        x = ReciprocalStep(d, x);
        x = ReciprocalStep(d, x);
        ulong xw = x << 31;                                               // 1/d with scale 2^62
        ulong y = b << 11;
        long ew = (1L << 62) - (long)MulHiOnly(y, xw);                    // 1 - d x, scale 2^62
        long ew4 = ew << 2;
        xw += MulHiOnly(xw, (ulong)ew4) - (ew4 < 0L ? xw : 0UL);          // x + x (1 - d x), the signed high word
        ulong q = MulHiOnly(qa << 10, xw) >> 6;                           // floor(qa 2^55 / b), within a few units
        long rem = (long)((qa << 55) - (q * b));                          // qa 2^55 - q b, exact in the low 64 bits
        long bs = (long)b;
        CorrectQuotientLow(ref q, ref rem, bs);
        CorrectQuotientLow(ref q, ref rem, bs);
        CorrectQuotientLow(ref q, ref rem, bs);
        CorrectQuotientHigh(ref q, ref rem, bs);
        CorrectQuotientHigh(ref q, ref rem, bs);
        CorrectQuotientHigh(ref q, ref rem, bs);
        return (q << 7) | (rem != 0L ? 1UL : 0UL);
    }

    // Square root: a Newton reciprocal square root (four 32-bit iterations from a linear seed and one 64-bit one), the
    // root estimate as one product, then the exact remainder and a fixed number of selects, as in Div.
    public static ulong Sqrt(ulong a)
    {
        ulong s = a & SignMask;
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask;
        if (ea == ExponentFieldMax)
        {
            if (fa != 0UL || s != 0UL)
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            return a;
        }
        if (ea == 0 && fa == 0UL) return a;
        if (s != 0UL)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        int e = ea - ExponentBias;
        if ((e & 1) != 0) { fa <<= 1; e -= 1; }
        ulong sig = RootNewton(fa);
        return RoundPack(0UL, (e >> 1) + ExponentBias, sig);
    }

    private static ulong RootStep(uint m, ulong y)
    {
        ulong sq = (y * y) >> 31;
        ulong t = ((ulong)m * sq) >> 30;                                  // m y^2, scale 2^31
        return (y * ((3UL << 31) - t)) >> 32;                             // y (3 - m y^2) / 2
    }

    private static void CorrectRootLow(ref ulong root, ref long rem)
    {
        bool low = rem < 0L;
        rem += low ? (long)((root << 1) - 1UL) : 0L;
        root -= low ? 1UL : 0UL;
    }

    private static void CorrectRootHigh(ref ulong root, ref long rem)
    {
        bool high = rem > (long)(root << 1);
        rem -= high ? (long)((root << 1) + 1UL) : 0L;
        root += high ? 1UL : 0UL;
    }

    // sig of sqrt(mp 2^56) for mp in [2^52, 2^54): the root to 55 bits, shifted to bit 62, with the sticky bit in bit 0.
    private static ulong RootNewton(ulong mp)
    {
        uint m = (uint)(mp >> 22);                                        // m in [1, 4) with scale 2^30
        ulong y = 2276332667UL - (((ulong)323196289UL * m) >> 30);        // 1.06 - 0.1505 m, about 1/sqrt(m), scale 2^31
        y = RootStep(m, y);
        y = RootStep(m, y);
        y = RootStep(m, y);
        y = RootStep(m, y);
        ulong yw = y << 32;                                               // scale 2^63
        ulong mw = mp << 10;                                              // scale 2^62
        long ew = (1L << 60) - (long)MulHiOnly(mw, MulHiOnly(yw, yw));    // 1 - m y^2, scale 2^60
        long ew3 = ew << 3;
        yw += MulHiOnly(yw, (ulong)ew3) - (ew3 < 0L ? yw : 0UL);          // y + y (1 - m y^2) / 2
        ulong root = MulHiOnly(mw, yw) >> 7;                              // sqrt(mp 2^56), within a few units
        long rem = (long)((mp << 56) - (root * root));
        CorrectRootLow(ref root, ref rem);
        CorrectRootLow(ref root, ref rem);
        CorrectRootLow(ref root, ref rem);
        CorrectRootHigh(ref root, ref rem);
        CorrectRootHigh(ref root, ref rem);
        CorrectRootHigh(ref root, ref rem);
        return (root << 8) | (rem != 0L ? 1UL : 0UL);
    }

    // Fused multiply-add a*b + c with one rounding: the 106-bit product and the addend are aligned in 128 bits, with everything
    // shifted out kept as a sticky bit (the jam sits at least 70 bits below the rounding point whenever bits are lost).
    public static ulong Fma(ulong a, ulong b, ulong c) => FmaCore(a, b, c, false);

    public static ulong FmaWords(ulong a, ulong b, ulong c) => FmaCore(a, b, c, true);

    private static ulong FmaCore(ulong a, ulong b, ulong c, bool words)
    {
        if (IsNaN(a) || IsNaN(b) || IsNaN(c))
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
            return CanonicalNaN;
        }
        ulong sp = (a ^ b) & SignMask, sc = c & SignMask;
        int ea = (int)((a >> FractionBits) & (ulong)ExponentFieldMax), eb = (int)((b >> FractionBits) & (ulong)ExponentFieldMax), ec = (int)((c >> FractionBits) & (ulong)ExponentFieldMax);
        ulong fa = a & FractionMask, fb = b & FractionMask, fc = c & FractionMask;
        bool zeroA = ea == 0 && fa == 0UL, zeroB = eb == 0 && fb == 0UL, zeroC = ec == 0 && fc == 0UL;
        if (ea == ExponentFieldMax || eb == ExponentFieldMax)
        {
            if (zeroA || zeroB || (ec == ExponentFieldMax && sc != sp))
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(232);
                return CanonicalNaN;
            }
            return sp | PositiveInfinity;
        }
        if (ec == ExponentFieldMax) return c;
        if (zeroA || zeroB)
        {
            if (zeroC) return sp == sc ? sp : 0UL;
            return c;
        }
        if (ea == 0) { int lz = Clz64(fa) - 11; fa <<= lz; ea = 1 - lz; } else fa |= 0x10000000000000UL;
        if (eb == 0) { int lz = Clz64(fb) - 11; fb <<= lz; eb = 1 - lz; } else fb |= 0x10000000000000UL;
        ulong plo;
        ulong phi = words ? MulHiWords(fa, fb, out plo) : MulHi(fa, fb, out plo);
        int s = (phi >> 41) != 0UL ? 21 : 22;
        ulong ph = (phi << s) | (plo >> (64 - s));
        ulong pl = plo << s;
        int ep = ea + eb - 2150 - s;          // weight of bit 0 of the product word
        ulong ch = 0UL, cl = 0UL;
        int ecw = ep;
        if (!zeroC)
        {
            if (ec == 0) { int lz = Clz64(fc) - 11; fc <<= lz; ec = 1 - lz; } else fc |= 0x10000000000000UL;
            ch = fc << 10;                    // fc << 74 in 128 bits
            cl = 0UL;
            ecw = ec - 1075 - 74;
        }
        int d = ep - ecw;
        ulong xh, xl, yh, yl;                 // x: the larger operand (or the product when equal weights and larger), y: the other
        ulong sx, sy;
        int e;
        if (zeroC)
        {
            xh = ph; xl = pl; yh = 0UL; yl = 0UL; sx = sp; sy = sp; e = ep;
        }
        else if (d > 0)
        {
            xh = ph; xl = pl; sx = sp; sy = sc; e = ep;
            ShiftRightJam128(ch, cl, d, out yh, out yl);
        }
        else if (d < 0)
        {
            xh = ch; xl = cl; sx = sc; sy = sp; e = ecw;
            ShiftRightJam128(ph, pl, -d, out yh, out yl);
        }
        else
        {
            e = ep;
            if (ph > ch || (ph == ch && pl >= cl)) { xh = ph; xl = pl; sx = sp; yh = ch; yl = cl; sy = sc; }
            else { xh = ch; xl = cl; sx = sc; yh = ph; yl = pl; sy = sp; }
        }
        ulong rh, rl;
        if (sx == sy)
        {
            rl = xl + yl;
            rh = xh + yh + (rl < xl ? 1UL : 0UL);
        }
        else
        {
            rl = xl - yl;
            rh = xh - yh - (xl < yl ? 1UL : 0UL);
            if ((rh | rl) == 0UL) return 0UL;
        }
        int lzr = rh != 0UL ? Clz64(rh) : 64 + Clz64(rl);
        if (lzr >= WordBits)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(229);
            rh = rl << (lzr - WordBits);
            rl = 0UL;
        }
        else if (lzr > 0) { rh = (rh << lzr) | (rl >> (64 - lzr)); rl <<= lzr; }
        ulong sig = (rh >> 1) | ((rh & 1UL) != 0UL || rl != 0UL ? 1UL : 0UL);
        return RoundPack(sx, e - lzr + 1150, sig);
    }
}
