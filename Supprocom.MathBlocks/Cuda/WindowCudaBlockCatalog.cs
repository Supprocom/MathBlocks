namespace Supprocom.MathBlocks.Cuda;

// The window.* forms and window-valid.* siblings run in one kernel that spreads rows across the grid. Opcode
// 2 * source + sibling, with source the index in the window source list (WindowMathBlocks), or 53 .. 58 for
// the window-accurate.* forms and window-accurate-valid.* siblings (sum, mean, population variance, sample variance,
// population and sample standard deviation); the source index selects the per-thread function and the scratch
// rule below, which mirrors mathblocks_window_scratch_count. The window-masked.* forms and window-masked-valid.* siblings
// (WindowMaskedMathBlocks.Sources, in that frozen order) take the opcodes 118 + 2 * index + sibling, so their source number
// opcode / 2 is 59 + index; they are the only entries with a source number of 59 or more. Their rows are one per thread, and
// their scratch is that of MaskedScratchDoubles and PackedScratchValues. Every rule for the sources 0 to
// 58 is unchanged.
internal static class WindowCudaBlockCatalog
{
    // Each thread's scratch slice is planned so that every slice of the grid fits this budget.
    internal const long ScratchBudgetBytes = 256L * 1024 * 1024;
    internal const int MaximumGridX = 65_535;

    // UGG override: UGG7001
    // Why: the source number of the first window-masked form (opcode 118) in the generated device table; the masked index is the source number minus this.
    internal const int FirstMaskedSource = 59;
    // UGG override: UGG7001
    // Why: the opcode of the first masked form in the generated device table.
    internal const int MaskedFirstOpcode = 118;

    // Source numbers (opcode / 2 in Features) that a rule below names.
    private const int DistanceCorrelation = 2;
    private const int InterquartileRange = 3;
    private const int KendallTauB = 4;
    private const int LinearIntercept = 5;
    private const int LinearRSquared = 6;
    private const int LinearSlope = 7;
    private const int MedianAbsoluteDeviation = 8;
    private const int PearsonCorrelation = 9;
    private const int PopulationCovariance = 10;
    private const int Pseudomedian = 15;
    private const int SampleCovariance = 18;
    private const int SpearmanCorrelation = 21;
    private const int RecurrenceRate = 30;
    private const int TheilSenSlope = 22;
    private const int WeightedMean = 23;
    private const int WeightedPopulationVariance = 24;
    private const int GiniImpurity = 38;
    private const int RawMoment = 16;
    private const int PowerVariation = 28;
    private const int ShannonEntropy = 35;
    private const int RenyiEntropy = 36;
    private const int TsallisEntropy = 37;
    private const int BinaryShannonEntropy = 39;
    private const int GeometricMean = 44;
    private const int Median = 47;
    private const int Quantile = 48;
    private const int Rank = 51;
    // UGG override: UGG7001
    // Why: the first window-accurate source number in the generated device table (opcode / 2 for window-accurate.sum@1).
    private const int AccurateSum = 53;
    private const int AccurateMean = 54;
    private const int AccuratePopulationVariance = 55;
    private const int AccurateSampleVariance = 56;
    private const int AccuratePopulationStandardDeviation = 57;
    private const int AccurateSampleStandardDeviation = 58;

    public static string KernelEntryPoint => "mathblocks_window";
    public static string HeadKernelEntryPoint => "mathblocks_window_head";
    public static uint BlockSize => 128;

