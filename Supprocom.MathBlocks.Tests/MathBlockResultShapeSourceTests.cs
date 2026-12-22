using System.Globalization;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;

namespace Supprocom.MathBlocks.Tests;

// Reads the CUDA translation units: how an operation asks whether its result fits, and that it writes its output only after that.
public sealed partial class MathBlockResultShapeSourceTests
{
    [Fact]
    public void EveryShapeCallEndsTheOperationOnAFalseAnswer()
    {
        var calls = 0;
        var failures = new List<string>();
        foreach (var (file, source) in TranslationUnits())
        {
            foreach (Match call in ShapeCall().Matches(source))
            {
                if (Declaration().IsMatch(source[..call.Index]))
                    continue;
                calls++;
                if (!NegatedCondition().IsMatch(source[..call.Index]) || !EndsTheOperation().IsMatch(source[call.Index..]))
                    failures.Add(Location(file, source, call.Index));
            }
        }

        Assert.True(calls > 100, "The translation units hold fewer shape calls than expected; the pattern no longer finds them.");
        Assert.Empty(failures);
    }

    [Fact]
    public void TheSizeIsComparedWithTheCapacityInOneFunction()
    {
        var comparisons = 0;
        var failures = new List<string>();
        foreach (var (file, source) in TranslationUnits())
        {
            foreach (Match use in CapacityUse().Matches(source))
            {
                var line = Line(source, use.Index);
                if (string.Equals(line, "return count >= 0 && count <= output->capacity;", StringComparison.Ordinal))
                    comparisons++;
                // The count an edge or run list reports when it does not fit: one more than the capacity.
                else if (!line.Contains("output->capacity == 2147483647", StringComparison.Ordinal) &&
                         !line.EndsWith(": output->capacity + 1;", StringComparison.Ordinal))
                    failures.Add(Location(file, source, use.Index));
            }
        }

        Assert.Equal(1, comparisons);
        Assert.Empty(failures);
    }

    [Fact]
    public void EveryOutputWriteFollowsACapacityAnswer()
    {
        var writes = 0;
        var failures = new List<string>();
        foreach (var (file, source) in TranslationUnits())
        {
            foreach (var index in OutputWrites(source))
            {
                writes++;
                if (!FollowsAnswer(source, index))
                    failures.Add(Location(file, source, index));
            }
        }

        Assert.True(writes > 200, "The translation units hold fewer output writes than expected; the pattern no longer finds them.");
        Assert.Empty(failures);
    }

    [Theory]
    [InlineData("{ float* result = (float*)output->data_pointer; result[0] = 1.0f; if (!mathblocks_set_vector_shape(output, 1)) return; }")]
    [InlineData("{ float* result = (float*)output->data_pointer; if (first) { if (!mathblocks_set_vector_shape(output, 1)) return; } result[0] = 1.0f; }")]
    [InlineData("{ float* result = (float*)output->data_pointer; switch (opcode) { case 0: if (!mathblocks_set_vector_shape(output, 1)) break; break; case 1: result[0] = 1.0f; break; } }")]
    [InlineData("{ float* result = (float*)output->data_pointer; float* alias = result + 1; mathblocks_fill(alias, 2); }")]
    public void AWriteWithoutAnAnswerIsFound(string body)
    {
        var source = "__device__ void sample(int opcode, MathBlockSlot* output)\n" + body;
        var write = Assert.Single(OutputWrites(source));
        Assert.False(FollowsAnswer(source, write));
    }

    // The positions that write an output payload, or hand it to a function, in the functions that take an output slot.
    private static IEnumerable<int> OutputWrites(string source)
    {
        foreach (Match function in OutputFunction().Matches(source))
        {
            // Its callers are checked instead: a call of it counts as a write.
            if (string.Equals(function.Groups["name"].Value, "mathblocks_copy_and_sort", StringComparison.Ordinal))
                continue;
            var end = function.Index + function.Length;
            var start = end + source.AsSpan(end).IndexOf('{');
            var body = source[start..BlockEnd(source, start)];
            var positions = new SortedSet<int>(DirectWrite().Matches(body).Select(match => match.Index));
            foreach (var name in PayloadPointers(body))
            {
                var write = string.Create(
                    CultureInfo.InvariantCulture,
                    $@"\b{name}\s*\[(?:[^\[\]]|\[[^\[\]]*\])*\](?:\.\w+)?\s*[-+*/|&^]?=(?!=)|(?<=[(,]\s*){name}(?=\s*(?:\+\s*\w+\s*)?[,)])");
                positions.UnionWith(Regex.Matches(body, write, RegexOptions.ExplicitCapture, TimeSpan.FromSeconds(5)).Select(match => match.Index));
            }

            foreach (var position in positions)
                yield return start + position;
        }
    }

