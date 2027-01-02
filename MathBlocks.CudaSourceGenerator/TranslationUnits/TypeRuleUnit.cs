#pragma warning disable CS0078, CS0649

// The output-type rules of the row-causal operations. This one file, free of any CSharp2CUDA type, is compiled twice:
// into Supprocom.MathBlocks, where the host resolver calls it directly, and by MathBlocks.CudaSourceGenerator, which
// emits it as the CUDA module Supprocom.MathBlocks.Cuda.MathBlockCudaTypeRuleModule. Both therefore run the same
// statements over the same int32 layout. It uses only ints, longs, pointers and the struct below. The generator also
// compiles TypeRuleDeviceUnit.cs, the one entry point that carries the CSharp2CUDA attributes, so the shipped assembly
// holds none of them; the helpers below are ordinary static methods that the transpiler reaches from that entry point.
//
// A signature row is the int sequence: rule, P, parameters[P], N, then N operand triples (accepted kind mask,
// unit constraint, constant-slot flag). The unit constraint is -1 for any unit, -2 for dimensionless and k (an
// earlier operand index) for the unit of operand k. Kinds are MathBlockValueKind values below 32, so a kind mask is
// an int. A resolved type of kind -1 is invalid.
//
// Rule 1 (Composed) parameters: outputKind (a kind above 0, or -k for the kind of operand k), shapeMode,
// shapeA, shapeB, unitMode, unitA, unitB, exponentNumerator, exponentDenominator.
//   shapeMode 0: rows and columns unknown. 1: copy operand shapeA. 3: rows of operand shapeA, columns unknown.
//   2, 4 and 7 merge operands: those whose bits are set in the mask shapeA must agree on rows and on columns wherever
//   they know them, and the output takes the first known rows and columns among those in the mask shapeB (shapeA when
//   shapeB is 0); 2 keeps rows and columns, 4 keeps the rows, 7 keeps neither (a check only).
//   5: rows of shapeA plus rows of shapeB when both are known, failing when the sum leaves int32. 6: rows of shapeA
//   plus the constant shapeB (an integer, not an operand index) when known, failing when the sum leaves int32; 9 is
//   6 with wrap-around. 8: rows of shapeA minus one, and at least one.
//   unitMode 0: dimensionless. 1: unit of unitA. 2: unit of unitA to the exponent. 3: unit of unitA times unit of
//   unitB. 4: unit of unitA divided by unit of unitB.
// Rule 2 (ElementwiseForm) parameters: validityFlag, then the embedded row of the lifted scalar operation.
// Rule 3 (WindowForm) parameters: validityFlag, lastRowFlag, seriesMask, then the embedded row of the lifted operation.
// Rule 4 (MaskedWindowForm) parameters are rule 3's. Its inputs are the series, the presence (a Boolean vector), the source parameters,
// the width, the maximum missing (a dimensionless scalar) and, for the form, the fill.
internal static unsafe class MathBlockTypeRuleModule
{
    public struct MathBlockDeviceType
    {
        public int kind;
        public int rows;
        public int columns;
        public int unit_numerator0;
        public int unit_numerator1;
        public int unit_numerator2;
        public int unit_numerator3;
        public int unit_denominator0;
        public int unit_denominator1;
        public int unit_denominator2;
        public int unit_denominator3;
    }

    // A unit has four base dimensions, held as four fields that are told apart by position.
    private enum UnitDimension
    {
        Second = 1,
        Third = 2,
        Count = 4
    }

    // A shape of one row less keeps at least one row.
    private enum MinimumRowRule
    {
        LeastRows = 1
    }

    // Status codes the generated device type rules return; host and device read the same numbers.
    private enum TypeRuleStatus
    {
        StatusOk = 0,
        StatusArity = 1,
        StatusKind = 2,
        StatusDimensionless = 3,
        StatusUnit = 4,
        StatusShape = 5,
        StatusOverflow = 6,
        StatusRule = 7
    }

