using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The largest and the smallest symmetric eigenvalue are one entry of the eigenvalue list. CoreCLR tests only that entry for finiteness, so a matrix whose other eigenvalues overflow or are
/// not numbers still has a valid result, and CUDA gives the same validity and the same bits, whichever entry the ordering of such a list selects. The whole list
/// (<c>matrix.symmetric-eigenvalues@1</c>) is valid on CoreCLR only when every entry is finite, and CUDA agrees.
/// </summary>
[Collection("CudaCard")]
public sealed class SymmetricEigenvalueSelectionTests
{
    private static readonly float[] Magnitudes = [float.MaxValue, 1e30f, 1e19f, 1f, 0.5f, 0f, 1e-30f];

    /// <summary>Sizes 2 to 8 with entries of the largest finite magnitude, mixed with small ones, in every sign pattern a fixed sequence gives.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDASelectsTheSameEigenvalueAsCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var state = 12345u;
        var worker = new MathBlocksCUDAWorker();
        foreach (var identity in new[] { "matrix.largest-symmetric-eigenvalue", "matrix.smallest-symmetric-eigenvalue", "matrix.symmetric-eigenvalues" })
        {
            for (var size = 2; size <= 8; size++)
            {
                var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
                var node = builder.Input("m", MathBlockType.Matrix(default, size, size));
                _ = builder.Output("result", builder.Apply(identifier: identity, 1, node));
                var program = builder.Build();
                MathBlocksCUDAProgram? compiled = null;
                try
                {
                    for (var variant = 0; variant < 12; variant++)
                    {
                        var entries = new float[size * size];
                        for (var row = 0; row < size; row++)
                        {
                            for (var column = row; column < size; column++)
                            {
                                state = unchecked((state * 1664525u) + 1013904223u);
                                var magnitude = variant < 4 ? float.MaxValue : Magnitudes[(int)(state >> 16) % Magnitudes.Length];
                                var value = ((state >> 8) & 1) == 0 ? magnitude : -magnitude;
                                entries[(row * size) + column] = value;
                                entries[(column * size) + row] = value;
                            }
                        }

                        var matrix = MathBlockValue.Matrix(new MathBlockMatrix(size, size, entries));
                        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["m"] = matrix };
                        var expected = program.Evaluate(inputs)["result"];
                        if (compiled is null)
                            compiled = worker.Compile(program, inputs);
                        compiled.UploadInputs(inputs);
                        compiled.ExecuteResident();
                        var actual = compiled.ReadOutputs()["result"];
                        var label = string.Create(CultureInfo.InvariantCulture, $"{identity} {size}x{size} first entries {string.Join(',', matrix.AsMatrix().ToArray().Take(4).Select(item => item.ToString("R", CultureInfo.InvariantCulture)))}");
                        if (expected.IsValid != actual.IsValid || (expected.IsValid && !Bits(expected).SequenceEqual(Bits(actual))))
                            failures.Add($"{label}: CoreCLR {Describe(expected)}; CUDA {Describe(actual)}");
                    }
                }
                finally
                {
                    compiled?.Dispose();
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(10)) + $"{Environment.NewLine}{failures.Count} cases differ");
    }

    private static IEnumerable<int> Bits(MathBlockValue value) => value.Type.Kind == MathBlockValueKind.Scalar
        ? [BitConverter.SingleToInt32Bits(value.AsScalar())]
        : value.AsVector().ToArray().Select(BitConverter.SingleToInt32Bits);

    private static string Describe(MathBlockValue value) => value.IsValid ? "valid " + string.Join(',', Bits(value).Take(8).Select(bits => bits.ToString("x8", CultureInfo.InvariantCulture))) : "invalid";
}
