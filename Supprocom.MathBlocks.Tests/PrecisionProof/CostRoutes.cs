namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>The names of the routes in the TSV files, and the options a route and a precision run with.</summary>
internal static class CostRoutes
{
    /// <summary>Gets the name of the route in the route column.</summary>
    internal static string Name(CostRoute route) => route switch
    {
        CostRoute.CoreClr => "coreclr",
        CostRoute.Device => "device",
        CostRoute.DeviceSoft => "device-soft",
        _ => throw new ArgumentOutOfRangeException(nameof(route), route, "Unknown route.")
    };

    /// <summary>Parses a route name; also accepts the enum name, in any case.</summary>
    internal static CostRoute Parse(string text)
    {
        var trimmed = text.Trim();
        foreach (var route in Enum.GetValues<CostRoute>())
        {
            if (string.Equals(trimmed, Name(route), StringComparison.OrdinalIgnoreCase) || string.Equals(trimmed, route.ToString(), StringComparison.OrdinalIgnoreCase))
                return route;
        }

        throw new ArgumentException("Unknown route " + text + "; use coreclr, device or device-soft.", nameof(text));
    }

    /// <summary>The domain options of one precision on one route. A soft route has no meaning for Single.</summary>
    internal static MathBlockDomainOptions Options(CostRoute route, MathBlockPrecision precision) => new()
    {
        Precision = precision,
        DoubleRoute = route == CostRoute.DeviceSoft ? MathBlockDoubleRoute.Emulated : MathBlockDoubleRoute.Native
    };

    /// <summary>Whether the combination is timed: the soft route exists for Double only.</summary>
    internal static bool Applies(CostRoute route, MathBlockPrecision precision) => route != CostRoute.DeviceSoft || precision == MathBlockPrecision.Double;
}
