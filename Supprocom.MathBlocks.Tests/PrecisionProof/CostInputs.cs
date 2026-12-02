namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Builds the class matrix of the cost matrix and the program inputs of one operation over one class.</summary>
internal static class CostInputs
{
    /// <summary>The fill of the elementwise form: the value of a row whose result is not valid.</summary>
    internal const float Fill = Proof.RowFunctionHarness.Fill;

    /// <summary>
    /// Builds the classes of a precision at a size: the eight classes of the Single proof matrix (typical, counts, extreme, near overflow, subnormal, invalid, domain edge and mixed, the mixed one
    /// holding all seven base classes in every 32-row warp), for Double also the Double-only classes (binary64 subnormals, beyond float range, halfway cases and their mix), and the Real class when columns are given.
    /// </summary>
    internal static List<CostInputSet> Classes(MathBlockPrecision precision, int rows, RealColumns? real)
    {
        var sets = new List<CostInputSet>();
        var floats = Proof.ProofSets.ForRows(rows, includeReal: false);
        for (var index = 0; index < floats.Length; index++)
            sets.Add(new CostInputSet(floats[index].Name, Widen(floats[index].First), Widen(floats[index].Second)));
        if (precision == MathBlockPrecision.Double)
        {
            var names = new List<string>(CostDoubleClasses.Names) { CostDoubleClasses.Mixed };
            for (var index = 0; index < names.Count; index++)
                sets.Add(new CostInputSet(names[index], CostDoubleClasses.Series(names[index], rows, 600 + index, 0), CostDoubleClasses.Series(names[index], rows, 700 + index, 1)));
        }

        if (real is not null)
            sets.Add(new CostInputSet("Real", Tile(real.Close, rows, 0), Tile(real.Volume, rows, 1)));
        return sets;
    }

    /// <summary>Builds the inputs of <c>elementwise.&lt;source&gt;</c> over a class: the operand vectors of the operation's arity, then the fill.</summary>
    internal static MathBlockValue[] FormInputs(int arity, MathBlockPrecision precision, CostInputSet set)
    {
        var inputs = new MathBlockValue[arity + 1];
        inputs[0] = Vector(precision, set.First);
        if (arity > 1)
            inputs[1] = Vector(precision, set.Second);
        for (var extra = 2; extra < arity; extra++)
            inputs[extra] = Vector(precision, set.First);
        inputs[arity] = precision == MathBlockPrecision.Double ? MathBlockValue.Scalar((double)Fill) : MathBlockValue.Scalar(Fill);
        return inputs;
    }

    private static MathBlockValue Vector(MathBlockPrecision precision, double[] values)
    {
        if (precision == MathBlockPrecision.Double)
            return MathBlockValue.DoubleVector(values);
        var narrowed = new float[values.Length];
        for (var index = 0; index < narrowed.Length; index++)
            narrowed[index] = (float)values[index];
        return MathBlockValue.Vector(narrowed);
    }

    private static double[] Widen(float[] values)
    {
        var wide = new double[values.Length];
        for (var index = 0; index < wide.Length; index++)
            wide[index] = values[index];
        return wide;
    }

    private static double[] Tile(double[] source, int count, int shift)
    {
        var tiled = new double[count];
        for (var row = 0; row < count; row++)
            tiled[row] = source[(row + shift) % source.Length];
        return tiled;
    }
}