    // Signature rule numbers: the values of MathBlockTypeRuleKind.
    private const int RuleComposed = 1;
    private const int RuleElementwiseForm = 2;
    private const int RuleWindowForm = 3;
    private const int RuleMaskedWindowForm = 4;

    // MathBlockValueKind values the rules test or assign, the kind of an unresolved type, and the mask width.
    private enum DeviceValueKind
    {
        KindInvalid = -1,
        KindScalar = 1,
        KindVector = 4,
        KindBooleanVector = 11,
        KindMaskLimit = 31
    }

    // The unit constraint that asks for a dimensionless operand.
    private const int ConstraintDimensionless = -2;

    // How a row sees its inputs: unchanged, a vector as its element (elementwise lift), or a series without its length.
    private const int InputUnchanged = 0;
    private const int InputElement = 1;
    private const int InputSeries = 2;

    // Sentinel indicating no presence slot is skipped when indexing inputs.
    private enum SkippedInputSentinel
    {
        None = -1
    }

    // Shape mode numbers of a composed rule; the host writes them and the device reads them.
    private enum ComposedShapeMode
    {
        Copy = 1,
        Merge = 2,
        RowsOf = 3,
        MergeRows = 4,
        RowsSum = 5,
        RowsPlus = 6,
        MergeCheck = 7,
        RowsMinusOne = 8,
        RowsPlusWrapping = 9
    }

    // Unit mode numbers of a composed rule; the host writes them and the device reads them.
    private enum ComposedUnitMode
    {
        None = 0,
        CopyOf = 1,
        Power = 2,
        Product = 3,
        Quotient = 4
    }

    private static long GreatestCommonDivisor(long left, long right)
    {
        if (left < 0)
            left = -left;
        if (right < 0)
            right = -right;
        if (left == 0)
        {
            if (right == 0)
                return 1;
            return right;
        }
        while (right != 0)
        {
            long next = left % right;
            left = right;
            right = next;
        }
        return left;
    }

    private static int UnitNumerator(MathBlockDeviceType* value, int dimension)
    {
        if (dimension == 0)
            return value->unit_numerator0;
        if (dimension == (int)UnitDimension.Second)
            return value->unit_numerator1;
        if (dimension == (int)UnitDimension.Third)
            return value->unit_numerator2;
        return value->unit_numerator3;
    }

    private static int UnitDenominator(MathBlockDeviceType* value, int dimension)
    {
        if (dimension == 0)
            return value->unit_denominator0;
        if (dimension == (int)UnitDimension.Second)
            return value->unit_denominator1;
        if (dimension == (int)UnitDimension.Third)
            return value->unit_denominator2;
        return value->unit_denominator3;
    }

    private static void SetUnit(MathBlockDeviceType* value, int dimension, int numerator, int denominator)
    {
        if (dimension == 0)
        {
            value->unit_numerator0 = numerator;
            value->unit_denominator0 = denominator;
        }
        else if (dimension == (int)UnitDimension.Second)
        {
            value->unit_numerator1 = numerator;
            value->unit_denominator1 = denominator;
        }
        else if (dimension == (int)UnitDimension.Third)
        {
            value->unit_numerator2 = numerator;
            value->unit_denominator2 = denominator;
        }
        else
        {
            value->unit_numerator3 = numerator;
            value->unit_denominator3 = denominator;
        }
    }

    // MathRational.CreateChecked: reduce, move the sign to the numerator, reject a result outside int32.
    private static int SetUnitChecked(MathBlockDeviceType* value, int dimension, long numerator, long denominator)
    {
        long divisor = GreatestCommonDivisor(numerator, denominator);
        numerator /= divisor;
        denominator /= divisor;
        if (denominator < 0)
        {
            numerator = -numerator;
            denominator = -denominator;
        }
        if (numerator < int.MinValue || numerator > int.MaxValue || denominator <= 0 || denominator > int.MaxValue)
        {
            Supprocom.MathBlocks.MathBlockTrace.RecordBranch(372);
            return 0;
        }
        if (numerator == 0)
            denominator = 1;
        SetUnit(value, dimension, (int)numerator, (int)denominator);
        return 1;
    }

