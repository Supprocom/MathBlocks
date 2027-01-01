
namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    // UGG override: UGG7001
    // Why: a chosen margin for the symmetric eigenvalue iteration; a Gram matrix holds squares of entries, so its entries take half the
    // exponent.
    internal const int SymmetricScaleLimit = 60, GramScaleLimit = SymmetricScaleLimit / 2;

    /// <summary>Multiplies two matrices. A right matrix with fewer rows than the left one has columns is refused with an exception.</summary>
    public static MathBlockMatrix Multiply(MathBlockMatrix left, MathBlockMatrix right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var result = new float[left.Rows * right.Columns];
        for (var row = 0; row < left.Rows; row++)
        {
            for (var inner = 0; inner < left.Columns; inner++)
            {
                var leftValue = left[row, inner];
                for (var column = 0; column < right.Columns; column++)
                    result[row * right.Columns + column] += leftValue * right[inner, column];
            }
        }
        return new MathBlockMatrix(left.Rows, right.Columns, result, true);
    }

    /// <summary>Multiplies a matrix by a vector. A vector shorter than the number of columns is refused with an exception.</summary>
    public static float[] Multiply(MathBlockMatrix matrix, IReadOnlyList<float> vector)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        ArgumentNullException.ThrowIfNull(vector);
        var result = new float[matrix.Rows];
        for (var row = 0; row < matrix.Rows; row++)
        {
            var sum = 0f;
            for (var column = 0; column < matrix.Columns; column++)
                sum += matrix[row, column] * vector[column];
            result[row] = sum;
        }
        return result;
    }

    /// <summary>Tests whether a square matrix is symmetric.</summary>
    public static bool IsSymmetric(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        if (matrix.Rows != matrix.Columns)
            return false;
        for (var row = 0; row < matrix.Rows; row++)
            for (var column = row + 1; column < matrix.Columns; column++)
                if (matrix[row, column] != matrix[column, row])
                    return false;
        return true;
    }

    /// <summary>Computes eigenvalues of a symmetric matrix. A matrix with fewer columns than rows is refused with an exception.</summary>
    public static float[] SymmetricEigenvalues(MathBlockMatrix matrix) => SymmetricEigenvalues(matrix, 64, out _);

    // Jacobi under the context's options. An evaluation that stops at the rotation budget with off-diagonal entries left is
    // counted; under the Invalid policy it returns null.
    internal static float[]? SymmetricEigenvalues(MathBlockMatrix matrix, MathBlockDomainContext domain)
    {
        var eigenvalues = SymmetricEigenvalues(matrix, domain.Options.JacobiRotationMultiplier, out var converged);
        if (converged)
            return eigenvalues;
        domain.RecordNonConvergence();
        return domain.Options.JacobiNonConvergence == MathBlockNonConvergencePolicy.Invalid ? null : eigenvalues;
    }

    // 1 when the largest magnitude is below 2^limit; else the power of two that brings it below 2^limit; NaN when a value
    // is NaN or infinite. A product with this power of two is exact unless the scaled value becomes subnormal; the error of such a
    // value is then far below the rounding of the largest one.
    internal static float PowerOfTwoScale(float largest, int limit)
    {
        if (!float.IsFinite(largest))
            return float.NaN;
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        return exponent < limit ? 1f : BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + limit - 1 - exponent) << MathBlockBits32.ExponentShift);
    }

    // PowerOfTwoScale of the largest magnitude of all values; a NaN stays the largest once it is taken.
    internal static float PowerOfTwoScale(ReadOnlySpan<float> values, int limit)
    {
        var largest = 0f;
        foreach (ref readonly var value in values)
        {
            var magnitude = Math.Abs(value);
            if (magnitude > largest || float.IsNaN(magnitude))
                largest = magnitude;
        }
        return PowerOfTwoScale(largest, limit);
    }

    // The rotation budget is rotationMultiplier * n * n, counted in 64-bit integers. converged is false when the budget ended
    // the sweep with a nonzero off-diagonal entry.
    internal static float[] SymmetricEigenvalues(MathBlockMatrix matrix, int rotationMultiplier, out bool converged)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var size = matrix.Rows;
        var values = matrix.ToArray();
        // Large entries are scaled down; the eigenvalues are scaled back.
        var scale = PowerOfTwoScale(values, SymmetricScaleLimit);
        if (float.IsNaN(scale))
        {
            converged = true;
            return MathBlockCollectionPrimitives.Repeat(float.NaN, size);
        }
        if (scale != 1f)
        {
            for (var index = 0; index < values.Length; index++)
                values[index] *= scale;
        }
        converged = RunJacobi(values, size, (long)rotationMultiplier * size * size);
        var result = new float[size];
        for (var index = 0; index < size; index++)
            result[index] = values[index * size + index];
        MathBlockCollectionPrimitives.StableMergeSort(
            result,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
        if (scale != 1f)
        {
            for (var index = 0; index < size; index++)
                result[index] /= scale;
        }
        return result;
    }

    // Rotates away the largest off-diagonal entry until none is left; the scan that finds the pivot is also the convergence
    // test. False when the budget of rotations ends first.
    internal static bool RunJacobi(Span<float> values, int size, long budget)
    {
        for (var iteration = 0L; ; iteration++)
        {
            var pivotRow = 0;
            var pivotColumn = 0;
            var largest = 0f;
            for (var row = 0; row < size; row++)
            {
                for (var column = row + 1; column < size; column++)
                {
                    var magnitude = Math.Abs(values[row * size + column]);
                    if (magnitude <= largest)
                        continue;
                    largest = magnitude;
                    pivotRow = row;
                    pivotColumn = column;
                }
            }

            if (largest == 0f)
                return true;
            if (iteration >= budget)
                return false;
            var angle = 0.5f * MathBlockScalar.ArcTangent2(
                2f * values[pivotRow * size + pivotColumn],
                values[pivotColumn * size + pivotColumn] - values[pivotRow * size + pivotRow]);
            var cosine = MathBlockScalar.Cosine(angle);
            var sine = MathBlockScalar.Sine(angle);
            var aa = values[pivotRow * size + pivotRow];
            var bb = values[pivotColumn * size + pivotColumn];
            var ab = values[pivotRow * size + pivotColumn];
            values[pivotRow * size + pivotRow] = cosine * cosine * aa - 2f * sine * cosine * ab + sine * sine * bb;
            values[pivotColumn * size + pivotColumn] = sine * sine * aa + 2f * sine * cosine * ab + cosine * cosine * bb;
            values[pivotRow * size + pivotColumn] = 0f;
            values[pivotColumn * size + pivotRow] = 0f;
            for (var other = 0; other < size; other++)
            {
                if (other == pivotRow || other == pivotColumn)
                    continue;
                var first = values[other * size + pivotRow];
                var second = values[other * size + pivotColumn];
                values[other * size + pivotRow] = values[pivotRow * size + other] = cosine * first - sine * second;
                values[other * size + pivotColumn] = values[pivotColumn * size + other] = sine * first + cosine * second;
            }
        }
    }

    private static MathBlockMatrix Elementwise(
        MathBlockMatrix left,
        MathBlockMatrix right,
        Func<float, float, float> function)
    {
        var leftValues = left.ToArray();
        var rightValues = right.ToArray();
        MathBlockGuard.RequireAtLeast(rightValues.Length, leftValues.Length, nameof(right));
        for (var index = 0; index < leftValues.Length; index++)
            leftValues[index] = function(leftValues[index], rightValues[index]);
        return new MathBlockMatrix(left.Rows, left.Columns, leftValues, true);
    }

    internal static void SwapRows(Span<float> values, int columns, int left, int right)
    {
        if (left == right)
            return;
        for (var column = 0; column < columns; column++)
            (values[left * columns + column], values[right * columns + column]) =
                (values[right * columns + column], values[left * columns + column]);
    }
}

