namespace Supprocom.MathBlocks;

/// <summary>Specifies resource and metadata rules for an OpenMath import.</summary>
[UnnecessaryGuardGuard.Configuration]
internal sealed class MathBlockOpenMathImportOptions
{
    private const int DefaultMaximumDocumentCharacters = 16 * 1024 * 1024;
    private const int DefaultMaximumDocumentBytes = 16 * 1024 * 1024 * 3 + 3;
    private const int DefaultMaximumNodes = int.MaxValue;
    private const int DefaultMaximumOutputs = int.MaxValue;
    private const int DefaultMaximumValueElements = int.MaxValue;
    private const bool DefaultRequireCanonicalSource = false;
    private const bool DefaultCaptureSourceLocations = false;

    private readonly int? maximumDocumentCharacters;
    private readonly int? maximumDocumentBytes;
    private readonly int? maximumNodes;
    private readonly int? maximumOutputs;
    private readonly int? maximumValueElements;
    private readonly bool? requireCanonicalSource;
    private readonly bool? captureSourceLocations;

    /// <summary>Gets the compatibility-preserving option set.</summary>
    public static MathBlockOpenMathImportOptions Default { get; } = new();

    // The longest .NET string (0x3FFFFFDF characters).
    internal const int MaximumStringLength = MathBlockOpenMath.MaximumStringLength;

    /// <summary>Gets the maximum number of decoded document characters. The range is 1 to 1,073,741,791, the longest .NET string.</summary>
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

    /// <summary>Gets the maximum number of source bytes. The range is 1 to 2,147,483,591, the longest .NET byte array.</summary>
    public int MaximumDocumentBytes
    {
        get
        {
            if (maximumDocumentBytes is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumDocumentBytes), DefaultMaximumDocumentBytes);
            return DefaultMaximumDocumentBytes;
        }
        init => maximumDocumentBytes = value;
    }

    /// <summary>Gets the maximum number of program nodes.</summary>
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

    /// <summary>Gets the maximum number of program outputs.</summary>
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

    /// <summary>Gets the maximum number of constant value elements. A graph counts its vertices and its edges.</summary>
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

    /// <summary>Gets a value that requires canonical source notation.</summary>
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

    /// <summary>Gets a value that enables source-location capture.</summary>
    public bool CaptureSourceLocations
    {
        get
        {
            if (captureSourceLocations is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(CaptureSourceLocations), 0L);
            return DefaultCaptureSourceLocations;
        }
        init => captureSourceLocations = value;
    }
}
