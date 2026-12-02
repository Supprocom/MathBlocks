using System.Globalization;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>A tab-separated file with a header line. Columns are read by name, so the column order of a file does not matter; blank lines and lines starting with # are skipped.</summary>
internal sealed class TsvTable
{
    private readonly Dictionary<string, int> columns = new(StringComparer.Ordinal);
    private readonly List<string[]> rows = [];

    private TsvTable()
    {
    }

    /// <summary>Gets the data rows.</summary>
    internal List<string[]> Rows => rows;

    /// <summary>Reads the table from a file.</summary>
    internal static TsvTable Read(string path) => Parse(File.ReadAllLines(path), path);

    /// <summary>Reads the table from lines; <paramref name="source"/> names them in error messages.</summary>
    internal static TsvTable Parse(IEnumerable<string> lines, string source)
    {
        var table = new TsvTable();
        foreach (var line in lines)
        {
            if (line.Length == 0 || line[0] == '#')
                continue;
            var cells = line.Split('\t');
            if (table.columns.Count == 0)
            {
                for (var index = 0; index < cells.Length; index++)
                    table.columns[cells[index].Trim()] = index;
            }
            else
            {
                table.rows.Add(cells);
            }
        }

        if (table.columns.Count == 0)
            throw new InvalidDataException(string.Create(CultureInfo.InvariantCulture, $"{source} has no header line."));
        return table;
    }

    /// <summary>Throws when the table lacks one of the columns.</summary>
    internal void Require(string source, params string[] names)
    {
        for (var index = 0; index < names.Length; index++)
        {
            if (!columns.ContainsKey(names[index]))
                throw new InvalidDataException(string.Create(CultureInfo.InvariantCulture, $"{source} has no column {names[index]}."));
        }
    }

    /// <summary>Returns the text of a column in a row, or an empty string when the row is shorter than the header.</summary>
    internal string Get(string[] row, string column)
    {
        var index = columns[column];
        return index < row.Length ? row[index].Trim() : string.Empty;
    }

    /// <summary>Returns the number in a column of a row, or NaN when the cell is empty, a dash or not a number.</summary>
    internal double Number(string[] row, string column) =>
        double.TryParse(Get(row, column), NumberStyles.Float, CultureInfo.InvariantCulture, out var value) ? value : double.NaN;
}