    internal static readonly MathBlockCudaFeature[] Features =
    [
        new("window.statistics.autocorrelation@1", MathBlockCudaFamily.Window, 0),
        new("window-valid.statistics.autocorrelation@1", MathBlockCudaFamily.Window, 1),
        new("window.statistics.central-moment@1", MathBlockCudaFamily.Window, 2),
        new("window-valid.statistics.central-moment@1", MathBlockCudaFamily.Window, 3),
        new("window.statistics.distance-correlation@1", MathBlockCudaFamily.Window, 4),
        new("window-valid.statistics.distance-correlation@1", MathBlockCudaFamily.Window, 5),
        new("window.statistics.interquartile-range@1", MathBlockCudaFamily.Window, 6),
        new("window-valid.statistics.interquartile-range@1", MathBlockCudaFamily.Window, 7),
        new("window.statistics.kendall-tau-b@1", MathBlockCudaFamily.Window, 8),
        new("window-valid.statistics.kendall-tau-b@1", MathBlockCudaFamily.Window, 9),
        new("window.statistics.linear-intercept@1", MathBlockCudaFamily.Window, 10),
        new("window-valid.statistics.linear-intercept@1", MathBlockCudaFamily.Window, 11),
        new("window.statistics.linear-r-squared@1", MathBlockCudaFamily.Window, 12),
        new("window-valid.statistics.linear-r-squared@1", MathBlockCudaFamily.Window, 13),
        new("window.statistics.linear-slope@1", MathBlockCudaFamily.Window, 14),
        new("window-valid.statistics.linear-slope@1", MathBlockCudaFamily.Window, 15),
        new("window.statistics.median-absolute-deviation@1", MathBlockCudaFamily.Window, 16),
        new("window-valid.statistics.median-absolute-deviation@1", MathBlockCudaFamily.Window, 17),
        new("window.statistics.pearson-correlation@1", MathBlockCudaFamily.Window, 18),
        new("window-valid.statistics.pearson-correlation@1", MathBlockCudaFamily.Window, 19),
        new("window.statistics.population-covariance@1", MathBlockCudaFamily.Window, 20),
        new("window-valid.statistics.population-covariance@1", MathBlockCudaFamily.Window, 21),
        new("window.statistics.population-excess-kurtosis@1", MathBlockCudaFamily.Window, 22),
        new("window-valid.statistics.population-excess-kurtosis@1", MathBlockCudaFamily.Window, 23),
        new("window.statistics.population-skewness@1", MathBlockCudaFamily.Window, 24),
        new("window-valid.statistics.population-skewness@1", MathBlockCudaFamily.Window, 25),
        new("window.statistics.population-standard-deviation@1", MathBlockCudaFamily.Window, 26),
        new("window-valid.statistics.population-standard-deviation@1", MathBlockCudaFamily.Window, 27),
        new("window.statistics.population-variance@1", MathBlockCudaFamily.Window, 28),
        new("window-valid.statistics.population-variance@1", MathBlockCudaFamily.Window, 29),
        new("window.statistics.pseudomedian@2", MathBlockCudaFamily.Window, 30),
        new("window-valid.statistics.pseudomedian@2", MathBlockCudaFamily.Window, 31),
        new("window.statistics.raw-moment@1", MathBlockCudaFamily.Window, 32),
        new("window-valid.statistics.raw-moment@1", MathBlockCudaFamily.Window, 33),
        new("window.statistics.root-mean-square@1", MathBlockCudaFamily.Window, 34),
        new("window-valid.statistics.root-mean-square@1", MathBlockCudaFamily.Window, 35),
        new("window.statistics.sample-covariance@1", MathBlockCudaFamily.Window, 36),
        new("window-valid.statistics.sample-covariance@1", MathBlockCudaFamily.Window, 37),
        new("window.statistics.sample-standard-deviation@1", MathBlockCudaFamily.Window, 38),
        new("window-valid.statistics.sample-standard-deviation@1", MathBlockCudaFamily.Window, 39),
        new("window.statistics.sample-variance@1", MathBlockCudaFamily.Window, 40),
        new("window-valid.statistics.sample-variance@1", MathBlockCudaFamily.Window, 41),
        new("window.statistics.spearman-correlation@1", MathBlockCudaFamily.Window, 42),
        new("window-valid.statistics.spearman-correlation@1", MathBlockCudaFamily.Window, 43),
        new("window.statistics.theil-sen-slope@2", MathBlockCudaFamily.Window, 44),
        new("window-valid.statistics.theil-sen-slope@2", MathBlockCudaFamily.Window, 45),
        new("window.statistics.weighted-mean@1", MathBlockCudaFamily.Window, 46),
        new("window-valid.statistics.weighted-mean@1", MathBlockCudaFamily.Window, 47),
        new("window.statistics.weighted-population-variance@1", MathBlockCudaFamily.Window, 48),
        new("window-valid.statistics.weighted-population-variance@1", MathBlockCudaFamily.Window, 49),
        new("window.path.longest-true-run@1", MathBlockCudaFamily.Window, 50),
        new("window-valid.path.longest-true-run@1", MathBlockCudaFamily.Window, 51),
        new("window.path.maximum-decline@1", MathBlockCudaFamily.Window, 52),
        new("window-valid.path.maximum-decline@1", MathBlockCudaFamily.Window, 53),
        new("window.path.maximum-relative-decline@1", MathBlockCudaFamily.Window, 54),
        new("window-valid.path.maximum-relative-decline@1", MathBlockCudaFamily.Window, 55),
        new("window.path.power-variation@1", MathBlockCudaFamily.Window, 56),
        new("window-valid.path.power-variation@1", MathBlockCudaFamily.Window, 57),
        new("window.path.quadratic-variation@1", MathBlockCudaFamily.Window, 58),
        new("window-valid.path.quadratic-variation@1", MathBlockCudaFamily.Window, 59),
        new("window.path.recurrence-rate@1", MathBlockCudaFamily.Window, 60),
        new("window-valid.path.recurrence-rate@1", MathBlockCudaFamily.Window, 61),
        new("window.path.total-variation@1", MathBlockCudaFamily.Window, 62),
        new("window-valid.path.total-variation@1", MathBlockCudaFamily.Window, 63),
        new("window.path.turning-point-count@1", MathBlockCudaFamily.Window, 64),
        new("window-valid.path.turning-point-count@1", MathBlockCudaFamily.Window, 65),
        new("window.path.zero-crossing-count@1", MathBlockCudaFamily.Window, 66),
        new("window-valid.path.zero-crossing-count@1", MathBlockCudaFamily.Window, 67),
        new("window.path.first-passage-index@1", MathBlockCudaFamily.Window, 68),
        new("window-valid.path.first-passage-index@1", MathBlockCudaFamily.Window, 69),
        new("window.information.shannon-entropy@1", MathBlockCudaFamily.Window, 70),
        new("window-valid.information.shannon-entropy@1", MathBlockCudaFamily.Window, 71),
        new("window.information.renyi-entropy@1", MathBlockCudaFamily.Window, 72),
        new("window-valid.information.renyi-entropy@1", MathBlockCudaFamily.Window, 73),
        new("window.information.tsallis-entropy@1", MathBlockCudaFamily.Window, 74),
        new("window-valid.information.tsallis-entropy@1", MathBlockCudaFamily.Window, 75),
        new("window.information.gini-impurity@1", MathBlockCudaFamily.Window, 76),
        new("window-valid.information.gini-impurity@1", MathBlockCudaFamily.Window, 77),
        new("window.information.binary-shannon-entropy@1", MathBlockCudaFamily.Window, 78),
        new("window-valid.information.binary-shannon-entropy@1", MathBlockCudaFamily.Window, 79),
        new("window.vector.sum@1", MathBlockCudaFamily.Window, 80),
        new("window-valid.vector.sum@1", MathBlockCudaFamily.Window, 81),
        new("window.vector.mean@1", MathBlockCudaFamily.Window, 82),
        new("window-valid.vector.mean@1", MathBlockCudaFamily.Window, 83),
        new("window.vector.minimum@1", MathBlockCudaFamily.Window, 84),
        new("window-valid.vector.minimum@1", MathBlockCudaFamily.Window, 85),
        new("window.vector.maximum@1", MathBlockCudaFamily.Window, 86),
        new("window-valid.vector.maximum@1", MathBlockCudaFamily.Window, 87),
        new("window.vector.geometric-mean@1", MathBlockCudaFamily.Window, 88),
        new("window-valid.vector.geometric-mean@1", MathBlockCudaFamily.Window, 89),
        new("window.vector.l1-norm@1", MathBlockCudaFamily.Window, 90),
        new("window-valid.vector.l1-norm@1", MathBlockCudaFamily.Window, 91),
        new("window.vector.l2-norm@1", MathBlockCudaFamily.Window, 92),
        new("window-valid.vector.l2-norm@1", MathBlockCudaFamily.Window, 93),
        new("window.vector.median@1", MathBlockCudaFamily.Window, 94),
        new("window-valid.vector.median@1", MathBlockCudaFamily.Window, 95),
        new("window.vector.quantile@1", MathBlockCudaFamily.Window, 96),
        new("window-valid.vector.quantile@1", MathBlockCudaFamily.Window, 97),
        new("window.vector.arg-maximum@1", MathBlockCudaFamily.Window, 98),
        new("window-valid.vector.arg-maximum@1", MathBlockCudaFamily.Window, 99),
        new("window.vector.arg-minimum@1", MathBlockCudaFamily.Window, 100),
        new("window-valid.vector.arg-minimum@1", MathBlockCudaFamily.Window, 101),
        new("window.vector.rank@1", MathBlockCudaFamily.Window, 102),
        new("window-valid.vector.rank@1", MathBlockCudaFamily.Window, 103),
        new("window.vector.standardize@1", MathBlockCudaFamily.Window, 104),
        new("window-valid.vector.standardize@1", MathBlockCudaFamily.Window, 105),
        new("window-accurate.sum@1", MathBlockCudaFamily.Window, 106),
        new("window-accurate-valid.sum@1", MathBlockCudaFamily.Window, 107),
        new("window-accurate.mean@1", MathBlockCudaFamily.Window, 108),
        new("window-accurate-valid.mean@1", MathBlockCudaFamily.Window, 109),
        new("window-accurate.population-variance@1", MathBlockCudaFamily.Window, 110),
        new("window-accurate-valid.population-variance@1", MathBlockCudaFamily.Window, 111),
        new("window-accurate.sample-variance@1", MathBlockCudaFamily.Window, 112),
        new("window-accurate-valid.sample-variance@1", MathBlockCudaFamily.Window, 113),
        new("window-accurate.population-standard-deviation@1", MathBlockCudaFamily.Window, 114),
        new("window-accurate-valid.population-standard-deviation@1", MathBlockCudaFamily.Window, 115),
        new("window-accurate.sample-standard-deviation@1", MathBlockCudaFamily.Window, 116),
        new("window-accurate-valid.sample-standard-deviation@1", MathBlockCudaFamily.Window, 117),
        .. CreateMaskedFeatures(),
    ];