public static partial class MathBlockPolynomial
{

    private static Complex ComplexCubeRoot(Complex value) => value.Real == 0f && value.Imaginary == 0f
        ? new Complex(0f, 0f)
        : MathBlockComplex.FromPolar(
            MathBlockScalar.CubeRoot(MathBlockComplex.Magnitude(value)),
            MathBlockComplex.Phase(value) / 3f);
}

internal static partial class MatrixMathBlocks
{
    private static readonly MathBlockValue matrixA = MathBlockValue.Matrix(
        new MathBlockMatrix(2, 2, [1f, 2f, 3f, 4f]));
    private static readonly MathBlockValue matrixB = MathBlockValue.Matrix(
        new MathBlockMatrix(2, 2, [2f, 0f, 1f, 2f]));
    private static readonly MathBlockValue symmetric = MathBlockValue.Matrix(
        new MathBlockMatrix(2, 2, [2f, 1f, 1f, 2f]));

    private static MathBlockOperation CreateUnaryMatrix(
        string identifier,
        Func<MathBlockMatrix, MathBlockMatrix> function,
        MathBlockMatrix expected,
        MathBlockTypeResolver resolver,
        MathBlockValue? sample = null) => MathBlockOperationFactory.Create(
        identifier, 1, resolver,
        inputs =>
        {
            var type = resolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
            return MathBlockValue.Matrix(function(inputs[0].AsMatrix()), type.Unit);
        },
        [sample ?? matrixA], MathBlockValue.Matrix(expected), 3e-5f, 8);

