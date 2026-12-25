using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The probability operations read an integer parameter through a test against 2147483647.0f, which as a float is 2^31: the value 2^31 passes the test and converts to int.MaxValue.
/// A loop that counts up to that parameter with <c>index &lt;= count</c> then never ends. Each operation at the float below 2^31, at 2^31 and at the float above gives on CUDA what CoreCLR gives
/// (for the CDF forms, whose CoreCLR evaluation is too slow at 2^31, only that the launch ends), and the launch ends.
/// </summary>
[Collection("CudaCard")]
public sealed class PoissonIntegerLimitTests
{
    private static readonly float[] Values = [2147483520f, 2147483648f, 2147483904f];

    private static readonly string[] Identities =
    [
        "probability.poisson-pmf@1",
        "probability.poisson-cdf@1",
        "elementwise.probability.poisson-pmf@1",
        "elementwise.probability.poisson-cdf@1",
        "combinatorics.binomial-coefficient@1",
        "combinatorics.ballot-count@1",
        "combinatorics.factorial@1"
    ];

    /// <summary>For each operation and each of its scalar arguments, alone and all together: the three values give the same validity and bits on CUDA as on CoreCLR, within 30 seconds each.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAFinishesAndEqualsCoreCLRAtTheLimitOfTheIntegerTest()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        // The first evaluation loads and compiles the device module (minutes with a cold driver cache); it is not part of the time limit.
        var warmUp = MathBlockCudaDeviceModule.GetOperation(Identities[0]);
        _ = EvaluateOnCuda(warmUp, warmUp.RegressionCases[0].Inputs.ToArray());
        foreach (var identity in Identities)
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            var template = contract.RegressionCases[0].Inputs.ToArray();
            var scalars = Enumerable.Range(0, template.Length).Where(index => template[index].Type.Kind == MathBlockValueKind.Scalar).ToArray();
            foreach (var value in Values)
            {
                // Rate and count both near 2^31 make the CDF sum billions of terms, on CoreCLR and on CUDA alike, so for the CDF forms each argument is changed alone.
                int[][] together = identity.Contains("-cdf", StringComparison.Ordinal) ? [] : [scalars];
                var variants = scalars.Select(index => new[] { index }).Concat(together).ToArray();
                foreach (var changed in variants)
                {
                    var inputs = (MathBlockValue[])template.Clone();
                    foreach (var index in changed)
                        inputs[index] = MathBlockValue.Scalar(value, template[index].Type.Unit);
                    var label = string.Create(CultureInfo.InvariantCulture, $"{identity} arguments [{string.Join(',', changed)}] = {value:R}");
                    if (!Run(contract, inputs, label, failures))
                    {
                        Assert.Fail(string.Join(Environment.NewLine, failures));
                    }
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // Runs one evaluation on CUDA in a background thread that is given 30 seconds; false when it did not finish (the device is then busy with it, so the test stops).
    private static bool Run(MathBlockCudaOperationContract contract, MathBlockValue[] inputs, string label, List<string> failures)
    {
        // CoreCLR sums the Poisson CDF term by term up to the count, which at 2^31 takes longer than a test can wait (several minutes of CPU were
        // spent on one case without an answer); for the CDF forms the test checks only that CUDA finishes and answers.
        var compare = !contract.Identity.Contains("-cdf", StringComparison.Ordinal);
        var expected = compare ? contract.EvaluateCoreCLR(inputs) : default;
        MathBlockValue? actual = null;
        string? error = null;
        var worker = new Thread(() =>
        {
            try
            {
                actual = EvaluateOnCuda(contract, inputs);
            }
            // Any failure of the device evaluation is the outcome of the case.
#pragma warning disable CA1031
            catch (Exception exception)
#pragma warning restore CA1031
            {
                error = $"{exception.GetType().Name}: {exception.Message}";
            }
        })
        { IsBackground = true };
        worker.Start();
        if (!worker.Join(TimeSpan.FromSeconds(30)))
        {
            failures.Add($"{label}: CUDA did not finish in 30 s (CoreCLR {(compare ? Describe(expected) : "not evaluated")})");
            return false;
        }

        if (error is not null)
            failures.Add($"{label}: CUDA failed: {error}");
        else if (compare && !Same(expected, actual!.Value))
            failures.Add($"{label}: CoreCLR {Describe(expected)}; CUDA {Describe(actual.Value)}");
        return true;
    }

    private static MathBlockValue EvaluateOnCuda(MathBlockCudaOperationContract contract, MathBlockValue[] values)
    {
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = new int[values.Length];
        for (var index = 0; index < values.Length; index++)
        {
            var name = string.Create(CultureInfo.InvariantCulture, $"input{index}");
            inputs.Add(name, values[index]);
            nodes[index] = builder.Input(name, values[index].Type);
        }

        _ = builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes));
        using var compiled = new MathBlocksCUDAWorker().Compile(builder.Build(), inputs);
        compiled.UploadInputs(inputs);
        compiled.ExecuteResident();
        return compiled.ReadOutputs()["result"];
    }

    private static bool Same(MathBlockValue expected, MathBlockValue actual)
    {
        if (expected.IsValid != actual.IsValid)
            return false;
        if (!expected.IsValid)
            return true;
        return expected.Type.Kind switch
        {
            MathBlockValueKind.Scalar => BitConverter.SingleToInt32Bits(expected.AsScalar()) == BitConverter.SingleToInt32Bits(actual.AsScalar()),
            MathBlockValueKind.Vector => expected.AsVector().ToArray().Select(BitConverter.SingleToInt32Bits)
                .SequenceEqual(actual.AsVector().ToArray().Select(BitConverter.SingleToInt32Bits)),
            _ => expected.Type == actual.Type
        };
    }

    private static string Describe(MathBlockValue value) => !value.IsValid
        ? "invalid"
        : value.Type.Kind == MathBlockValueKind.Scalar
            ? value.AsScalar().ToString("R", CultureInfo.InvariantCulture)
            : value.Type.ToString();
}
