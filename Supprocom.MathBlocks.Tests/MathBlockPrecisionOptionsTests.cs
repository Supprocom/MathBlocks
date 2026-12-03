using System.Security.Cryptography;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests for <see cref="MathBlockDomainOptions.Precision"/> and <see cref="MathBlockDomainOptions.DoubleRoute"/>: defaults, validation, equality and the source fingerprint.</summary>
public sealed class MathBlockPrecisionOptionsTests
{
    // The SHA-256 of the device source for the default options, as of the 0.8.0-local.4 source: the Single source must not change.
    private const string SingleSourceFingerprint = "4DF85C8D0658F6588CFA49BD08400FFCE5BF6D5069A3FA0196254B8895C3EA09";

    /// <summary>Verifies the defaults are Single and the native route.</summary>
    [Fact]
    public void TheDefaultsAreSingleAndNative()
    {
        Assert.Equal(MathBlockPrecision.Single, MathBlockDomainOptions.Default.Precision);
        Assert.Equal(MathBlockDoubleRoute.Native, MathBlockDomainOptions.Default.DoubleRoute);
        Assert.Equal(0, (int)MathBlockPrecision.Single);
        Assert.Equal(1, (int)MathBlockPrecision.Double);
        Assert.Equal(0, (int)MathBlockDoubleRoute.Native);
        Assert.Equal(1, (int)MathBlockDoubleRoute.Emulated);
        Assert.Equal(MathBlockPrecision.Single, new MathBlockDomainOptions().Precision);
    }

    /// <summary>Verifies an undefined precision or route is rejected where the options are loaded.</summary>
    [Fact]
    public void AnUndefinedPrecisionOrRouteIsRejectedByEveryLoader()
    {
        var precision = new MathBlockDomainOptions { Precision = (MathBlockPrecision)7 };
        var route = new MathBlockDomainOptions { DoubleRoute = (MathBlockDoubleRoute)7 };

        Assert.Equal(nameof(MathBlockDomainOptions.Precision), Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockCudaDeviceModule.GetSource(precision)).ParamName);
        Assert.Equal(nameof(MathBlockDomainOptions.DoubleRoute), Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockCudaDeviceModule.GetSource(route)).ParamName);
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
            MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions { Precision = MathBlockPrecision.Double }),
            MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions { Precision = MathBlockPrecision.Double }),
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
        Assert.Equal(SingleSourceFingerprint, MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions { Precision = MathBlockPrecision.Single }), StringComparer.Ordinal);
        Assert.DoesNotContain("MATHBLOCKS_PRECISION_DOUBLE", source, StringComparison.Ordinal);
    }

    /// <summary>Verifies the route does not change the Single source, and Double and Emulated each change the fingerprint.</summary>
    [Fact]
    public void DoubleAndEmulatedChangeTheFingerprintAndTheRouteIsIgnoredForSingle()
    {
        var single = MathBlockCudaDeviceModule.GetSourceFingerprint(MathBlockDomainOptions.Default);
        var singleEmulated = MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions { DoubleRoute = MathBlockDoubleRoute.Emulated });
        var native = MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions { Precision = MathBlockPrecision.Double });
        var emulated = MathBlockCudaDeviceModule.GetSourceFingerprint(
            new MathBlockDomainOptions { Precision = MathBlockPrecision.Double, DoubleRoute = MathBlockDoubleRoute.Emulated });

        Assert.Equal(single, singleEmulated, StringComparer.Ordinal);
        Assert.NotEqual(single, native, StringComparer.Ordinal);
        Assert.NotEqual(single, emulated, StringComparer.Ordinal);
        Assert.NotEqual(native, emulated, StringComparer.Ordinal);
        Assert.Contains("#define MATHBLOCKS_PRECISION_DOUBLE 1", MathBlockCudaDeviceModule.GetSource(new MathBlockDomainOptions { Precision = MathBlockPrecision.Double }), StringComparison.Ordinal);
        Assert.DoesNotContain(
            "MATHBLOCKS_DOUBLE_ROUTE_EMULATED",
            MathBlockCudaDeviceModule.GetSource(new MathBlockDomainOptions { Precision = MathBlockPrecision.Double }),
            StringComparison.Ordinal);
        Assert.Contains(
            "#define MATHBLOCKS_DOUBLE_ROUTE_EMULATED 1",
            MathBlockCudaDeviceModule.GetSource(new MathBlockDomainOptions { Precision = MathBlockPrecision.Double, DoubleRoute = MathBlockDoubleRoute.Emulated }),
            StringComparison.Ordinal);
    }

    /// <summary>Verifies the precision takes part in the limits the way the element stride does.</summary>
    [Fact]
    public void TheElementwiseValueStrideFollowsThePrecisionInTheLimits()
    {
        var single = Assert.Single(MathBlockLimits.Resolve(), limit => string.Equals(limit.Name, "cuda.elementwise.value-element-bytes", StringComparison.Ordinal));
        var doubled = Assert.Single(
            MathBlockLimits.Resolve(domain: new MathBlockDomainOptions { Precision = MathBlockPrecision.Double }),
            limit => string.Equals(limit.Name, "cuda.elementwise.value-element-bytes", StringComparison.Ordinal));

        Assert.Equal(4, single.Value);
        Assert.Equal(8, doubled.Value);
        Assert.Equal(4, MathBlockCudaDeviceModule.GetElementwiseValueElementBytes(MathBlockPrecision.Single));
        Assert.Equal(8, MathBlockCudaDeviceModule.GetElementwiseValueElementBytes(MathBlockPrecision.Double));
        Assert.Equal(4, MathBlockCudaDeviceModule.GetElementwiseValidityElementBytes(MathBlockPrecision.Double));
    }
}