    private static void Clear(MathBlockDeviceType* value, int kind)
    {
        value->kind = kind;
        value->rows = 0;
        value->columns = 0;
        for (int dimension = 0; dimension < (int)UnitDimension.Count; dimension++)
            SetUnit(value, dimension, 0, 1);
    }

    private static void CopyUnit(MathBlockDeviceType* source, MathBlockDeviceType* target)
    {
        for (int dimension = 0; dimension < (int)UnitDimension.Count; dimension++)
            SetUnit(target, dimension, UnitNumerator(source, dimension), UnitDenominator(source, dimension));
    }

    private static bool UnitsEqual(MathBlockDeviceType* left, MathBlockDeviceType* right)
    {
        for (int dimension = 0; dimension < (int)UnitDimension.Count; dimension++)
        {
            if (UnitNumerator(left, dimension) != UnitNumerator(right, dimension) ||
                UnitDenominator(left, dimension) != UnitDenominator(right, dimension))
                return false;
        }
        return true;
    }

    private static bool IsDimensionless(MathBlockDeviceType* value)
    {
        for (int dimension = 0; dimension < (int)UnitDimension.Count; dimension++)
        {
            if (UnitNumerator(value, dimension) != 0)
                return false;
        }
        return true;
    }

    // Writes left^leftSign * right^rightSign * exponent into target, dimension by dimension, where the right
    // operand may be absent (a null pointer) and the exponent is exponentNumerator / exponentDenominator. Each
    // dimension is the exact checked rational sum, as the host MathRational operators compute it.
    private static int CombineUnit(
        MathBlockDeviceType* left,
        MathBlockDeviceType* right,
        int rightSign,
        int exponentNumerator,
        int exponentDenominator,
        MathBlockDeviceType* target)
    {
        for (int dimension = 0; dimension < (int)UnitDimension.Count; dimension++)
        {
            long numerator = UnitNumerator(left, dimension);
            long denominator = UnitDenominator(left, dimension);
            if (right != null)
            {
                long rightNumerator = UnitNumerator(right, dimension);
                long rightDenominator = UnitDenominator(right, dimension);
                long sum = numerator * rightDenominator + rightSign * rightNumerator * denominator;
                long product = denominator * rightDenominator;
                if (SetUnitChecked(target, dimension, sum, product) == 0)
                    return 0;
                numerator = UnitNumerator(target, dimension);
                denominator = UnitDenominator(target, dimension);
            }
            if (SetUnitChecked(target, dimension, numerator * exponentNumerator, denominator * exponentDenominator) == 0)
                return 0;
        }
        return 1;
    }

    // Maps a logical operand index to its position in inputs, skipping the presence slot of a masked window form.
    private static int InputIndex(int index, int skipIndex)
    {
        if (skipIndex >= 0 && index >= skipIndex)
            return index + 1;
        return index;
    }

    // The input i as the operation under resolution sees it: unchanged (mode 0), a vector as the scalar of its unit
    // (mode 1, the elementwise lift), or a series input as the unit-carrying type without a length (mode 2).
    private static MathBlockDeviceType Input(
        MathBlockDeviceType* inputs,
        int index,
        int mode,
        int seriesMask,
        int skipIndex)
    {
        MathBlockDeviceType value = inputs[InputIndex(index, skipIndex)];
        if (mode == InputElement && value.kind == (int)DeviceValueKind.KindVector)
        {
            value.kind = (int)DeviceValueKind.KindScalar;
            value.rows = 0;
            value.columns = 0;
        }
        else if (mode == InputSeries && ((seriesMask >> index) & 1) != 0)
        {
            value.rows = 0;
            value.columns = 0;
        }
        return value;
    }

