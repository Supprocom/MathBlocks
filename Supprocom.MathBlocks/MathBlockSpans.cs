using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks;

// Reads the elements of a list as a span without copying, so a reduction can loop over memory instead of calling
// the list interface once per element. The span is over the list's own storage and is valid only while the list is
// not resized or replaced.
internal static class MathBlockSpans
{
    internal static bool TryGet(IReadOnlyList<float> values, out ReadOnlySpan<float> span)
    {
        switch (values)
        {
            case MathBlockVector vector:
                span = vector.Span;
                return true;
            case float[] array:
                span = array;
                return true;
            case List<float> list:
                span = CollectionsMarshal.AsSpan(list);
                return true;
            default:
                span = default;
                return false;
        }
    }
}
