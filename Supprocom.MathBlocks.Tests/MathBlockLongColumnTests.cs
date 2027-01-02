using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The Gini coefficient, the energy distance and the distance correlation of long columns, against references in double.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockLongColumnTests
{
    private const double Tolerance = 1e-5;
    private const string Gini = "inequality.gini-coefficient@1";
    private const string Energy = "transport.energy-distance@1";
    private const string Correlation = "statistics.distance-correlation@1";

    private static readonly MathBlockOperation GiniOperation = MathBlockCatalog.Standard.Get("inequality.gini-coefficient");
    private static readonly MathBlockOperation EnergyOperation = MathBlockCatalog.Standard.Get("transport.energy-distance");
    private static readonly MathBlockOperation CorrelationOperation = MathBlockCatalog.Standard.Get("statistics.distance-correlation");

    private static MathBlockValue GiniValue(float[] x) =>
        GiniOperation.Evaluate(MathBlockValue.Vector(x));

    private static MathBlockValue EnergyValue(float[] x, float[] y) =>
        EnergyOperation.Evaluate(MathBlockValue.Vector(x), MathBlockValue.Vector(y));

    private static MathBlockValue CorrelationValue(float[] x, float[] y) =>
        CorrelationOperation.Evaluate(MathBlockValue.Vector(x), MathBlockValue.Vector(y));

    /// <summary>The shapes of the skewed columns.</summary>
    public enum Shape
    {
        /// <summary>Normal numbers.</summary>
        Normal,

        /// <summary>Normal numbers with one value of 1,000.</summary>
        NormalWithOutlier,

        /// <summary>Log-normal volumes.</summary>
        LogNormal,

        /// <summary>Log-normal volumes with one value 100 times the largest.</summary>
        LogNormalWithOutlier
    }

    /// <summary>Verifies the three operations on a pseudo-random column against the n log n formulas in double.</summary>
    [Theory]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(1000)]
    [InlineData(4096)]
    [InlineData(8192)]
    [InlineData(16384)]
    [InlineData(50000)]
    [InlineData(100000)]
    public void LongColumnsMatchTheDoubleReference(int rows)
    {
        var (x, y) = Columns(rows);

        Close(GiniReference(x), GiniValue(x).AsScalar());
        Close(EnergyReference(x, y), EnergyValue(x, y).AsScalar());
        Close(CorrelationReference(x, y), CorrelationValue(x, y).AsScalar());
    }

    /// <summary>Verifies the Gini coefficient of columns whose sum, or row count times sum, does not fit a single, and of tiny values.</summary>
    [Theory]
    [InlineData(5e37f, 4)]
    [InlineData(2e37f, 100)]
    [InlineData(1e34f, 10000)]
    [InlineData(4e-38f, 4)]
    public void GiniOfVeryLargeAndVerySmallValues(float largest, int rows)
    {
        var x = Linear(largest, rows);

        Close(GiniReference(x), GiniValue(x).AsScalar());
    }

    /// <summary>Verifies the distance correlation of skewed columns, where the range is far wider than most values.</summary>
    [Theory]
    [InlineData(Shape.Normal, 16384)]
    [InlineData(Shape.Normal, 100000)]
    [InlineData(Shape.Normal, 1000000)]
    [InlineData(Shape.NormalWithOutlier, 16384)]
    [InlineData(Shape.NormalWithOutlier, 100000)]
    [InlineData(Shape.NormalWithOutlier, 1000000)]
    [InlineData(Shape.LogNormal, 16384)]
    [InlineData(Shape.LogNormal, 100000)]
    [InlineData(Shape.LogNormal, 1000000)]
    [InlineData(Shape.LogNormalWithOutlier, 16384)]
    [InlineData(Shape.LogNormalWithOutlier, 100000)]
    [InlineData(Shape.LogNormalWithOutlier, 1000000)]
    public void CorrelationOfSkewedColumnsMatchesTheDoubleReference(Shape shape, int rows)
    {
        var (x, y) = Shaped(shape, rows);

        Close(CorrelationReference(x, y), CorrelationValue(x, y).AsScalar());
    }

    /// <summary>Verifies the device gives the CoreCLR bits on the distance correlation of log-normal columns.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData(Shape.LogNormal, 16384)]
    [InlineData(Shape.LogNormal, 100000)]
    [InlineData(Shape.LogNormal, 1000000)]
    [InlineData(Shape.LogNormalWithOutlier, 16384)]
    [InlineData(Shape.LogNormalWithOutlier, 100000)]
    [InlineData(Shape.LogNormalWithOutlier, 1000000)]
    public void CUDAMatchesCoreCLROnSkewedColumns(Shape shape, int rows)
    {
        var (x, y) = Shaped(shape, rows);

        AssertDeviceMatches(Correlation, x, y);
    }

    /// <summary>Verifies the three operations against the sums over all pairs, with and without ties.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ColumnsMatchTheSumsOverAllPairs(bool ties)
    {
        var (x, y) = ties ? Tied(1000) : Columns(1000);

        Close(GiniOverPairs(x), GiniValue(x).AsScalar());
        Close(EnergyOverPairs(x, y), EnergyValue(x, y).AsScalar());
        Close(EnergyOverPairs(x, y[..317]), EnergyValue(x, y[..317]).AsScalar());
        Close(CorrelationOverPairs(x, y), CorrelationValue(x, y).AsScalar());
        Close(CorrelationOverPairs(x, y), CorrelationReference(x, y));
    }

    /// <summary>Verifies constant columns and columns of one row.</summary>
    [Fact]
    public void ConstantColumnsAndOneRow()
    {
        var constant = Enumerable.Repeat(0.1f, 16384).ToArray();

        Assert.Equal(0f, GiniValue(constant).AsScalar());
        Assert.Equal(0f, EnergyValue(constant, constant).AsScalar());
        Assert.False(CorrelationValue(constant, constant).IsValid);
        Assert.Equal(0f, GiniValue([5f]).AsScalar());
        Assert.False(GiniValue([0f, 0f]).IsValid);
        Assert.Equal(2f, EnergyValue([1f], [3f]).AsScalar());
        Assert.False(CorrelationValue([1f], [3f]).IsValid);
    }

    /// <summary>Verifies a value that is not finite, at the first row and at a later one, is rejected and invalid inputs propagate as invalid.</summary>
    [Theory]
    [InlineData(float.NaN)]
    [InlineData(float.PositiveInfinity)]
    [InlineData(float.NegativeInfinity)]
    public void AValueThatIsNotFiniteGivesNaN(float value)
    {
        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([value]));
        foreach (var row in (int[])[0, 57])
        {
            var (x, y) = Columns(100);
            var broken = (float[])x.Clone();
            broken[row] = value;

            Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(broken));
            var invalid = MathBlockValue.Invalid(MathBlockType.Vector(length: broken.Length), "Non-finite value.");
            var validY = MathBlockValue.Vector(y);
            Assert.False(GiniOperation.Evaluate(invalid).IsValid);
            Assert.False(EnergyOperation.Evaluate(invalid, validY).IsValid);
            Assert.False(EnergyOperation.Evaluate(validY, invalid).IsValid);
            Assert.False(CorrelationOperation.Evaluate(invalid, validY).IsValid);
            Assert.False(CorrelationOperation.Evaluate(validY, invalid).IsValid);
        }
    }

    /// <summary>Verifies the device gives the CoreCLR bits on long columns.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(1000)]
    [InlineData(4096)]
    [InlineData(8192)]
    [InlineData(16384)]
    [InlineData(50000)]
    [InlineData(100000)]
    public void CUDAMatchesCoreCLROnLongColumns(int rows)
    {
        var (x, y) = Columns(rows);

        AssertDeviceMatches(Gini, x);
        AssertDeviceMatches(Energy, x, y);
        AssertDeviceMatches(Correlation, x, y);
    }

    /// <summary>Verifies the device gives the CoreCLR bits on the Gini coefficient of very large and very small values.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData(5e37f, 4)]
    [InlineData(2e37f, 100)]
    [InlineData(1e34f, 10000)]
    [InlineData(4e-38f, 4)]
    public void CUDAMatchesCoreCLROnVeryLargeAndVerySmallValues(float largest, int rows) =>
        AssertDeviceMatches(Gini, Linear(largest, rows));

    /// <summary>Verifies the device and CoreCLR on ties, constant columns, one row and values that are not finite.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLROnEdgeColumns()
    {
        var (x, y) = Tied(1000);
        var constant = Enumerable.Repeat(0.1f, 1000).ToArray();
        float[] zeros = [0f, -0f, 0f, -0f];

        AssertDeviceMatches(Gini, x);
        AssertDeviceMatches(Energy, x, y[..317]);
        AssertDeviceMatches(Correlation, x, y);
        foreach (var column in (float[][])[constant, zeros, [5f], [0f]])
        {
            AssertDeviceMatches(Gini, column);
            AssertDeviceMatches(Energy, column, column);
            AssertDeviceMatches(Correlation, column, column);
        }

        foreach (var value in (float[])[float.NaN, float.PositiveInfinity, float.NegativeInfinity])
        {
            var broken = (float[])x.Clone();
            broken[57] = value;
            AssertDeviceMatches(Gini, broken);
            AssertDeviceMatches(Energy, y, broken);
            AssertDeviceMatches(Correlation, broken, y);
        }
    }

    private static void AssertDeviceMatches(string identity, params float[][] columns)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, [.. columns.Select(column => MathBlockValue.Vector(column))]);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, inputs);
        var coreclr = program.Evaluate(inputs)["result"];
        var cuda = compiled.Execute(inputs)["result"];

        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda), $"{identity} with {columns[0].Length} rows differs.");
    }

    private static void Close(double expected, double actual) =>
        Assert.True(Math.Abs(actual - expected) <= Tolerance * Math.Abs(expected), $"Expected {expected:R}, got {actual:R}.");

    // A fixed pseudo-random column in [0, 10) and one that depends on it.
    private static (float[] X, float[] Y) Columns(int rows)
    {
        var state = 12345UL;
        double Next()
        {
            state = unchecked((state * 6364136223846793005UL) + 1442695040888963407UL);
            return (state >> 40) / 16777216.0;
        }

        var x = new float[rows];
        var y = new float[rows];
        for (var row = 0; row < rows; row++)
        {
            x[row] = (float)(Next() * 10);
            y[row] = (float)((x[row] * 0.5) + (Next() * 3));
        }

        return (x, y);
    }

    // rows values in equal steps from a quarter of largest to largest.
    private static float[] Linear(float largest, int rows) =>
        [.. Enumerable.Range(0, rows).Select(row => (float)(largest * (0.25 + (0.75 * row / (rows - 1)))))];

    // A fixed pseudo-random column of the shape and one that depends on it; the one large value is in the first column only.
    private static (float[] X, float[] Y) Shaped(Shape shape, int rows)
    {
        var state = 12345UL;
        double Next()
        {
            state = unchecked((state * 6364136223846793005UL) + 1442695040888963407UL);
            return (state >> 11) / 9007199254740992.0;
        }

        double Normal() => Math.Sqrt(-2 * Math.Log(1 - Next())) * Math.Cos(2 * Math.PI * Next());
        var volumes = shape is Shape.LogNormal or Shape.LogNormalWithOutlier;
        var x = new float[rows];
        var y = new float[rows];
        for (var row = 0; row < rows; row++)
        {
            var first = Normal();
            var second = (0.5 * first) + Normal();
            x[row] = (float)(volumes ? Math.Exp(10 + (1.5 * first)) : first);
            y[row] = (float)(volumes ? Math.Exp(10 + (1.5 * second)) : second);
        }

        if (shape == Shape.NormalWithOutlier)
            x[7] = 1000f;
        if (shape == Shape.LogNormalWithOutlier)
            x[7] = 100f * x.Max();
        return (x, y);
    }

    // The same columns rounded down to whole numbers.
    private static (float[] X, float[] Y) Tied(int rows)
    {
        var (x, y) = Columns(rows);
        return ([.. x.Select(MathF.Floor)], [.. y.Select(MathF.Floor)]);
    }

    private static double[] Sorted(float[] values)
    {
        var sorted = Array.ConvertAll(values, value => (double)value);
        Array.Sort(sorted);
        return sorted;
    }

    private static double GiniReference(float[] x)
    {
        var sorted = Sorted(x);
        var sum = 0.0;
        for (var index = 0; index < sorted.Length; index++)
            sum += ((2.0 * index) - sorted.Length + 1) * sorted[index];
        return sum / (sorted.Length * sorted.Sum());
    }

    private static double MeanDistance(float[] left, float[] right)
    {
        var sum = 0.0;
        foreach (var first in left)
            foreach (var second in right)
                sum += Math.Abs((double)first - second);
        return sum / ((double)left.Length * right.Length);
    }

    private static double GiniOverPairs(float[] x) => MeanDistance(x, x) / (2 * x.Average(value => (double)value));

    private static double EnergyOverPairs(float[] x, float[] y) =>
        Math.Sqrt((2 * MeanDistance(x, y)) - MeanDistance(x, x) - MeanDistance(y, y));

    // The root of the integral of 2 (F - G)^2 over the merged values.
    private static double EnergyReference(float[] x, float[] y)
    {
        var left = Sorted(x);
        var right = Sorted(y);
        double[] merged = [.. left, .. right];
        Array.Sort(merged);
        var sum = 0.0;
        var leftRows = 0;
        var rightRows = 0;
        for (var index = 0; index + 1 < merged.Length; index++)
        {
            while (leftRows < left.Length && left[leftRows] <= merged[index])
                leftRows++;
            while (rightRows < right.Length && right[rightRows] <= merged[index])
                rightRows++;
            var difference = ((double)leftRows / left.Length) - ((double)rightRows / right.Length);
            sum += difference * difference * (merged[index + 1] - merged[index]);
        }

        return Math.Sqrt(2 * sum);
    }

    // The doubly centred moment of two distance matrices from the sum over all pairs of their products and their row sums.
    private static double Moment(double products, double[] first, double[] second)
    {
        double rows = first.Length;
        var mixed = first.Zip(second, (a, b) => a * b).Sum();
        return (products / (rows * rows)) - (2 * mixed / (rows * rows * rows)) +
               (first.Sum() * second.Sum() / (rows * rows * rows * rows));
    }

    private static double CorrelationOverPairs(float[] x, float[] y)
    {
        var a = new double[x.Length];
        var b = new double[x.Length];
        double ab = 0, aa = 0, bb = 0;
        for (var row = 0; row < x.Length; row++)
        {
            for (var other = 0; other < x.Length; other++)
            {
                var dx = Math.Abs((double)x[row] - x[other]);
                var dy = Math.Abs((double)y[row] - y[other]);
                a[row] += dx;
                b[row] += dy;
                ab += dx * dy;
                aa += dx * dx;
                bb += dy * dy;
            }
        }

        return Math.Sqrt(Moment(ab, a, b) / Math.Sqrt(Moment(aa, a, a) * Moment(bb, b, b)));
    }

    // The distances of each row to all rows, from the sorted column and its running sums.
    private static double[] RowSums(double[] values)
    {
        var sorted = (double[])values.Clone();
        Array.Sort(sorted);
        var before = new double[sorted.Length + 1];
        for (var index = 0; index < sorted.Length; index++)
            before[index + 1] = before[index] + sorted[index];
        var total = before[sorted.Length];
        return Array.ConvertAll(values, value =>
        {
            var found = Array.BinarySearch(sorted, value);
            return (value * found) - before[found] + (total - before[found]) - (value * (sorted.Length - found));
        });
    }

    // The n log n form: the sum of dx dy over the pairs comes from a walk in the order of x with trees over the ranks of y
    // that hold the count and the sums of x, y and x y of the rows walked.
    private static double CorrelationReference(float[] first, float[] second)
    {
        var rows = first.Length;
        var firstMean = first.Average(value => (double)value);
        var secondMean = second.Average(value => (double)value);
        var x = Array.ConvertAll(first, value => value - firstMean);
        var y = Array.ConvertAll(second, value => value - secondMean);
        var ranks = (double[])y.Clone();
        Array.Sort(ranks);
        var order = Enumerable.Range(0, rows).OrderBy(row => x[row]).ToArray();
        var trees = new double[4, rows + 1];
        var totals = new double[4];
        var pairs = 0.0;
        var below = new double[4];
        foreach (var row in order)
        {
            var rank = Array.BinarySearch(ranks, y[row]) + 1;
            Array.Clear(below);
            for (var node = rank; node > 0; node &= node - 1)
                for (var part = 0; part < 4; part++)
                    below[part] += trees[part, node];
            // The rows at or below in y count as they are, those above with the sign turned.
            var count = (2 * below[0]) - totals[0];
            var sumX = (2 * below[1]) - totals[1];
            var sumY = (2 * below[2]) - totals[2];
            var sumXY = (2 * below[3]) - totals[3];
            pairs += (count * x[row] * y[row]) - (x[row] * sumY) - (y[row] * sumX) + sumXY;
            double[] added = [1, x[row], y[row], x[row] * y[row]];
            for (var part = 0; part < 4; part++)
            {
                for (var node = rank; node <= rows; node += node & -node)
                    trees[part, node] += added[part];
                totals[part] += added[part];
            }
        }

        var a = RowSums(x);
        var b = RowSums(y);
        var xx = (2.0 * rows * x.Sum(value => value * value)) - (2 * x.Sum() * x.Sum());
        var yy = (2.0 * rows * y.Sum(value => value * value)) - (2 * y.Sum() * y.Sum());
        return Math.Sqrt(Moment(2 * pairs, a, b) / Math.Sqrt(Moment(xx, a, a) * Moment(yy, b, b)));
    }
}
