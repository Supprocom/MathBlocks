using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that the length of a chain of nodes is not bounded by the call stack.</summary>
public sealed class MathBlockDeepProgramTests
{
    private const string ChildVariable = "MATHBLOCKS_DEEP_PROGRAM_MARKER";
    private const int Length = 200_000;

    /// <summary>
    /// Verifies a chain of 200,000 blocks through the formula builder and the planner's walk, and a flat sum of 100,000 terms
    /// through the import. A stack overflow ends its process, so the work runs in a child test run, on a thread with the usual
    /// 1 MB stack.
    /// </summary>
    [Fact]
    public async Task LongChainsAreWalkedWithoutRecursion()
    {
        var marker = Environment.GetEnvironmentVariable(ChildVariable);
        if (marker is not null)
        {
            Exception? failure = null;
            var thread = new Thread(
                () =>
                {
                    try
                    {
                        RunLongChains();
                    }
#pragma warning disable CA1031 // the assertion below reports whatever the walk on the small stack threw
                    catch (Exception exception)
#pragma warning restore CA1031
                    {
                        failure = exception;
                    }
                },
                1024 * 1024);
            thread.Start();
            thread.Join();
            Assert.Null(failure);
            await File.WriteAllTextAsync(marker, "done");
            return;
        }

        var path = Path.Combine(Path.GetTempPath(), Path.GetRandomFileName());
        var start = new ProcessStartInfo(Environment.GetEnvironmentVariable("DOTNET_HOST_PATH") ?? "dotnet")
        {
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            UseShellExecute = false
        };
        start.ArgumentList.Add("vstest");
        start.ArgumentList.Add(typeof(MathBlockDeepProgramTests).Assembly.Location);
        start.ArgumentList.Add($"--TestCaseFilter:FullyQualifiedName={typeof(MathBlockDeepProgramTests).FullName}.{nameof(LongChainsAreWalkedWithoutRecursion)}");
        start.Environment[ChildVariable] = path;
        try
        {
            using var child = Process.Start(start)!;
            var output = child.StandardOutput.ReadToEndAsync();
            var error = child.StandardError.ReadToEndAsync();
            await child.WaitForExitAsync();
            var text = await output + await error;
            Assert.True(child.ExitCode == 0 && File.Exists(path), text[^Math.Min(text.Length, 4000)..]);
        }
        finally
        {
            File.Delete(path);
        }
    }

    private static void RunLongChains()
    {
        var formula = new MathBlockFormulaBuilder(MathBlockCatalog.Standard)
            .Input("n0", MathBlockType.Scalar())
            .Input("one", MathBlockType.Scalar());
        for (var index = 1; index <= Length; index++)
            formula.Block(Name(index), "scalar.add", inputs: [Name(index - 1), "one"]);
        var program = formula.Output("result", Name(Length)).Build();
        var values = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["n0"] = MathBlockValue.Scalar(0f),
            ["one"] = MathBlockValue.Scalar(1f)
        };
        Assert.Equal((float)Length, program.Evaluate(values)["result"].AsScalar());
        RequireEveryInputIsRecorded(program);

        var cycle = new MathBlockFormulaBuilder(MathBlockCatalog.Standard);
        for (var index = 0; index < Length; index++)
            cycle.Block(Name(index), "scalar.absolute", inputs: [Name((index + 1) % Length)]);
        var found = Assert.Throws<InvalidOperationException>(() => cycle.Output("result", Name(0)).Build());
        Assert.Equal("Formula node 'n0' is part of a cycle.", found.Message);

        const int terms = Length / 2;
        var source = new StringBuilder("<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/>");
        for (var index = 0; index < terms; index++)
            source.Append("<ci>x</ci>");
        source.Append("</apply></math>");
        var imported = MathBlockFormulaInterchange.Import(
            source.ToString(),
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar() },
            "result",
            new MathBlockFormulaInterchangeOptions
            {
                MaximumExpressionElements = 2 * terms,
                OpenMath = new MathBlockOpenMathImportOptions
                {
                    MaximumDocumentCharacters = 200_000_000,
                    MaximumDocumentBytes = 600_000_000
                }
            });
        var sum = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = MathBlockValue.Scalar(1f) });
        Assert.Equal((float)terms, sum["result"].AsScalar());
        RequireEveryInputIsRecorded(imported.Program);
    }

    // The planner's walk from a size back to the scalar inputs it comes from, which needs no device.
    private static void RequireEveryInputIsRecorded(MathBlockProgram program)
    {
        var walk = typeof(MathBlockProgram).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCUDAProgram", true)!
            .GetMethod("RecordSizeRead", BindingFlags.Static | BindingFlags.NonPublic)!;
        var nodes = program.PlanNodes;
        var reads = new byte[nodes.Count];
        walk.Invoke(null, [nodes, nodes.Count - 1, reads, (byte)1]);
        for (var index = 0; index < nodes.Count; index++)
            Assert.Equal(1, reads[index]);
    }

    private static string Name(int index) =>
        index == 0 ? "n0" : string.Concat("n", index.ToString(CultureInfo.InvariantCulture));
}