    private static MathBlockOperation CreateBinaryMatrix(
        string identifier,
        Func<MathBlockMatrix, MathBlockMatrix, MathBlockMatrix> function,
        MathBlockMatrix expected,
        MathBlockTypeResolver resolver,
        bool sameShape = true) => MathBlockOperationFactory.Create(
        identifier, 2, resolver,
        inputs =>
        {
            var left = inputs[0].AsMatrix();
            var right = inputs[1].AsMatrix();
            if (sameShape && (left.Rows != right.Rows || left.Columns != right.Columns))
                return MathBlockOperationFactory.Invalid(resolver, inputs, "The matrices must have the same shape.");
            if (!sameShape && left.Columns != right.Rows)
                return MathBlockOperationFactory.Invalid(resolver, inputs, "The inner matrix dimensions must be equal.");
            var type = resolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
            return MathBlockValue.Matrix(function(left, right), type.Unit);
        },
        [matrixA, matrixB], MathBlockValue.Matrix(expected), 3e-5f, 8);

    // A scalar reduction of a symmetric matrix through Jacobi eigenvalues: the function reads the eigenvalues, ascending.
    private static MathBlockOperation CreateEigenvalueReduction(
        string identifier,
        Func<float[], float> function,
        MathBlockValue sample,
        float expected,
        MathBlockTypeResolver resolver) => MathBlockOperationFactory.CreateDomain(
        identifier, 1, resolver,
        (inputs, domain) =>
        {
            var type = resolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
            if (!MathBlockGuard.IsSquare(inputs[0].AsMatrix()))
                return MathBlockValue.Invalid(type, "The matrix is not square.");
            var eigenvalues = MathBlockLinearAlgebra.SymmetricEigenvalues(inputs[0].AsMatrix(), domain);
            return eigenvalues is null
                ? MathBlockValue.Invalid(type, "The Jacobi iteration did not converge.")
                : MathBlockValue.Scalar(function(eigenvalues), type.Unit);
        },
        [sample], MathBlockValue.Scalar(expected), 3e-5f, 8);

    private static MathBlockOperation CreateScalarMatrixReduction(
        string identifier,
        Func<MathBlockMatrix, float> function,
        MathBlockValue sample,
        float expected,
        MathBlockTypeResolver resolver,
        bool square = false) => MathBlockOperationFactory.Create(
        identifier, 1, resolver,
        inputs =>
        {
            if (square && !MathBlockGuard.IsSquare(inputs[0].AsMatrix()))
                return MathBlockOperationFactory.Invalid(resolver, inputs, "The matrix is not square.");
            var type = resolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
            return MathBlockValue.Scalar(function(inputs[0].AsMatrix()), type.Unit);
        },
        [sample], MathBlockValue.Scalar(expected), 3e-5f, 8);

