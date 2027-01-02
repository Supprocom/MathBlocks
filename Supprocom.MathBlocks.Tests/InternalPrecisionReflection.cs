using System.Globalization;
using System.Reflection;
using System.Runtime.ExceptionServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

internal static class InternalPrecisionReflection
{
    private const BindingFlags StaticFlags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;
    private const BindingFlags InstanceFlags = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;

    private static readonly Assembly Library = typeof(MathBlockValue).Assembly;
    private static readonly Type ValueType = typeof(MathBlockValue);
    private static readonly Type DomainOptionsType = typeof(MathBlockDomainOptions);
    private static readonly Type CodecType = typeof(MathBlockCudaValueCodec);
    private static readonly Type DeviceModuleType = typeof(MathBlockCudaDeviceModule);

    internal static readonly Type PrecisionType = Library.GetType("Supprocom.MathBlocks.MathBlockPrecision", throwOnError: true)!;
    internal static readonly Type DoubleRouteType = Library.GetType("Supprocom.MathBlocks.MathBlockDoubleRoute", throwOnError: true)!;
    internal static readonly Type DoubleVectorType = Library.GetType("Supprocom.MathBlocks.MathBlockDoubleVector", throwOnError: true)!;
    internal static readonly Type DoubleMatrixType = Library.GetType("Supprocom.MathBlocks.MathBlockDoubleMatrix", throwOnError: true)!;
    internal static readonly Type FusedResultType = Library.GetType("Supprocom.MathBlocks.MathBlockFusedResult", throwOnError: true)!;

    internal static object SinglePrecision { get; } = Enum.Parse(PrecisionType, "Single");
    internal static object DoublePrecision { get; } = Enum.Parse(PrecisionType, "Double");
    internal static object NativeRoute { get; } = Enum.Parse(DoubleRouteType, "Native");
    internal static object EmulatedRoute { get; } = Enum.Parse(DoubleRouteType, "Emulated");

    internal static string SchemaDefinitionDouble { get; } =
        (string)CodecType.GetField("SchemaDefinitionDouble", StaticFlags)!.GetRawConstantValue()!;