    private static readonly Dictionary<string, MathBlockCudaFeature> featuresByIdentity = CreateIndex();

    // The window source (0 to 52) that each masked index evaluates, in the order of WindowMaskedMathBlocks.Sources. The device
    // table mathblocks_window_masked_source (WindowModule.cs) holds the same numbers; a test pins both.
    internal static readonly int[] MaskedSources = CreateMaskedSourceNumbers();

    internal static IReadOnlyCollection<string> Identities { get; } =
        Array.AsReadOnly(MathBlockCollectionPrimitives.Map(Features, feature => feature.Identity));

    internal static bool IsWindowIdentity(string? identity) =>
        identity is not null && featuresByIdentity.ContainsKey(identity);

    internal static MathBlockCudaFeature Resolve(string identity) =>
        featuresByIdentity.TryGetValue(identity, out var feature)
            ? feature
            : throw new NotSupportedException($"MathBlock '{identity}' has no CUDA implementation.");

    // Scratch doubles one thread needs. The order-statistic sources (interquartile range, median absolute deviation,
    // median, pseudomedian, quantile): a share of its block's sorted group (MathBlockOrderStatistic.ScratchValues). The sources over the block's terms (raw moment,
    // power variation, entropies): a value per thread and width, shared by the block (mathblocks_window_term_rows).
    // Otherwise for one window: the logarithms
    // (geometric mean), the shared window of a warp (distance correlation, MathBlockDistanceWindow.ScratchValues, and
    // Spearman, two doubled ranks a member). The window-accurate sources (53 .. 58): the held suffix states of one segment, 2 ceil(sqrt(n)) of
    // them for a series of n rows (MathBlockWindowAccurateSegment.ScratchValues).
    internal static long ScratchDoubles(int source, long width) => BlockScratchDoubles(source, width, (int)BlockSize);

