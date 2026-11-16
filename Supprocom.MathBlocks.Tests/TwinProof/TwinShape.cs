namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>The argument mixes that an elementwise form admits: each argument is a vector (one value per row) or a scalar (the same value in every row), and at least one is a vector.</summary>
internal enum TwinShape
{
    VectorVector,
    VectorScalar,
    ScalarVector,
    Unary
}
