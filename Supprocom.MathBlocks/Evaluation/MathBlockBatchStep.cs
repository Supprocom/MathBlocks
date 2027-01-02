namespace Supprocom.MathBlocks;

/// <summary>Represents one immutable step inside a <see cref="MathBlockBatchFormula"/>.</summary>
public readonly record struct MathBlockBatchStep
{
    /// <summary>Gets the sentinel index denoting an unused operand or column slot.</summary>
    public static int UnusedIndex => -MathBlockSampleSizes.Single;

    /// <summary>Initializes a new <see cref="MathBlockBatchStep"/> with all fields explicitly specified.</summary>
    /// <param name="kind">The role of the step.</param>
    /// <param name="columnIndex">The input column index for <see cref="MathBlockBatchStepKind.Column"/> steps, or <see cref="UnusedIndex"/>.</param>
    /// <param name="lag">The non-negative row lag for <see cref="MathBlockBatchStepKind.Column"/> steps.</param>
    /// <param name="operationIdentity">The canonical MathBlocks operation identity for <see cref="MathBlockBatchStepKind.Operation"/> steps, or empty.</param>
    /// <param name="firstOperand">The step index of the first operand, or <see cref="UnusedIndex"/>.</param>
    /// <param name="secondOperand">The step index of the second operand, or <see cref="UnusedIndex"/>.</param>
    /// <param name="thirdOperand">The step index of the third operand, or <see cref="UnusedIndex"/>.</param>
    /// <param name="windowWidth">The trailing-window width for window operations, or zero for row operations.</param>
    /// <param name="constant">The scalar value or primary scalar parameter for the step.</param>
    /// <param name="secondaryConstant">The secondary scalar or Boolean parameter (positive values represent true).</param>
    public MathBlockBatchStep(
        MathBlockBatchStepKind kind,
        int columnIndex,
        int lag,
        string operationIdentity,
        int firstOperand,
        int secondOperand,
        int thirdOperand,
        int windowWidth,
        float constant,
        float secondaryConstant)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        Kind = kind;
        ColumnIndex = columnIndex;
        Lag = lag;
        OperationIdentity = operationIdentity;
        FirstOperand = firstOperand;
        SecondOperand = secondOperand;
        ThirdOperand = thirdOperand;
        WindowWidth = windowWidth;
        Constant = constant;
        SecondaryConstant = secondaryConstant;
    }

    /// <summary>Gets the role of this step.</summary>
    public MathBlockBatchStepKind Kind { get; }

    /// <summary>Gets the input column index, or <see cref="UnusedIndex"/> when not a column step.</summary>
    public int ColumnIndex { get; }

    /// <summary>Gets the non-negative row lag applied to a column step.</summary>
    public int Lag { get; }

    /// <summary>Gets the canonical MathBlocks operation identity, or an empty string for non-operation steps.</summary>
    public string OperationIdentity { get; }

    /// <summary>Gets the step index of the first operand, or <see cref="UnusedIndex"/>.</summary>
    public int FirstOperand { get; }

    /// <summary>Gets the step index of the second operand, or <see cref="UnusedIndex"/>.</summary>
    public int SecondOperand { get; }

    /// <summary>Gets the step index of the third operand, or <see cref="UnusedIndex"/>.</summary>
    public int ThirdOperand { get; }

    /// <summary>Gets the trailing-window width for window operations, or zero for row operations.</summary>
    public int WindowWidth { get; }

    /// <summary>Gets the scalar value or primary scalar parameter of the step.</summary>
    public float Constant { get; }

    /// <summary>Gets the secondary scalar or Boolean parameter of the step.</summary>
    public float SecondaryConstant { get; }

    /// <summary>Creates a column-read step at lag zero.</summary>
    /// <param name="columnIndex">The zero-based input column index.</param>
    /// <returns>A column step reading <paramref name="columnIndex"/> without lag.</returns>
    public static MathBlockBatchStep FromColumn(int columnIndex) =>
        FromColumn(columnIndex, 0);

    /// <summary>Creates a column-read step with a non-negative row lag.</summary>
    /// <param name="columnIndex">The zero-based input column index.</param>
    /// <param name="lag">The non-negative row lag.</param>
    /// <returns>A lagged column step.</returns>
    public static MathBlockBatchStep FromColumn(int columnIndex, int lag)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(columnIndex);
        ArgumentOutOfRangeException.ThrowIfNegative(lag);
        return new(MathBlockBatchStepKind.Column, columnIndex, lag, string.Empty, UnusedIndex, UnusedIndex, UnusedIndex, 0, 0f, 0f);
    }

    /// <summary>Creates a scalar constant step broadcast across all evaluated rows.</summary>
    /// <param name="value">The finite scalar value to broadcast.</param>
    /// <returns>A constant step.</returns>
    public static MathBlockBatchStep FromConstant(float value) =>
        new(MathBlockBatchStepKind.Constant, UnusedIndex, 0, string.Empty, UnusedIndex, UnusedIndex, UnusedIndex, 0, value, 0f);

    /// <summary>Creates a unary row operation step.</summary>
    /// <param name="operationIdentity">The canonical MathBlocks operation identity.</param>
    /// <param name="operand">The earlier step index providing the operand.</param>
    /// <returns>A unary operation step.</returns>
    public static MathBlockBatchStep Unary(string operationIdentity, int operand)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(operand);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, operand, UnusedIndex, UnusedIndex, 0, 0f, 0f);
    }

    /// <summary>Creates a unary row operation step taking one scalar parameter (such as <c>vector.scale@1</c> or <c>vector.power@1</c>).</summary>
    /// <param name="operationIdentity">The canonical MathBlocks operation identity.</param>
    /// <param name="operand">The earlier step index providing the series operand.</param>
    /// <param name="scalar">The scalar parameter.</param>
    /// <returns>A unary-with-scalar operation step.</returns>
    public static MathBlockBatchStep UnaryWithScalar(string operationIdentity, int operand, float scalar)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(operand);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, operand, UnusedIndex, UnusedIndex, 0, scalar, 0f);
    }

    /// <summary>Creates a binary row operation step.</summary>
    /// <param name="operationIdentity">The canonical MathBlocks operation identity.</param>
    /// <param name="firstOperand">The earlier step index providing the first operand.</param>
    /// <param name="secondOperand">The earlier step index providing the second operand.</param>
    /// <returns>A binary operation step.</returns>
    public static MathBlockBatchStep Binary(string operationIdentity, int firstOperand, int secondOperand)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(firstOperand);
        ArgumentOutOfRangeException.ThrowIfNegative(secondOperand);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, firstOperand, secondOperand, UnusedIndex, 0, 0f, 0f);
    }

    /// <summary>Creates a ternary row operation step (such as <c>vector.select@1</c>).</summary>
    /// <param name="operationIdentity">The canonical MathBlocks operation identity.</param>
    /// <param name="firstOperand">The earlier step index providing the first operand.</param>
    /// <param name="secondOperand">The earlier step index providing the second operand.</param>
    /// <param name="thirdOperand">The earlier step index providing the third operand.</param>
    /// <returns>A ternary operation step.</returns>
    public static MathBlockBatchStep Ternary(string operationIdentity, int firstOperand, int secondOperand, int thirdOperand)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(firstOperand);
        ArgumentOutOfRangeException.ThrowIfNegative(secondOperand);
        ArgumentOutOfRangeException.ThrowIfNegative(thirdOperand);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, firstOperand, secondOperand, thirdOperand, 0, 0f, 0f);
    }

    /// <summary>Creates a single-series trailing-window operation step.</summary>
    /// <param name="operationIdentity">The canonical MathBlocks window operation identity.</param>
    /// <param name="operand">The earlier step index providing the input series.</param>
    /// <param name="windowWidth">The positive window width in rows.</param>
    /// <returns>A unary window operation step.</returns>
    public static MathBlockBatchStep WindowUnary(string operationIdentity, int operand, int windowWidth)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(operand);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(windowWidth);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, operand, UnusedIndex, UnusedIndex, windowWidth, 0f, 0f);
    }

    /// <summary>Creates a single-series trailing-window operation step with one scalar parameter (such as quantile probability or autocorrelation lag).</summary>
    /// <param name="operationIdentity">The canonical MathBlocks window operation identity.</param>
    /// <param name="operand">The earlier step index providing the input series.</param>
    /// <param name="windowWidth">The positive window width in rows.</param>
    /// <param name="parameter">The scalar parameter.</param>
    /// <returns>A parameterized unary window operation step.</returns>
    public static MathBlockBatchStep WindowUnaryWithScalar(string operationIdentity, int operand, int windowWidth, float parameter)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(operand);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(windowWidth);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, operand, UnusedIndex, UnusedIndex, windowWidth, parameter, 0f);
    }

    /// <summary>Creates a single-series trailing-window operation step with two scalar/Boolean parameters (such as <c>window.path.first-passage-index@1</c>).</summary>
    /// <param name="operationIdentity">The canonical MathBlocks window operation identity.</param>
    /// <param name="operand">The earlier step index providing the input series.</param>
    /// <param name="windowWidth">The positive window width in rows.</param>
    /// <param name="firstParameter">The primary scalar parameter.</param>
    /// <param name="secondParameter">The secondary scalar or Boolean parameter.</param>
    /// <returns>A dual-parameter unary window operation step.</returns>
    public static MathBlockBatchStep WindowUnaryWithTwoScalars(
        string operationIdentity,
        int operand,
        int windowWidth,
        float firstParameter,
        float secondParameter)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(operand);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(windowWidth);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, operand, UnusedIndex, UnusedIndex, windowWidth, firstParameter, secondParameter);
    }

    /// <summary>Creates a paired two-series trailing-window operation step (such as Pearson correlation or linear slope).</summary>
    /// <param name="operationIdentity">The canonical MathBlocks window operation identity.</param>
    /// <param name="firstOperand">The earlier step index providing the first series.</param>
    /// <param name="secondOperand">The earlier step index providing the second series.</param>
    /// <param name="windowWidth">The positive window width in rows.</param>
    /// <returns>A binary window operation step.</returns>
    public static MathBlockBatchStep WindowBinary(string operationIdentity, int firstOperand, int secondOperand, int windowWidth)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        ArgumentOutOfRangeException.ThrowIfNegative(firstOperand);
        ArgumentOutOfRangeException.ThrowIfNegative(secondOperand);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(windowWidth);
        return new(MathBlockBatchStepKind.Operation, UnusedIndex, 0, operationIdentity, firstOperand, secondOperand, UnusedIndex, windowWidth, 0f, 0f);
    }
}
