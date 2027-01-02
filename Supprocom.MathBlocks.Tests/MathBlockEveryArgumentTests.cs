using System.Globalization;
using System.Numerics;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the sine, cosine and tangent of every finite float, the minimum assignment of any size and the triangle count beyond the int range, on
/// CoreCLR and on the card.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockEveryArgumentTests
{
    // The argument, its sine, cosine and tangent as bits, each rounded to the nearest float. Computed with whole numbers only: pi by Machin's formula,
    // the remainder by pi/2 and the Taylor series in fixed point. The arguments are 2^24 and its neighbours, 2^25 + 4, 1e10, 1e22, 1e30, the largest
    // floats, the floats beyond 2^24 that come closest to a multiple of pi/2 by exponent, and random floats beyond 2^24, each with both signs.
    private static readonly (uint Argument, uint Sine, uint Cosine, uint Tangent)[] References =
    [
        (0x4b800000u, 0xbf47917cu, 0x3f2056b4u, 0xbf9f5141u),
        (0xcb800000u, 0x3f47917cu, 0x3f2056b4u, 0x3f9f5141u),
        (0x4b7fffffu, 0xbf72bf60u, 0xbea29962u, 0x403f1803u),
        (0xcb7fffffu, 0x3f72bf60u, 0xbea29962u, 0xc03f1803u),
        (0x4b800001u, 0x3f64d864u, 0x3ee57c2au, 0x3fff494eu),
        (0xcb800001u, 0xbf64d864u, 0x3ee57c2au, 0xbfff494eu),
        (0x4b800002u, 0x3d11a119u, 0xbf7fd691u, 0xbd11b8afu),
        (0xcb800002u, 0xbd11a119u, 0xbf7fd691u, 0x3d11b8afu),
        (0x4c000001u, 0x3f4d248fu, 0xbf192451u, 0xbfab76bau),
        (0xcc000001u, 0xbf4d248fu, 0xbf192451u, 0x3fab76bau),
        (0x501502f9u, 0xbef99a64u, 0x3f5f84c5u, 0xbf0ef000u),
        (0xd01502f9u, 0x3ef99a64u, 0x3f5f84c5u, 0x3f0ef000u),
        (0x64078678u, 0xbf3becc4u, 0x3f2dd6f7u, 0xbf8a5efeu),
        (0xe4078678u, 0x3f3becc4u, 0x3f2dd6f7u, 0x3f8a5efeu),
        (0x7149f2cau, 0xbf4a89b0u, 0xbf1c9222u, 0x3fa5943bu),
        (0xf149f2cau, 0x3f4a89b0u, 0xbf1c9222u, 0xbfa5943bu),
        (0x7f7fffffu, 0xbf0599b3u, 0x3f5a5f96u, 0xbf1c9ecau),
        (0xff7fffffu, 0x3f0599b3u, 0x3f5a5f96u, 0x3f1c9ecau),
        (0x7f7ffffeu, 0xbf24672cu, 0xbf443bd1u, 0x3f56798bu),
        (0xff7ffffeu, 0x3f24672cu, 0xbf443bd1u, 0xbf56798bu),
        (0x6f79be45u, 0x3f800000u, 0xb0ddeea9u, 0xce13a60eu),
        (0xef79be45u, 0xbf800000u, 0xb0ddeea9u, 0x4e13a60eu),
        (0x50a3e87fu, 0x3f800000u, 0xb10a4ed8u, 0xcdeceba8u),
        (0xd0a3e87fu, 0xbf800000u, 0xb10a4ed8u, 0x4deceba8u),
        (0x6ff9be45u, 0xb15deea9u, 0xbf800000u, 0x315deea9u),
        (0xeff9be45u, 0x315deea9u, 0xbf800000u, 0xb15deea9u),
        (0x5123e87fu, 0xb18a4ed8u, 0xbf800000u, 0x318a4ed8u),
        (0xd123e87fu, 0x318a4ed8u, 0xbf800000u, 0xb18a4ed8u),
        (0x7079be45u, 0x31ddeea9u, 0x3f800000u, 0x31ddeea9u),
        (0xf079be45u, 0xb1ddeea9u, 0x3f800000u, 0xb1ddeea9u),
        (0x6a1976f1u, 0x3f800000u, 0xb1de3bdfu, 0xcd1372c2u),
        (0xea1976f1u, 0xbf800000u, 0xb1de3bdfu, 0x4d1372c2u),
        (0x53b146a6u, 0xbf800000u, 0xb1eda4f2u, 0x4d09e302u),
        (0xd3b146a6u, 0x3f800000u, 0xb1eda4f2u, 0xcd09e302u),
        (0x65898498u, 0x3f800000u, 0xb1fbf026u, 0xcd02104fu),
        (0xe5898498u, 0xbf800000u, 0xb1fbf026u, 0x4d02104fu),
        (0x51a3e87fu, 0x320a4ed8u, 0x3f800000u, 0x320a4ed8u),
        (0xd1a3e87fu, 0xb20a4ed8u, 0x3f800000u, 0xb20a4ed8u),
        (0x77584625u, 0xbf800000u, 0xb22fa975u, 0x4cba8a45u),
        (0xf7584625u, 0x3f800000u, 0xb22fa975u, 0xccba8a45u),
        (0x4c2332e9u, 0xbf800000u, 0x32493de6u, 0xcca2d439u),
        (0xcc2332e9u, 0x3f800000u, 0x32493de6u, 0x4ca2d439u),
        (0x6c55da58u, 0x3f800000u, 0x324dba59u, 0x4c9f4741u),
        (0xec55da58u, 0xbf800000u, 0x324dba59u, 0xcc9f4741u),
        (0x7dab0e7bu, 0xbf4106deu, 0xbf282818u, 0x3f92ee5bu),
        (0xfdab0e7bu, 0x3f4106deu, 0xbf282818u, 0xbf92ee5bu),
        (0x7ed04279u, 0x3de95318u, 0xbf7e554cu, 0xbdeada8du),
        (0xfed04279u, 0xbde95318u, 0xbf7e554cu, 0x3deada8du),
        (0x6ddb03a6u, 0xbf7fe26cu, 0x3cf617d5u, 0xc20517c0u),
        (0xeddb03a6u, 0x3f7fe26cu, 0x3cf617d5u, 0x420517c0u),
        (0x5b4ac6b3u, 0xbe04387bu, 0xbf7ddb62u, 0x3e05563au),
        (0xdb4ac6b3u, 0x3e04387bu, 0xbf7ddb62u, 0xbe05563au),
        (0x7577007du, 0xbf3d3df3u, 0x3f2c67acu, 0xbf8c801du),
        (0xf577007du, 0x3f3d3df3u, 0x3f2c67acu, 0x3f8c801du),
        (0x6a82c3b4u, 0x3f7e7497u, 0x3de0a1edu, 0x4110fe62u),
        (0xea82c3b4u, 0xbf7e7497u, 0x3de0a1edu, 0xc110fe62u),
        (0x7663a663u, 0xbed172d4u, 0xbf699987u, 0x3ee5886eu),
        (0xf663a663u, 0x3ed172d4u, 0xbf699987u, 0xbee5886eu),
        (0x7bed07d5u, 0x3f2f2af6u, 0xbf3ab003u, 0xbf70340au),
        (0xfbed07d5u, 0xbf2f2af6u, 0xbf3ab003u, 0x3f70340au),
        (0x4bfa493fu, 0xbf717402u, 0x3eaa223fu, 0xc035a836u),
        (0xcbfa493fu, 0x3f717402u, 0x3eaa223fu, 0x4035a836u),
        (0x5a578812u, 0x3f79f9b0u, 0x3e5cd8bdu, 0x4090e1f5u),
        (0xda578812u, 0xbf79f9b0u, 0x3e5cd8bdu, 0xc090e1f5u),
        (0x6221bef0u, 0x3e6865c7u, 0x3f7951ebu, 0x3e6e9fc9u),
        (0xe221bef0u, 0xbe6865c7u, 0x3f7951ebu, 0xbe6e9fc9u),
        (0x731d9923u, 0x3f7aaac6u, 0x3e4fec66u, 0x409a5040u),
        (0xf31d9923u, 0xbf7aaac6u, 0x3e4fec66u, 0xc09a5040u),
        (0x52bdd004u, 0xbed2f46cu, 0x3f6942b9u, 0xbee78509u),
        (0xd2bdd004u, 0x3ed2f46cu, 0x3f6942b9u, 0x3ee78509u),
        (0x5c06428au, 0xbf670f98u, 0x3edc6ceeu, 0xc0062d0au),
        (0xdc06428au, 0x3f670f98u, 0x3edc6ceeu, 0x40062d0au),
        (0x6ac1eae9u, 0x3e8372aeu, 0xbf776b5eu, 0xbe8801b3u),
        (0xeac1eae9u, 0xbe8372aeu, 0xbf776b5eu, 0x3e8801b3u),
        (0x6a2d92c3u, 0xbd68bc9cu, 0x3f7f961fu, 0xbd691d06u),
        (0xea2d92c3u, 0x3d68bc9cu, 0x3f7f961fu, 0x3d691d06u),
        (0x5a6bfed9u, 0x3e86da51u, 0xbf76f5fdu, 0xbe8bc9e1u),
        (0xda6bfed9u, 0xbe86da51u, 0xbf76f5fdu, 0x3e8bc9e1u),
        (0x68789551u, 0x3f5776ccu, 0x3f0a3e51u, 0x3fc77fb1u),
        (0xe8789551u, 0xbf5776ccu, 0x3f0a3e51u, 0xbfc77fb1u),
        (0x7bd60e90u, 0x3f110957u, 0x3f52f383u, 0x3f300257u),
        (0xfbd60e90u, 0xbf110957u, 0x3f52f383u, 0xbf300257u),
        (0x71fd7b3du, 0xbe62ba0eu, 0xbf79a568u, 0x3e687f51u),
        (0xf1fd7b3du, 0x3e62ba0eu, 0xbf79a568u, 0xbe687f51u),
        (0x6915d649u, 0xbf33557cu, 0xbf36b070u, 0x3f7b4c5cu),
        (0xe915d649u, 0x3f33557cu, 0xbf36b070u, 0xbf7b4c5cu),
        (0x5b61860bu, 0xbf161606u, 0x3f4f6393u, 0xbf3943f9u),
        (0xdb61860bu, 0x3f161606u, 0x3f4f6393u, 0x3f3943f9u),
        (0x568d1715u, 0xbee0d854u, 0xbf65fe6eu, 0x3efa44dcu),
        (0xd68d1715u, 0x3ee0d854u, 0xbf65fe6eu, 0xbefa44dcu),
        (0x55773ac6u, 0xbf419cf2u, 0xbf277b36u, 0x3f93f8bau),
        (0xd5773ac6u, 0x3f419cf2u, 0xbf277b36u, 0xbf93f8bau),
        (0x536e63ddu, 0xbf7b9d19u, 0xbe3cbefbu, 0x40aaa263u),
        (0xd36e63ddu, 0x3f7b9d19u, 0xbe3cbefbu, 0xc0aaa263u),
        (0x5f0030b0u, 0xbeb6cd4eu, 0x3f6f2096u, 0xbec3b34du),
        (0xdf0030b0u, 0x3eb6cd4eu, 0x3f6f2096u, 0x3ec3b34du),
        (0x6dad8f48u, 0xbec35266u, 0x3f6ca3c2u, 0xbed34d45u),
        (0xedad8f48u, 0x3ec35266u, 0x3f6ca3c2u, 0x3ed34d45u),
        (0x4f13c805u, 0x3e2ad26fu, 0xbf7c69b0u, 0xbe2d3fe8u),
        (0xcf13c805u, 0xbe2ad26fu, 0xbf7c69b0u, 0x3e2d3fe8u),
        (0x68bf5fd6u, 0x3e92619eu, 0x3f755079u, 0x3e98c1eeu),
        (0xe8bf5fd6u, 0xbe92619eu, 0x3f755079u, 0xbe98c1eeu),
        (0x7a71768au, 0xbefbdd4cu, 0xbf5ee230u, 0x3f10a4bau),
        (0xfa71768au, 0x3efbdd4cu, 0xbf5ee230u, 0xbf10a4bau),
        (0x5877234au, 0x3f7ce534u, 0xbe1efe92u, 0xc0cb988au),
        (0xd877234au, 0xbf7ce534u, 0xbe1efe92u, 0x40cb988au),
        (0x640f417bu, 0xbf67e20bu, 0xbed8f1edu, 0x4008d046u),
        (0xe40f417bu, 0x3f67e20bu, 0xbed8f1edu, 0xc008d046u),
        (0x6bbe7ee0u, 0xbf0791adu, 0xbf59281eu, 0x3f1fd18fu),
        (0xebbe7ee0u, 0x3f0791adu, 0xbf59281eu, 0xbf1fd18fu),
        (0x76b86e00u, 0xbf604ff0u, 0xbef6bd25u, 0x3fe8bb4cu),
        (0xf6b86e00u, 0x3f604ff0u, 0xbef6bd25u, 0xbfe8bb4cu),
        (0x556f96ffu, 0x3e2a921du, 0xbf7c6c68u, 0xbe2cfcd0u),
        (0xd56f96ffu, 0xbe2a921du, 0xbf7c6c68u, 0x3e2cfcd0u),
        (0x4efe3e36u, 0xbf7f4fccu, 0xbd96140cu, 0x4159c097u),
        (0xcefe3e36u, 0x3f7f4fccu, 0xbd96140cu, 0xc159c097u),
        (0x4bcb1045u, 0x3f398c3eu, 0xbf305fe7u, 0xbf86a842u),
        (0xcbcb1045u, 0xbf398c3eu, 0xbf305fe7u, 0x3f86a842u),
        (0x71982c7bu, 0x3f7c4033u, 0xbe2e9c38u, 0xc0b8ea50u),
        (0xf1982c7bu, 0xbf7c4033u, 0xbe2e9c38u, 0x40b8ea50u),
        (0x6e8dff09u, 0xbec45730u, 0xbf6c6dc8u, 0x3ed497e2u),
        (0xee8dff09u, 0x3ec45730u, 0xbf6c6dc8u, 0xbed497e2u),
        (0x60063ae9u, 0xbf7f3115u, 0xbda29d7bu, 0x4148dec6u),
        (0xe0063ae9u, 0x3f7f3115u, 0xbda29d7bu, 0xc148dec6u),
        (0x793e55cdu, 0x3f3d8ee1u, 0x3f2c0eacu, 0x3f8d0500u),
        (0xf93e55cdu, 0xbf3d8ee1u, 0x3f2c0eacu, 0xbf8d0500u),
        (0x58bcf976u, 0xbec7aa29u, 0x3f6bbb5au, 0xbed8d4f0u),
        (0xd8bcf976u, 0x3ec7aa29u, 0x3f6bbb5au, 0x3ed8d4f0u),
        (0x5151a5f3u, 0x3ecf8818u, 0xbf6a06ecu, 0xbee30454u),
        (0xd151a5f3u, 0xbecf8818u, 0xbf6a06ecu, 0x3ee30454u),
        (0x7b15ac5eu, 0x3f548d21u, 0x3f0eae6au, 0x3fbeae40u),
        (0xfb15ac5eu, 0xbf548d21u, 0x3f0eae6au, 0xbfbeae40u),
        (0x6b04e8e1u, 0xbf244f1eu, 0x3f444ff6u, 0xbf56442cu),
        (0xeb04e8e1u, 0x3f244f1eu, 0x3f444ff6u, 0x3f56442cu),
        (0x77edba79u, 0x3f5fabecu, 0x3ef90defu, 0x3fe5e8c6u),
        (0xf7edba79u, 0xbf5fabecu, 0x3ef90defu, 0xbfe5e8c6u),
        (0x763b7371u, 0x3f51beebu, 0x3f12c63cu, 0x3fb6eaa4u),
        (0xf63b7371u, 0xbf51beebu, 0x3f12c63cu, 0xbfb6eaa4u),
        (0x752d98a1u, 0x3f1b4995u, 0xbf4b8604u, 0xbf4353a5u),
        (0xf52d98a1u, 0xbf1b4995u, 0xbf4b8604u, 0x3f4353a5u),
        (0x7ede3e68u, 0x3ea81b66u, 0x3f71cecbu, 0x3eb1f93du),
        (0xfede3e68u, 0xbea81b66u, 0x3f71cecbu, 0xbeb1f93du),
        (0x68c84829u, 0xbf7fa785u, 0x3d54c54bu, 0xc199cc5bu),
        (0xe8c84829u, 0x3f7fa785u, 0x3d54c54bu, 0x4199cc5bu),
    ];

    private static readonly MathBlockOperation SineOperation = MathBlockCatalog.Standard.Get("scalar.sine");
    private static readonly MathBlockOperation CosineOperation = MathBlockCatalog.Standard.Get("scalar.cosine");
    private static readonly MathBlockOperation TangentOperation = MathBlockCatalog.Standard.Get("scalar.tangent");
    private static readonly MathBlockOperation MinimumAssignmentOperation =
        MathBlockCatalog.Standard.Operations.Single(operation => string.Equals(operation.Identity, "transport.minimum-assignment@2", StringComparison.Ordinal));

    private static float[] MinimumAssignment(MathBlockMatrix costs) =>
        MinimumAssignmentOperation.Evaluate([MathBlockValue.Matrix(costs)]).AsVector().ToArray();

    /// <summary>Verifies every reference argument is within one unit in the last place of the exact value.</summary>
    [Fact]
    public void SineCosineAndTangentHaveTheValueOfEveryFiniteArgument()
    {
        var failures = new List<string>();
        foreach (var (argument, sine, cosine, tangent) in References)
        {
            var value = BitConverter.UInt32BitsToSingle(argument);
            var scalar = MathBlockValue.Scalar(value);
            Check("sine", SineOperation.Evaluate([scalar]).AsScalar(), sine);
            Check("cosine", CosineOperation.Evaluate([scalar]).AsScalar(), cosine);
            Check("tangent", TangentOperation.Evaluate([scalar]).AsScalar(), tangent);

            void Check(string name, float actual, uint expected)
            {
                var bits = BitConverter.SingleToUInt32Bits(actual);
                if ((bits & 0x8000_0000u) != (expected & 0x8000_0000u) || Math.Abs((long)bits - expected) > 1)
                    failures.Add(string.Create(
                        CultureInfo.InvariantCulture, $"{name}({value:R}) = {actual:R}, expected {BitConverter.UInt32BitsToSingle(expected):R}"));
            }
        }

        Assert.Empty(failures);
        foreach (var value in new[] { float.NaN, float.PositiveInfinity, float.NegativeInfinity })
        {
            var scalar = MathBlockValue.Scalar(value);
            Assert.False(SineOperation.Evaluate([scalar]).IsValid);
            Assert.False(CosineOperation.Evaluate([scalar]).IsValid);
            Assert.False(TangentOperation.Evaluate([scalar]).IsValid);
        }
    }

    /// <summary>Verifies the bits of the sine and cosine of ordinary arguments, up to 2^24, are those of the reduction with 96 bits of 2/pi.</summary>
    [Fact]
    public void SineAndCosineUpToTheExactIntegersKeepTheirBits()
    {
        foreach (var value in new[] { 0.5f, 1f, -2.5f, 3.14159274f, 100f, -12_345.678f, 8_388_609f, 16_777_215f, -16_777_216f })
        {
            var scalar = MathBlockValue.Scalar(value);
            Assert.Equal(
                BitConverter.SingleToInt32Bits(OldSineOrCosine(value, 0)), BitConverter.SingleToInt32Bits(SineOperation.Evaluate([scalar]).AsScalar()));
            Assert.Equal(
                BitConverter.SingleToInt32Bits(OldSineOrCosine(value, 1)), BitConverter.SingleToInt32Bits(CosineOperation.Evaluate([scalar]).AsScalar()));
        }
    }

    /// <summary>Verifies the card gives the CoreCLR bits on every finite reference argument.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData("scalar.sine")]
    [InlineData("scalar.cosine")]
    [InlineData("scalar.tangent")]
    public void CUDAMatchesCoreCLRBeyondTheExactIntegers(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var rows = References.Select(reference => BitConverter.UInt32BitsToSingle(reference.Argument)).ToArray();

        var (coreclr, cuda) = Run($"elementwise.{source}@1", [MathBlockValue.Vector(rows), MathBlockValue.Scalar(-777f)]);

        Assert.True(coreclr.IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    /// <summary>Verifies the assignment has the cost of the best permutation, up to seven rows, also where the costs are near the largest float.</summary>
    [Fact]
    public void TheAssignmentIsTheCheapestPermutation()
    {
        foreach (var costs in SmallCosts())
        {
            var columns = MinimumAssignment(costs);
            Assert.Equal(Cheapest(costs, 0, new bool[costs.Rows]), Cost(costs, columns));
        }
    }

    /// <summary>Verifies the columns of ordinary costs with one best assignment are those of the search over all subsets of columns.</summary>
    [Fact]
    public void TheAssignmentOfOrdinaryCostsKeepsItsBits()
    {
        var random = new Random(20270102);
        for (var round = 0; round < 200; round++)
        {
            var size = random.Next(1, 9);
            var costs = new MathBlockMatrix(size, size, Enumerable.Range(0, size * size).Select(_ => (float)((random.NextDouble() * 20) - 10)));

            Assert.Equal(OverSubsets(costs), MinimumAssignment(costs));
        }
    }

    /// <summary>Verifies the total of random whole-number costs from 1 to 10, with their many ties, is that of the best permutation.</summary>
    [Fact]
    public void TiedCostsHaveTheCheapestTotal()
    {
        var random = new Random(20270104);
        for (var round = 0; round < 300; round++)
        {
            var costs = Square(2 + (round % 7), (_, _) => random.Next(1, 11));

            Assert.Equal(Cheapest(costs, 0, new bool[costs.Rows]), Cost(costs, MinimumAssignment(costs)));
        }
    }

    /// <summary>Verifies costs with several assignments of the least total, 3.</summary>
    [Fact]
    public void SeveralCheapestAssignmentsHaveTheirTotal()
    {
        var costs = Tied();

        Assert.Equal(3d, Cost(costs, MinimumAssignment(costs)));
    }

    /// <summary>Verifies the card takes the same one of several cheapest assignments as CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDATakesTheSameOfSeveralCheapestAssignments()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");

        var (coreclr, cuda) = Run("transport.minimum-assignment@2", [MathBlockValue.Matrix(Tied())]);

        Assert.True(coreclr.IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    /// <summary>Verifies closed forms at 50 and 200 rows: the products reverse the order and the squared differences keep it.</summary>
    [Theory]
    [InlineData(50)]
    [InlineData(200)]
    public void TheAssignmentOfManyRowsHasItsClosedForm(int size)
    {
        var products = Square(size, (row, column) => (row + 1f) * (column + 1f));
        var differences = Square(size, (row, column) => (float)(row - column) * (row - column));

        Assert.Equal(Enumerable.Range(0, size).Select(row => (float)(size - 1 - row)), MinimumAssignment(products));
        Assert.Equal(Enumerable.Range(0, size).Select(row => (float)row), MinimumAssignment(differences));
        var value = MathBlockCudaDeviceModule.GetOperation("transport.minimum-assignment@2").EvaluateCoreCLR([MathBlockValue.Matrix(products)]);
        Assert.True(value.IsValid);
        Assert.Equal(MinimumAssignment(products), value.AsVector().ToArray());
    }

    /// <summary>Verifies the card gives the CoreCLR columns on small, large and huge costs.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLROnTheAssignment()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var random = new Random(20270103);
        var cases = SmallCosts().TakeLast(12).ToList();
        cases.Add(Square(50, (row, column) => (row + 1f) * (column + 1f)));
        cases.Add(Square(200, (_, _) => (float)((random.NextDouble() * 20) - 10)));
        foreach (ref readonly var costs in CollectionsMarshal.AsSpan(cases))
        {
            var (coreclr, cuda) = Run("transport.minimum-assignment@2", [MathBlockValue.Matrix(costs)]);

            Assert.True(coreclr.IsValid);
            Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda), $"{costs.Rows} rows differ.");
        }
    }

    /// <summary>
    /// Verifies a count that does not fit int, that of a graph of three parts with an edge between every two vertices of different parts. The parts
    /// have 1,292, 1,291 and 1,290 vertices; the smallest part has the most neighbours and the lowest ids, so the count takes one step for each
    /// triangle, about 2.15 billion, half of what a complete graph takes.
    /// </summary>
    [Fact]
    public void TheTriangleCountGoesBeyondTheIntRange()
    {
        const int small = 1290, middle = 1291, large = 1292;
        var edges = new MathBlockGraphEdge[(small * middle) + (small * large) + (middle * large)];
        var index = 0;
        Join(0, small, small, middle);
        Join(0, small, small + middle, large);
        Join(small, middle, small + middle, large);

        var expected = (long)((BigInteger)small * middle * large);
        Assert.True(expected > int.MaxValue);
        var value = MathBlockCatalog.Standard.Get("graph.triangle-count")
            .Evaluate([MathBlockValue.Graph(new MathBlockGraph(small + middle + large, edges))]);

        Assert.True(value.IsValid);
        Assert.Equal((float)expected, value.AsScalar());

        void Join(int first, int firstCount, int second, int secondCount)
        {
            for (var one = first; one < first + firstCount; one++)
            {
                for (var other = second; other < second + secondCount; other++)
                    edges[index++] = new MathBlockGraphEdge(one, other, 1f);
            }
        }
    }

    /// <summary>Verifies the count of an ordinary graph has the bits of the count as int, on CoreCLR and on the card.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAKeepsTheTriangleCountOfAnOrdinaryGraph()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var graph = new MathBlockGraph(5, [new(0, 1, 1f), new(1, 2, 1f), new(2, 0, 1f), new(2, 3, 1f), new(3, 0, 1f), new(4, 4, 1f)]);

        var (coreclr, cuda) = Run("graph.triangle-count@1", [MathBlockValue.Graph(graph)]);

        Assert.Equal(BitConverter.SingleToInt32Bits(2), BitConverter.SingleToInt32Bits(coreclr.AsScalar()));
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    private static (MathBlockValue CoreCLR, MathBlockValue Cuda) Run(string identity, IReadOnlyList<MathBlockValue> values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        var coreclr = new MathBlocksCoreCLRWorker().Execute(program, inputs).Outputs["result"];
        return (coreclr, MathBlockCudaHarness.Execute(program, inputs)["result"]);
    }

    private static MathBlockMatrix Tied() => new(3, 3, [1f, 1f, 1f, 1f, 1f, 1f, 1f, 1f, 2f]);

    private static MathBlockMatrix Square(int size, Func<int, int, float> cost) =>
        new(size, size, Enumerable.Range(0, size * size).Select(index => cost(index / size, index % size)));

    // Random costs up to seven rows: small whole numbers with ties, fractions, and multiples of 2^118 up to near the largest float.
    private static IEnumerable<MathBlockMatrix> SmallCosts()
    {
        var random = new Random(20270101);
        yield return new MathBlockMatrix(2, 2, [3.4e38f, 1f, 1f, 3.4e38f]);
        yield return new MathBlockMatrix(2, 2, [1f, 3.4e38f, 3.4e38f, 1f]);
        for (var round = 0; round < 300; round++)
        {
            var size = 1 + (round % 7);
            var kind = round % 3;
            yield return Square(size, (_, _) => kind switch
            {
                0 => random.Next(-5, 6),
                1 => random.Next(0, 1000) / 8f,
                _ => random.Next(-1023, 1024) * MathF.ScaleB(1f, 118)
            });
        }
    }

    // The sum over the rows in order, in double, which holds every sum of these costs exactly.
    private static double Cost(MathBlockMatrix costs, float[] columns)
    {
        Assert.Equal(costs.Rows, columns.Distinct().Count());
        var total = 0d;
        for (var row = 0; row < costs.Rows; row++)
            total += costs[row, (int)columns[row]];
        return total;
    }

    private static double Cheapest(MathBlockMatrix costs, int row, bool[] taken)
    {
        if (row == costs.Rows)
            return 0d;
        var best = double.PositiveInfinity;
        for (var column = 0; column < costs.Rows; column++)
        {
            if (taken[column])
                continue;
            taken[column] = true;
            best = Math.Min(best, costs[row, column] + Cheapest(costs, row + 1, taken));
            taken[column] = false;
        }

        return best;
    }

    // The earlier search: the cheapest cost of every set of columns given to the first rows.
    private static float[] OverSubsets(MathBlockMatrix cost)
    {
        var size = cost.Rows;
        var values = Enumerable.Repeat(float.PositiveInfinity, 1 << size).ToArray();
        var previousMask = new int[1 << size];
        var chosenColumn = new int[1 << size];
        values[0] = 0f;
        for (var mask = 0; mask < values.Length; mask++)
        {
            var row = BitOperations.PopCount((uint)mask);
            if (row >= size || !float.IsFinite(values[mask]))
                continue;
            for (var column = 0; column < size; column++)
            {
                if ((mask & (1 << column)) != 0)
                    continue;
                var next = mask | (1 << column);
                var candidate = values[mask] + cost[row, column];
                if (candidate >= values[next])
                    continue;
                values[next] = candidate;
                previousMask[next] = mask;
                chosenColumn[next] = column;
            }
        }

        var result = new float[size];
        var current = values.Length - 1;
        for (var row = size - 1; row >= 0; row--)
        {
            result[row] = chosenColumn[current];
            current = previousMask[current];
        }

        return result;
    }

    // The sine (turn 0) or cosine (turn 1) as it was for 0.75 <= |value| <= 2^24, and for smaller values with no reduction.
    private static float OldSineOrCosine(float value, int turn)
    {
        var magnitude = MathF.Abs(value);
        var r = magnitude;
        var low = 0f;
        var quadrant = turn;
        if (magnitude >= 0.75f)
        {
            var bits = BitConverter.SingleToInt32Bits(magnitude);
            var significand = (ulong)((bits & 0x007fffff) | 0x00800000);
            var exponent = (bits >> 23) - 150;
            var turns = ((significand * 0xa2f9836eul) << (exponent + 30)) + ((significand * 0x4e441529ul) >> (2 - exponent))
                + ((significand * 0xfc2757d1ul) >> (34 - exponent));
            var nearest = (turns + 0x2000000000000000ul) >> 62;
            var fraction = (long)(turns - (nearest << 62));
            var high = (float)fraction;
            var rest = (float)(fraction - (long)high);
            high *= 2.16840434497e-19f;
            rest *= 2.16840434497e-19f;
            var product = high * 1.57079637051f;
            var error = ProductError(high, 1.57079637051f, product) + ((high * -4.37113900019e-08f) + (rest * 1.57079637051f));
            r = Sum(product, error, out low);
            quadrant += (int)nearest;
        }

        var square = r * r;
        var squareError = ProductError(r, r, square);
        float result;
        float resultLow;
        if ((quadrant & 1) != 0)
        {
            var half = 0.5f * square;
            var leading = 1f - half;
            var series = 0.0416666679084f + (square * (-0.00138888892252f + (square * (2.48015876e-05f
                + (square * (-2.75573188e-07f + (square * 2.08767570e-09f)))))));
            var correction = ((1f - leading) - half) + (((square * square) * series) - ((r * low) + (0.5f * squareError)));
            result = Sum(leading, correction, out resultLow);
        }
        else
        {
            var series = -0.166666671634f + (square * (0.00833333376795f + (square * (-0.000198412701138f
                + (square * (2.75573188446e-06f + (square * -2.50521079e-08f)))))));
            var correction = ((r * square) * series) + (low - (0.5f * square * low));
            result = Sum(r, correction, out resultLow);
        }

        var rounded = result + resultLow;
        if ((quadrant & 2) != 0)
            rounded = -rounded;
        return turn == 0 && BitConverter.SingleToInt32Bits(value) < 0 ? -rounded : rounded;
    }

    private static float Sum(float a, float b, out float error)
    {
        var sum = a + b;
        var added = sum - a;
        error = (a - (sum - added)) + (b - added);
        return sum;
    }

    private static float ProductError(float a, float b, float product)
    {
        var aHigh = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(a) & -4096);
        var bHigh = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(b) & -4096);
        var aLow = a - aHigh;
        var bLow = b - bHigh;
        return (((aHigh * bHigh - product) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }
}