    // The same for blocks of blockSize threads and a series of at most rows values, which the order-statistic sources'
    // shares and the window-accurate sources' states depend on.
    internal static long BlockScratchDoubles(int source, long width, int blockSize, long rows = long.MaxValue) => source switch
    {
        _ when IsOrderStatistic(UnmaskedSource(source)) => MathBlockOrderStatistic.ScratchValues(rows, width, blockSize),
        >= FirstMaskedSource => MaskedScratchDoubles(source - FirstMaskedSource, width),
        DistanceCorrelation => MathBlockDistanceWindow.ScratchValues(width, blockSize),
        SpearmanCorrelation => 2L * MathBlockDistanceWindow.Slots(width, blockSize),
        RawMoment or PowerVariation or ShannonEntropy or RenyiEntropy or TsallisEntropy or GiniImpurity or BinaryShannonEntropy => width,
        // The planned width may come from a prototype; sized for the series, the scratch holds every width that fits it.
        >= AccurateSum => SourceScratch(source, rows == long.MaxValue ? width : rows),
        _ => SourceScratch(source, width)
    };

    // The window source a masked form (59 + its masked index) evaluates; an unmasked source itself.
    private static int UnmaskedSource(int source) => source >= FirstMaskedSource ? MaskedSources[source - FirstMaskedSource] : source;