    // The common checks of a row: operand count, accepted kinds and unit constraints.
    private static int CheckOperands(
        int* row,
        int start,
        MathBlockDeviceType* inputs,
        int count,
        int mode,
        int seriesMask,
        int skipIndex)
    {
        int operandStart = start + 2 + row[start + 1];
        if (row[operandStart] != count)
            return (int)TypeRuleStatus.StatusArity;
        for (int index = 0; index < count; index++)
        {
            MathBlockDeviceType input = Input(inputs, index, mode, seriesMask, skipIndex);
            int kind = input.kind;
            int mask = row[operandStart + 1 + index * 3];
            int constraint = row[operandStart + 2 + index * 3];
            if (kind < (int)DeviceValueKind.KindScalar || kind > (int)DeviceValueKind.KindMaskLimit || ((mask >> kind) & 1) == 0)
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordBranch(371);
                return (int)TypeRuleStatus.StatusKind;
            }
            if (constraint == ConstraintDimensionless)
            {
                if (!IsDimensionless(&input))
                    return (int)TypeRuleStatus.StatusDimensionless;
            }
            else if (constraint >= 0)
            {
                MathBlockDeviceType other = Input(inputs, constraint, mode, seriesMask, skipIndex);
                if (!UnitsEqual(&input, &other))
                    return (int)TypeRuleStatus.StatusUnit;
            }
        }
        return (int)TypeRuleStatus.StatusOk;
    }

    // The operands named by checkMask must agree on their rows, and on their columns, wherever they know them. The
    // output takes the first known rows and the first known columns among the operands named by outputMask, or by
    // checkMask when outputMask is 0.
    private static int MergeShape(
        MathBlockDeviceType* inputs,
        int checkMask,
        int outputMask,
        int mode,
        int seriesMask,
        int count,
        int skipIndex,
        MathBlockDeviceType* output)
    {
        if (outputMask == 0)
            outputMask = checkMask;
        int rows = 0;
        int columns = 0;
        int outputRows = 0;
        int outputColumns = 0;
        for (int index = 0; index < count; index++)
        {
            if (((checkMask >> index) & 1) == 0)
                continue;
            MathBlockDeviceType input = Input(inputs, index, mode, seriesMask, skipIndex);
            if (input.rows != 0)
            {
                if (rows != 0 && rows != input.rows)
                    return (int)TypeRuleStatus.StatusShape;
                rows = input.rows;
            }
            if (input.columns != 0)
            {
                if (columns != 0 && columns != input.columns)
                    return (int)TypeRuleStatus.StatusShape;
                columns = input.columns;
            }
            if (((outputMask >> index) & 1) != 0)
            {
                if (outputRows == 0)
                    outputRows = input.rows;
                if (outputColumns == 0)
                    outputColumns = input.columns;
            }
        }
        output->rows = outputRows;
        output->columns = outputColumns;
        return (int)TypeRuleStatus.StatusOk;
    }

    // Resolves a rule-1 row.
    private static int Composed(
        int* row,
        int start,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output,
        int mode,
        int seriesMask,
        int skipIndex)
    {
        int p = start + 2;
        int outputKind = row[p + 0];
        if (outputKind <= 0)
            outputKind = Input(inputs, -outputKind, mode, seriesMask, skipIndex).kind;
        Clear(output, outputKind);

        int shapeMode = row[p + 1];
        if (shapeMode == (int)ComposedShapeMode.Merge || shapeMode == (int)ComposedShapeMode.MergeRows || shapeMode == (int)ComposedShapeMode.MergeCheck)
        {
            int merged = MergeShape(inputs, row[p + 2], row[p + 3], mode, seriesMask, count, skipIndex, output);
            if (merged != (int)TypeRuleStatus.StatusOk)
                return merged;
            if (shapeMode == (int)ComposedShapeMode.MergeRows)
                output->columns = 0;
            else if (shapeMode == (int)ComposedShapeMode.MergeCheck)
            {
                output->rows = 0;
                output->columns = 0;
            }
        }
        else if (shapeMode >= (int)ComposedShapeMode.Copy)
        {
            MathBlockDeviceType shapeA = Input(inputs, row[p + 2], mode, seriesMask, skipIndex);
            if (shapeMode == (int)ComposedShapeMode.Copy)
            {
                output->rows = shapeA.rows;
                output->columns = shapeA.columns;
            }
            else if (shapeMode == (int)ComposedShapeMode.RowsOf)
            {
                output->rows = shapeA.rows;
            }
            else if (shapeMode == (int)ComposedShapeMode.RowsSum)
            {
                MathBlockDeviceType shapeB = Input(inputs, row[p + 3], mode, seriesMask, skipIndex);
                if (shapeA.rows > 0 && shapeB.rows > 0)
                {
                    long total = (long)shapeA.rows + shapeB.rows;
                    if (total > int.MaxValue)
                        return (int)TypeRuleStatus.StatusOverflow;
                    output->rows = (int)total;
                }
            }
            else if (shapeMode == (int)ComposedShapeMode.RowsPlus)
            {
                if (shapeA.rows > 0)
                {
                    long total = (long)shapeA.rows + row[p + 3];
                    if (total > int.MaxValue)
                        return (int)TypeRuleStatus.StatusOverflow;
                    output->rows = (int)total;
                }
            }
            else if (shapeMode == (int)ComposedShapeMode.RowsPlusWrapping)
            {
                if (shapeA.rows > 0)
                    output->rows = (int)((long)shapeA.rows + row[p + 3]);
            }
            else if (shapeMode == (int)ComposedShapeMode.RowsMinusOne)
            {
                if (shapeA.rows > (int)MinimumRowRule.LeastRows)
                {
                    output->rows = shapeA.rows - 1;
                }
                else
                {
                    Supprocom.MathBlocks.MathBlockTrace.RecordLimit(370, shapeA.rows, (int)MinimumRowRule.LeastRows);
                    output->rows = (int)MinimumRowRule.LeastRows;
                }
            }
        }

        int unitMode = row[p + 4];
        if (unitMode == (int)ComposedUnitMode.None)
            return (int)TypeRuleStatus.StatusOk;
        MathBlockDeviceType unitA = Input(inputs, row[p + 5], mode, seriesMask, skipIndex);
        MathBlockDeviceType unitB;
        Clear(&unitB, 0);
        if (unitMode == (int)ComposedUnitMode.Product || unitMode == (int)ComposedUnitMode.Quotient)
            unitB = Input(inputs, row[p + 6], mode, seriesMask, skipIndex);
        int combined = 1;
        if (unitMode == (int)ComposedUnitMode.CopyOf)
            CopyUnit(&unitA, output);
        else if (unitMode == (int)ComposedUnitMode.Power)
            combined = CombineUnit(&unitA, null, 1, row[p + 7], row[p + 8], output);
        else if (unitMode == (int)ComposedUnitMode.Product)
            combined = CombineUnit(&unitA, &unitB, 1, 1, 1, output);
        else if (unitMode == (int)ComposedUnitMode.Quotient)
            combined = CombineUnit(&unitA, &unitB, -1, 1, 1, output);
        if (combined == 0)
            return (int)TypeRuleStatus.StatusOverflow;
        return (int)TypeRuleStatus.StatusOk;
    }

    // Resolves a plain (non-lift) row against the inputs as seen under the mode.
    private static int Core(
        int* row,
        int start,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output,
        int mode,
        int seriesMask,
        int skipIndex)
    {
        int checkedOperands = CheckOperands(row, start, inputs, count, mode, seriesMask, skipIndex);
        if (checkedOperands != (int)TypeRuleStatus.StatusOk)
            return checkedOperands;
        if (row[start] == RuleComposed)
            return Composed(row, start, inputs, count, output, mode, seriesMask, skipIndex);
        return (int)TypeRuleStatus.StatusRule;
    }

    // The fill operand of a lift is a scalar of the unit of the lifted result.
    private static int LiftResult(
        MathBlockDeviceType* inputs,
        MathBlockDeviceType* sourceResult,
        int validity,
        int fillIndex,
        int rows,
        MathBlockDeviceType* output)
    {
        if (validity != 0)
        {
            Clear(output, (int)DeviceValueKind.KindBooleanVector);
            output->rows = rows;
            return (int)TypeRuleStatus.StatusOk;
        }
        MathBlockDeviceType fill = inputs[fillIndex];
        if (fill.kind != (int)DeviceValueKind.KindScalar)
            return (int)TypeRuleStatus.StatusKind;
        if (!UnitsEqual(&fill, sourceResult))
            return (int)TypeRuleStatus.StatusUnit;
        CopyUnit(sourceResult, output);
        output->kind = (int)DeviceValueKind.KindVector;
        output->rows = rows;
        output->columns = 0;
        return (int)TypeRuleStatus.StatusOk;
    }

    // Resolves a rule-2 row: the elementwise form of a scalar operation, or its validity sibling.
    private static int ElementwiseForm(
        int* row,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output)
    {
        int validity = row[2];
        int source = 3;
        int sourceArity = row[source + 2 + row[source + 1]];
        if (count != sourceArity + 1 - validity)
            return (int)TypeRuleStatus.StatusArity;
        int rows = 0;
        int vectors = 0;
        int consistent = 1;
        for (int index = 0; index < sourceArity; index++)
        {
            if (inputs[index].kind != (int)DeviceValueKind.KindVector)
                continue;
            vectors++;
            int length = inputs[index].rows;
            if (length > 0)
            {
                if (rows == 0)
                    rows = length;
                else if (rows != length)
                    consistent = 0;
            }
        }
        if (vectors == 0)
            return (int)TypeRuleStatus.StatusRule;
        if (consistent == 0)
            rows = 0;
        MathBlockDeviceType result;
        Clear(&result, 0);
        int status = Core(row, source, inputs, sourceArity, &result, InputElement, 0, (int)SkippedInputSentinel.None);
        if (status != (int)TypeRuleStatus.StatusOk)
            return status;
        if (result.kind != (int)DeviceValueKind.KindScalar)
            return (int)TypeRuleStatus.StatusKind;
        return LiftResult(inputs, &result, validity, sourceArity, rows, output);
    }

    // Resolves a rule-3 row: the trailing-window form of a series operation, or its validity sibling.
    private static int WindowForm(
        int* row,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output)
    {
        return WindowFormCore(row, inputs, count, output, (int)SkippedInputSentinel.None);
    }

    // Resolves a window form without mutating inputs; when skipIndex is non-negative, inputs carries a presence slot at
    // skipIndex and a maximum-missing slot at sourceArity + 2, with width at sourceArity + 1 and fill at sourceArity + 3.
    private static int WindowFormCore(
        int* row,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output,
        int skipIndex)
    {
        int validity = row[2];
        int lastRow = row[3];
        int seriesMask = row[4];
        int source = 5;
        int sourceArity = row[source + 2 + row[source + 1]];
        if (count != sourceArity + 2 - validity)
            return (int)TypeRuleStatus.StatusArity;
        int rows = 0;
        int consistent = 1;
        for (int index = 0; index < sourceArity; index++)
        {
            if (((seriesMask >> index) & 1) == 0)
            {
                Supprocom.MathBlocks.MathBlockTrace.RecordSkip(6);
                continue;
            }
            int physicalIndex = InputIndex(index, skipIndex);
            int kind = inputs[physicalIndex].kind;
            if (kind != (int)DeviceValueKind.KindVector && kind != (int)DeviceValueKind.KindBooleanVector)
                return (int)TypeRuleStatus.StatusKind;
            int length = inputs[physicalIndex].rows;
            if (length > 0)
            {
                if (rows == 0)
                    rows = length;
                else if (rows != length)
                    consistent = 0;
            }
        }
        if (skipIndex >= 0)
        {
            int presenceRows = inputs[skipIndex].rows;
            if (presenceRows > 0)
            {
                if (rows == 0)
                    rows = presenceRows;
                else if (rows != presenceRows)
                    consistent = 0;
            }
        }
        if (consistent == 0)
            rows = 0;
        MathBlockDeviceType result;
        Clear(&result, 0);
        int status = Core(row, source, inputs, sourceArity, &result, InputSeries, seriesMask, skipIndex);
        if (status != (int)TypeRuleStatus.StatusOk)
            return status;
        int expectedKind = (int)DeviceValueKind.KindScalar;
        if (lastRow != 0)
            expectedKind = (int)DeviceValueKind.KindVector;
        if (result.kind != expectedKind)
            return (int)TypeRuleStatus.StatusKind;
        int widthIndex = sourceArity;
        int fillIndex = sourceArity + 1;
        if (skipIndex >= 0)
        {
            widthIndex = sourceArity + 1;
            fillIndex = sourceArity + 3;
        }
        MathBlockDeviceType width = inputs[widthIndex];
        if (width.kind != (int)DeviceValueKind.KindScalar)
            return (int)TypeRuleStatus.StatusKind;
        if (!IsDimensionless(&width))
            return (int)TypeRuleStatus.StatusDimensionless;
        return LiftResult(inputs, &result, validity, fillIndex, rows, output);
    }

    // Resolves a rule-4 row: the masked trailing-window form of a series operation, or its validity sibling. It checks the presence and the
    // maximum missing, then resolves the result through WindowFormCore without modifying inputs.
    private static int MaskedWindowForm(
        int* row,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output)
    {
        int validity = row[2];
        int seriesMask = row[4];
        int source = 5;
        int sourceArity = row[source + 2 + row[source + 1]];
        if (count != sourceArity + 4 - validity)
            return (int)TypeRuleStatus.StatusArity;
        int seriesCount = 0;
        for (int index = 0; index < sourceArity; index++)
            seriesCount += (seriesMask >> index) & 1;
        MathBlockDeviceType presence = inputs[seriesCount];
        if (presence.kind != (int)DeviceValueKind.KindBooleanVector)
            return (int)TypeRuleStatus.StatusKind;
        MathBlockDeviceType missing = inputs[sourceArity + 2];
        if (missing.kind != (int)DeviceValueKind.KindScalar)
            return (int)TypeRuleStatus.StatusKind;
        if (!IsDimensionless(&missing))
            return (int)TypeRuleStatus.StatusDimensionless;
        return WindowFormCore(row, inputs, count - 2, output, seriesCount);
    }

    // Resolves a signature row and returns the status: 0 for a valid type, otherwise the first failing check.
    internal static int ResolveStatus(
        int* signature_row,
        MathBlockDeviceType* inputs,
        int count,
        MathBlockDeviceType* output)
    {
        int rule = signature_row[0];
        int status = (int)TypeRuleStatus.StatusRule;
        if (rule == RuleElementwiseForm)
            status = ElementwiseForm(signature_row, inputs, count, output);
        else if (rule == RuleWindowForm)
            status = WindowForm(signature_row, inputs, count, output);
        else if (rule == RuleMaskedWindowForm)
            status = MaskedWindowForm(signature_row, inputs, count, output);
        else
            status = Core(signature_row, 0, inputs, count, output, InputUnchanged, 0, (int)SkippedInputSentinel.None);
        if (status != (int)TypeRuleStatus.StatusOk)
            Clear(output, (int)DeviceValueKind.KindInvalid);
        return status;
    }
}
