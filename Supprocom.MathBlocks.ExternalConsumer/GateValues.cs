using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.ExternalConsumer;

// Helpers that read a MathBlockValue as flat floats, rebuild a value of the same kind and unit with other
// dimensions or elements, and print or compare values by their bits.
internal static class GateValues
{
    public static bool IsVectorLike(MathBlockValueKind kind) =>
        kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector or MathBlockValueKind.ComplexVector
            or MathBlockValueKind.PointSet or MathBlockValueKind.Matrix or MathBlockValueKind.ComplexMatrix
            or MathBlockValueKind.Graph or MathBlockValueKind.RunSet;

    public static bool IsNumericKind(MathBlockValueKind kind) => kind != MathBlockValueKind.Boolean &&
        kind != MathBlockValueKind.BooleanVector;

    // The elements of a valid value in storage order; complex numbers and points are interleaved, a graph gives its weights.
    public static float[] Flat(MathBlockValue value)
    {
        switch (value.Type.Kind)
        {
            case MathBlockValueKind.Scalar:
                return [value.AsScalar()];
            case MathBlockValueKind.Boolean:
                return [value.AsBoolean() ? 1f : 0f];
            case MathBlockValueKind.Complex:
                return [value.AsComplex().Real, value.AsComplex().Imaginary];
            case MathBlockValueKind.Vector:
                return value.AsVector().ToArray();
            case MathBlockValueKind.BooleanVector:
                return [.. value.AsBooleanVector().Select(item => item ? 1f : 0f)];
            case MathBlockValueKind.Matrix:
                return value.AsMatrix().ToArray();
            case MathBlockValueKind.ComplexVector:
                return Interleave(value.AsComplexVector().ToArray());
            case MathBlockValueKind.ComplexMatrix:
                return Interleave(value.AsComplexMatrix().ToArray());
            case MathBlockValueKind.PointSet:
                return [.. value.AsPointSet().SelectMany(point => new[] { point.X, point.Y })];
            case MathBlockValueKind.Graph:
                return [.. value.AsGraph().Select(edge => edge.Weight)];
            case MathBlockValueKind.RunSet:
                return [.. value.AsRunSet().Select(run => run.Value)];
            default:
                return [];
        }
    }

    private static float[] Interleave(Complex[] items)
    {
        var result = new float[items.Length * 2];
        for (var index = 0; index < items.Length; index++)
        {
            result[index * 2] = items[index].Real;
            result[(index * 2) + 1] = items[index].Imaginary;
        }
        return result;
    }

    // The two dimensions that define the shape: length, count or vertex count first; columns second.
    public static (int First, int Second) Dims(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Vector => (value.AsVector().Count, 0),
        MathBlockValueKind.BooleanVector => (value.AsBooleanVector().Count, 0),
        MathBlockValueKind.ComplexVector => (value.AsComplexVector().Count, 0),
        MathBlockValueKind.PointSet => (value.AsPointSet().Count, 0),
        MathBlockValueKind.Matrix => (value.AsMatrix().Rows, value.AsMatrix().Columns),
        MathBlockValueKind.ComplexMatrix => (value.AsComplexMatrix().Rows, value.AsComplexMatrix().Columns),
        MathBlockValueKind.Graph => (value.AsGraph().VertexCount, 0),
        MathBlockValueKind.RunSet => (value.AsRunSet().Count, 0),
        _ => (0, 0)
    };

    // A value of the template's kind and unit with the given dimensions and elements. A graph keeps the template's
    // edges, folded into the new vertex count; a run set is returned unchanged.
    public static MathBlockValue Build(MathBlockValue template, int first, int second, Func<int, float> element)
    {
        var unit = template.Type.Unit;
        switch (template.Type.Kind)
        {
            case MathBlockValueKind.Scalar:
                return MathBlockValue.Scalar(element(0), unit);
            case MathBlockValueKind.Boolean:
                return MathBlockValue.Boolean(element(0) > 0.5f);
            case MathBlockValueKind.Complex:
                return MathBlockValue.Complex(new Complex(element(0), element(1)), unit);
            case MathBlockValueKind.Vector:
                return MathBlockValue.VectorOwned([.. Enumerable.Range(0, first).Select(element)], unit);
            case MathBlockValueKind.BooleanVector:
                return MathBlockValue.BooleanVector(Enumerable.Range(0, first).Select(index => element(index) > 0.5f).ToArray());
            case MathBlockValueKind.Matrix:
                return MathBlockValue.Matrix(
                    new MathBlockMatrix(first, second, Enumerable.Range(0, checked(first * second)).Select(element).ToArray()),
                    unit);
            case MathBlockValueKind.ComplexVector:
                return MathBlockValue.ComplexVector(
                    Enumerable.Range(0, first).Select(index => new Complex(element(index * 2), element((index * 2) + 1))).ToArray(),
                    unit);
            case MathBlockValueKind.ComplexMatrix:
                return MathBlockValue.ComplexMatrix(
                    new MathBlockComplexMatrix(
                        first,
                        second,
                        Enumerable.Range(0, checked(first * second))
                            .Select(index => new Complex(element(index * 2), element((index * 2) + 1))).ToArray()),
                    unit);
            case MathBlockValueKind.PointSet:
                return MathBlockValue.PointSet(
                    new MathBlockPointSet(
                        Enumerable.Range(0, first).Select(index => new MathBlockPoint(element(index * 2), element((index * 2) + 1))).ToArray()),
                    unit);
            case MathBlockValueKind.Graph:
                var edges = first == 0 ? [] : template.AsGraph().ToArray();
                return MathBlockValue.Graph(
                    new MathBlockGraph(
                        first,
                        edges.Select((edge, index) => new MathBlockGraphEdge(
                            edge.From % first,
                            edge.To % first,
                            element(index))).ToArray()),
                    unit);
            default:
                return template;
        }
    }

