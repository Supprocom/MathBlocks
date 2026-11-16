using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// Runs the twins on the device through the module's own dispatch: the setup kernel builds the slots, then the module's grid-striped <c>mathblocks_elementwise</c> kernel runs with the
/// opcode of the identity's contract (the contract opcode, with no vector mask: the kernel reads the argument kinds from the slots). It also runs the scalar operation of the same source
/// through the scalar family's dispatch as the per-row reference, and times either with CUDA events.
/// </summary>
internal sealed class TwinDeviceRig : IDisposable
{
    private const int ElementwiseBlock = 128;
    private const int ReferenceBlock = 256;
    private const int SlotBytes = 256;
    private const int Batch = 4;

    private readonly TwinDeviceSession session;
    private readonly int rows;
    private readonly ulong first;
    private readonly ulong second;
    private readonly ulong operands;
    private readonly ulong pointers;
    private readonly ulong outputSlot;
    private readonly ulong output;
    private readonly ulong referenceValues;
    private readonly ulong referenceValid;
    private readonly IntPtr setup;
    private readonly IntPtr elementwise;
    private readonly IntPtr reference;

    /// <summary>Compiles the consumer kernels after the module source for the options (the defaults when null) and allocates the buffers for the given number of rows.</summary>
    internal TwinDeviceRig(int rows, MathBlockDomainOptions? options)
    {
        this.rows = rows;
        session = new TwinDeviceSession(TwinKernels.Source, "twin-proof.cu", options);
        first = session.Allocate(rows * (long)sizeof(double));
        second = session.Allocate(rows * (long)sizeof(double));
        operands = session.Allocate(3L * SlotBytes);
        pointers = session.Allocate(4L * IntPtr.Size);
        outputSlot = session.Allocate(SlotBytes);
        output = session.Allocate(rows * (long)sizeof(double));
        referenceValues = session.Allocate(rows * (long)sizeof(double));
        referenceValid = session.Allocate(rows * (long)sizeof(int));
        setup = session.Function("twin_setup");
        elementwise = session.Function("mathblocks_elementwise");
        reference = session.Function("twin_scalar_reference");
    }

    /// <summary>Uploads the two operand columns.</summary>
    internal void Upload(double[] firstValues, double[] secondValues)
    {
        TwinDeviceSession.Upload(first, firstValues);
        TwinDeviceSession.Upload(second, secondValues);
    }

    /// <summary>Runs the value form and the sibling of an identity over the uploaded operands and returns the rows they wrote.</summary>
    internal TwinRows Run(TwinIdentity identity, TwinShape shape, double firstScalar, double secondScalar, double fill)
    {
        Launch(identity, shape, false, firstScalar, secondScalar, fill);
        TwinDeviceSession.Synchronize();
        var bits = TwinDeviceSession.DownloadBits(output, rows);
        var rowValues = new double[rows];
        for (var row = 0; row < rows; row++)
            rowValues[row] = BitConverter.Int64BitsToDouble(bits[row]);
        Launch(identity, shape, true, firstScalar, secondScalar, fill);
        TwinDeviceSession.Synchronize();
        var flags = TwinDeviceSession.DownloadInts(output, rows);
        var valid = new bool[rows];
        for (var row = 0; row < rows; row++)
            valid[row] = flags[row] != 0;
        return new TwinRows(rowValues, valid);
    }

    /// <summary>Times the module's dispatch for the value form or the sibling: the median of five batches of four launches between CUDA events, in nanoseconds per row.</summary>
    internal double TimeTwin(TwinIdentity identity, bool sibling)
    {
        var shape = identity.Arity == 1 ? TwinShape.Unary : TwinShape.VectorVector;
        var function = Prepare(identity, shape, sibling, 0d, 0d, 0d, out var arguments);
        return Time(function, arguments, ElementwiseBlock);
    }

    /// <summary>Times the scalar operation of the identity's source through the scalar family's dispatch, one row per thread, in nanoseconds per row.</summary>
    internal double TimeReference(TwinIdentity identity)
    {
        var arguments = ReferenceArguments(identity);
        return Time(reference, arguments, ReferenceBlock);
    }

    /// <summary>Runs the reference kernel once and returns the rows it wrote, which the parity test compares with the twin's.</summary>
    internal TwinRows RunReference(TwinIdentity identity)
    {
        var arguments = ReferenceArguments(identity);
        TwinDeviceSession.Launch(reference, arguments, rows, ReferenceBlock);
        TwinDeviceSession.Synchronize();
        var bits = TwinDeviceSession.DownloadBits(referenceValues, rows);
        var flags = TwinDeviceSession.DownloadInts(referenceValid, rows);
        var values = new double[rows];
        var valid = new bool[rows];
        for (var row = 0; row < rows; row++)
        {
            values[row] = BitConverter.Int64BitsToDouble(bits[row]);
            valid[row] = flags[row] != 0;
        }

        return new TwinRows(values, valid);
    }

    /// <summary>Releases the buffers and the module.</summary>
    public void Dispose() => session.Dispose();

    private IntPtr ReferenceArguments(TwinIdentity identity)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity.ScalarIdentity);
        return session.Arguments((int)contract.Family, contract.Opcode, identity.Arity, rows, first, second, referenceValues, referenceValid);
    }

    private void Launch(TwinIdentity identity, TwinShape shape, bool sibling, double firstScalar, double secondScalar, double fill)
    {
        var function = Prepare(identity, shape, sibling, firstScalar, secondScalar, fill, out var arguments);
        TwinDeviceSession.Launch(function, arguments, rows, ElementwiseBlock);
    }

    // Builds the slots for the identity and shape on the device and returns the module's elementwise kernel with its argument block.
    private IntPtr Prepare(TwinIdentity identity, TwinShape shape, bool sibling, double firstScalar, double secondScalar, double fill, out IntPtr arguments)
    {
        var firstVector = shape is TwinShape.VectorVector or TwinShape.VectorScalar or TwinShape.Unary;
        var secondVector = shape is TwinShape.VectorVector or TwinShape.ScalarVector;
        var setupArguments = session.Arguments(
            operands, pointers, outputSlot, rows, identity.Arity, sibling ? 1 : 0, firstVector ? 1 : 0, secondVector ? 1 : 0, firstScalar, secondScalar, fill, first, second, output);
        TwinDeviceSession.Launch(setup, setupArguments, 1, 1);
        TwinDeviceSession.Synchronize();
        var contract = MathBlockCudaDeviceModule.GetOperation(sibling ? identity.SiblingIdentity : identity.FormIdentity);
        var count = identity.Arity + (sibling ? 0 : 1);
        arguments = session.Arguments(contract.Opcode, pointers, count, outputSlot);
        return elementwise;
    }

    private double Time(IntPtr function, IntPtr arguments, int block)
    {
        _ = TwinDeviceSession.TimeBatchMilliseconds(function, arguments, rows, block, Batch);
        var samples = new double[TwinTiming.Samples];
        for (var index = 0; index < samples.Length; index++)
            samples[index] = TwinDeviceSession.TimeBatchMilliseconds(function, arguments, rows, block, Batch) * 1e6d;
        return TwinTiming.Median(samples) / rows;
    }
}
