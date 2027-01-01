namespace Supprocom.MathBlocks;

/// <summary>The parts of one output form that a constant value is written from.</summary>
internal interface IMathBlockValueSink
{
    /// <summary>Opens the application of a value symbol.</summary>
    void Start(string symbol);

    /// <summary>Closes the open application.</summary>
    void End();

    /// <summary>Writes a float.</summary>
    void Float(float value);

    /// <summary>Writes an integer.</summary>
    void Integer(int value);

    /// <summary>Writes a Boolean.</summary>
    void Boolean(bool value);

    /// <summary>Writes the shape of a matrix, in a form that holds it among the values.</summary>
    void Shape(int rows, int columns);
}

/// <summary>Walks a constant value for the OpenMath and formula writers.</summary>
internal static class MathBlockValueWriter
{
    /// <summary>Writes a valid value; returns false, with nothing written, for a kind that has no form.</summary>
    public static bool TryWrite<TSink>(ref TSink sink, MathBlockValue value)
        where TSink : struct, IMathBlockValueSink
    {
        switch (value.Type.Kind)
        {
            case MathBlockValueKind.Scalar:
                sink.Float(value.AsScalar());
                break;
            case MathBlockValueKind.Boolean:
                sink.Boolean(value.AsBoolean());
                break;
            case MathBlockValueKind.Complex:
                WriteComplex(ref sink, value.AsComplex());
                break;
            case MathBlockValueKind.Vector:
                var vector = value.AsVector();
                sink.Start("vector");
                for (var index = 0; index < vector.Count; index++)
                    sink.Float(vector[index]);
                sink.End();
                break;
            case MathBlockValueKind.Matrix:
                var matrix = value.AsMatrix();
                sink.Start("matrix");
                sink.Shape(matrix.Rows, matrix.Columns);
                for (var row = 0; row < matrix.Rows; row++)
                    for (var column = 0; column < matrix.Columns; column++)
                        sink.Float(matrix[row, column]);
                sink.End();
                break;
            case MathBlockValueKind.ComplexVector:
                var complexVector = value.AsComplexVector();
                sink.Start("complex-vector");
                for (var index = 0; index < complexVector.Count; index++)
                    WriteComplex(ref sink, complexVector[index]);
                sink.End();
                break;
            case MathBlockValueKind.ComplexMatrix:
                var complexMatrix = value.AsComplexMatrix();
                sink.Start("complex-matrix");
                sink.Shape(complexMatrix.Rows, complexMatrix.Columns);
                for (var row = 0; row < complexMatrix.Rows; row++)
                    for (var column = 0; column < complexMatrix.Columns; column++)
                        WriteComplex(ref sink, complexMatrix[row, column]);
                sink.End();
                break;
            case MathBlockValueKind.PointSet:
                var points = value.AsPointSet();
                sink.Start("point-set");
                for (var index = 0; index < points.Count; index++)
                {
                    sink.Start("point");
                    sink.Float(points[index].X);
                    sink.Float(points[index].Y);
                    sink.End();
                }
                sink.End();
                break;
            case MathBlockValueKind.Graph:
                var graph = value.AsGraph();
                sink.Start("graph");
                sink.Integer(graph.VertexCount);
                for (var index = 0; index < graph.Count; index++)
                {
                    var edge = graph[index];
                    sink.Start("edge");
                    sink.Integer(edge.From);
                    sink.Integer(edge.To);
                    sink.Float(edge.Weight);
                    sink.End();
                }
                sink.End();
                break;
            case MathBlockValueKind.RunSet:
                var runs = value.AsRunSet();
                sink.Start("run-set");
                for (var index = 0; index < runs.Count; index++)
                {
                    sink.Start("run");
                    sink.Integer(runs[index].Start);
                    sink.Integer(runs[index].Length);
                    sink.Float(runs[index].Value);
                    sink.End();
                }
                sink.End();
                break;
            case MathBlockValueKind.BooleanVector:
                var booleans = value.AsBooleanVector();
                sink.Start("boolean-vector");
                for (var index = 0; index < booleans.Count; index++)
                    sink.Boolean(booleans[index]);
                sink.End();
                break;
            default:
                return false;
        }
        return true;
    }

    private static void WriteComplex<TSink>(ref TSink sink, MathBlockComplexValue value)
        where TSink : struct, IMathBlockValueSink
    {
        sink.Start("complex");
        sink.Float(value.Real);
        sink.Float(value.Imaginary);
        sink.End();
    }
}
