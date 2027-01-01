using System.Reflection;
using System.Runtime.ExceptionServices;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Accesses internalized double-precision types and members in Supprocom.MathBlocks via reflection.</summary>
internal static class CostPrecisionReflection
{
    private const string SingleName = "Single";
    private const string DoubleName = "Double";

    private const BindingFlags StaticAny = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;
    private const BindingFlags InstanceAny = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;

    private static readonly Assembly MathBlocksAssembly = typeof(MathBlockValue).Assembly;
    private static readonly Type PrecisionType = RequireType("Supprocom.MathBlocks.MathBlockPrecision");
    private static readonly Type DoubleRouteType = RequireType("Supprocom.MathBlocks.MathBlockDoubleRoute");
    private static readonly object SinglePrecisionValue = Enum.Parse(PrecisionType, SingleName, ignoreCase: false);
    private static readonly object DoublePrecisionValue = Enum.Parse(PrecisionType, DoubleName, ignoreCase: false);
    private static readonly object NativeDoubleRouteValue = Enum.Parse(DoubleRouteType, "Native", ignoreCase: false);
    private static readonly object EmulatedDoubleRouteValue = Enum.Parse(DoubleRouteType, "Emulated", ignoreCase: false);
    private static readonly MethodInfo DomainOptionsSetPrecision = RequirePropertySetter(typeof(MathBlockDomainOptions), "Precision");
    private static readonly MethodInfo DomainOptionsSetDoubleRoute = RequirePropertySetter(typeof(MathBlockDomainOptions), "DoubleRoute");
    private static readonly MethodInfo DoubleScalarMethod = RequireMethod(typeof(MathBlockValue), "Scalar", [typeof(double)]);
    private static readonly MethodInfo DoubleVectorMethod = RequireMethod(typeof(MathBlockValue), "DoubleVector", [typeof(IEnumerable<double>), typeof(MathBlockUnit)]);

    /// <summary>Parses a precision name against the runtime precision enum and returns its canonical name.</summary>
    internal static string ParsePrecision(string name)
    {
        var parsed = Enum.Parse(PrecisionType, name, ignoreCase: true);
        if (!Enum.IsDefined(PrecisionType, parsed))
            throw new ArgumentException("Unknown precision " + name + "; use single or double.", nameof(name));
        return parsed.ToString() ?? throw new InvalidOperationException("Parsed precision value has no name.");
    }

    /// <summary>Gets whether the canonical precision name represents IEEE binary64.</summary>
    internal static bool IsDouble(string precision) =>
        string.Equals(precision, DoubleName, StringComparison.Ordinal);

    /// <summary>Creates domain options configured for the specified precision and double-precision route.</summary>
    internal static MathBlockDomainOptions CreateDomainOptions(string precision, bool emulatedDoubleRoute)
    {
        var options = new MathBlockDomainOptions();
        var precisionValue = IsDouble(precision) ? DoublePrecisionValue : SinglePrecisionValue;
        var routeValue = emulatedDoubleRoute ? EmulatedDoubleRouteValue : NativeDoubleRouteValue;
        InvokeCore(DomainOptionsSetPrecision, options, [precisionValue], out _);
        InvokeCore(DomainOptionsSetDoubleRoute, options, [routeValue], out _);
        return options;
    }

    /// <summary>Creates a double-precision scalar value via <c>MathBlockValue.Scalar(double)</c>.</summary>
    internal static MathBlockValue DoubleScalar(double value)
    {
        InvokeCore(DoubleScalarMethod, null, [value], out var result);
        return result is MathBlockValue scalar
            ? scalar
            : throw new InvalidOperationException("MathBlockValue.Scalar(double) returned an unexpected value.");
    }

    /// <summary>Creates a double-precision vector value via <c>MathBlockValue.DoubleVector(IEnumerable&lt;double&gt;, MathBlockUnit)</c>.</summary>
    internal static MathBlockValue DoubleVector(double[] values)
    {
        InvokeCore(DoubleVectorMethod, null, [values, default(MathBlockUnit)], out var result);
        return result is MathBlockValue vector
            ? vector
            : throw new InvalidOperationException("MathBlockValue.DoubleVector returned an unexpected value.");
    }

    private static Type RequireType(string fullName) =>
        MathBlocksAssembly.GetType(fullName, throwOnError: true)
        ?? throw new InvalidOperationException("Missing runtime type: " + fullName);

    private static MethodInfo RequirePropertySetter(Type declaringType, string propertyName)
    {
        var property = declaringType.GetProperty(propertyName, InstanceAny)
            ?? throw new InvalidOperationException($"Missing property {declaringType.FullName}.{propertyName}.");
        return property.GetSetMethod(nonPublic: true)
            ?? throw new InvalidOperationException($"Missing setter for {declaringType.FullName}.{propertyName}.");
    }

    private static MethodInfo RequireMethod(Type declaringType, string methodName, Type[] parameterTypes) =>
        declaringType.GetMethod(methodName, StaticAny, binder: null, parameterTypes, modifiers: null)
        ?? throw new InvalidOperationException($"Missing static method {declaringType.FullName}.{methodName}.");

    private static void InvokeCore(MethodInfo method, object? instance, object?[] parameters, out object? result)
    {
        try
        {
            result = method.Invoke(instance, parameters);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            result = null;
            ExceptionDispatchInfo.Capture(exception.InnerException).Throw();
        }
    }
}
