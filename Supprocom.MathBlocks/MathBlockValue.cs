
namespace Supprocom.MathBlocks;

/// <summary>Represents a typed result, including an explicit invalid-result state.</summary>
public readonly struct MathBlockValue
{
    private readonly float scalar;
    private readonly bool boolean;
    private readonly Complex complex;
    private readonly object? reference;

    private MathBlockValue(
        MathBlockType type,
        bool isValid,
        string? invalidReason,
        // UGG override: UGG7002
        // Why: the value of the default argument is the payload of a value that has none, not a bound.
        float scalar = default,
        bool boolean = default,
        Complex complex = default,
        object? reference = null)
    {
        Type = type;
        IsValid = isValid;
        InvalidReason = invalidReason;
        this.scalar = scalar;
        this.boolean = boolean;
        this.complex = complex;
        this.reference = reference;
    }

    /// <summary>Gets the value kind, unit, and shape.</summary>
    public MathBlockType Type { get; }
    /// <summary>Gets whether the result contains a valid payload.</summary>
    public bool IsValid { get; }
    /// <summary>Gets the reason for an invalid result, if any.</summary>
    public string? InvalidReason { get; }

    /// <summary>Gets the precision of the value's numbers: <see cref="MathBlockPrecision.Double"/> for a value made from doubles, and <see cref="MathBlockPrecision.Single"/> for every other value.</summary>
    /// <remarks>
    /// A Boolean value and a Boolean vector hold no numbers; they are reported as Single and are accepted by an evaluation of either precision. The
    /// other kinds (complex values, point sets, graphs and run sets) exist in Single only.
    /// </remarks>
    // UGG override: UGG4002
    // Why: the payload type is what marks a value as double precision; every other payload is single.
    public MathBlockPrecision Precision => reference is DoublePayload or MathBlockDoubleVector or MathBlockDoubleMatrix
        ? MathBlockPrecision.Double
        : MathBlockPrecision.Single;

    // The payload of a Double value that has no collection: the number of a scalar (NaN for an invalid one, which only marks the precision). A float
    // scalar and a double scalar are held differently, so that a Single value keeps its fields and the size of this struct does not grow.
    internal sealed class DoublePayload
    {
        internal DoublePayload(double value) => Value = value;

        internal double Value { get; }
    }

    private static readonly DoublePayload InvalidDoublePayload = new(double.NaN);

    /// <summary>Creates an invalid result with its expected type and reason.</summary>
    public static MathBlockValue Invalid(MathBlockType type, string reason) =>
        new(type, false, RequireReason(reason));

    /// <summary>Creates a finite scalar value with the specified unit.</summary>
    // RS0027 wants the overload with optional parameters to have the most parameters. The shipped float signature keeps its optional unit, and the double
    // overloads (and DoubleVector) take the unit as a required parameter or under another name, so that no call of the float factory becomes ambiguous.
    [System.Diagnostics.CodeAnalysis.SuppressMessage(
        "ApiDesign",
        "RS0027:API with optional parameter(s) should have the most parameters amongst its public overloads",
        Justification = "The shipped float signature is binary-compatible API; the double overloads have a required unit.")]
    public static MathBlockValue Scalar(float value, MathBlockUnit unit = default) =>
        Math.IsFinite(value)
            ? new(MathBlockType.Scalar(unit), true, null, scalar: value)
            : Invalid(MathBlockType.Scalar(unit), "The scalar result is not finite.");

    /// <summary>Creates an invalid <see cref="MathBlockPrecision.Double"/> result with its expected type and reason.</summary>
    public static MathBlockValue InvalidDouble(MathBlockType type, string reason) =>
        new(type, false, RequireReason(reason), reference: InvalidDoublePayload);

    /// <summary>Creates a finite <see cref="MathBlockPrecision.Double"/> scalar value with the specified unit.</summary>
    public static MathBlockValue Scalar(double value) => Scalar(value, default(MathBlockUnit));

    /// <summary>Creates a finite <see cref="MathBlockPrecision.Double"/> scalar value with the specified unit.</summary>
    public static MathBlockValue Scalar(double value, MathBlockUnit unit) =>
        double.IsFinite(value)
            ? new(MathBlockType.Scalar(unit), true, null, reference: new DoublePayload(value))
            : InvalidDouble(MathBlockType.Scalar(unit), "The scalar result is not finite.");

    /// <summary>Copies finite numbers into a typed <see cref="MathBlockPrecision.Double"/> vector value.</summary>
    public static MathBlockValue DoubleVector(IEnumerable<double> values, MathBlockUnit unit = default)
    {
        var vector = new MathBlockDoubleVector(values);
        return new MathBlockValue(MathBlockType.Vector(unit, vector.Count), true, null, reference: vector);
    }

    internal static MathBlockValue DoubleVector(double[] values, MathBlockUnit unit, bool takeOwnership) =>
        AllFinite(values)
            ? new(MathBlockType.Vector(unit, values.Length), true, null,
                reference: new MathBlockDoubleVector(values, takeOwnership))
            : InvalidDouble(MathBlockType.Vector(unit, values.Length), "The vector result contains a nonfinite value.");

    /// <summary>Wraps a finite <see cref="MathBlockPrecision.Double"/> matrix in a typed value.</summary>
    public static MathBlockValue Matrix(MathBlockDoubleMatrix value) => Matrix(value, default(MathBlockUnit));

    /// <summary>Wraps a finite <see cref="MathBlockPrecision.Double"/> matrix in a typed value with the specified unit.</summary>
    public static MathBlockValue Matrix(MathBlockDoubleMatrix value, MathBlockUnit unit)
    {
        ArgumentNullException.ThrowIfNull(value);
        foreach (ref readonly var item in value.Span)
            if (!double.IsFinite(item))
                return InvalidDouble(MathBlockType.Matrix(unit, value.Rows, value.Columns),
                    "The matrix result contains a nonfinite value.");
        return new MathBlockValue(
            MathBlockType.Matrix(unit, value.Rows, value.Columns), true, null, reference: value);
    }

    private static bool AllFinite(double[] values)
    {
        foreach (var item in values)
            if (!double.IsFinite(item))
                return false;
        return true;
    }

    /// <summary>Creates a Boolean value.</summary>
    public static MathBlockValue Boolean(bool value) =>
        new(MathBlockType.Boolean, true, null, boolean: value);

    /// <summary>Creates a finite complex value with the specified unit.</summary>
    public static MathBlockValue Complex(Complex value, MathBlockUnit unit = default) =>
        MathBlockDataValidation.IsFinite(value)
            ? new(MathBlockType.Complex(unit), true, null, complex: value)
            : Invalid(MathBlockType.Complex(unit), "The complex result is not finite.");

    /// <summary>Copies finite numbers into a typed vector value.</summary>
    public static MathBlockValue Vector(IEnumerable<float> values, MathBlockUnit unit = default)
    {
        var vector = new MathBlockVector(values);
        return new MathBlockValue(MathBlockType.Vector(unit, vector.Count), true, null, reference: vector);
    }

    /// <summary>
    /// Creates a typed vector value that takes ownership of <paramref name="values"/> without copying it.
    /// The caller must not read-modify or write the array afterwards: the value keeps and shares it.
    /// Behaves exactly like <see cref="Vector(IEnumerable{float}, MathBlockUnit)"/> otherwise, including
    /// the <see cref="ArgumentException"/> thrown for a nonfinite element.
    /// </summary>
    /// <exception cref="ArgumentNullException"><paramref name="values"/> is null.</exception>
    /// <exception cref="ArgumentException"><paramref name="values"/> contains a nonfinite element.</exception>
    public static MathBlockValue VectorOwned(float[] values, MathBlockUnit unit)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (!MathBlockSimd.AllFinite(values))
            throw new ArgumentException("A valid vector must contain finite values.", nameof(values));
        return new MathBlockValue(MathBlockType.Vector(unit, values.Length), true, null,
            reference: new MathBlockVector(values, takeOwnership: true));
    }

    internal static MathBlockValue Vector(float[] values, MathBlockUnit unit, bool takeOwnership) =>
        MathBlockSimd.AllFinite(values)
            ? new(MathBlockType.Vector(unit, values.Length), true, null,
                reference: new MathBlockVector(values, takeOwnership))
            : Invalid(MathBlockType.Vector(unit, values.Length), "The vector result contains a nonfinite value.");

    /// <summary>Wraps a finite matrix in a typed value.</summary>
    // RS0027 wants the overload with optional parameters to have the most parameters. The shipped float signature keeps its optional unit, and the double
    // overloads (and DoubleVector) take the unit as a required parameter or under another name, so that no call of the float factory becomes ambiguous.
    [System.Diagnostics.CodeAnalysis.SuppressMessage(
        "ApiDesign",
        "RS0027:API with optional parameter(s) should have the most parameters amongst its public overloads",
        Justification = "The shipped float signature is binary-compatible API; the double overloads have a required unit.")]
    public static MathBlockValue Matrix(MathBlockMatrix value, MathBlockUnit unit = default)
    {
        ArgumentNullException.ThrowIfNull(value);
        foreach (ref readonly var item in value.Span)
            if (!Math.IsFinite(item))
                return Invalid(MathBlockType.Matrix(unit, value.Rows, value.Columns),
                    "The matrix result contains a nonfinite value.");
        return new MathBlockValue(
            MathBlockType.Matrix(unit, value.Rows, value.Columns), true, null, reference: value);
    }

    /// <summary>Copies finite complex numbers into a typed vector value.</summary>
    public static MathBlockValue ComplexVector(IEnumerable<Complex> values, MathBlockUnit unit = default)
    {
        var vector = new MathBlockComplexVector(values);
        return new MathBlockValue(MathBlockType.ComplexVector(unit, vector.Count), true, null, reference: vector);
    }

    internal static MathBlockValue ComplexVector(Complex[] values, MathBlockUnit unit, bool takeOwnership) =>
        MathBlockCollectionPrimitives.All(values, MathBlockDataValidation.IsFinite)
            ? new(MathBlockType.ComplexVector(unit, values.Length), true, null,
                reference: new MathBlockComplexVector(values, takeOwnership))
            : Invalid(MathBlockType.ComplexVector(unit, values.Length), "The complex vector result contains a nonfinite value.");

    /// <summary>Copies Boolean values into a typed vector value.</summary>
    public static MathBlockValue BooleanVector(IEnumerable<bool> values)
    {
        var vector = new MathBlockBooleanVector(values);
        return new MathBlockValue(MathBlockType.BooleanVector(vector.Count), true, null, reference: vector);
    }

    internal static MathBlockValue BooleanVector(bool[] values, bool takeOwnership) =>
        new(MathBlockType.BooleanVector(values.Length), true, null,
            reference: new MathBlockBooleanVector(values, takeOwnership));

    /// <summary>Wraps a finite complex matrix in a typed value.</summary>
    public static MathBlockValue ComplexMatrix(MathBlockComplexMatrix value, MathBlockUnit unit = default)
    {
        ArgumentNullException.ThrowIfNull(value);
        foreach (ref readonly var item in value.Span)
            if (!MathBlockDataValidation.IsFinite(item))
                return Invalid(MathBlockType.ComplexMatrix(unit, value.Rows, value.Columns),
                    "The complex matrix result contains a nonfinite value.");
        return new MathBlockValue(
            MathBlockType.ComplexMatrix(unit, value.Rows, value.Columns), true, null, reference: value);
    }

    /// <summary>Wraps a point set in a typed value.</summary>
    public static MathBlockValue PointSet(MathBlockPointSet value, MathBlockUnit unit = default)
    {
        ArgumentNullException.ThrowIfNull(value);
        return new MathBlockValue(MathBlockType.PointSet(unit, value.Count), true, null, reference: value);
    }

    /// <summary>Wraps a graph in a typed value.</summary>
    public static MathBlockValue Graph(MathBlockGraph value, MathBlockUnit unit = default)
    {
        ArgumentNullException.ThrowIfNull(value);
        return new MathBlockValue(MathBlockType.Graph(unit, value.VertexCount), true, null, reference: value);
    }

    /// <summary>Wraps a run set in a typed value.</summary>
    public static MathBlockValue RunSet(MathBlockRunSet value, MathBlockUnit unit = default)
    {
        ArgumentNullException.ThrowIfNull(value);
        return new MathBlockValue(MathBlockType.RunSet(unit, value.Count), true, null, reference: value);
    }

    /// <summary>Gets the scalar payload, requiring a valid scalar type of <see cref="MathBlockPrecision.Single"/>.</summary>
    public float AsScalar()
    {
        // UGG override: UGG4002
        // Why: reference is read only to tell the inline scalar from a boxed one; a scalar with a reference goes on to the checked read below.
        if (IsValid && Type.Kind == MathBlockValueKind.Scalar && reference is null)
            return scalar;
        RequirePrecision(MathBlockPrecision.Single, nameof(AsDoubleScalar));
        return Require<float>(MathBlockValueKind.Scalar, scalar);
    }

    /// <summary>Gets the scalar payload of a <see cref="MathBlockPrecision.Double"/> value, requiring a valid scalar type.</summary>
    public double AsDoubleScalar()
    {
        RequirePrecision(MathBlockPrecision.Double, nameof(AsScalar));
        RequireValid(MathBlockValueKind.Scalar);
        return RequireReference<DoublePayload>(MathBlockValueKind.Scalar).Value;
    }

    /// <summary>Gets the vector payload of a <see cref="MathBlockPrecision.Double"/> value, requiring a valid vector type.</summary>
    public MathBlockDoubleVector AsDoubleVector()
    {
        RequirePrecision(MathBlockPrecision.Double, nameof(AsVector));
        return RequireReference<MathBlockDoubleVector>(MathBlockValueKind.Vector);
    }

    /// <summary>Gets the matrix payload of a <see cref="MathBlockPrecision.Double"/> value, requiring a valid matrix type.</summary>
    public MathBlockDoubleMatrix AsDoubleMatrix()
    {
        RequirePrecision(MathBlockPrecision.Double, nameof(AsMatrix));
        return RequireReference<MathBlockDoubleMatrix>(MathBlockValueKind.Matrix);
    }
    /// <summary>Gets the Boolean payload, requiring a valid Boolean type.</summary>
    public bool AsBoolean() => Require<bool>(MathBlockValueKind.Boolean, boolean);
    /// <summary>Gets the complex payload, requiring a valid complex type.</summary>
    public Complex AsComplex() => Require<Complex>(MathBlockValueKind.Complex, complex);
    /// <summary>Gets the vector payload, requiring a valid vector type.</summary>
    public MathBlockVector AsVector()
    {
        if (IsValid && Type.Kind == MathBlockValueKind.Vector && reference is MathBlockVector vector)
            return vector;
        RequirePrecision(MathBlockPrecision.Single, nameof(AsDoubleVector));
        return RequireReference<MathBlockVector>(MathBlockValueKind.Vector);
    }
    /// <summary>Gets the matrix payload, requiring a valid matrix type.</summary>
    public MathBlockMatrix AsMatrix()
    {
        if (IsValid && Type.Kind == MathBlockValueKind.Matrix && reference is MathBlockMatrix matrix)
            return matrix;
        RequirePrecision(MathBlockPrecision.Single, nameof(AsDoubleMatrix));
        return RequireReference<MathBlockMatrix>(MathBlockValueKind.Matrix);
    }
    /// <summary>Gets the complex-vector payload, requiring a valid type.</summary>
    public MathBlockComplexVector AsComplexVector() => RequireReference<MathBlockComplexVector>(MathBlockValueKind.ComplexVector);
    /// <summary>Gets the Boolean-vector payload, requiring a valid type.</summary>
    public MathBlockBooleanVector AsBooleanVector() => RequireReference<MathBlockBooleanVector>(MathBlockValueKind.BooleanVector);
    /// <summary>Gets the complex-matrix payload, requiring a valid type.</summary>
    public MathBlockComplexMatrix AsComplexMatrix() => RequireReference<MathBlockComplexMatrix>(MathBlockValueKind.ComplexMatrix);
    /// <summary>Gets the point-set payload, requiring a valid type.</summary>
    public MathBlockPointSet AsPointSet() => RequireReference<MathBlockPointSet>(MathBlockValueKind.PointSet);
    /// <summary>Gets the graph payload, requiring a valid graph type.</summary>
    public MathBlockGraph AsGraph() => RequireReference<MathBlockGraph>(MathBlockValueKind.Graph);
    /// <summary>Gets the run-set payload, requiring a valid type.</summary>
    public MathBlockRunSet AsRunSet() => RequireReference<MathBlockRunSet>(MathBlockValueKind.RunSet);

    /// <summary>Compares valid numeric payloads within a relative tolerance.</summary>
    // UGG override: UGG7002
    // Why: the tolerance a comparison uses when the caller states none; every caller can pass its own.
    public bool ApproximatelyEquals(MathBlockValue other, float tolerance = 2e-6f)
    {
        // UGG override: UGG3105
        // Why: the answer false is the record: the two values differ.
        if (Type != other.Type || IsValid != other.IsValid)
            return false;
        // UGG override: UGG3105
        // Why: the answer false is the record: the two values differ.
        if (Precision != other.Precision)
            return false;
        if (!IsValid)
            return true;
        if (Precision == MathBlockPrecision.Double)
            return DoubleNear(other, tolerance);
        // UGG override: UGG3103
        // Why: every kind is listed; the answer false for another says the values are not equal.
        return Type.Kind switch
        {
            MathBlockValueKind.Scalar => Near(scalar, other.scalar, tolerance),
            MathBlockValueKind.Boolean => boolean == other.boolean,
            MathBlockValueKind.Complex => Near(complex.Real, other.complex.Real, tolerance) &&
                                          Near(complex.Imaginary, other.complex.Imaginary, tolerance),
            MathBlockValueKind.Vector => SequenceNear(AsVector(), other.AsVector(), tolerance),
            MathBlockValueKind.Matrix => MatrixNear(AsMatrix(), other.AsMatrix(), tolerance),
            MathBlockValueKind.ComplexVector => ComplexSequenceNear(AsComplexVector(), other.AsComplexVector(), tolerance),
            MathBlockValueKind.ComplexMatrix => ComplexMatrixNear(AsComplexMatrix(), other.AsComplexMatrix(), tolerance),
            MathBlockValueKind.PointSet => PointSetNear(AsPointSet(), other.AsPointSet(), tolerance),
            MathBlockValueKind.Graph => GraphNear(AsGraph(), other.AsGraph(), tolerance),
            MathBlockValueKind.RunSet => RunSetNear(AsRunSet(), other.AsRunSet(), tolerance),
            MathBlockValueKind.BooleanVector => BooleanSequenceEqual(AsBooleanVector(), other.AsBooleanVector()),
            _ => false
        };
    }

    private bool DoubleNear(MathBlockValue other, double tolerance)
    {
        switch (Type.Kind)
        {
            case MathBlockValueKind.Scalar:
                return Near(AsDoubleScalar(), other.AsDoubleScalar(), tolerance);
            case MathBlockValueKind.Vector:
                var left = AsDoubleVector();
                var right = other.AsDoubleVector();
                if (left.Count != right.Count)
                    return false;
                for (var index = 0; index < left.Count; index++)
                    if (!Near(left[index], right[index], tolerance))
                        return false;
                return true;
            case MathBlockValueKind.Matrix:
                var leftMatrix = AsDoubleMatrix();
                var rightMatrix = other.AsDoubleMatrix();
                if (leftMatrix.Rows != rightMatrix.Rows || leftMatrix.Columns != rightMatrix.Columns)
                    return false;
                for (var row = 0; row < leftMatrix.Rows; row++)
                    for (var column = 0; column < leftMatrix.Columns; column++)
                        if (!Near(leftMatrix[row, column], rightMatrix[row, column], tolerance))
                            return false;
                return true;
            default:
                return false;
        }
    }

    private static bool Near(double left, double right, double tolerance) =>
        (left > right ? left - right : right - left) <= tolerance * MaxMagnitude(left, right);

    private static double MaxMagnitude(double left, double right)
    {
        var a = left < 0d ? -left : left;
        var b = right < 0d ? -right : right;
        var larger = a > b ? a : b;
        // UGG override: UGG7001
        // Why: the comparison is relative to the larger magnitude, and absolute below one.
        const double AbsoluteScale = 1d;
        return larger > AbsoluteScale ? larger : AbsoluteScale;
    }

    // A value's accessor of the other precision is a mistake, not an empty value.
    private void RequirePrecision(MathBlockPrecision expected, string otherAccessor)
    {
        if (Precision != expected)
        {
            throw new InvalidOperationException(
                $"The MathBlock value has {Precision} precision; use {otherAccessor} for it.");
        }
    }

    // UGG override: UGG4003
    // Why: only an invalid value is asked for its reason, and every invalid value is made with one.
    internal string RequiredReason => InvalidReason!;

    private T Require<T>(MathBlockValueKind kind, T value)
    {
        RequireValid(kind);
        return value;
    }

    private T RequireReference<T>(MathBlockValueKind kind) where T : class
    {
        RequireValid(kind);
        return reference as T
            ?? throw new InvalidOperationException("The MathBlock value has no compatible reference value.");
    }

    private void RequireValid(MathBlockValueKind kind)
    {
        if (!IsValid)
            throw new InvalidOperationException($"The MathBlock value is invalid: {InvalidReason}");
        if (Type.Kind != kind)
            throw new InvalidOperationException($"Expected MathBlock kind '{kind}', but found '{Type.Kind}'.");
    }

    private static string RequireReason(string reason) =>
        string.IsNullOrWhiteSpace(reason)
            ? throw new ArgumentException("An invalid value reason is required.", nameof(reason))
            : reason.Trim();

    private static bool Near(float left, float right, float tolerance) =>
        Math.Abs(left - right) <= tolerance * Math.Max(1f, Math.Max(Math.Abs(left), Math.Abs(right)));

    private static bool SequenceNear(Supprocom.MathBlocks.MathBlockVector left, Supprocom.MathBlocks.MathBlockVector right, float tolerance)
    {
        if (left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
            if (!Near(left[index], right[index], tolerance))
                return false;
        return true;
    }

    private static bool MatrixNear(MathBlockMatrix left, MathBlockMatrix right, float tolerance)
    {
        if (left.Rows != right.Rows || left.Columns != right.Columns)
            return false;
        for (var row = 0; row < left.Rows; row++)
            for (var column = 0; column < left.Columns; column++)
                if (!Near(left[row, column], right[row, column], tolerance))
                    return false;
        return true;
    }

    private static bool ComplexSequenceNear(
        Supprocom.MathBlocks.MathBlockComplexVector left,
        Supprocom.MathBlocks.MathBlockComplexVector right,
        float tolerance)
    {
        if (left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
            if (!Near(left[index].Real, right[index].Real, tolerance) ||
                !Near(left[index].Imaginary, right[index].Imaginary, tolerance))
                return false;
        return true;
    }

    private static bool ComplexMatrixNear(
        MathBlockComplexMatrix left,
        MathBlockComplexMatrix right,
        float tolerance)
    {
        if (left.Rows != right.Rows || left.Columns != right.Columns)
            return false;
        for (var row = 0; row < left.Rows; row++)
            for (var column = 0; column < left.Columns; column++)
                if (!Near(left[row, column].Real, right[row, column].Real, tolerance) ||
                    !Near(left[row, column].Imaginary, right[row, column].Imaginary, tolerance))
                    return false;
        return true;
    }

    private static bool PointSetNear(MathBlockPointSet left, MathBlockPointSet right, float tolerance)
    {
        if (left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
            if (!Near(left[index].X, right[index].X, tolerance) ||
                !Near(left[index].Y, right[index].Y, tolerance))
                return false;
        return true;
    }

    private static bool GraphNear(MathBlockGraph left, MathBlockGraph right, float tolerance)
    {
        if (left.VertexCount != right.VertexCount || left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
            if (left[index].From != right[index].From || left[index].To != right[index].To ||
                !Near(left[index].Weight, right[index].Weight, tolerance))
                return false;
        return true;
    }

    private static bool RunSetNear(MathBlockRunSet left, MathBlockRunSet right, float tolerance)
    {
        if (left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
            if (left[index].Start != right[index].Start || left[index].Length != right[index].Length ||
                !Near(left[index].Value, right[index].Value, tolerance))
                return false;
        return true;
    }

    private static bool BooleanSequenceEqual(Supprocom.MathBlocks.MathBlockBooleanVector left, Supprocom.MathBlocks.MathBlockBooleanVector right)
    {
        if (left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
            if (left[index] != right[index])
                return false;
        return true;
    }
}
