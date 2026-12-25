namespace Supprocom.MathBlocks.Tests;

/// <summary>Serializes test classes that execute work on the CUDA device so card tests do not contend with one another while CPU tests run in parallel.</summary>
[CollectionDefinition("CudaCard", DisableParallelization = true)]
public sealed class CudaCardCollectionDefinition;
