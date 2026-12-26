using System.Security.Cryptography;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests for <c>MathBlockDomainOptions.Precision</c> and <c>MathBlockDomainOptions.DoubleRoute</c>: defaults, validation, equality and the source fingerprint.</summary>
public sealed class MathBlockPrecisionOptionsTests
{
    // The SHA-256 of the device source for the default options, as of the 0.8.0-local.4 source: the Single source must not change.
    private const string SingleSourceFingerprint = "B636998D0AFF7FB052C0C58DCBF59CA519419EE4D6F67029B632646AE0D6F466";

    /// <summary>Verifies the defaults are Single and the native route.</summary>
    [Fact]
    public void TheDefaultsAreSingleAndNative()
    {
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(MathBlockDomainOptions.Default));
        Assert.Equal(InternalPrecisionReflection.NativeRoute, InternalPrecisionReflection.GetDoubleRoute(MathBlockDomainOptions.Default));
        Assert.Equal(0, InternalPrecisionReflection.ToInt32(InternalPrecisionReflection.SinglePrecision));
        Assert.Equal(1, InternalPrecisionReflection.ToInt32(InternalPrecisionReflection.DoublePrecision));
        Assert.Equal(0, InternalPrecisionReflection.ToInt32(InternalPrecisionReflection.NativeRoute));
        Assert.Equal(1, InternalPrecisionReflection.ToInt32(InternalPrecisionReflection.EmulatedRoute));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(new MathBlockDomainOptions()));
    }

    /// <summary>Verifies an undefined precision or route is rejected where the options are loaded.</summary>
    [Fact]
    public void AnUndefinedPrecisionOrRouteIsRejectedByEveryLoader()
    {
        var precision = InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.PrecisionFromRaw(7));
        var route = InternalPrecisionReflection.CreateDomainOptions(doubleRoute: InternalPrecisionReflection.DoubleRouteFromRaw(7));

        Assert.Equal("Precision", Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockCudaDeviceModule.GetSource(precision)).ParamName);
        Assert.Equal("DoubleRoute", Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockCudaDeviceModule.GetSource(route)).ParamName);
        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlocksCoreCLRWorker.Create(precision));
        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlocksCoreCLRWorker.Create(route));
        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockLimits.Resolve(domain: precision));
    }

    /// <summary>Verifies the options keep the reference equality of the existing options, and an equal option set has the same fingerprint.</summary>
    [Fact]
    public void EqualOptionsHaveTheSameFingerprintAndTheDefaultIsOneInstance()
    {
        Assert.Same(MathBlockDomainOptions.Default, MathBlockDomainOptions.Default);
        Assert.NotSame(MathBlockDomainOptions.Default, new MathBlockDomainOptions());
        Assert.Equal(
            MathBlockCudaDeviceModule.GetSourceFingerprint(InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision)),
            MathBlockCudaDeviceModule.GetSourceFingerprint(InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision)),
            StringComparer.Ordinal);
        Assert.Equal(MathBlockCudaDeviceModule.SourceFingerprint, MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions()), StringComparer.Ordinal);
    }

    /// <summary>Verifies the Single source and its fingerprint are the text of the 0.8.0-local.4 source.</summary>
    [Fact]
    public void TheSingleSourceAndItsFingerprintAreUnchanged()
    {
        var source = MathBlockCudaDeviceModule.GetSource(MathBlockDomainOptions.Default);

        Assert.Equal(source, MathBlockCudaDeviceModule.Source, StringComparer.Ordinal);
        Assert.Equal(SingleSourceFingerprint, Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(source))), StringComparer.Ordinal);
        Assert.Equal(SingleSourceFingerprint, MathBlockCudaDeviceModule.SourceFingerprint, StringComparer.Ordinal);
        Assert.Equal(SingleSourceFingerprint, MathBlockCudaDeviceModule.GetSourceFingerprint(InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.SinglePrecision)), StringComparer.Ordinal);
        Assert.DoesNotContain("MATHBLOCKS_PRECISION_DOUBLE", source, StringComparison.Ordinal);
    }

    /// <summary>Verifies the route does not change the Single source, and Double and Emulated each change the fingerprint.</summary>
    [Fact]
    public void DoubleAndEmulatedChangeTheFingerprintAndTheRouteIsIgnoredForSingle()
    {
        var single = MathBlockCudaDeviceModule.GetSourceFingerprint(MathBlockDomainOptions.Default);
        var singleEmulated = MathBlockCudaDeviceModule.GetSourceFingerprint(InternalPrecisionReflection.CreateDomainOptions(doubleRoute: InternalPrecisionReflection.EmulatedRoute));
        var native = MathBlockCudaDeviceModule.GetSourceFingerprint(InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision));
        var emulated = MathBlockCudaDeviceModule.GetSourceFingerprint(
            InternalPrecisionReflection.CreateDomainOptions(
                precision: InternalPrecisionReflection.DoublePrecision,
                doubleRoute: InternalPrecisionReflection.EmulatedRoute));

        Assert.Equal(single, singleEmulated, StringComparer.Ordinal);
        Assert.NotEqual(single, native, StringComparer.Ordinal);
        Assert.NotEqual(single, emulated, StringComparer.Ordinal);
        Assert.NotEqual(native, emulated, StringComparer.Ordinal);
        Assert.Contains("#define MATHBLOCKS_PRECISION_DOUBLE 1", MathBlockCudaDeviceModule.GetSource(InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision)), StringComparison.Ordinal);
        Assert.DoesNotContain(
            "MATHBLOCKS_DOUBLE_ROUTE_EMULATED",
            MathBlockCudaDeviceModule.GetSource(InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision)),
            StringComparison.Ordinal);
        Assert.Contains(
            "#define MATHBLOCKS_DOUBLE_ROUTE_EMULATED 1",
            MathBlockCudaDeviceModule.GetSource(InternalPrecisionReflection.CreateDomainOptions(
                precision: InternalPrecisionReflection.DoublePrecision,
                doubleRoute: InternalPrecisionReflection.EmulatedRoute)),
            StringComparison.Ordinal);
    }

    /// <summary>Verifies the precision takes part in the limits the way the element stride does.</summary>
    [Fact]
    public void TheElementwiseValueStrideFollowsThePrecisionInTheLimits()
    {
        var single = Assert.Single(MathBlockLimits.Resolve(), limit => string.Equals(limit.Name, "cuda.elementwise.value-element-bytes", StringComparison.Ordinal));
        var doubled = Assert.Single(
            MathBlockLimits.Resolve(domain: InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision)),
            limit => string.Equals(limit.Name, "cuda.elementwise.value-element-bytes", StringComparison.Ordinal));

        Assert.Equal(4, single.Value);
        Assert.Equal(8, doubled.Value);
        Assert.Equal(4, InternalPrecisionReflection.GetElementwiseValueElementBytes(InternalPrecisionReflection.SinglePrecision));
        Assert.Equal(8, InternalPrecisionReflection.GetElementwiseValueElementBytes(InternalPrecisionReflection.DoublePrecision));
        Assert.Equal(4, InternalPrecisionReflection.GetElementwiseValidityElementBytes(InternalPrecisionReflection.DoublePrecision));
    }
}