    // Kind, shape and unit in short: Vector[6], Matrix[2x3], Scalar<d0^1|d1^0|d2^0|d3^0>; no unit text for a dimensionless value.
    public static string TypeText(MathBlockType type) =>
        string.Create(
            CultureInfo.InvariantCulture,
            $"{type.Kind}[{type.Rows}{(type.Columns > 0 ? $"x{type.Columns}" : string.Empty)}]{(type.Unit.IsDimensionless ? string.Empty : $"<{type.Unit}>")}");

    public static string Hex(float value) =>
        string.Create(CultureInfo.InvariantCulture, $"{value:R}/0x{BitConverter.SingleToInt32Bits(value):x8}");

    // Text of a value with the bits of every element in hex, as many elements as the limit allows.
    public static string Describe(MathBlockValue value, int limit = 12)
    {
        if (!value.IsValid)
            return $"invalid {TypeText(value.Type)} ({value.InvalidReason})";
        var flat = Flat(value);
        var text = new StringBuilder();
        text.Append(CultureInfo.InvariantCulture, $"valid {TypeText(value.Type)} ");
        if (value.Type.Kind == MathBlockValueKind.Boolean || value.Type.Kind == MathBlockValueKind.BooleanVector)
        {
            text.Append('[').AppendJoin(',', flat.Take(limit).Select(item => item > 0.5f ? "T" : "F"));
            return text.Append(flat.Length > limit ? ",..." : string.Empty).Append(']').ToString();
        }
        text.Append('[').AppendJoin(',', flat.Take(limit).Select(Hex));
        return text.Append(flat.Length > limit ? string.Create(CultureInfo.InvariantCulture, $",...({flat.Length} values)") : string.Empty)
            .Append(']').ToString();
    }

    // Empty when the values agree in kind, unit, shape, validity and bits; else the names of the properties that differ.
    // The shape of an invalid value is not compared: it carries no payload.
    public static string Differences(MathBlockValue expected, MathBlockValue actual)
    {
        var problems = new List<string>();
        var typeDiffers = expected.IsValid && actual.IsValid
            ? expected.Type != actual.Type
            : expected.Type.Kind != actual.Type.Kind || expected.Type.Unit != actual.Type.Unit;
        if (typeDiffers)
            problems.Add("type");
        if (expected.IsValid != actual.IsValid)
            problems.Add("validity");
        else if (expected.IsValid && !SameBits(expected, actual))
            problems.Add(Flat(expected).Length != Flat(actual).Length ? "count" : "bits");
        return string.Join('+', problems);
    }

    // The first differing element index, or -1; with a different count the shorter length.
    public static int FirstDifference(MathBlockValue expected, MathBlockValue actual)
    {
        var left = Flat(expected);
        var right = Flat(actual);
        for (var index = 0; index < Math.Min(left.Length, right.Length); index++)
            if (BitConverter.SingleToInt32Bits(left[index]) != BitConverter.SingleToInt32Bits(right[index]))
                return index;
        return left.Length == right.Length ? -1 : Math.Min(left.Length, right.Length);
    }

    private static bool SameBits(MathBlockValue expected, MathBlockValue actual)
    {
        var left = Flat(expected);
        var right = Flat(actual);
        if (left.Length != right.Length)
            return false;
        for (var index = 0; index < left.Length; index++)
            if (BitConverter.SingleToInt32Bits(left[index]) != BitConverter.SingleToInt32Bits(right[index]))
                return false;
        if (expected.Type.Kind == MathBlockValueKind.Graph)
        {
            var a = expected.AsGraph();
            var b = actual.AsGraph();
            return a.VertexCount == b.VertexCount &&
                   Enumerable.Range(0, a.Count).All(index => a[index].From == b[index].From && a[index].To == b[index].To);
        }
        if (expected.Type.Kind == MathBlockValueKind.RunSet)
        {
            var a = expected.AsRunSet();
            var b = actual.AsRunSet();
            return Enumerable.Range(0, a.Count).All(index => a[index].Start == b[index].Start && a[index].Length == b[index].Length);
        }
        return true;
    }
}