    private static readonly MethodInfo DomainOptionsPrecisionGetter =
        DomainOptionsType.GetProperty("Precision", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo DomainOptionsPrecisionSetter =
        DomainOptionsType.GetProperty("Precision", InstanceFlags)!.GetSetMethod(nonPublic: true)!;
    private static readonly MethodInfo DomainOptionsDoubleRouteGetter =
        DomainOptionsType.GetProperty("DoubleRoute", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo DomainOptionsDoubleRouteSetter =
        DomainOptionsType.GetProperty("DoubleRoute", InstanceFlags)!.GetSetMethod(nonPublic: true)!;

    private static readonly MethodInfo ValuePrecisionGetter =
        ValueType.GetProperty("Precision", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo ValueInvalidDoubleMethod =
        ValueType.GetMethod("InvalidDouble", StaticFlags, null, [typeof(MathBlockType), typeof(string)], null)!;
    private static readonly MethodInfo ValueScalarMethod =
        ValueType.GetMethod("Scalar", StaticFlags, null, [typeof(double)], null)!;
    private static readonly MethodInfo ValueScalarWithUnitMethod =
        ValueType.GetMethod("Scalar", StaticFlags, null, [typeof(double), typeof(MathBlockUnit)], null)!;
    private static readonly MethodInfo ValueDoubleVectorMethod =
        ValueType.GetMethod("DoubleVector", StaticFlags, null, [typeof(IEnumerable<double>), typeof(MathBlockUnit)], null)!;
    private static readonly MethodInfo ValueMatrixMethod =
        ValueType.GetMethod("Matrix", StaticFlags, null, [DoubleMatrixType], null)!;
    private static readonly MethodInfo ValueMatrixWithUnitMethod =
        ValueType.GetMethod("Matrix", StaticFlags, null, [DoubleMatrixType, typeof(MathBlockUnit)], null)!;
    private static readonly MethodInfo ValueAsDoubleScalarMethod =
        ValueType.GetMethod("AsDoubleScalar", InstanceFlags, null, Type.EmptyTypes, null)!;
    private static readonly MethodInfo ValueAsDoubleVectorMethod =
        ValueType.GetMethod("AsDoubleVector", InstanceFlags, null, Type.EmptyTypes, null)!;
    private static readonly MethodInfo ValueAsDoubleMatrixMethod =
        ValueType.GetMethod("AsDoubleMatrix", InstanceFlags, null, Type.EmptyTypes, null)!;

    private static readonly ConstructorInfo DoubleVectorConstructor =
        DoubleVectorType.GetConstructor(InstanceFlags, null, [typeof(IEnumerable<double>)], null)!;
    private static readonly ConstructorInfo DoubleMatrixConstructor =
        DoubleMatrixType.GetConstructor(InstanceFlags, null, [typeof(int), typeof(int), typeof(IEnumerable<double>)], null)!;
    private static readonly MethodInfo DoubleMatrixRowsGetter =
        DoubleMatrixType.GetProperty("Rows", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo DoubleMatrixColumnsGetter =
        DoubleMatrixType.GetProperty("Columns", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo DoubleMatrixItemGetter =
        DoubleMatrixType.GetMethod("get_Item", InstanceFlags, null, [typeof(int), typeof(int)], null)!;
    private static readonly MethodInfo DoubleMatrixToArrayMethod =
        DoubleMatrixType.GetMethod("ToArray", InstanceFlags, null, Type.EmptyTypes, null)!;

    private static readonly MethodInfo ExecutionResultPrecisionGetter =
        typeof(MathBlockExecutionResult).GetProperty("Precision", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedResultPrecisionGetter =
        FusedResultType.GetProperty("Precision", InstanceFlags)!.GetGetMethod(nonPublic: true)!;

    private static readonly MethodInfo FusedResultPrecisionSetter =
        FusedResultType.GetProperty("Precision", InstanceFlags)!.GetSetMethod(nonPublic: true)!;

    private static readonly MethodInfo CodecDidNotFitMethod = CodecType.GetMethod("DidNotFit", StaticFlags)!;
    private static readonly MethodInfo CodecResultDidNotFitMethod = CodecType.GetMethod("ResultDidNotFit", StaticFlags)!;

    private static readonly MethodInfo CodecSchemaForMethod =
        CodecType.GetMethod("SchemaFor", StaticFlags, null, [PrecisionType], null)!;
    private static readonly MethodInfo CodecGetPayloadByteCountMethod =
        CodecType.GetMethod("GetPayloadByteCount", StaticFlags, null, [typeof(MathBlockValueKind), typeof(int), PrecisionType], null)!;
    private static readonly MethodInfo CodecReadValueMethod =
        CodecType.GetMethod("ReadValue", StaticFlags, null, [typeof(IntPtr), typeof(int), typeof(int), typeof(MathBlockType), PrecisionType], null)!;
    private static readonly MethodInfo CodecWriteHeaderMethod =
        CodecType.GetMethod("WriteHeader", StaticFlags, null, [typeof(IntPtr), typeof(int), typeof(ulong), typeof(ulong), typeof(int), typeof(int), typeof(MathBlockType), typeof(bool), PrecisionType], null)!;

    private static readonly MethodInfo DeviceValueElementBytesMethod =
        DeviceModuleType.GetMethod("GetElementwiseValueElementBytes", StaticFlags, null, [PrecisionType], null)!;
    private static readonly MethodInfo DeviceValidityElementBytesMethod =
        DeviceModuleType.GetMethod("GetElementwiseValidityElementBytes", StaticFlags, null, [PrecisionType], null)!;

    internal static object PrecisionFromRaw(int value) => Enum.ToObject(PrecisionType, value);

    internal static object DoubleRouteFromRaw(int value) => Enum.ToObject(DoubleRouteType, value);

    internal static int ToInt32(object enumValue) => Convert.ToInt32(enumValue, CultureInfo.InvariantCulture);

    internal static MathBlockDomainOptions CreateDomainOptions(object? precision = null, object? doubleRoute = null) =>
        SetPrecisionAndRoute(new MathBlockDomainOptions(), precision, doubleRoute);

    internal static MathBlockDomainOptions SetPrecisionAndRoute(
        MathBlockDomainOptions options,
        object? precision = null,
        object? doubleRoute = null)
    {
        if (precision is not null)
            _ = Invoke(DomainOptionsPrecisionSetter, options, [precision]);
        if (doubleRoute is not null)
            _ = Invoke(DomainOptionsDoubleRouteSetter, options, [doubleRoute]);
        return options;
    }

    internal static object GetPrecision(MathBlockDomainOptions options) =>
        Invoke(DomainOptionsPrecisionGetter, options, null)!;

    internal static object GetDoubleRoute(MathBlockDomainOptions options) =>
        Invoke(DomainOptionsDoubleRouteGetter, options, null)!;

    internal static object GetPrecision(MathBlockValue value) =>
        Invoke(ValuePrecisionGetter, value, null)!;

    internal static MathBlockValue InvalidDouble(MathBlockType type, string reason) =>
        (MathBlockValue)Invoke(ValueInvalidDoubleMethod, null, [type, reason])!;

    internal static MathBlockValue DoubleScalar(double value) =>
        (MathBlockValue)Invoke(ValueScalarMethod, null, [value])!;

    internal static MathBlockValue DoubleScalar(double value, MathBlockUnit unit) =>
        (MathBlockValue)Invoke(ValueScalarWithUnitMethod, null, [value, unit])!;

    internal static MathBlockValue DoubleVector(IEnumerable<double> values, MathBlockUnit unit = default) =>
        (MathBlockValue)Invoke(ValueDoubleVectorMethod, null, [values, unit])!;

    internal static IReadOnlyList<double> CreateDoubleVector(IEnumerable<double> values) =>
        (IReadOnlyList<double>)InvokeConstructor(DoubleVectorConstructor, [values]);

    internal static DoubleMatrixView CreateDoubleMatrix(int rows, int columns, IEnumerable<double> values) =>
        new(InvokeConstructor(DoubleMatrixConstructor, [rows, columns, values]));

    internal static MathBlockValue DoubleMatrixValue(DoubleMatrixView matrix) =>
        (MathBlockValue)Invoke(ValueMatrixMethod, null, [matrix.Instance])!;

    internal static MathBlockValue DoubleMatrixValue(DoubleMatrixView matrix, MathBlockUnit unit) =>
        (MathBlockValue)Invoke(ValueMatrixWithUnitMethod, null, [matrix.Instance, unit])!;

    internal static double AsDoubleScalar(MathBlockValue value) =>
        (double)Invoke(ValueAsDoubleScalarMethod, value, null)!;

    internal static IReadOnlyList<double> AsDoubleVector(MathBlockValue value) =>
        (IReadOnlyList<double>)Invoke(ValueAsDoubleVectorMethod, value, null)!;

    internal static DoubleMatrixView AsDoubleMatrix(MathBlockValue value) =>
        new(Invoke(ValueAsDoubleMatrixMethod, value, null)!);

    internal static object GetPrecision(MathBlockExecutionResult result) =>
        Invoke(ExecutionResultPrecisionGetter, result, null)!;

    internal static object GetPrecision(MathBlockFusedTestSupport.ReflectedFusedResult result) =>
        Invoke(FusedResultPrecisionGetter, result.Instance, null)!;

    internal static object GetPrecision(object result) =>
        Invoke(FusedResultPrecisionGetter, result is MathBlockFusedTestSupport.ReflectedFusedResult wrapped ? wrapped.Instance : result, null)!;

    internal static void SetPrecision(MathBlockFusedTestSupport.ReflectedFusedResult result, object precision) =>
        _ = Invoke(FusedResultPrecisionSetter, result.Instance, [precision]);

    internal static void SetPrecision(object result, object precision) =>
        _ = Invoke(FusedResultPrecisionSetter, result is MathBlockFusedTestSupport.ReflectedFusedResult wrapped ? wrapped.Instance : result, [precision]);

    internal static bool DidNotFit(MathBlockCudaSlotDescriptor slot, MathBlockValueKind kind) =>
        (bool)Invoke(CodecDidNotFitMethod, null, [slot, kind])!;

    internal static InvalidOperationException ResultDidNotFit(MathBlockCudaSlotDescriptor slot, string? operationIdentity) =>
        (InvalidOperationException)Invoke(CodecResultDidNotFitMethod, null, [slot, operationIdentity])!;

    internal static MathBlockCudaValueCodecSchema SchemaFor(object precision) =>
        (MathBlockCudaValueCodecSchema)Invoke(CodecSchemaForMethod, null, [precision])!;

    internal static int GetPayloadByteCount(MathBlockValueKind kind, int capacity, object precision) =>
        (int)Invoke(CodecGetPayloadByteCountMethod, null, [kind, capacity, precision])!;

    internal static MathBlockValue ReadValue(IntPtr arena, int slotOffset, int payloadOffset, MathBlockType type, object precision) =>
        (MathBlockValue)Invoke(CodecReadValueMethod, null, [arena, slotOffset, payloadOffset, type, precision])!;

    internal static void WriteHeader(
        IntPtr arena,
        int slotOffset,
        ulong payloadPointer,
        ulong scratchPointer,
        int scratchBytes,
        int capacity,
        MathBlockType type,
        bool valid,
        object precision) =>
        _ = Invoke(CodecWriteHeaderMethod, null, [arena, slotOffset, payloadPointer, scratchPointer, scratchBytes, capacity, type, valid, precision]);

    internal static int GetElementwiseValueElementBytes(object precision) =>
        (int)Invoke(DeviceValueElementBytesMethod, null, [precision])!;

    internal static int GetElementwiseValidityElementBytes(object precision) =>
        (int)Invoke(DeviceValidityElementBytesMethod, null, [precision])!;

    private static object? Invoke(MethodInfo method, object? instance, object?[]? arguments)
    {
        try
        {
            return method.Invoke(instance, arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            ExceptionDispatchInfo.Capture(exception.InnerException).Throw();
            throw;
        }
    }

    private static object InvokeConstructor(ConstructorInfo constructor, object?[] arguments)
    {
        try
        {
            return constructor.Invoke(arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            ExceptionDispatchInfo.Capture(exception.InnerException).Throw();
            throw;
        }
    }

    internal sealed class DoubleMatrixView
    {
        internal DoubleMatrixView(object instance) => Instance = instance;

        internal object Instance { get; }

        internal int Rows => (int)Invoke(DoubleMatrixRowsGetter, Instance, null)!;

        internal int Columns => (int)Invoke(DoubleMatrixColumnsGetter, Instance, null)!;

        internal double this[int row, int column] =>
            (double)Invoke(DoubleMatrixItemGetter, Instance, [row, column])!;

        internal double[] ToArray() =>
            (double[])Invoke(DoubleMatrixToArrayMethod, Instance, null)!;
    }
}