    // The order-statistic sources sort a group of rows once per block and slide each thread's set of ranks over it.
    private static bool IsOrderStatistic(int source) => source is InterquartileRange or MedianAbsoluteDeviation or Median or Pseudomedian or Quantile or Rank;

    internal static bool IsOrderStatisticSource(int source) => IsOrderStatistic(UnmaskedSource(source));

    // On a device with multiprocessorCount multiprocessors, an order-statistic launch runs two blocks per multiprocessor at
    // short widths (up to 32) and one block per multiprocessor above that, bounded by the blocks that keep at least four widths
    // and four rows per thread in each group (at least one block).
    internal static long OrderStatisticDeviceBlocks(long rows, long? plannedWidth, long blockSize, int multiprocessorCount)
    {
        long blocksPerMultiprocessor = plannedWidth is > 0L and <= MathBlockOrderStatistic.ShortWidthLimit ? 2L : 1L;
        long target = blocksPerMultiprocessor * multiprocessorCount;
        long effectiveWidth = plannedWidth is > 0L ? plannedWidth.Value : 1L;
        long ends = rows >= effectiveWidth ? rows - effectiveWidth + 1L : 1L;
        long leastGroup = plannedWidth is { } groupWidth ? Math.Max(4L * groupWidth, 4L * blockSize) : 4L * blockSize;
        long useful = leastGroup <= 0L ? 1L : Math.Max(1L, ends / leastGroup);
        return target < useful ? target : useful;
    }

    // The scratch of the per-window function of a source, which the other masked forms run on their gathered values.
    private static long SourceScratch(int source, long width)
    {
        // UGG override: UGG7001
        // Why: fixed per-thread scratch counts in 4-byte values required by the device kernels: KendallTauB uses 12 (two buffers of 64-bit scan sums: three counts and one) and RecurrenceRate uses 4.
        return source switch
        {
            GeometricMean => width,
            KendallTauB => 12,
            RecurrenceRate => 4,
            AccurateSum or AccurateMean =>
                MathBlockWindowAccurateSegment.ScratchValues(MathBlockWindowAccurateSegment.Sum, (int)width),
            AccuratePopulationVariance or AccurateSampleVariance or AccuratePopulationStandardDeviation or AccurateSampleStandardDeviation
                => MathBlockWindowAccurateSegment.ScratchValues(MathBlockWindowAccurateSegment.Moment, (int)width),
            _ => 0
        };
    }

    // The sources whose input is two series (the others read one).
    internal static int SeriesCount(int source) => source is DistanceCorrelation or KendallTauB or LinearIntercept or LinearRSquared
        or LinearSlope or PearsonCorrelation or PopulationCovariance or SampleCovariance or SpearmanCorrelation or TheilSenSlope
        or WeightedMean or WeightedPopulationVariance ? 2 : 1;

    // Scratch values one thread needs for one masked window of the given width: a term per row for the term sources. Every other
    // masked row keeps nothing of its own: it reads the launch's packed values (PackedScratchValues). The order statistics have
    // their own rule (BlockScratchDoubles).
    internal static long MaskedScratchDoubles(int maskedIndex, long width) =>
        MaskedSources[maskedIndex] is GeometricMean or RawMoment or PowerVariation or ShannonEntropy or RenyiEntropy or
            TsallisEntropy or GiniImpurity or BinaryShannonEntropy
            ? width
            : 0;

