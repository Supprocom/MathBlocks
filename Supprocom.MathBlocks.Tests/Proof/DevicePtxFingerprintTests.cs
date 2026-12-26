using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>Hashes the PTX of each device function of the module, to show which functions two commits compile to identical text.</summary>
[Collection("CudaCard")]
public sealed partial class DevicePtxFingerprintTests
{
    // Shares the unmodified compute_86 --fmad=false --prec-div=true --prec-sqrt=true PTX compile with MathBlockPtxAllowListTests.
    [GeneratedRegex(@"^\s*(?:\.visible\s+|\.weak\s+)?\.(?<kind>entry|func)\s+(?:\([^)]*\)\s*)?(?<name>[\w$.]+)", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 5000)]
    private static partial Regex FunctionStart();

    /// <summary>Compiles the full device module, splits the PTX per function and writes a table of sizes and SHA-256 hashes.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void DevicePtxPerFunctionHashes()
    {
        var source = MathBlockCudaDeviceModule.Source;
        var raw = MathBlockCudaTestPtx.DefaultUnmodifiedCompute86Ptx.Value;

        // Lines starting with "//" are the compiler's own header comments (generator, build identifiers); they are dropped before hashing
        // so that only instructions and declarations decide a hash.
        var lines = raw.ReplaceLineEndings("\n").Split('\n')
            .Where(line => !line.TrimStart().StartsWith("//", StringComparison.Ordinal))
            .ToArray();
        var ptx = string.Join('\n', lines);

        var rows = new StringBuilder();
        rows.Append("kind\tname\tbytes\tsha256\n");
        var entries = 0;
        var funcs = 0;
        var index = 0;
        while (index < lines.Length)
        {
            var match = FunctionStart().Match(lines[index]);
            if (!match.Success)
            {
                index++;
                continue;
            }

            var depth = 0;
            var opened = false;
            var end = index;
            for (; end < lines.Length; end++)
            {
                foreach (var ch in lines[end])
                {
                    if (ch == '{')
                    {
                        depth++;
                        opened = true;
                    }
                    else if (ch == '}')
                    {
                        depth--;
                    }
                }

                if (opened && depth == 0)
                    break;
                // A declaration without a body ends at its semicolon.
                if (!opened && lines[end].TrimEnd().EndsWith(';'))
                    break;
            }

            if (end >= lines.Length)
                end = lines.Length - 1;
            var text = string.Join('\n', lines[index..(end + 1)]);
            var kind = match.Groups["kind"].Value;
            if (string.Equals(kind, "entry", StringComparison.Ordinal))
                entries++;
            else
                funcs++;
            AppendRow(rows, kind, match.Groups["name"].Value, text);
            index = end + 1;
        }

        AppendRow(rows, "module", "-", ptx);
        AppendRow(rows, "source", "-", source);
        var path = ProofReport.WriteText("device-ptx-functions.tsv", rows.ToString());
        var summary = string.Create(CultureInfo.InvariantCulture, $"entries={entries} funcs={funcs} module sha256={Hash(ptx)} table={path}");
        Console.WriteLine(summary);

        Assert.NotEmpty(raw);
        Assert.True(entries >= 1, "No .entry was found in the PTX.");
    }

    private static void AppendRow(StringBuilder rows, string kind, string name, string text) =>
        rows.Append(kind).Append('\t').Append(name).Append('\t')
            .Append(Encoding.UTF8.GetByteCount(text).ToString(CultureInfo.InvariantCulture)).Append('\t')
            .Append(Hash(text)).Append('\n');

    private static string Hash(string text) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text)));
}
