using static Supprocom.MathBlocks.MathBlockInterchangeShapes;

namespace Supprocom.MathBlocks;

/// <summary>Reads the structured constant values for the OpenMath and formula readers.</summary>
internal static class MathBlockValueReader
{
    public static MathBlockComplexValue Complex<TItem, TSource>(TItem item, TSource source)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var children = source.Application(item, "complex", "complex value", ComplexChildren.Length);
        return new MathBlockComplexValue(source.Number(children[1]), source.Number(children[2]));
    }

    public static MathBlockValue Vector<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var values = new float[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = source.Number(children[index + 1]);
        return MathBlockValue.Vector(values, unit);
    }

    public static MathBlockValue Matrix<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var (rows, columns, first) = source.MatrixShape(children, "matrix");
        var values = new float[rows * columns];
        for (var index = 0; index < values.Length; index++)
            values[index] = source.Number(children[index + first]);
        return MathBlockValue.Matrix(new MathBlockMatrix(rows, columns, values), unit);
    }

    public static MathBlockValue ComplexVector<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var values = new MathBlockComplexValue[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = Complex(children[index + 1], source);
        return MathBlockValue.ComplexVector(values, unit);
    }

    public static MathBlockValue ComplexMatrix<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var (rows, columns, first) = source.MatrixShape(children, "complex matrix");
        var values = new MathBlockComplexValue[rows * columns];
        for (var index = 0; index < values.Length; index++)
            values[index] = Complex(children[index + first], source);
        return MathBlockValue.ComplexMatrix(new MathBlockComplexMatrix(rows, columns, values), unit);
    }

    public static MathBlockValue PointSet<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var values = new MathBlockPoint[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            var point = source.Application(children[index + 1], "point", "point", PointChildren.Length);
            values[index] = new MathBlockPoint(source.Number(point[1]), source.Number(point[2]));
        }
        return MathBlockValue.PointSet(new MathBlockPointSet(values), unit);
    }

    public static MathBlockValue Graph<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        if (children.Length < GraphHeadCount)
            throw new FormatException($"{source.Subject} graph is invalid.");
        var vertexCount = source.Integer(children[1]);
        var edges = new MathBlockGraphEdge[children.Length - 2];
        for (var index = 0; index < edges.Length; index++)
        {
            var edge = source.Application(children[index + 2], "edge", "graph edge", EdgeChildren.Length);
            edges[index] = new MathBlockGraphEdge(
                source.Integer(edge[1]),
                source.Integer(edge[2]),
                source.Number(edge[3]));
        }
        return MathBlockValue.Graph(new MathBlockGraph(vertexCount, edges), unit);
    }

    public static MathBlockValue RunSet<TItem, TSource>(TItem[] children, TSource source, MathBlockUnit unit)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var values = new MathBlockRun[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            var run = source.Application(children[index + 1], "run", "run", RunChildren.Length);
            values[index] = new MathBlockRun(
                source.Integer(run[1]),
                source.Integer(run[2]),
                source.Number(run[3]));
        }
        return MathBlockValue.RunSet(new MathBlockRunSet(values), unit);
    }

    public static MathBlockValue BooleanVector<TItem, TSource>(TItem[] children, TSource source)
        where TSource : struct, IMathBlockValueSource<TItem>
    {
        var values = new bool[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = source.Boolean(children[index + 1]);
        return MathBlockValue.BooleanVector(values);
    }
}
