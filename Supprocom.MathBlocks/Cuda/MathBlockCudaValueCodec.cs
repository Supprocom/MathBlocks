namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Value Codec contract.</summary>
public static class MathBlockCudaValueCodec
{
    /// <summary>Gets the schema version value.</summary>
    // UGG override: UGG7001
    // Why: the number of the encoded layout, a version and no bound.
    public const int SchemaVersion = 1;
    /// <summary>Gets the schema definition of <see cref="MathBlockPrecision.Single"/>: every number is an IEEE binary32 (f32); the slot's scalar cell is 8 bytes of which a Single value uses the first 4.</summary>
    public const string SchemaDefinition = """
        byte-order=little-endian
        slot=scalar:f32,valid:i32,data:u64,scratch:u64,boolean:i32,reserved:i32,rows:i32,columns:i32,count:i32,capacity:i32,scratch-bytes:i32,needed-scratch-units:i32
        invalid=valid:0,count:0,payload:none
        scalar=slot.scalar:f32,payload:none,count:0,rows:0,columns:0
        boolean=slot.boolean:i32,payload:none,count:0,rows:0,columns:0
        complex=payload:[real:f32,imaginary:f32],count:1,rows:0,columns:0,capacity:at-least-1
        vector=payload:f32[count],rows:count,columns:1
        boolean-vector=payload:i32[count],rows:count,columns:1
        matrix=payload:f32[rows*columns],count:rows*columns
        complex-vector=payload:[real:f32,imaginary:f32][count],rows:count,columns:1
        complex-matrix=payload:[real:f32,imaginary:f32][rows*columns],count:rows*columns
        point-set=payload:[x:f32,y:f32][count],rows:count,columns:0
        graph=payload:graph-edge[count],rows:vertex-count,columns:0
        run-set=payload:run[count],rows:count,columns:0
        header-count=static-matrix-product|complex-one|declared-capacity
        read-validity=valid-zero-is-invalid
        capacity=count-must-not-exceed-capacity
        """;

    /// <summary>Gets the schema definition of <see cref="MathBlockPrecision.Double"/>: every number is an IEEE binary64 (f64), the slot's scalar cell holds the whole double, and the kinds that exist in Single only are marked.</summary>
    internal const string SchemaDefinitionDouble = """
        byte-order=little-endian
        slot=scalar:f64,data:u64,scratch:u64,boolean:i32,valid:i32,rows:i32,columns:i32,count:i32,capacity:i32,scratch-bytes:i32,needed-scratch-units:i32
        invalid=valid:0,count:0,payload:none
        scalar=slot.scalar:f64,payload:none,count:0,rows:0,columns:0
        boolean=slot.boolean:i32,payload:none,count:0,rows:0,columns:0
        complex=single-only
        vector=payload:f64[count],rows:count,columns:1
        boolean-vector=payload:i32[count],rows:count,columns:1
        matrix=payload:f64[rows*columns],count:rows*columns
        complex-vector=single-only
        complex-matrix=single-only
        point-set=single-only
        graph=single-only
        run-set=single-only
        header-count=static-matrix-product|complex-one|declared-capacity
        read-validity=valid-zero-is-invalid
        capacity=count-must-not-exceed-capacity
        """;

    /// <summary>Gets the schema value of <see cref="MathBlockPrecision.Single"/>.</summary>
    public static MathBlockCudaValueCodecSchema Schema { get; } =
        new(SchemaVersion, SchemaDefinition);

    /// <summary>Gets the schema fingerprint value of <see cref="MathBlockPrecision.Single"/>.</summary>
    public static string SchemaFingerprint => Schema.Fingerprint;

    private static readonly MathBlockCudaValueCodecSchema DoubleSchema = new(SchemaVersion, SchemaDefinitionDouble);

