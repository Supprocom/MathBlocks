using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for the unified formula-interchange public API surface.</summary>
public sealed class MathBlockFormulaInterchangeApiTests
{
    /// <summary>Verifies public API contains the unified 3-method exchange surface.</summary>
    [Fact]
    public void PublicAPIContainsTheUnifiedExchangeSurface()
    {
        var methods = typeof(MathBlockFormulaInterchange)
            .GetMethods(BindingFlags.Public | BindingFlags.Static | BindingFlags.DeclaredOnly)
            .Where(method => !method.IsSpecialName)
            .ToArray();

        Assert.Equal(3, methods.Length);
        Assert.Equal(
            new Dictionary<string, int>(StringComparer.Ordinal)
            {
                ["Export"] = 1,
                ["Import"] = 1,
                ["TryImport"] = 1
            },
            methods
                .GroupBy(method => method.Name, StringComparer.Ordinal)
                .ToDictionary(group => group.Key, group => group.Count(), StringComparer.Ordinal));

        RequireMethod(
            "Export",
            typeof(string),
            typeof(MathBlockProgram),
            typeof(MathBlockFormulaFormat),
            typeof(string));
        RequireMethod(
            "Import",
            typeof(MathBlockProgram),
            typeof(string),
            typeof(MathBlockFormulaInterchangeOptions));
        RequireMethod(
            "TryImport",
            typeof(bool),
            typeof(string),
            typeof(MathBlockProgram).MakeByRefType(),
            typeof(MathBlockFormulaDiagnostic).MakeByRefType(),
            typeof(MathBlockFormulaInterchangeOptions));

        Assert.Throws<ArgumentNullException>(() => MathBlockFormulaInterchange.Import(null!));
        Assert.Throws<ArgumentNullException>(() => MathBlockFormulaInterchange.Export(null!, MathBlockFormulaFormat.OpenMath));
    }

    /// <summary>Verifies public formula types are the simplified minimal set.</summary>
    [Fact]
    public void PublicFormulaTypesAreTheMinimalSet()
    {
        var names = typeof(MathBlockFormulaInterchange).Assembly
            .GetExportedTypes()
            .Where(type => string.Equals(type.Namespace, typeof(MathBlockFormulaInterchange).Namespace, StringComparison.Ordinal))
            .Select(type => type.Name)
            .Where(name => name.StartsWith("MathBlockFormula", StringComparison.Ordinal))
            .Order(StringComparer.Ordinal)
            .ToArray();

        Assert.Equal(
            [
                "MathBlockFormulaBuilder",
                "MathBlockFormulaDiagnostic",
                "MathBlockFormulaDiagnosticCode",
                "MathBlockFormulaFormat",
                "MathBlockFormulaInterchange",
                "MathBlockFormulaInterchangeOptions"
            ],
            names);

        Assert.Empty(typeof(MathBlockFormulaDiagnostic).GetConstructors());
        Assert.NotNull(typeof(MathBlockFormulaDiagnostic).GetProperty("Code"));
        Assert.NotNull(typeof(MathBlockFormulaDiagnostic).GetProperty("Message"));
        Assert.NotNull(typeof(MathBlockFormulaDiagnostic).GetProperty("Line"));
        Assert.NotNull(typeof(MathBlockFormulaDiagnostic).GetProperty("Column"));
    }

    private static void RequireMethod(string name, Type returnType, params Type[] parameterTypes)
    {
        var method = typeof(MathBlockFormulaInterchange).GetMethod(
            name,
            BindingFlags.Public | BindingFlags.Static | BindingFlags.DeclaredOnly,
            null,
            parameterTypes,
            null);
        Assert.NotNull(method);
        Assert.Equal(returnType, method.ReturnType);
    }
}
