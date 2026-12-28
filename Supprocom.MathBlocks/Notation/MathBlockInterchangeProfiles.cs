using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks;

/// <summary>Defines the operation sets of the published OpenMath and formula profiles.</summary>
internal static class MathBlockInterchangeProfiles
{
    /// <summary>Gets the prefix used by exported operation symbol names.</summary>
    internal const string OperationNamePrefix = "op.";

    /// <summary>Gets the number of standard operations that Profile 1 binds.</summary>
    // UGG override: UGG7001
    // Why: immutable published Profile 1 operation count bound by openmath/v1 and formula/v1 artifacts.
    internal const int Profile1OperationCount = 337;

    /// <summary>Gets the number of active standard operations that Profile 1 resolves.</summary>
    internal const int Profile1ActiveOperationCount = 336;

    /// <summary>Gets the number of standard operations that Profile 2 binds.</summary>
    internal const int Profile2OperationCount = 675;

    private const string OperationVersionMarker = ".v";

    // Operations from MathBlocks 0.5.2 whose version 1 was replaced by a newer contract version.
    private static readonly HashSet<string> RetiredProfile1Identities = new(StringComparer.Ordinal)
    {
        "statistics.pseudomedian@1"
    };

    // The 337 operation identities of MathBlocks 0.5.2, in ordinal order. OpenMath Profile 1 and
    // Formula Interchange Profile 1 bind exactly these identities, whatever else the standard
    // catalog later contains.
    private static readonly string[] Profile1Identities =
    [
        "boolean-vector.all@1",
        "boolean-vector.and@1",
        "boolean-vector.any@1",
        "boolean-vector.not@1",
        "boolean-vector.or@1",
        "boolean-vector.true-count@1",
        "boolean-vector.true-indices@1",
        "boolean-vector.xor@1",
        "boolean.and@1",
        "boolean.not@1",
        "boolean.or@1",
        "boolean.xor@1",
        "capacity.choquet-integral@1",
        "capacity.is-submodular@1",
        "capacity.mobius-transform@1",
        "combinatorics.ballot-count@1",
        "combinatorics.binomial-coefficient@1",
        "combinatorics.factorial@1",
        "combinatorics.nonempty-subset-sums@1",
        "complex-matrix.pick@1",
        "complex-vector.create@1",
        "complex-vector.imaginary@1",
        "complex-vector.magnitude@1",
        "complex-vector.real@1",
        "complex.add@1",
        "complex.conjugate@1",
        "complex.create@1",
        "complex.divide@1",
        "complex.exponential@1",
        "complex.from-polar@1",
        "complex.magnitude@1",
        "complex.multiply@1",
        "complex.natural-logarithm@1",
        "complex.negate@1",
        "complex.phase@1",
        "complex.power@1",
        "complex.square-root@1",
        "complex.subtract@1",
        "cooperative.shapley-values@1",
        "extension.mcshane@1",
        "extension.whitney@1",
        "geometry.barycentric-coordinates@1",
        "geometry.centroid@1",
        "geometry.circumradius@1",
        "geometry.contains-point@1",
        "geometry.convex-hull@1",
        "geometry.delaunay-graph@1",
        "geometry.diameter@1",
        "geometry.discrete-frechet-distance@1",
        "geometry.distance@1",
        "geometry.fisher-rao-distance@1",
        "geometry.gabriel-graph@1",
        "geometry.halfspace-depth@1",
        "geometry.hausdorff-distance@1",
        "geometry.path-length@1",
        "geometry.perimeter@1",
        "geometry.point-to-segment-distance@1",
        "geometry.polygon-area@1",
        "geometry.signed-polygon-area@1",
        "geometry.simplicial-depth@1",
        "graph.algebraic-connectivity@1",
        "graph.conductance@1",
        "graph.connected-component-count@1",
        "graph.degree@1",
        "graph.from-directed-adjacency@1",
        "graph.hodge-potential@1",
        "graph.hodge-residual-norm@1",
        "graph.is-connected@1",
        "graph.minimum-spanning-forest@1",
        "graph.page-rank@1",
        "graph.to-directed-adjacency@1",
        "graph.triangle-count@1",
        "graph.undirected-adjacency-matrix@1",
        "graph.undirected-laplacian@1",
        "graph.undirected-shortest-paths@1",
        "graph.weighted-degree@1",
        "inequality.gini-coefficient@1",
        "inequality.lorenz-curve@1",
        "information.bhattacharyya-coefficient@1",
        "information.binary-shannon-entropy@1",
        "information.conditional-mutual-information@1",
        "information.cross-entropy@1",
        "information.gini-impurity@1",
        "information.hellinger-distance@1",
        "information.jensen-shannon@1",
        "information.kullback-leibler@1",
        "information.mutual-information@1",
        "information.renyi-entropy@1",
        "information.shannon-entropy@1",
        "information.total-variation-distance@1",
        "information.tsallis-entropy@1",
        "markov.entropy-production@1",
        "markov.stationary-distribution@1",
        "matrix.add@1",
        "matrix.append-row@1",
        "matrix.column-sums@1",
        "matrix.column@1",
        "matrix.commutator@1",
        "matrix.determinant@1",
        "matrix.diagonal-from-vector@1",
        "matrix.diagonal@1",
        "matrix.exponential@1",
        "matrix.flatten@1",
        "matrix.frobenius-norm@1",
        "matrix.gram@1",
        "matrix.hadamard-product@1",
        "matrix.hankel@1",
        "matrix.identity@1",
        "matrix.integer-power@1",
        "matrix.inverse@1",
        "matrix.is-positive-definite@1",
        "matrix.is-symmetric@1",
        "matrix.is-totally-nonnegative@1",
        "matrix.kronecker-product@1",
        "matrix.largest-symmetric-eigenvalue@1",
        "matrix.maximal-minors@1",
        "matrix.multiply-vector@1",
        "matrix.multiply@1",
        "matrix.outer-product@1",
        "matrix.perron-value@1",
        "matrix.perron-vector@1",
        "matrix.principal-minors@1",
        "matrix.rank@1",
        "matrix.reshape@1",
        "matrix.row-sums@1",
        "matrix.row@1",
        "matrix.scale@1",
        "matrix.schur-complement@1",
        "matrix.smallest-symmetric-eigenvalue@1",
        "matrix.solve@1",
        "matrix.spectral-norm@1",
        "matrix.stack-rows@1",
        "matrix.subtract@1",
        "matrix.symmetric-eigenvalues@1",
        "matrix.toeplitz@1",
        "matrix.trace@1",
        "matrix.transpose@1",
        "order.isotonic-regression@1",
        "order.majorizes@1",
        "path.cumulative-deviation@1",
        "path.dynamic-time-warping@1",
        "path.first-passage-index@1",
        "path.hysteresis@1",
        "path.lead-lag-transform@1",
        "path.longest-true-run@1",
        "path.maximum-decline@1",
        "path.maximum-relative-decline@1",
        "path.power-variation@1",
        "path.quadratic-variation@1",
        "path.recurrence-rate@1",
        "path.reflected-cumulative-sum@1",
        "path.run-length-encode@1",
        "path.signature-level-one@1",
        "path.signature-level-three@1",
        "path.signature-level-two@1",
        "path.total-variation@1",
        "path.turning-point-count@1",
        "path.zero-crossing-count@1",
        "point-set.from-matrix@1",
        "point-set.to-matrix@1",
        "polynomial.bernstein-evaluate@1",
        "polynomial.cubic-roots@1",
        "polynomial.derivative@1",
        "polynomial.elementary-symmetric@1",
        "polynomial.evaluate@1",
        "probability.log-sum-exp@1",
        "probability.normal-cdf@1",
        "probability.normalize@1",
        "probability.poisson-cdf@1",
        "probability.poisson-pmf@1",
        "probability.softmax@1",
        "projective.hilbert-distance@1",
        "scalar.absolute@1",
        "scalar.add@1",
        "scalar.arc-cosine@1",
        "scalar.arc-sine@1",
        "scalar.arc-tangent-2@1",
        "scalar.arc-tangent@1",
        "scalar.binary-logarithm@1",
        "scalar.ceiling@1",
        "scalar.clamp@1",
        "scalar.common-logarithm@1",
        "scalar.cosine@1",
        "scalar.cube-root@1",
        "scalar.cube@1",
        "scalar.divide@1",
        "scalar.equal@1",
        "scalar.exponential@1",
        "scalar.floor@1",
        "scalar.greater-or-equal@1",
        "scalar.greater-than@1",
        "scalar.hyperbolic-cosine@1",
        "scalar.hyperbolic-sine@1",
        "scalar.hyperbolic-tangent@1",
        "scalar.inverse-hyperbolic-cosine@1",
        "scalar.inverse-hyperbolic-sine@1",
        "scalar.inverse-hyperbolic-tangent@1",
        "scalar.less-or-equal@1",
        "scalar.less-than@1",
        "scalar.log-one-plus@1",
        "scalar.logistic@1",
        "scalar.logit@1",
        "scalar.maximum@1",
        "scalar.minimum@1",
        "scalar.modulo@1",
        "scalar.multiply@1",
        "scalar.natural-logarithm@1",
        "scalar.negate@1",
        "scalar.not-equal@1",
        "scalar.positive-part@1",
        "scalar.power@1",
        "scalar.reciprocal@1",
        "scalar.round@1",
        "scalar.select@1",
        "scalar.sign@1",
        "scalar.sine@1",
        "scalar.softplus@1",
        "scalar.square-root@1",
        "scalar.square@1",
        "scalar.subtract@1",
        "scalar.tangent@1",
        "scalar.truncate@1",
        "sequence.convolution@1",
        "sequence.difference@1",
        "sequence.exponential-moving-average@1",
        "sequence.rolling-maximum@1",
        "sequence.rolling-mean@1",
        "sequence.rolling-median@1",
        "sequence.rolling-minimum@1",
        "sequence.rolling-quantile@1",
        "sequence.rolling-standard-deviation@1",
        "sequence.rolling-sum@1",
        "sequence.rolling-variance@1",
        "shape.greatest-convex-minorant@1",
        "shape.is-completely-monotone@1",
        "shape.is-log-concave@1",
        "shape.least-concave-majorant@1",
        "special.beta@1",
        "special.error-function@1",
        "special.log-gamma@1",
        "special.regularized-incomplete-beta@1",
        "state.transition-counts@1",
        "statistics.autocorrelation@1",
        "statistics.central-moment@1",
        "statistics.covariance-matrix@1",
        "statistics.distance-correlation@1",
        "statistics.histogram@1",
        "statistics.interquartile-range@1",
        "statistics.kendall-tau-b@1",
        "statistics.linear-intercept@1",
        "statistics.linear-r-squared@1",
        "statistics.linear-slope@1",
        "statistics.median-absolute-deviation@1",
        "statistics.pearson-correlation@1",
        "statistics.population-covariance@1",
        "statistics.population-excess-kurtosis@1",
        "statistics.population-skewness@1",
        "statistics.population-standard-deviation@1",
        "statistics.population-variance@1",
        "statistics.pseudomedian@1",
        "statistics.raw-moment@1",
        "statistics.root-mean-square@1",
        "statistics.sample-covariance@1",
        "statistics.sample-standard-deviation@1",
        "statistics.sample-variance@1",
        "statistics.spearman-correlation@1",
        "statistics.theil-sen-slope@1",
        "statistics.weighted-mean@1",
        "statistics.weighted-population-variance@1",
        "survival.discrete-hazard@1",
        "survival.product-limit@1",
        "topology.zero-dimensional-persistence@1",
        "transform.discrete-fourier@1",
        "transform.haar@1",
        "transform.inverse-discrete-fourier@1",
        "transform.walsh-hadamard@1",
        "transport.assignment-cost@1",
        "transport.coupling-cost@1",
        "transport.energy-distance@1",
        "transport.minimum-assignment@1",
        "transport.monotone-coupling@1",
        "transport.ordered-earth-mover@1",
        "transport.sinkhorn-coupling@1",
        "transport.uniform-wasserstein@1",
        "transport.weighted-wasserstein-1@1",
        "tropical.max-plus-multiply@1",
        "tropical.min-plus-multiply@1",
        "vector.absolute@1",
        "vector.add-scalar@1",
        "vector.add@1",
        "vector.append@1",
        "vector.arg-maximum@1",
        "vector.arg-minimum@1",
        "vector.concatenate@1",
        "vector.cumulative-product@1",
        "vector.cumulative-sum@1",
        "vector.divide@1",
        "vector.dot@1",
        "vector.equal@1",
        "vector.exponential@1",
        "vector.gather@1",
        "vector.geometric-mean@1",
        "vector.greater-than@1",
        "vector.index@1",
        "vector.l1-norm@1",
        "vector.l2-norm@1",
        "vector.length@1",
        "vector.less-than@1",
        "vector.linspace@1",
        "vector.maximum@1",
        "vector.mean@1",
        "vector.median@1",
        "vector.minimum@1",
        "vector.multiply@1",
        "vector.natural-logarithm@1",
        "vector.normalize-l1@1",
        "vector.normalize-l2@1",
        "vector.pair@1",
        "vector.positive-part@1",
        "vector.power@1",
        "vector.prepend@1",
        "vector.product@1",
        "vector.quantile@1",
        "vector.rank@1",
        "vector.repeat@1",
        "vector.reverse@1",
        "vector.scale@1",
        "vector.select@1",
        "vector.sign@1",
        "vector.slice@1",
        "vector.sort@1",
        "vector.square-root@1",
        "vector.square@1",
        "vector.standardize@1",
        "vector.subtract@1",
        "vector.sum@1",
        "vector.unique@1"
    ];

