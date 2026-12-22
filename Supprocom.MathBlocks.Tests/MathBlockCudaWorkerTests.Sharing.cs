using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

// Cases that plan alike run on one compiled program.
public sealed partial class MathBlockCudaWorkerTests
{
    // The CUDA result of each case, in case order. Cases with the same operation and the same prototype as the planner sees it run on one
    // program, compiled once by the given compile, and each uploads its own inputs.
    private static MathBlockValue[] ExecuteSharingPrograms(
        (MathBlockOperation Operation, MathBlockValue[] Prototype, MathBlockValue[] Inputs)[] cases,
        Func<MathBlockOperation, MathBlockValue[], MathBlocksCUDAProgram> compile)
    {
        var results = new MathBlockValue[cases.Length];
        var groups = Enumerable.Range(0, cases.Length)
            .GroupBy(index => PlanKey(cases[index].Operation, cases[index].Prototype, index), StringComparer.Ordinal);
        foreach (var group in groups)
        {
            var members = group.ToArray();
            using var compiled = compile(cases[members[0]].Operation, cases[members[0]].Prototype);
            foreach (var index in members)
                results[index] = compiled.Execute(NameWindowInputs(cases[index].Inputs))["result"];
        }

        return results;
    }

    // What a program is planned from: the operation, each input's type, the length of a vector and the value of a scalar or Boolean. A case
    // with any other prototype value keeps a program of its own.
    private static string PlanKey(MathBlockOperation operation, MathBlockValue[] prototype, int ownIndex)
    {
        var parts = new string[prototype.Length];
        for (var index = 0; index < prototype.Length; index++)
        {
            var value = prototype[index];
            var planned = !value.IsValid
                ? $"own {ownIndex}"
                : value.Type.Kind switch
                {
                    MathBlockValueKind.Scalar => $"value {BitConverter.SingleToInt32Bits(value.AsScalar())}",
                    MathBlockValueKind.Boolean => $"value {value.AsBoolean()}",
                    MathBlockValueKind.Vector => $"length {value.AsVector().Count}",
                    MathBlockValueKind.BooleanVector => $"length {value.AsBooleanVector().Count}",
                    _ => $"own {ownIndex}"
                };
            parts[index] = $"{value.Type} {planned}";
        }

        return $"{operation.Identity}({string.Join("; ", parts)})";
    }
}
