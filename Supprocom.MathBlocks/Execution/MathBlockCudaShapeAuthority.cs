using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

[StructLayout(LayoutKind.Sequential)]
// Known: the size comes from a value (a constant or an input prototype), or from an operation whose inputs are known and whose result
// does not take its size at run time. A size built from a value or an override is known (the parameter defaults to true); default(MathBlockCudaShapeAuthority)
// is unknown. A known size can be 0 (an empty vector); an unknown one is not a size at all.
internal readonly record struct MathBlockCudaShapeAuthority(int Rows, int Columns, bool Known = true);
