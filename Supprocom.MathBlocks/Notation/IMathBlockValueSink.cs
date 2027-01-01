namespace Supprocom.MathBlocks;

/// <summary>The parts of one output form that a constant value is written from.</summary>
internal interface IMathBlockValueSink
{
    /// <summary>Opens the application of a value symbol.</summary>
    void Start(string symbol);

    /// <summary>Closes the open application.</summary>
    void End();

    /// <summary>Writes a float.</summary>
    void Float(float value);

    /// <summary>Writes an integer.</summary>
    void Integer(int value);

    /// <summary>Writes a Boolean.</summary>
    void Boolean(bool value);

    /// <summary>Writes the shape of a matrix, in a form that holds it among the values.</summary>
    void Shape(int rows, int columns);
}
