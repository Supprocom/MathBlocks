namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Real market columns for the Real class: the close price and the base volume of every accepted row, with the files and the date range they came from.</summary>
/// <param name="Close">The close prices.</param>
/// <param name="Volume">The base volumes.</param>
/// <param name="Files">The files that were read.</param>
/// <param name="First">The open time of the first accepted row.</param>
/// <param name="Last">The open time of the last accepted row.</param>
internal sealed record RealColumns(double[] Close, double[] Volume, string[] Files, string First, string Last);