    // The pointers declared in a function body that point into the output payload.
    private static List<string> PayloadPointers(string body)
    {
        var names = new List<string>();
        foreach (Match declaration in PointerDeclaration().Matches(body))
        {
            var value = declaration.Groups["value"].Value;
            if (value.Contains("output->data_pointer", StringComparison.Ordinal) ||
                names.Exists(name => Regex.IsMatch(value, $@"\b{name}\b(?!\s*\[)", RegexOptions.ExplicitCapture, TimeSpan.FromSeconds(5))))
                names.Add(declaration.Groups["name"].Value);
        }

        return names;
    }

    // An answer stands before the write in a block that holds the write, with no other case label of that block between them.
    private static bool FollowsAnswer(string source, int write) =>
        Answer().Matches(source[..write]).Any(answer =>
        {
            var depth = 0;
            foreach (Match token in BlockToken().Matches(source[answer.Index..write]))
            {
                if (string.Equals(token.Value, "{", StringComparison.Ordinal))
                    depth++;
                else if (string.Equals(token.Value, "}", StringComparison.Ordinal))
                    depth--;
                else if (depth <= 0)
                    return false;
                if (depth < 0)
                    return false;
            }

            return true;
        });

    private static int BlockEnd(string source, int open)
    {
        var depth = 0;
        for (var index = open; index < source.Length; index++)
        {
            if (source[index] == '{')
                depth++;
            else if (source[index] == '}' && --depth == 0)
                return index + 1;
        }

        return source.Length;
    }

    private static string Line(string source, int index)
    {
        var start = source.LastIndexOf('\n', index) + 1;
        var end = source.IndexOf('\n', index);
        return source[start..(end < 0 ? source.Length : end)].Trim();
    }

    private static string Location(string file, string source, int index) =>
        file + ":" + (source.AsSpan(0, index).Count('\n') + 1).ToString(CultureInfo.InvariantCulture) + " " + Line(source, index);

    // The kernel strings of the catalogs (the KernelSource raw string of every *BlockCatalog.cs in SHAPE_CATALOG_DIR) without their line comments, with line numbers unchanged in the string.
    private static IEnumerable<(string File, string Source)> TranslationUnits([CallerFilePath] string sourceFile = "")
    {
        var directory = Path.Combine(Path.GetDirectoryName(sourceFile)!, "..", "Supprocom.MathBlocks", "Cuda", "Blocks");
        foreach (var path in Directory.GetFiles(directory, "*BlockCatalog.cs", SearchOption.AllDirectories).Where(item => !item.Contains("Fused", StringComparison.Ordinal)).Order(StringComparer.Ordinal))
        {
            var text = File.ReadAllText(path).ReplaceLineEndings("\n");
            var start = text.IndexOf("KernelSource = \"\"\"", StringComparison.Ordinal);
            if (start < 0)
                continue;
            start = text.IndexOf('\n', start) + 1;
            var end = text.IndexOf("\"\"\";", start, StringComparison.Ordinal);
            var body = string.Join('\n', text[start..end].Split('\n').Select(line => line.StartsWith("        ", StringComparison.Ordinal) ? line[8..] : line));
            yield return (Path.GetFileName(path), LineComment().Replace(body, string.Empty));
        }
    }

    [GeneratedRegex(@"//[^\n]*", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex LineComment();

    [GeneratedRegex(@"\bmathblocks_(?:set_vector|sequence_set_vector|sequence_set_matrix|matrix|complex)_shape\s*\(", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex ShapeCall();

    [GeneratedRegex(@"\b__device__\s+\w+\s+$", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex Declaration();

    [GeneratedRegex(@"\bif\s*\([^;{}]*!\s*$", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex NegatedCondition();

    [GeneratedRegex(@"\A[^;{}]*\)\s*\)\s*(?:return|break)\s*;", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex EndsTheOperation();

    [GeneratedRegex(@"->capacity\b", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex CapacityUse();

    [GeneratedRegex(@"\bmathblocks_(?:result_fits|set_vector_shape|sequence_set_vector_shape|sequence_set_matrix_shape|matrix_shape|complex_shape)\s*\(", RegexOptions.ExplicitCapture, 5000)]
    private static partial Regex Answer();

    [GeneratedRegex(@"\b(?:__device__|__global__)\s+[\w*]+\s+(?<name>\w+)\s*\([^)]*\bMathBlockSlot\*\s+output\b[^)]*\)(?=\s*\{)", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex OutputFunction();

    [GeneratedRegex(@"\b\w+\*+\s+(?<name>\w+)\s*=(?<value>[^;]*);", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex PointerDeclaration();

    [GeneratedRegex(@"\(\w+\*\)\s*output->data_pointer\s*[,)\[]|\bmathblocks_copy_and_sort\s*\(", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex DirectWrite();

    [GeneratedRegex(@"[{}]|\bcase\s+\d+\s*:|\bdefault\s*:", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex BlockToken();
}
