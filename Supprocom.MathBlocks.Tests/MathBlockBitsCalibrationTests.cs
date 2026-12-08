using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The calibration of the CoreCLR choice table. It times every implementation of every bit-level function over two datasets on the CPU of this machine, keeps the ones the proof
/// log shows bit-identical over the whole range, and chooses per function and precision the one whose slower dataset is fastest (the reference when another is within 50 percent).
/// Without MATHBLOCKS_CALIBRATE_WRITE=1 it only prints the rows; with it the rows of this CPU in MathBlockImplementationChoices.json are rewritten and those of other targets kept.
/// MATHBLOCKS_PROOF_LOG names the log written by the exhaustive proofs (one line per case).
/// </summary>
public sealed class MathBlockBitsCalibrationTests
{
    private const double Tolerance = 1.5;

    // The original primitives whose code is the reference's code under another name: timing them differs only by noise, and they are not a choice.
    private static readonly string[] IdenticalToTheReference = ["abs", "copysign", "trunc", "isfinite", "isnan"];

    /// <summary>Calibrates this CPU.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void CalibrationMeasuresEveryImplementationAndChoosesTheFastestProvenOne()
    {
        var target = MathBlockImplementationChoices.DetectTarget();
        var proofs = ReadProofLog();
        var rows = new JsonArray();
        foreach (var group in MathBlockBitsProofCases.All.Where(proofCase => proofCase.Available).GroupBy(proofCase => (proofCase.Function, proofCase.Bits)))
        {
            var measured = group.Select(proofCase =>
            {
                var proven = string.Equals(proofCase.Candidate, "bits", StringComparison.Ordinal);
                var proofText = proven ? "the reference" : "not run";
                if (!proven && proofs.TryGetValue((proofCase.Function, proofCase.Bits, proofCase.Candidate), out var proof))
                {
                    proven = proof.Mismatches == 0;
                    proofText = string.Create(CultureInfo.InvariantCulture, $"{proof.Inputs} tuples, {proof.Mismatches} mismatches, {proof.NaNPayloadOnly} NaN-payload-only");
                }

                return (Case: proofCase, Typical: proofCase.Time(MathBlockBitsDataset.Typical), Uniform: proofCase.Time(MathBlockBitsDataset.Uniform), Proven: proven, ProofText: proofText);
            }).ToArray();

            var reference = measured.First(item => string.Equals(item.Case.Candidate, "bits", StringComparison.Ordinal));
            var best = reference;
            foreach (var item in measured.Where(item => item.Proven && !(string.Equals(item.Case.Candidate, "legacy", StringComparison.Ordinal) && IdenticalToTheReference.Contains(item.Case.Function, StringComparer.Ordinal))))
            {
                if (Math.Max(item.Typical, item.Uniform) * Tolerance < Math.Max(best.Typical, best.Uniform))
                    best = item;
            }

            var ns = new JsonObject();
            var proof2 = new JsonObject();
            foreach (var item in measured)
            {
                ns[item.Case.Candidate] = new JsonObject
                {
                    ["typical"] = Math.Round(item.Typical, 3, MidpointRounding.ToEven),
                    ["uniform"] = Math.Round(item.Uniform, 3, MidpointRounding.ToEven)
                };
                proof2[item.Case.Candidate] = item.ProofText;
            }

            rows.Add(new JsonObject
            {
                ["function"] = group.Key.Function,
                ["route"] = "coreclr",
                ["precision"] = group.Key.Bits == 32 ? "single" : "double",
                ["target"] = target,
                ["choice"] = char.ToUpperInvariant(best.Case.Candidate[0]) + best.Case.Candidate[1..],
                ["ns"] = ns,
                ["proof"] = proof2
            });
        }

        var path = Path.Combine(MathBlockBitsDeviceSourceTests.FindRepositoryRoot(), "Supprocom.MathBlocks", "Core", "Bits", "MathBlockImplementationChoices.json");
        var kept = new JsonArray();
        if (File.Exists(path))
        {
            var existing = JsonNode.Parse(File.ReadAllText(path))!["rows"]!.AsArray();
            foreach (var row in existing)
            {
                var sameCpu = string.Equals((string?)row!["route"], "coreclr", StringComparison.Ordinal) && string.Equals((string?)row["target"], target, StringComparison.Ordinal);
                if (!sameCpu)
                    kept.Add(row.DeepClone());
            }
        }

        foreach (var row in rows)
            kept.Add(row!.DeepClone());
        var document = new JsonObject
        {
            ["schema"] = 1,
            ["note"] = "Implementation choice per function, route, precision and target; ns is nanoseconds per element over 2^20 elements (typical series values, and uniformly random bit patterns); the choice is the proven candidate with the lowest slower-dataset time, the reference unless another is faster by more than 50 percent (measurements on a shared machine vary by up to a factor of two between runs).",
            ["rows"] = kept
        };
        var text = document.ToJsonString(new JsonSerializerOptions { WriteIndented = true }) + "\n";
        Console.WriteLine(text);
        if (string.Equals(Environment.GetEnvironmentVariable("MATHBLOCKS_CALIBRATE_WRITE"), "1", StringComparison.Ordinal))
            File.WriteAllText(path, text);
        Assert.NotEmpty(rows);
    }

    private static Dictionary<(string Function, int Bits, string Candidate), MathBlockBitsProof> ReadProofLog()
    {
        var result = new Dictionary<(string, int, string), MathBlockBitsProof>();
        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_PROOF_LOG");
        if (string.IsNullOrEmpty(path) || !File.Exists(path))
            return result;
        foreach (var line in File.ReadLines(path))
        {
            var parts = line.Split('\t');
            if (parts.Length < 7)
                continue;
            result[(parts[0], int.Parse(parts[1], CultureInfo.InvariantCulture), parts[2])] = new MathBlockBitsProof(
                long.Parse(parts[3], CultureInfo.InvariantCulture),
                long.Parse(parts[4], CultureInfo.InvariantCulture),
                long.Parse(parts[5], CultureInfo.InvariantCulture),
                parts.Length > 7 ? parts[7] : string.Empty);
        }

        return result;
    }
}
