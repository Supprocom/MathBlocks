# MathBlocks OpenMath API

This guide describes full-program OpenMath 2.0 XML serialization through
`MathBlockFormulaInterchange` across all 675 operations of
`MathBlockCatalog.Standard`.

Full-program OpenMath represents a complete typed `MathBlockProgram`, preserving
node order, operand order, shared nodes, constants, units, shapes, and all named
outputs. OpenMath Profile 1 (`openmath/v1/`) covers the frozen MathBlocks 0.5.2
operation subset still supported by this release; OpenMath Profile 2
(`openmath/v2/`) covers all 675 standard operations.

This API does not parse presentation text such as `sin(x) + x^2`. For
single-output formula projection and external Content MathML / OpenMath
expression import, see [the formula interchange guide](formula-interchange-api.md).

## Canonical form

`MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath)`
returns canonical OpenMath 2.0 XML (`application/openmath+xml`) in the oldest
published profile containing every operation in the program. Its UTF-8 encoding
conforms to Canonical XML 1.1 without comments
(`http://www.w3.org/2006/12/xml-c14n11`).

Canonical output has no XML declaration, no byte-order mark, and no final
newline. It uses full end elements, one fixed attribute order, and 16-digit
uppercase hexadecimal `OMF` values preserving finite numbers and negative zero.
Program node order determines the emitted operation order; export does not
simplify or reorder the graph.

## Export and import

```csharp
var notation = MathBlockFormulaInterchange.Export(
    program,
    MathBlockFormulaFormat.OpenMath);

var imported = MathBlockFormulaInterchange.Import(notation);

var options = new MathBlockFormulaInterchangeOptions
{
    MaximumDocumentCharacters = 4 * 1024 * 1024,
    MaximumNodes = 50_000,
    MaximumOutputs = 1_000,
    MaximumValueElements = 2_000_000,
    RequireCanonicalSource = true
};

if (!MathBlockFormulaInterchange.TryImport(
        untrustedSource,
        out var parsed,
        out var diagnostic,
        options))
{
    Console.WriteLine(
        $"OpenMath failure {diagnostic.Code} at {diagnostic.Line}:{diagnostic.Column}.");
}
```

`Import` and `TryImport` auto-detect OpenMath Profile 1 and Profile 2
documents. Equivalent noncanonical XML forms (such as reordered attributes,
namespace prefixes, empty elements, character references, and CDATA) are
accepted unless `RequireCanonicalSource` is `true`. Trailing XML whitespace is
allowed; trailing content or a second document is rejected. Documents that mix
Profile 1 and Profile 2 identifiers are rejected.

## Import options

`MathBlockFormulaInterchangeOptions` bounds resource consumption and canonical
enforcement:

- `MaximumDocumentCharacters`: defaults to `100,663,296` (up to `1,073,741,791`,
  the longest .NET string).
- `MaximumNodes`, `MaximumOutputs`, and `MaximumValueElements`: default to
  `Int32.MaxValue`. A graph constant counts its vertices and edges as value
  elements.
- `RequireCanonicalSource`: rejects valid noncanonical OpenMath program XML
  when `true` (defaults to `false`).

Every numeric limit must be positive and within its .NET bound; invalid options
throw `ArgumentOutOfRangeException` before input is parsed.

## Diagnostic codes

`TryImport` avoids exception-driven control flow for document failures by
returning `false` with one `MathBlockFormulaDiagnostic` containing:

- `Code`: stable `MathBlockFormulaDiagnosticCode` value;
- `Message`: invariant English description (never containing source excerpts);
- `Line` and `Column`: one-based XML positions when available.

`MathBlockFormulaDiagnosticCode` distinguishes `SourceNull`, `SourceEmpty`,
`DocumentCharacterLimitExceeded`, `DocumentByteLimitExceeded`, `InvalidUtf8`,
`InvalidXml`, `UnsupportedDocumentContent`, `MissingExactAnnotation`,
`DuplicateExactAnnotation`, `InvalidExactAnnotation`,
`VisibleExpressionMismatch`, `NoncanonicalSource`, `ProgramNull`,
`InvalidOutputName`, `MissingOutput`, `OperationOutsideProfile`, and
`InvalidProgram`.

Invalid options, allocation failures, and implementation errors still throw.

## Security boundary

MathBlocks uses a forward-only XML reader with DTD processing prohibited and no
XML resolver. Import never retrieves schemas, content dictionaries, entities,
or external references, and performs no network access.

Node references may target only earlier nodes in the same document. Set smaller
`MaximumDocumentCharacters`, `MaximumNodes`, `MaximumOutputs`, and
`MaximumValueElements` values for untrusted inputs. Enable
`RequireCanonicalSource` before verifying signatures or hashes over source text.

Diagnostics contain no source excerpts, so applications can log `Code`, `Line`,
and `Column` without disclosing untrusted document contents.

## Thread safety

All `MathBlockFormulaInterchange` methods are stateless and safe for concurrent
calls. Options are validated per call without mutating global parser or writer
settings.
