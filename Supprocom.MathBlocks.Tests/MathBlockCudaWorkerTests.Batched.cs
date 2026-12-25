using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

// Many input sets of one scalar, complex or short-vector operation in one program, so that a batch is one upload, launch and read-back.
public sealed partial class MathBlockCudaWorkerTests
{
    private const int OperationBatch = 1_024;

    // The CUDA result of the operation on each case, in case order; the cases have the prototype's types and shapes. The program holds one
    // node of the operation per case of a batch, each over its own inputs and compiled with the prototype, and the last batch repeats the
    // last case to fill up.
    private static MathBlockValue[] ExecuteBatched(
        MathBlocksCUDAWorker worker,
        MathBlockOperation operation,
        MathBlockValue[] prototype,
        MathBlockValue[][] cases)
    {
        var size = Math.Min(OperationBatch, cases.Length);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        for (var slot = 0; slot < size; slot++)
        {
            var nodes = new int[prototype.Length];
            for (var index = 0; index < prototype.Length; index++)
                nodes[index] = builder.Input($"input-{slot}-{index}", prototype[index].Type);
            builder.Output($"result-{slot}", builder.Apply(operation.Identifier, operation.Version, nodes));
        }

        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        for (var slot = 0; slot < size; slot++)
        {
            for (var index = 0; index < prototype.Length; index++)
                inputs[$"input-{slot}-{index}"] = prototype[index];
        }

        using var compiled = worker.Compile(builder.Build(), inputs);
        var results = new MathBlockValue[cases.Length];
        for (var start = 0; start < cases.Length; start += size)
        {
            for (var slot = 0; slot < size; slot++)
            {
                var values = cases[Math.Min(start + slot, cases.Length - 1)];
                for (var index = 0; index < prototype.Length; index++)
                    inputs[$"input-{slot}-{index}"] = values[index];
            }

            compiled.UploadInputs(inputs);
            compiled.ExecuteResident();
            var outputs = compiled.ReadOutputs();
            for (var slot = 0; slot < size && start + slot < cases.Length; slot++)
                results[start + slot] = outputs[$"result-{slot}"];
        }

        return results;
    }
}