    private static MathBlockOperation CreateBooleanMatrix(
        string identifier,
        Func<MathBlockMatrix, bool> function,
        MathBlockValue sample,
        bool expected) => MathBlockOperationFactory.Create(
        identifier, 1,
        types => { MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix); return MathBlockType.Boolean; },
        inputs => MathBlockValue.Boolean(function(inputs[0].AsMatrix())),
        [sample], MathBlockValue.Boolean(expected), performanceIterations: 8);

    private static MathBlockType TransposeType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        return MathBlockType.Matrix(types[0].Unit, types[0].Columns, types[0].Rows);
    }

    private static MathBlockType SameMatrices(IReadOnlyList<MathBlockType> types) =>
        MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Matrix);

    private static MathBlockType HadamardType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Matrix);
        MathBlockTypeRules.RequireCompatibleShape(types[0], types[1]);
        return MathBlockType.Matrix(types[0].Unit.Multiply(types[1].Unit), types[0].Rows, types[0].Columns);
    }

    private static MathBlockType MatrixScaleType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
        return MathBlockType.Matrix(types[0].Unit.Multiply(types[1].Unit), types[0].Rows, types[0].Columns);
    }

    private static MathBlockType MultiplyType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Matrix);
        if (types[0].Columns != 0 && types[1].Rows != 0 && types[0].Columns != types[1].Rows)
            throw new InvalidOperationException("The inner matrix dimensions must be equal.");
        return MathBlockType.Matrix(types[0].Unit.Multiply(types[1].Unit), types[0].Rows, types[1].Columns);
    }

    private static MathBlockType MatrixVectorType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Vector);
        if (types[0].Columns != 0 && types[1].Rows != 0 && types[0].Columns != types[1].Rows)
            throw new InvalidOperationException("The matrix and vector dimensions must agree.");
        return MathBlockType.Vector(types[0].Unit.Multiply(types[1].Unit), types[0].Rows);
    }

    private static MathBlockType OuterProductType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Vector);
        return MathBlockType.Matrix(types[0].Unit.Multiply(types[1].Unit), types[0].Rows, types[1].Rows);
    }

    private static MathBlockType TraceType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        return MathBlockType.Scalar(types[0].Unit);
    }

    private static MathBlockType FrobeniusNormType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        return MathBlockType.Scalar(types[0].Unit);
    }

    private static MathBlockType DeterminantType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        if (types[0].Rows == 0)
            throw new InvalidOperationException("The determinant requires a known matrix size.");
        return MathBlockType.Scalar(types[0].Unit.Pow(new MathRational(types[0].Rows)));
    }

    private static MathBlockType SolveType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Vector);
        if (types[0].Rows != 0 && types[1].Rows != 0 && types[0].Rows != types[1].Rows)
            throw new InvalidOperationException("The matrix and vector dimensions must agree.");
        return MathBlockType.Vector(types[1].Unit.Divide(types[0].Unit), types[1].Rows);
    }

    private static MathBlockType InverseType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        return MathBlockType.Matrix(types[0].Unit.Pow(new MathRational(-1)), types[0].Rows, types[0].Columns);
    }

    private static MathBlockType EigenvaluesType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        return MathBlockType.Vector(types[0].Unit, types[0].Rows);
    }

    private static MathBlockType GramType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        return MathBlockType.Matrix(types[0].Unit.Pow(new MathRational(2)), types[0].Columns, types[0].Columns);
    }

    private static MathBlockType CovarianceMatrixType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        return MathBlockType.Matrix(types[0].Unit.Pow(new MathRational(2)), types[0].Columns, types[0].Columns);
    }
}
