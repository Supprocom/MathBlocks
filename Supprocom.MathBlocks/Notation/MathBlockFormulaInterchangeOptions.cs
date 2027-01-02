using System.Globalization;

namespace Supprocom.MathBlocks;

/// <summary>Specifies size limits, canonicality, and optional explicit input type bindings for formula import.</summary>
/// <remarks>Every default is the ceiling earlier versions fixed. A value above the real .NET limit it is bounded by throws <see cref="ArgumentOutOfRangeException"/> when an import receives the options.</remarks>
[UnnecessaryGuardGuard.Configuration]
public sealed class MathBlockFormulaInterchangeOptions
{
    // The longest .NET string: 0x3FFFFFDF characters.
    internal const int MaximumStringLength = MathBlockOpenMathImportOptions.MaximumStringLength;

    private const int DefaultMaximumDocumentCharacters = 6 * 16 * 1024 * 1024;
    private const int DefaultMaximumDocumentUtf8Bytes = 6 * 16 * 1024 * 1024 * 3 + 3;
    private const int DefaultMaximumExpressionElements = 16 * 1024;
    private const int DefaultMaximumExpressionDepth = 256;
    private const int DefaultMaximumNodes = int.MaxValue;
    private const int DefaultMaximumOutputs = int.MaxValue;
    private const int DefaultMaximumValueElements = int.MaxValue;
    private const bool DefaultRequireCanonicalSource = false;

    private readonly int? maximumDocumentCharacters;
    private readonly int? maximumDocumentUtf8Bytes;
    private readonly int? maximumExpressionElements;
    private readonly int? maximumExpressionDepth;
    private readonly int? maximumNodes;
    private readonly int? maximumOutputs;
    private readonly int? maximumValueElements;
    private readonly bool? requireCanonicalSource;

    /// <summary>Gets the option set with today's ceilings.</summary>
    public static MathBlockFormulaInterchangeOptions Default { get; } = new();