    // The scratch of a masked launch that packs its present values (every masked source but the order statistics and the term
    // sources), mirroring mathblocks_window_run: one scratch for the whole launch over a series of rows values, with the packed
    // values of each series, rows + 1 numbers of present rows and the counts of up to 128 threads. 0 for every other source.
    internal static long PackedScratchValues(int source, long rows) =>
        source >= FirstMaskedSource && !IsOrderStatisticSource(source) && MaskedScratchDoubles(source - FirstMaskedSource, 1) == 0
            ? (rows * (1 + SeriesCount(MaskedSources[source - FirstMaskedSource]))) + 1 + BlockSize
            : 0;

    private static int[] CreateMaskedSourceNumbers()
    {
        var sources = WindowMaskedMathBlocks.Sources;
        var result = new int[sources.Length];
        for (var index = 0; index < sources.Length; index++)
            result[index] = Resolve($"window.{sources[index]}@1").Opcode / 2;
        return result;
    }

    private static MathBlockCudaFeature[] CreateMaskedFeatures()
    {
        var sources = WindowMaskedMathBlocks.Sources;
        var result = new MathBlockCudaFeature[sources.Length * 2];
        for (var index = 0; index < sources.Length; index++)
        {
            result[index * 2] = new($"{WindowMaskedMathBlocks.FormFamily}.{sources[index]}@1", MathBlockCudaFamily.Window, MaskedFirstOpcode + (index * 2));
            result[(index * 2) + 1] = new($"{WindowMaskedMathBlocks.ValidityFamily}.{sources[index]}@1", MathBlockCudaFamily.Window, MaskedFirstOpcode + (index * 2) + 1);
        }
        return result;
    }

    // The largest width whose scratch for one block of threads fits the int byte count of the plan (the plan needs at least
    // one block); a source whose scratch does not depend on the width has no limit.
    internal static long MaximumWidth(int source) => MaximumWidth(source, (int)BlockSize);

    // The same for a launch of blockSize threads per block: the one block's scratch grows with the block size, so the largest
    // width shrinks with it (the results of the widths that fit do not depend on it).
    internal static long MaximumWidth(int source, int blockSize) => MaximumWidth(source, blockSize, MathBlockPrecision.Single);

    // The same for a precision: a scratch element is one number of the precision, 4 bytes for Single and 8 for Double.
    internal static long MaximumWidth(int source, int blockSize, MathBlockPrecision precision)
    {
        long limit = int.MaxValue / (MathBlockElementLayout.For(precision).ElementBytes * (long)blockSize);
        // A source has no limit only when even the widest width fits: the scratch at width 1 can be 0 while it grows with the width
        // (a source's scratch can grow with the width from a value that fits at width 1), so that is not the test.
        if (BlockScratchDoubles(source, int.MaxValue, blockSize) <= limit)
            return int.MaxValue;
        long low = 1;
        long high = int.MaxValue;
        while (low < high)
        {
            var middle = low + ((high - low + 1) / 2);
            if (BlockScratchDoubles(source, middle, blockSize) <= limit)
                low = middle;
            else
                high = middle - 1;
        }

        return low;
    }

    // Rows each thread evaluates. The order-statistic sources: a block's group over its threads. The window-accurate
    // sources: at most a segment of width rows (256 without a plan-time width). Distance correlation: the longest run of rows
    // of one window, over the threads that share it (Spearman correlation likewise). The Theil-Sen slope: a run of twice the width (at least 32 rows), which
    // keeps building its first window below half of the work. The other sources evaluate one row per thread. The
    // block size changes only the speed: every row's bits are those of the sequential pass.
    internal static long RowsPerThread(int source, long? width, int blockSize)
    {
        if (IsOrderStatistic(UnmaskedSource(source)))
        {
            if (width is not { } orderWidth)
                return MathBlockOrderStatistic.WideRowsPerLane;
            return (MathBlockOrderStatistic.GroupRows(orderWidth, BlockSize) + BlockSize - 1L) / BlockSize;
        }
        if (source >= FirstMaskedSource)
            return 1;
        // The pair counts run in blocks of one run of rows each, which first goes over the width - 1 rows before it.
        if (source is KendallTauB or RecurrenceRate)
        {
            // UGG override: UGG7001
            // Why: the 128-row threshold only sets how many consecutive rows one thread takes for speed and changes no result bit.
            return width is not { } pairWidth ? 16 : pairWidth < 128 ? 4 : pairWidth / 32;
        }
        if (source is >= AccurateSum)
        {
            if (width is not { } accurateWidth)
                return 256;
            return accurateWidth;
        }
        if (source is TheilSenSlope)
            return width is { } slopeWidth ? Math.Max(ShortestRun, 2 * slopeWidth) : UnplannedRun;
        if (source is not (DistanceCorrelation or SpearmanCorrelation))
            return 1;
        var run = width is { } planned ? LongestRunWidths * Math.Max(ShortestRun, planned) : UnplannedRun;
        return RunRowsPerThread(run, blockSize);
    }

