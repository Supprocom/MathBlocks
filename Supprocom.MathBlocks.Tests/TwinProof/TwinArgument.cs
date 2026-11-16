namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>One argument of a twin: a vector with a value per row, or a scalar that stands for the same value in every row.</summary>
/// <param name="vector">The vector, or null for a scalar.</param>
/// <param name="constant">The scalar's value; ignored for a vector.</param>
internal sealed class TwinArgument(double[]? vector, double constant)
{
    /// <summary>Gets the vector, or null for a scalar.</summary>
    internal double[]? Vector { get; } = vector;

    /// <summary>Gets the scalar's value.</summary>
    internal double Constant { get; } = constant;

    /// <summary>Gets the argument's value in a row.</summary>
    internal double At(int row) => Vector is null ? Constant : Vector[row];

    /// <summary>Gets the argument as a whole value; a vector or scalar that holds a non-finite number gives an invalid value.</summary>
    internal MathBlockValue ToValue() => Vector is null ? MathBlockValue.Scalar(Constant) : MathBlockValue.Vector(Vector);

    /// <summary>Gets the argument of the one-row call for a row.</summary>
    internal MathBlockValue ToRowValue(int row) => Vector is null ? MathBlockValue.Scalar(Constant) : MathBlockValue.Vector([Vector[row]]);

    /// <summary>Builds the two arguments of a shape from a set; the scalar of a mixed shape is a finite value taken from the set's row 3 (or its last row when it is shorter).</summary>
    internal static (TwinArgument First, TwinArgument Second) Make(TwinShape shape, TwinSet set)
    {
        var pick = Math.Min(3, set.First.Length - 1);
        var firstConstant = double.IsFinite(set.First[pick]) ? set.First[pick] : 1.5d;
        var secondConstant = double.IsFinite(set.Second[pick]) ? set.Second[pick] : 1.5d;
        return shape switch
        {
            TwinShape.VectorVector => (new TwinArgument(set.First, 0d), new TwinArgument(set.Second, 0d)),
            TwinShape.VectorScalar => (new TwinArgument(set.First, 0d), new TwinArgument(null, secondConstant)),
            TwinShape.ScalarVector => (new TwinArgument(null, firstConstant), new TwinArgument(set.Second, 0d)),
            _ => (new TwinArgument(set.First, 0d), new TwinArgument(null, 0d))
        };
    }

    /// <summary>Gets the shapes that an identity of the given arity admits.</summary>
    internal static TwinShape[] Shapes(int arity)
    {
        if (arity == 1)
            return [TwinShape.Unary];
        return [TwinShape.VectorVector, TwinShape.VectorScalar, TwinShape.ScalarVector];
    }
}
