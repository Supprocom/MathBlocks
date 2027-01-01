namespace Supprocom.MathBlocks;

// Marks a pointer parameter that is only read. The device translation reads the CSharp2CUDA attribute of this name in its
// place (Shared/MathBlockSquareRoot.cs).
[AttributeUsage(AttributeTargets.Parameter)]
internal sealed class CudaReadOnlyAttribute : Attribute;