    /// <summary>Resolves the frozen Profile 1 identities to exact registry instances.</summary>
    internal static MathBlockOperation[] ResolveProfile1(MathBlockRegistry registry)
    {
        var byIdentity = new Dictionary<string, MathBlockOperation>(StringComparer.Ordinal);
        for (var index = 0; index < registry.Operations.Count; index++)
            byIdentity.Add(registry.Operations[index].Identity, registry.Operations[index]);

        var result = new List<MathBlockOperation>(Profile1Identities.Length);
        for (var index = 0; index < Profile1Identities.Length; index++)
        {
            var identity = Profile1Identities[index];
            if (byIdentity.TryGetValue(identity, out var operation))
            {
                result.Add(operation);
            }
            else if (!RetiredProfile1Identities.Contains(identity))
            {
                throw new InvalidOperationException(
                    $"Profile 1 operation '{identity}' is missing from the standard catalog.");
            }
        }
        return [.. result];
    }

    /// <summary>Parses an exported operation symbol name of the form <c>op.&lt;identifier&gt;.v&lt;version&gt;</c>.</summary>
    internal static bool TryParseOperationSymbolName(
        string name,
        out string identifier,
        out int version)
    {
        identifier = string.Empty;
        version = 0;
        if (!name.StartsWith(OperationNamePrefix, StringComparison.Ordinal))
            return false;
        var mark = name.LastIndexOf(OperationVersionMarker, StringComparison.Ordinal);
        if (mark <= OperationNamePrefix.Length ||
            !TryReadVersion(name[(mark + OperationVersionMarker.Length)..], out version))
        {
            return false;
        }
        identifier = name[OperationNamePrefix.Length..mark];
        return true;
    }