    /// <summary>Gets the schema of a precision.</summary>
    internal static MathBlockCudaValueCodecSchema SchemaFor(MathBlockPrecision precision) => precision switch
    {
        MathBlockPrecision.Single => Schema,
        MathBlockPrecision.Double => DoubleSchema,
        _ => throw new ArgumentOutOfRangeException(nameof(precision), precision, "The precision is not defined.")
    };

    /// <summary>
    /// Gets the implementation fingerprint value: SHA-256 over the codec schema fingerprint and the bytes that the
    /// codec's own write, header and read paths produce for a fixed, versioned corpus of values, headers and device
    /// slots (every value kind, the edge values, units, shapes and every invalid state). It changes when what the codec
    /// writes or reads changes, and for no other reason.
    /// </summary>
    public static string ImplementationFingerprint => implementationFingerprint.Value;

    private static readonly Lazy<string> implementationFingerprint = new(
        () => MathBlockCudaContractHash.CreateCodecImplementation(
            MathBlockCudaValueCodecCorpus.Version,
            SchemaFingerprint,
            MathBlockCudaContractHash.EncodeCorpus()),
        LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>Computes the device payload size for a value kind and capacity, in <see cref="MathBlockPrecision.Single"/>.</summary>
    public static int GetPayloadByteCount(MathBlockValueKind kind, int capacity) =>
        GetPayloadByteCount(kind, capacity, MathBlockPrecision.Single);

    /// <summary>Computes the device payload size for a value kind and capacity in a precision.</summary>
    /// <exception cref="NotSupportedException">The kind has no payload in the precision: complex values, point sets, graphs and run sets exist in Single only.</exception>
    internal static int GetPayloadByteCount(MathBlockValueKind kind, int capacity, MathBlockPrecision precision) =>
        checked((int)GetPayloadByteCountLong(kind, capacity, precision));

    internal static unsafe long GetPayloadByteCountLong(MathBlockValueKind kind, int capacity, MathBlockPrecision precision)
    {
        if (!Enum.IsDefined(kind))
            throw new ArgumentOutOfRangeException(nameof(kind), kind, "The value kind is not defined.");
        ArgumentOutOfRangeException.ThrowIfNegative(capacity);
        var layout = MathBlockElementLayout.For(precision);
        if (precision == MathBlockPrecision.Double &&
            kind is MathBlockValueKind.Complex or MathBlockValueKind.ComplexVector or MathBlockValueKind.ComplexMatrix or
                MathBlockValueKind.PointSet or MathBlockValueKind.Graph or MathBlockValueKind.RunSet)
        {
            throw new NotSupportedException($"The CUDA value ABI does not support '{kind}' in {precision} precision.");
        }

        return kind switch
        {
            MathBlockValueKind.Scalar or MathBlockValueKind.Boolean => 0L,
            MathBlockValueKind.Vector or MathBlockValueKind.Matrix =>
                checked((long)capacity * layout.ElementBytes),
            MathBlockValueKind.BooleanVector => checked((long)capacity * layout.ValidityBytes),
            MathBlockValueKind.Complex or MathBlockValueKind.ComplexVector or
                MathBlockValueKind.ComplexMatrix or MathBlockValueKind.PointSet =>
                checked((long)capacity * layout.PairBytes),
            MathBlockValueKind.Graph =>
                checked((long)capacity * sizeof(MathBlockCudaGraphEdgeDescriptor)),
            MathBlockValueKind.RunSet =>
                checked((long)capacity * sizeof(MathBlockCudaRunDescriptor)),
            _ => throw new NotSupportedException($"The CUDA value ABI does not support '{kind}'.")
        };
    }

    /// <summary>Gets the number of elements encoded by a typed value.</summary>
    public static int GetElementCount(MathBlockValue value)
    {
        // UGG override: UGG7001
        // Why: a complex value occupies one pair slot (1 element) in the CUDA payload layout, not a configurable bound.
        return value.Type.Kind switch
        {
            MathBlockValueKind.Scalar or MathBlockValueKind.Boolean => 0,
            MathBlockValueKind.Complex => 1,
            MathBlockValueKind.Vector => value.Precision == MathBlockPrecision.Double ? value.AsDoubleVector().Count : value.AsVector().Count,
            MathBlockValueKind.BooleanVector => value.AsBooleanVector().Count,
            MathBlockValueKind.Matrix => value.Precision == MathBlockPrecision.Double
                ? checked(value.AsDoubleMatrix().Rows * value.AsDoubleMatrix().Columns)
                : checked(value.AsMatrix().Rows * value.AsMatrix().Columns),
            MathBlockValueKind.ComplexVector => value.AsComplexVector().Count,
            MathBlockValueKind.ComplexMatrix =>
                checked(value.AsComplexMatrix().Rows * value.AsComplexMatrix().Columns),
            MathBlockValueKind.PointSet => value.AsPointSet().Count,
            MathBlockValueKind.Graph => value.AsGraph().Count,
            MathBlockValueKind.RunSet => value.AsRunSet().Count,
            _ => throw new NotSupportedException(
                $"The CUDA value ABI does not support '{value.Type.Kind}'.")
        };
    }

    /// <summary>Writes the header of a Single slot.</summary>
    /// <remarks>See the overload that takes a precision.</remarks>
    public static unsafe void WriteHeader(
        IntPtr arena,
        int slotOffset,
        ulong payloadPointer,
        ulong scratchPointer,
        int scratchBytes,
        int capacity,
        MathBlockType type,
        bool valid) =>
        WriteHeader(arena, slotOffset, payloadPointer, scratchPointer, scratchBytes, capacity, type, valid, MathBlockPrecision.Single);

    /// <summary>Writes the header of a slot of a precision: the valid flag goes where that precision reads it.</summary>
    /// <remarks>
    /// <paramref name="scratchBytes"/> is the size of the memory at <paramref name="scratchPointer"/>, the
    /// <see cref="MathBlockCudaOperationPlan.ScratchBytes"/> of the plan. An input larger than the planned one needs a new plan: the dispatcher
    /// refuses the slot when the operation needs more than it holds, which ReadValue reports. A size above 0 needs a pointer.
    /// </remarks>
    internal static unsafe void WriteHeader(
        IntPtr arena,
        int slotOffset,
        ulong payloadPointer,
        ulong scratchPointer,
        int scratchBytes,
        int capacity,
        MathBlockType type,
        bool valid,
        MathBlockPrecision precision)
    {
        RequireArena(arena);
        RequireOffset(slotOffset, nameof(slotOffset));
        ArgumentOutOfRangeException.ThrowIfNegative(capacity);
        ArgumentOutOfRangeException.ThrowIfNegative(scratchBytes);
        if (scratchBytes > 0 && scratchPointer == 0)
            throw new ArgumentException($"A scratch of {scratchBytes} bytes needs a scratch pointer.", nameof(scratchPointer));
        var slot = new MathBlockCudaSlotDescriptor
        {
            ScratchBytes = scratchBytes,
            DataPointer = payloadPointer,
            ScratchPointer = scratchPointer,
            Valid = valid && precision == MathBlockPrecision.Single ? 1 : 0,
            Rows = type.Rows,
            Columns = GetColumns(type),
            Count = type.Kind is MathBlockValueKind.Matrix or MathBlockValueKind.ComplexMatrix &&
                    type.Rows > 0 &&
                    type.Columns > 0
                ? MatrixHeaderCount(type, capacity)
                : type.Kind == MathBlockValueKind.Complex
                    ? 1
                    : capacity,
            Capacity = capacity
        };
        *View<MathBlockCudaSlotDescriptor>(arena, slotOffset) = slot;
        if (valid && precision == MathBlockPrecision.Double)
            *View<int>(arena, slotOffset + MathBlockCudaSlotLayout.DoubleValidOffset) = 1;
    }

    // The header count of a matrix slot is rows * columns. A matrix whose shape is known only at run time (matrix.identity@1,
    // state.transition-counts@1) is planned with both dimensions equal to its capacity, so the product is capacity squared, which does not fit an
    // int from a capacity of 46,341; the kernel that publishes the slot writes the shape and count, and the capacity is the bound the header holds.
    private static int MatrixHeaderCount(MathBlockType type, int capacity)
    {
        var product = (long)type.Rows * type.Columns;
        return product > capacity ? capacity : (int)product;
    }

    /// <summary>Writes a formula or typed MathBlocks program in the selected interchange format.</summary>
    public static unsafe void WriteValue(
        IntPtr arena,
        int slotOffset,
        int payloadOffset,
        ulong payloadPointer,
        ulong scratchPointer,
        int capacity,
        MathBlockValue value)
    {
        RequireArena(arena);
        RequireOffset(slotOffset, nameof(slotOffset));
        ArgumentOutOfRangeException.ThrowIfNegative(capacity);
        var count = 0;
        if (value.IsValid)
        {
            count = GetElementCount(value);
            if (count > capacity)
            {
                throw new ArgumentException(
                    $"The CUDA input requires {count} elements, but its capacity is {capacity}.",
                    nameof(value));
            }
        }

        var slot = new MathBlockCudaSlotDescriptor
        {
            ScalarValue = value.IsValid && value.Type.Kind == MathBlockValueKind.Scalar &&
                value.Precision == MathBlockPrecision.Single
                ? value.AsScalar()
                : 0f,
            DataPointer = payloadPointer,
            ScratchPointer = scratchPointer,
            BooleanValue = value.IsValid &&
                value.Type.Kind == MathBlockValueKind.Boolean &&
                value.AsBoolean()
                    ? 1
                    : 0,
            Valid = value.IsValid && value.Precision == MathBlockPrecision.Single ? 1 : 0,
            Rows = GetRows(value, count),
            Columns = GetColumns(value),
            Count = count,
            Capacity = capacity
        };
        if (value.IsValid && count != 0)
            WritePayload(arena, payloadOffset, value, count);
        *View<MathBlockCudaSlotDescriptor>(arena, slotOffset) = slot;
        // The slot reserves 8 bytes for the scalar cell: a Single value is the float of the descriptor, a Double value is the whole 8 bytes, so a
        // Double slot keeps its valid flag after the boolean value.
        if (value.IsValid && value.Precision == MathBlockPrecision.Double)
            *View<int>(arena, slotOffset + MathBlockCudaSlotLayout.DoubleValidOffset) = 1;
        if (value.IsValid && value.Type.Kind == MathBlockValueKind.Scalar && value.Precision == MathBlockPrecision.Double)
            *View<double>(arena, slotOffset + MathBlockCudaSlotLayout.ScalarValueOffset) = value.AsDoubleScalar();
    }

    /// <summary>Reads a formula or typed MathBlocks program from the supplied document.</summary>
    /// <exception cref="InvalidOperationException">The result needs more elements, or the operation more working memory, than the slot was planned with.</exception>
    public static MathBlockValue ReadValue(
        IntPtr arena,
        int slotOffset,
        int payloadOffset,
        MathBlockType type) =>
        ReadValue(arena, slotOffset, payloadOffset, type, MathBlockPrecision.Single);

    /// <summary>Reads a value of a precision from the arena.</summary>
    /// <exception cref="NotSupportedException">The kind exists in Single only.</exception>
    /// <exception cref="InvalidOperationException">The result needs more elements, or the operation more working memory, than the slot was planned with.</exception>
    internal static unsafe MathBlockValue ReadValue(
        IntPtr arena,
        int slotOffset,
        int payloadOffset,
        MathBlockType type,
        MathBlockPrecision precision)
    {
        RequireArena(arena);
        RequireOffset(slotOffset, nameof(slotOffset));
        var slot = *View<MathBlockCudaSlotDescriptor>(arena, slotOffset);
        if (precision == MathBlockPrecision.Double)
            return ReadDoubleValue(arena, slotOffset, payloadOffset, type, slot);
        if (slot.Valid == 0 && DidNotFit(slot, type.Kind))
            throw ResultDidNotFit(slot, null);
        if (slot.Valid == 0)
            return MathBlockValue.Invalid(type, "The CUDA result is invalid. If every result of a kernel is invalid, the kernel was compiled with another MathBlocks version: compile the kernel again with the MathBlocks version the application uses.");
        if (slot.Count < 0 || slot.Count > slot.Capacity)
            throw new InvalidOperationException("The CUDA result count exceeds its arena capacity.");
        return type.Kind switch
        {
            MathBlockValueKind.Scalar => MathBlockValue.Scalar(slot.ScalarValue, type.Unit),
            MathBlockValueKind.Boolean => MathBlockValue.Boolean(slot.BooleanValue != 0),
            MathBlockValueKind.Complex => MathBlockValue.Complex(
                ReadComplex(arena, payloadOffset),
                type.Unit),
            MathBlockValueKind.Vector => MathBlockValue.Vector(
                ReadDoubles(arena, payloadOffset, slot.Count),
                type.Unit),
            MathBlockValueKind.BooleanVector => MathBlockValue.BooleanVector(
                ReadBooleans(arena, payloadOffset, slot.Count)),
            MathBlockValueKind.Matrix => MathBlockValue.Matrix(
                new MathBlockMatrix(
                    slot.Rows,
                    MatrixColumns(slot),
                    ReadDoubles(arena, payloadOffset, slot.Count),
                    takeOwnership: true),
                type.Unit),
            MathBlockValueKind.ComplexVector => MathBlockValue.ComplexVector(
                ReadComplexValues(arena, payloadOffset, slot.Count),
                type.Unit),
            MathBlockValueKind.ComplexMatrix => MathBlockValue.ComplexMatrix(
                new MathBlockComplexMatrix(
                    slot.Rows,
                    MatrixColumns(slot),
                    ReadComplexValues(arena, payloadOffset, slot.Count),
                    takeOwnership: true),
                type.Unit),
            MathBlockValueKind.PointSet => MathBlockValue.PointSet(
                new MathBlockPointSet(ReadPoints(arena, payloadOffset, slot.Count)),
                type.Unit),
            MathBlockValueKind.Graph => MathBlockValue.Graph(
                new MathBlockGraph(slot.Rows, ReadGraphEdges(arena, payloadOffset, slot.Count)),
                type.Unit),
            MathBlockValueKind.RunSet => MathBlockValue.RunSet(
                new MathBlockRunSet(ReadRuns(arena, payloadOffset, slot.Count)),
                type.Unit),
            _ => throw new InvalidOperationException(
                $"Unsupported CUDA output kind '{type.Kind}'.")
        };
    }

    private static unsafe MathBlockValue ReadDoubleValue(
        IntPtr arena,
        int slotOffset,
        int payloadOffset,
        MathBlockType type,
        MathBlockCudaSlotDescriptor slot)
    {
        var invalid = *View<int>(arena, slotOffset + MathBlockCudaSlotLayout.DoubleValidOffset) == 0;
        if (invalid && DidNotFit(slot, type.Kind))
            throw ResultDidNotFit(slot, null);
        if (invalid)
            return MathBlockValue.InvalidDouble(type, "The CUDA result is invalid.");
        if (slot.Count < 0 || slot.Count > slot.Capacity)
            throw new InvalidOperationException("The CUDA result count exceeds its arena capacity.");
        switch (type.Kind)
        {
            case MathBlockValueKind.Scalar:
                return MathBlockValue.Scalar(
                    *View<double>(arena, slotOffset + MathBlockCudaSlotLayout.ScalarValueOffset),
                    type.Unit);
            case MathBlockValueKind.Boolean:
                return MathBlockValue.Boolean(slot.BooleanValue != 0);
            case MathBlockValueKind.Vector:
                return MathBlockValue.DoubleVector(ReadDoublePayload(arena, payloadOffset, slot.Count), type.Unit, takeOwnership: true);
            case MathBlockValueKind.BooleanVector:
                return MathBlockValue.BooleanVector(ReadBooleans(arena, payloadOffset, slot.Count));
            case MathBlockValueKind.Matrix:
                return MathBlockValue.Matrix(
                    new MathBlockDoubleMatrix(slot.Rows, slot.Columns, ReadDoublePayload(arena, payloadOffset, slot.Count)),
                    type.Unit);
            default:
                throw new NotSupportedException($"The CUDA value ABI does not support '{type.Kind}' in Double precision.");
        }
    }

    // The device writes the size a result needs into count and clears valid when that size is above the capacity; a result refused for another reason
    // holds no such count (a scalar operation never writes it), so an invalid slot with a count above its capacity did not fit. A complex result is one
    // element, which every dispatched complex operation has room for, while the header of a complex slot says count 1 also where no element is
    // planned (an operation that is always invalid), so the count of a complex slot says nothing. A slot of any kind that the dispatcher refused for
    // too little working memory holds the needed units, and one that depends on a slot that did not fit holds the amount handed on to it, a
    // negative number (DeviceDispatchModule).
    internal static bool DidNotFit(MathBlockCudaSlotDescriptor slot, MathBlockValueKind kind) =>
        slot.NeededScratchUnits != 0 || (kind != MathBlockValueKind.Complex && slot.Count > slot.Capacity);

    internal static InvalidOperationException ResultDidNotFit(MathBlockCudaSlotDescriptor slot, string? operationIdentity)
    {
        var operation = operationIdentity is null ? string.Empty : $" of operation '{operationIdentity}'";
        if (slot.NeededScratchUnits < 0)
        {
            var carried = -(long)slot.NeededScratchUnits;
            var missing = (carried & 1L) != 0L
                ? $"capacity: at least {carried >> 1} elements are needed"
                : $"working memory: at least {(carried >> 1) * 8L} bytes of working memory are needed";
            return new InvalidOperationException(
                $"The CUDA result{operation} was not computed, because it depends on a result that did not fit its planned {missing}. " +
                "An earlier operation may be the one that needs it. Plan with prototype inputs that cover the largest shapes you launch.");
        }

        var shortfall = slot.NeededScratchUnits > 0
            ? $"does not fit its planned working memory: it needs at least {slot.NeededScratchUnits * 8L} bytes of working memory and {slot.ScratchBytes} were planned"
            : $"does not fit its planned capacity: it needs at least {slot.Count} elements and {slot.Capacity} were planned";
        return new InvalidOperationException(
            $"The CUDA result{operation} {shortfall}. " +
            $"Plan with prototype inputs that cover the largest shapes you launch, and give the slot the planned {(slot.NeededScratchUnits > 0 ? "ScratchBytes" : "capacity")}.");
    }

    private static unsafe double[] ReadDoublePayload(IntPtr arena, int payloadOffset, int count)
    {
        var values = new double[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<double>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = source[index];
        return values;
    }

    private static unsafe void WriteDoublePayload(IntPtr arena, int payloadOffset, MathBlockValue value, int count)
    {
        var destination = View<double>(arena, payloadOffset);
        if (value.Type.Kind == MathBlockValueKind.Vector)
        {
            var source = value.AsDoubleVector();
            for (var index = 0; index < count; index++)
                destination[index] = source[index];
        }
        else
        {
            var source = value.AsDoubleMatrix();
            var index = 0;
            for (var row = 0; row < source.Rows; row++)
                for (var column = 0; column < source.Columns; column++)
                    destination[index++] = source[row, column];
        }
    }

    private static unsafe void WriteSinglePayload(IntPtr arena, int payloadOffset, MathBlockValue value, int count)
    {
        var destination = View<float>(arena, payloadOffset);
        if (value.Type.Kind == MathBlockValueKind.Vector)
        {
            var source = value.AsVector();
            for (var index = 0; index < count; index++)
                destination[index] = source[index];
        }
        else
        {
            var source = value.AsMatrix();
            var index = 0;
            for (var row = 0; row < source.Rows; row++)
                for (var column = 0; column < source.Columns; column++)
                    destination[index++] = source[row, column];
        }
    }

    private static unsafe void WritePayload(
        IntPtr arena,
        int payloadOffset,
        MathBlockValue value,
        int count)
    {
        RequirePayload(payloadOffset);
        if (value.Precision == MathBlockPrecision.Double && value.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.Matrix)
        {
            WriteDoublePayload(arena, payloadOffset, value, count);
        }
        else if (value.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.Matrix)
        {
            WriteSinglePayload(arena, payloadOffset, value, count);
        }
        else if (value.Type.Kind == MathBlockValueKind.BooleanVector)
        {
            var source = value.AsBooleanVector();
            var destination = View<int>(arena, payloadOffset);
            for (var index = 0; index < count; index++)
                destination[index] = source[index] ? 1 : 0;
        }
        else if (value.Type.Kind == MathBlockValueKind.Complex)
        {
            var source = value.AsComplex();
            var destination = View<float>(arena, payloadOffset);
            destination[0] = source.Real;
            destination[1] = source.Imaginary;
        }
        else if (value.Type.Kind is MathBlockValueKind.ComplexVector or
                 MathBlockValueKind.ComplexMatrix)
        {
            var destination = View<float>(arena, payloadOffset);
            if (value.Type.Kind == MathBlockValueKind.ComplexVector)
            {
                var source = value.AsComplexVector();
                for (var index = 0; index < count; index++)
                {
                    destination[index * 2] = source[index].Real;
                    destination[index * 2 + 1] = source[index].Imaginary;
                }
            }
            else
            {
                var source = value.AsComplexMatrix();
                var index = 0;
                for (var row = 0; row < source.Rows; row++)
                    for (var column = 0; column < source.Columns; column++)
                    {
                        var item = source[row, column];
                        destination[index * 2] = item.Real;
                        destination[index * 2 + 1] = item.Imaginary;
                        index++;
                    }
            }
        }
        else if (value.Type.Kind == MathBlockValueKind.PointSet)
        {
            var source = value.AsPointSet();
            var destination = View<float>(arena, payloadOffset);
            for (var index = 0; index < count; index++)
            {
                destination[index * 2] = source[index].X;
                destination[index * 2 + 1] = source[index].Y;
            }
        }
        else if (value.Type.Kind == MathBlockValueKind.Graph)
        {
            var source = value.AsGraph();
            var destination = View<MathBlockCudaGraphEdgeDescriptor>(arena, payloadOffset);
            for (var index = 0; index < count; index++)
            {
                destination[index] = new MathBlockCudaGraphEdgeDescriptor
                {
                    From = source[index].From,
                    To = source[index].To,
                    Weight = source[index].Weight
                };
            }
        }
        else if (value.Type.Kind == MathBlockValueKind.RunSet)
        {
            var source = value.AsRunSet();
            var destination = View<MathBlockCudaRunDescriptor>(arena, payloadOffset);
            for (var index = 0; index < count; index++)
            {
                destination[index] = new MathBlockCudaRunDescriptor
                {
                    Start = source[index].Start,
                    Length = source[index].Length,
                    Value = source[index].Value
                };
            }
        }
    }

    private static int GetRows(MathBlockValue value, int count)
    {
        if (!value.IsValid)
            return value.Type.Rows;
        return value.Type.Kind switch
        {
            MathBlockValueKind.Matrix => value.Precision == MathBlockPrecision.Double ? value.AsDoubleMatrix().Rows : value.AsMatrix().Rows,
            MathBlockValueKind.ComplexMatrix => value.AsComplexMatrix().Rows,
            MathBlockValueKind.Graph => value.AsGraph().VertexCount,
            MathBlockValueKind.Scalar or MathBlockValueKind.Boolean or MathBlockValueKind.Complex => 0,
            _ => count
        };
    }

    // A vector says it is a vector: columns is 1, empty or not. A scalar has 0, a matrix its own count.
    private static int GetColumns(MathBlockType type) =>
        type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector or MathBlockValueKind.ComplexVector
            ? 1
            : type.Columns;

    private static int GetColumns(MathBlockValue value)
    {
        if (!value.IsValid)
            return GetColumns(value.Type);
        return value.Type.Kind switch
        {
            MathBlockValueKind.Matrix => value.Precision == MathBlockPrecision.Double ? value.AsDoubleMatrix().Columns : value.AsMatrix().Columns,
            MathBlockValueKind.ComplexMatrix => value.AsComplexMatrix().Columns,
            _ => GetColumns(value.Type)
        };
    }

    // The matrix takes the array that was read, so it is not checked again: a dimension can be 0, and the shape has to give the count.
    private static int MatrixColumns(MathBlockCudaSlotDescriptor slot)
    {
        if (slot.Rows < 0 || slot.Columns < 0 || (long)slot.Rows * slot.Columns != slot.Count)
            throw new InvalidOperationException("The CUDA result shape does not match its count.");
        return slot.Columns;
    }

    private static unsafe Complex ReadComplex(IntPtr arena, int payloadOffset)
    {
        RequirePayload(payloadOffset);
        var source = View<float>(arena, payloadOffset);
        return new Complex(source[0], source[1]);
    }

    private static unsafe Complex[] ReadComplexValues(IntPtr arena, int payloadOffset, int count)
    {
        var values = new Complex[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<float>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = new Complex(source[index * 2], source[index * 2 + 1]);
        return values;
    }

    private static unsafe MathBlockPoint[] ReadPoints(IntPtr arena, int payloadOffset, int count)
    {
        var values = new MathBlockPoint[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<float>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = new MathBlockPoint(source[index * 2], source[index * 2 + 1]);
        return values;
    }

    private static unsafe MathBlockGraphEdge[] ReadGraphEdges(
        IntPtr arena,
        int payloadOffset,
        int count)
    {
        var values = new MathBlockGraphEdge[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<MathBlockCudaGraphEdgeDescriptor>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = new MathBlockGraphEdge(source[index].From, source[index].To, source[index].Weight);
        return values;
    }

    private static unsafe MathBlockRun[] ReadRuns(IntPtr arena, int payloadOffset, int count)
    {
        var values = new MathBlockRun[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<MathBlockCudaRunDescriptor>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = new MathBlockRun(source[index].Start, source[index].Length, source[index].Value);
        return values;
    }

    private static unsafe float[] ReadDoubles(IntPtr arena, int payloadOffset, int count)
    {
        var values = new float[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<float>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = source[index];
        return values;
    }

    private static unsafe bool[] ReadBooleans(IntPtr arena, int payloadOffset, int count)
    {
        var values = new bool[count];
        if (count == 0)
            return values;
        RequirePayload(payloadOffset);
        var source = View<int>(arena, payloadOffset);
        for (var index = 0; index < count; index++)
            values[index] = source[index] != 0;
        return values;
    }

    // The arena is the caller's block of device memory; every typed view of it is made here.
    [UnnecessaryGuardGuard.GuardBoundary]
    internal static unsafe T* View<T>(IntPtr arena, int byteOffset)
        where T : unmanaged => (T*)((byte*)arena + byteOffset);

    private static void RequireArena(IntPtr arena)
    {
        if (arena == IntPtr.Zero)
            throw new ArgumentException("The CUDA arena pointer is required.", nameof(arena));
    }

    private static void RequireOffset(int offset, string parameterName)
    {
        if (offset < 0)
            throw new ArgumentOutOfRangeException(parameterName);
    }

    private static void RequirePayload(int payloadOffset)
    {
        if (payloadOffset < 0)
            throw new InvalidOperationException("The CUDA value has no payload allocation.");
    }
}