    // UGG override: UGG7001
    // Why: the run of rows of one window of distance correlation or the Theil-Sen slope without a plan-time width; it changes speed and no result bit.
    private const long UnplannedRun = 256;

    // UGG override: UGG7001
    // Why: a series is shared over this many runs, so that many windows work at once; it changes speed and no result bit.
    private const long RunsPerSeries = 512;

    // UGG override: UGG7001
    // Why: a run shorter than this leaves most of a batch of 32 rows empty; it changes speed and no result bit.
    private const long ShortestRun = 32;

    // UGG override: UGG7001
    // Why: a run of at least width / 2 rows keeps building its first window from all pairs a bounded part of the work; it
    // changes speed and no result bit.
    private const long ShortestRunDivisor = 2;

    // UGG override: UGG7001
    // Why: beyond four widths the first window is a small part of the work and longer runs only leave fewer windows at work;
    // it changes speed and no result bit.
    private const long LongestRunWidths = 4;

    // UGG override: UGG7001
    // Why: 32 blocks of 128 threads, chosen from measured kernel times (RTX 3060 Ti, 23 Dec 2026, widths 89 and 256); it only sets how many consecutive rows one thread takes for speed and changes no result bit.
    private const long SharedThreads = 4096;

    // The series shared over SharedThreads, held between lower and upper rows per thread.
    internal static long SharedRows(long rows, long lower, long upper) =>
        Math.Max(lower, rows / SharedThreads < upper ? rows / SharedThreads : upper);

    // A run rounded up to a multiple of 32, over the threads that share its window (MathBlockDistanceWindow.ScratchValues).
    private static long RunRowsPerThread(long run, int blockSize) =>
        (run + 31L) / 32L * 32L / MathBlockDistanceWindow.Lanes(blockSize);

    // The rows per thread of a launch over rows rows. A short series takes short runs, so that more windows work at once; a
    // long one takes long runs, up to RowsPerThread, because a run of distance correlation or of the Theil-Sen slope first
    // builds its window from all pairs. The window-accurate sources share a segment among several threads in whole chunks,
    // from about an eighth of the width up to the whole segment.
    internal static long PlannedRowsPerThread(int source, long? width, long rows, int blockSize)
    {
        if (width is not { } planned || planned <= 0)
            return RowsPerThread(source, width, blockSize);
        if (source is >= AccurateSum and < FirstMaskedSource)
        {
            var chunk = MathBlockWindowAccurateSegment.Chunk((int)planned);
            // UGG override: UGG7001
            // Why: an eighth of the width as the fewest rows only sets how many threads share a segment, so it changes speed and no result bit.
            var shared = SharedRows(rows, Math.Max(1L, planned / 8), planned);
            return Math.Min(planned, (shared + chunk - 1) / chunk * chunk);
        }
        if (source is TheilSenSlope)
            return SharedRows(rows, Math.Min(planned, Math.Max(ShortestRun, planned / 4)), 2 * planned);
        if (source is not (DistanceCorrelation or SpearmanCorrelation))
            return RowsPerThread(source, width, blockSize);
        var shortest = Math.Max(ShortestRun, planned / ShortestRunDivisor);
        var longest = LongestRunWidths * Math.Max(ShortestRun, planned);
        return RunRowsPerThread(Math.Clamp(rows / RunsPerSeries, shortest, longest), blockSize);
    }

    private static Dictionary<string, MathBlockCudaFeature> CreateIndex()
    {
        var result = new Dictionary<string, MathBlockCudaFeature>(Features.Length, StringComparer.Ordinal);
        foreach (var feature in Features)
            result.Add(feature.Identity, feature);
        return result;
    }
}