    /// <summary>Parses a strictly positive invariant decimal operation version.</summary>
    internal static bool TryReadVersion(string text, out int version) =>
        int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out version) && version > 0;

    /// <summary>Gets the distinct ascending versions registered for an operation identifier.</summary>
    internal static int[] GetRegisteredVersions(MathBlockRegistry registry, string identifier)
    {
        var versions = new List<int>();
        for (var index = 0; index < registry.Operations.Count; index++)
        {
            var candidate = registry.Operations[index];
            if (string.Equals(candidate.Identifier, identifier, StringComparison.Ordinal) &&
                !versions.Contains(candidate.Version))
            {
                versions.Add(candidate.Version);
            }
        }
        for (var index = 1; index < versions.Count; index++)
        {
            var current = versions[index];
            var position = index - 1;
            while (position >= 0 && versions[position] > current)
            {
                versions[position + 1] = versions[position];
                position--;
            }
            versions[position + 1] = current;
        }
        return [.. versions];
    }

    /// <summary>Formats registered operation versions as an invariant comma-separated list.</summary>
    internal static string FormatVersions(int[] versions)
    {
        // UGG override: UGG7001
        // Why: a single version needs no comma separator or StringBuilder.
        if (versions.Length == 1)
            return versions[0].ToString(CultureInfo.InvariantCulture);
        var builder = new StringBuilder();
        for (var index = 0; index < versions.Length; index++)
        {
            if (index > 0)
                builder.Append(", ");
            builder.Append(versions[index].ToString(CultureInfo.InvariantCulture));
        }
        return builder.ToString();
    }

    /// <summary>Resolves every registry operation for Profile 2 in registry order.</summary>
    internal static MathBlockOperation[] ResolveProfile2(MathBlockRegistry registry)
    {
        var result = MathBlockCollectionPrimitives.Copy(registry.Operations);
        if (result.Length != Profile2OperationCount)
        {
            throw new InvalidOperationException(
                $"Profile 2 requires exactly {Profile2OperationCount} operations.");
        }
        return result;
    }
}