    /// <summary>Gets the maximum number of decoded formula-document characters. The range is 1 to 1,073,741,791, the longest .NET string.</summary>
    public int MaximumDocumentCharacters
    {
        get
        {
            if (maximumDocumentCharacters is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumDocumentCharacters), DefaultMaximumDocumentCharacters);
            return DefaultMaximumDocumentCharacters;
        }
        init => maximumDocumentCharacters = value;
    }

    /// <summary>Gets the maximum number of formula-document UTF-8 bytes. The range is 1 to 2,147,483,591, the longest .NET byte array.</summary>
    internal int MaximumDocumentUtf8Bytes
    {
        get
        {
            if (maximumDocumentUtf8Bytes is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumDocumentUtf8Bytes), DefaultMaximumDocumentUtf8Bytes);
            return DefaultMaximumDocumentUtf8Bytes;
        }
        init => maximumDocumentUtf8Bytes = value;
    }

    /// <summary>Gets the maximum number of buffered visible-expression elements. The range is 1 to 2,147,483,591, the longest .NET array.</summary>
    public int MaximumExpressionElements
    {
        get
        {
            if (maximumExpressionElements is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumExpressionElements), DefaultMaximumExpressionElements);
            return DefaultMaximumExpressionElements;
        }
        init => maximumExpressionElements = value;
    }

    /// <summary>Gets the maximum visible-expression nesting depth. The range is 1 to 2,147,483,591, the longest .NET array, because each level is a buffered element; the parser also needs one stack frame set per level, and an expression deeper than the stack allows is rejected as a <see cref="FormatException"/>.</summary>
    public int MaximumExpressionDepth
    {
        get
        {
            if (maximumExpressionDepth is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumExpressionDepth), DefaultMaximumExpressionDepth);
            return DefaultMaximumExpressionDepth;
        }
        init => maximumExpressionDepth = value;
    }

    /// <summary>Gets the maximum number of program nodes accepted during import.</summary>
    public int MaximumNodes
    {
        get
        {
            if (maximumNodes is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumNodes), DefaultMaximumNodes);
            return DefaultMaximumNodes;
        }
        init => maximumNodes = value;
    }

    /// <summary>Gets the maximum number of program outputs accepted during import.</summary>
    public int MaximumOutputs
    {
        get
        {
            if (maximumOutputs is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumOutputs), DefaultMaximumOutputs);
            return DefaultMaximumOutputs;
        }
        init => maximumOutputs = value;
    }

    /// <summary>Gets the maximum number of constant value elements accepted during import. A graph counts its vertices and its edges.</summary>
    public int MaximumValueElements
    {
        get
        {
            if (maximumValueElements is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumValueElements), DefaultMaximumValueElements);
            return DefaultMaximumValueElements;
        }
        init => maximumValueElements = value;
    }

    /// <summary>Gets a value that requires canonical source notation when importing OpenMath program documents.</summary>
    public bool RequireCanonicalSource
    {
        get
        {
            if (requireCanonicalSource is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(RequireCanonicalSource), 0L);
            return DefaultRequireCanonicalSource;
        }
        init => requireCanonicalSource = value;
    }

    /// <summary>Gets explicit input variable types for importing a visible standard OpenMath or Content MathML expression instead of an exact program annotation.</summary>
    public IReadOnlyDictionary<string, MathBlockType>? InputTypes { get; init; }

    /// <summary>Gets the output name assigned when importing a visible expression without an exact annotation, defaulting to <c>result</c>.</summary>
    public string? OutputName { get; init; }

    /// <summary>Gets the OpenMath import options applied to the exact annotation, or builds them from these limits when null.</summary>
    internal MathBlockOpenMathImportOptions? OpenMath { get; init; }

    // Throws ArgumentOutOfRangeException naming the option and the .NET limit that bounds it.
    internal void Validate()
    {
        RequireRange(MaximumDocumentCharacters, MaximumStringLength, nameof(MaximumDocumentCharacters), "the longest .NET string");
        RequireRange(MaximumDocumentUtf8Bytes, Array.MaxLength, nameof(MaximumDocumentUtf8Bytes), "the longest .NET byte array");
        RequireRange(MaximumExpressionElements, Array.MaxLength, nameof(MaximumExpressionElements), "the longest .NET array");
        RequireRange(MaximumExpressionDepth, Array.MaxLength, nameof(MaximumExpressionDepth), "the longest .NET array");
        RequireRange(MaximumNodes, int.MaxValue, nameof(MaximumNodes), "the largest 32-bit integer");
        RequireRange(MaximumOutputs, int.MaxValue, nameof(MaximumOutputs), "the largest 32-bit integer");
        RequireRange(MaximumValueElements, int.MaxValue, nameof(MaximumValueElements), "the largest 32-bit integer");
    }

    internal MathBlockOpenMathImportOptions OpenMathOptions => OpenMath ?? BuildOpenMathOptions();

    internal MathBlockOpenMathImportOptions SynthesizedOpenMathOptions => OpenMath ?? BuildSynthesizedOpenMathOptions();

    internal MathBlockOpenMathImportOptions BuildOpenMathOptions() => new()
    {
        MaximumDocumentCharacters = MaximumDocumentCharacters,
        MaximumDocumentBytes = MaximumDocumentUtf8Bytes,
        MaximumNodes = MaximumNodes,
        MaximumOutputs = MaximumOutputs,
        MaximumValueElements = MaximumValueElements,
        RequireCanonicalSource = RequireCanonicalSource
    };

    private MathBlockOpenMathImportOptions BuildSynthesizedOpenMathOptions() => new()
    {
        MaximumDocumentCharacters = MaximumStringLength,
        MaximumDocumentBytes = Array.MaxLength,
        MaximumNodes = MaximumNodes,
        MaximumOutputs = MaximumOutputs,
        MaximumValueElements = MaximumValueElements,
        RequireCanonicalSource = RequireCanonicalSource
    };

    private const int MinimumLimit = 1;

    private static void RequireRange(int value, int maximum, string name, string limit)
    {
        if (value < MinimumLimit || value > maximum)
        {
            throw new ArgumentOutOfRangeException(
                name,
                value,
                string.Create(
                    CultureInfo.InvariantCulture,
                    $"{name} must be from 1 to {maximum:N0}, {limit}."));
        }
    }
}
