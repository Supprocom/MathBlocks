namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The three formulas of the comparison graph, each written three times: as an ordinary CUDA kernel, as ordinary C# and as a MathBlocks program.
/// The ordinary versions are the same expressions in the same order, in single precision throughout.
/// </summary>
internal static class GraphFormulas
{
    /// <summary>The number of rows.</summary>
    internal const int Rows = 1_000_000;

    private const float Rad = 0.017453292f;
    private const float Lat0 = 5.0f;
    private const float Lon0 = 5.0f;
    private const float EarthRadius = 6371.0f;

    /// <summary>The names the output uses, in formula order.</summary>
    internal static readonly string[] Names = ["sqrt(|x*y+x|)", "sqrt(x*x+y*y)", "haversine km"];

    /// <summary>The ordinary CUDA kernels o1, o2 and o3 (no intrinsics); the compiler decides fused multiply-add and the rounding of sqrtf, sinf, cosf and asinf.</summary>
    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    internal const string OrdinaryCuda = """
        extern "C" __global__ void o1(const float* x, const float* y, float* o, int n) { int i = blockIdx.x * blockDim.x + threadIdx.x; if (i >= n) return;
            o[i] = sqrtf(fabsf(x[i] * y[i] + x[i])); }
        extern "C" __global__ void o2(const float* x, const float* y, float* o, int n) { int i = blockIdx.x * blockDim.x + threadIdx.x; if (i >= n) return;
            o[i] = sqrtf(x[i] * x[i] + y[i] * y[i]); }
        extern "C" __global__ void o3(const float* x, const float* y, float* o, int n) { int i = blockIdx.x * blockDim.x + threadIdx.x; if (i >= n) return;
            const float rad = 0.017453292f; const float lat0 = 5.0f; const float lon0 = 5.0f; const float R = 6371.0f;
            float lat = x[i]; float lon = y[i];
            float dLat = (lat - lat0) * rad; float dLon = (lon - lon0) * rad;
            float sLat = sinf(dLat * 0.5f); float sLon = sinf(dLon * 0.5f);
            float a = sLat * sLat + cosf(lat0 * rad) * cosf(lat * rad) * sLon * sLon;
            o[i] = 2.0f * R * asinf(sqrtf(a)); }
        """;
#pragma warning restore MA0136

    /// <summary>The rows: x first, then y, uniform in [-10, 10), from Random(12345).</summary>
    internal static (float[] X, float[] Y) CreateRows()
    {
        // A fixed seed so every run, on every machine, has the same rows; this is test data, not security.
#pragma warning disable CA5394
        var random = new Random(12345);
        var x = new float[Rows];
        var y = new float[Rows];
        for (var index = 0; index < Rows; index++)
            x[index] = (float)((random.NextDouble() * 20) - 10);
        for (var index = 0; index < Rows; index++)
            y[index] = (float)((random.NextDouble() * 20) - 10);
#pragma warning restore CA5394
        return (x, y);
    }

    /// <summary>The ordinary C# of formula <paramref name="formula"/> (0, 1 or 2) on one row.</summary>
    internal static float OrdinaryCSharp(int formula, float x, float y)
    {
        switch (formula)
        {
            case 0:
                return MathF.Sqrt(MathF.Abs((x * y) + x));
            case 1:
                return MathF.Sqrt((x * x) + (y * y));
            default:
                const float rad = Rad;
                const float lat0 = Lat0;
                const float lon0 = Lon0;
                const float r = EarthRadius;
                var lat = x;
                var lon = y;
                var dLat = (lat - lat0) * rad;
                var dLon = (lon - lon0) * rad;
                var sLat = MathF.Sin(dLat * 0.5f);
                var sLon = MathF.Sin(dLon * 0.5f);
                var a = (sLat * sLat) + (MathF.Cos(lat0 * rad) * MathF.Cos(lat * rad) * sLon * sLon);
                return 2.0f * r * MathF.Asin(MathF.Sqrt(a));
        }
    }

    /// <summary>The MathBlocks programs of the three formulas; each takes the vectors x and y and has the output r.</summary>
    internal static MathBlockProgram[] CreatePrograms() => [Sum(), Length(), Haversine()];

    private static MathBlockProgram Sum()
    {
        var b = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = b.Input("x", MathBlockType.Vector());
        var y = b.Input("y", MathBlockType.Vector());
        var t = Apply(b, "vector.add", Apply(b, "vector.multiply", x, y), x);
        return b.Output("r", Apply(b, "vector.square-root", Apply(b, "vector.absolute", t))).Build();
    }

    private static MathBlockProgram Length()
    {
        var b = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = b.Input("x", MathBlockType.Vector());
        var y = b.Input("y", MathBlockType.Vector());
        var t = Apply(b, "vector.add", Apply(b, "vector.multiply", x, x), Apply(b, "vector.multiply", y, y));
        return b.Output("r", Apply(b, "vector.square-root", t)).Build();
    }

    // The haversine's constant cos(lat0 * rad) is computed per row (scale by 0, add, cosine): a fused expression takes only operations that work row by row.
    private static MathBlockProgram Haversine()
    {
        var b = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = b.Input("x", MathBlockType.Vector());
        var y = b.Input("y", MathBlockType.Vector());
        var fill = Constant(b, 0f);
        var dLat = Apply(b, "vector.scale", Apply(b, "vector.add-scalar", x, Constant(b, -Lat0)), Constant(b, Rad));
        var dLon = Apply(b, "vector.scale", Apply(b, "vector.add-scalar", y, Constant(b, -Lon0)), Constant(b, Rad));
        var sLat = Apply(b, "elementwise.scalar.sine", Apply(b, "vector.scale", dLat, Constant(b, 0.5f)), fill);
        var sLon = Apply(b, "elementwise.scalar.sine", Apply(b, "vector.scale", dLon, Constant(b, 0.5f)), fill);
        var c0 = Apply(b, "elementwise.scalar.cosine", Apply(b, "vector.add-scalar", Apply(b, "vector.scale", x, Constant(b, 0f)), Constant(b, Lat0 * Rad)), fill);
        var cl = Apply(b, "elementwise.scalar.cosine", Apply(b, "vector.scale", x, Constant(b, Rad)), fill);
        var term = Apply(b, "vector.multiply", Apply(b, "vector.multiply", Apply(b, "vector.multiply", c0, cl), sLon), sLon);
        var a = Apply(b, "vector.add", Apply(b, "vector.multiply", sLat, sLat), term);
        var asin = Apply(b, "elementwise.scalar.arc-sine", Apply(b, "vector.square-root", a), fill);
        return b.Output("r", Apply(b, "vector.scale", asin, Constant(b, 2.0f * EarthRadius))).Build();
    }

    private static int Apply(MathBlockProgramBuilder builder, string identifier, params int[] nodes) => builder.Apply(identifier, 1, nodes);

    private static int Constant(MathBlockProgramBuilder builder, float value) => builder.Constant(MathBlockValue.Scalar(value));
}
