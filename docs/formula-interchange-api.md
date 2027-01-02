# MathBlocks Formula Interchange API

This guide covers `MathBlockFormulaInterchange` for OpenMath 2.0 and Strict
Content MathML 3.0 across all 675 operations of `MathBlockCatalog.Standard`.

`MathBlockFormulaInterchange` exports either a complete `MathBlockProgram`
(OpenMath) or one named output projected to its reachable nodes (OpenMath or
Content MathML), preserving operand order and shared nodes. It does not
simplify, reorder, evaluate, or infer formulas.

## Supported standards

`MathBlockFormulaFormat.OpenMath` uses
[OpenMath 2.0 Revision 2](https://openmath.org/standard/) XML and media type
`application/openmath+xml`.

`MathBlockFormulaFormat.ContentMathMl` uses
[Strict Content MathML 3.0](https://www.w3.org/TR/MathML3/chapter4.html) and
media type `application/mathml-content+xml`. Strict Content MathML is the
one-to-one Content MathML vocabulary for OpenMath objects:

| OpenMath | Content MathML |
| --- | --- |
| `OMA` | `apply` |
| `OMS` | `csymbol` |
| `OMV` | `ci` |
| `OMF` and `OMI` | `cn` |
| `OMR` | `share` |
| `OMATTR` | `semantics` |

The Content MathML root references the profile content-dictionary group with
`cdgroup`. Strict `csymbol` elements use `cd` names from that group, and shared
nodes use the standard `share src` form. The local resolver recognizes the
published profile groups and does not retrieve arbitrary groups. A symbol under
an unknown group is undefined unless an explicit supported `cdbase` resolves it
on compatibility input.

Documents remain within the compatible Strict Content MathML 3.0 core.

## Export and import

`MathBlockFormulaInterchange` exposes three methods: `Export`, `Import`, and
`TryImport`.

- `Export(program, format, output = null)` returns canonical XML in the oldest
  published profile covering every exported operation. Omitting `output` exports
  the full program for `MathBlockFormulaFormat.OpenMath`, or the sole output
  for `MathBlockFormulaFormat.ContentMathMl` (multi-output programs require an
  explicit `output` name for Content MathML).
- `Import(source, options = null)` auto-detects the format, document kind, and
  published profile (Profiles 1, 2, and 3) and returns the `MathBlockProgram`.
- `TryImport(source, out program, out diagnostic, options = null)` converts
  null sources and document `FormatException` failures into one
  `MathBlockFormulaDiagnostic` (`Code`, `Message`, `Line`, `Column`). Invalid
  options still throw `ArgumentOutOfRangeException`.

```csharp
var source = MathBlockFormulaInterchange.Export(
    program,
    MathBlockFormulaFormat.ContentMathMl,
    "result");

var imported = MathBlockFormulaInterchange.Import(source);
Console.WriteLine(imported.Fingerprint);

if (!MathBlockFormulaInterchange.TryImport(untrustedSource, out var parsed, out var diagnostic))
    Console.WriteLine($"{diagnostic.Code} at {diagnostic.Line}:{diagnostic.Column}");
```

To import a formula produced by independent mathematics software, supply
`InputTypes` (the MathBlocks type of every free variable) and an optional
`OutputName` (default `"result"`) via `MathBlockFormulaInterchangeOptions`.
This reads the visible OpenMath or Content MathML expression without requiring
a MathBlocks annotation:

```csharp
var options = new MathBlockFormulaInterchangeOptions
{
    InputTypes = new Dictionary<string, MathBlockType>
    {
        ["x"] = MathBlockType.Scalar()
    },
    OutputName = "result"
};

var external = MathBlockFormulaInterchange.Import(externalMathMl, options);
```

The visible-expression path recognizes strict `csymbol` applications and the
standard Content MathML operator elements used by common producers. It also
accepts decimal or hexadecimal OpenMath floats, resolves local backward `share`
or `OMR` references, and deterministically left-folds n-ary standard `plus`,
`times`, `and`, `or`, and `xor` applications. Unannotated numeric and
structured constants are dimensionless; exact units and types require explicit
`InputTypes` or a verified MathBlocks annotation.

## Notation read by the explicit-type import

Supplying `InputTypes` on `MathBlockFormulaInterchangeOptions` enables reading
the notation below. Annotated formula documents require canonical form, and
`Export` always writes canonical form.

```csharp
var types = new Dictionary<string, MathBlockType> { ["x"] = MathBlockType.Scalar() };
var area = MathBlockFormulaInterchange.Import(
    "<math xmlns=\"http://www.w3.org/1998/Math/MathML\">" +
    "<apply><times/><pi/><ci>x</ci><ci>x</ci></apply></math>",
    new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result" });
```

The XML fragments below stand inside `<math>` (Content MathML) or `<OMOBJ>`
(OpenMath).

### Standard operators

```xml
<apply><max/><ci>x</ci><ci>y</ci><ci>z</ci></apply>
<apply><root/><ci>x</ci></apply>
<apply><log/><logbase><cn>2</cn></logbase><ci>x</ci></apply>
<apply><rem/><ci>x</ci><ci>y</ci></apply>
<apply><factorial/><ci>x</ci></apply>
```

`max` and `min` take numbers, or two or more vectors of one length, which are
compared element by element. As `csymbol` or `OMS` symbols (`minmax1`) they
take one `set1:set` of the values, or one value. `root` is the square root: it
takes no `degree`, or the degree 2. `log` without `logbase` is the logarithm to
base 10; `logbase` can be 10, 2 or e. The symbol forms take their arguments in
the order of the content dictionary: `arith1:root` the value and the degree,
`transc1:log` the base and the value. The remainder (`integer1:remainder`) has
the sign of the dividend. The factorial is valid for the integers 0 to 34.

Refused: the maximum or minimum of no values, of an empty set or of a single
vector; every other root degree, including the cube root; every other logarithm
base, and a base that is not a number written in the formula or e.

### Constants

```xml
<apply><times/><pi/><ci>x</ci></apply>
<csymbol cd="nums1">gamma</csymbol>
<OMS cd="nums1" name="i"/>
```

`pi`, `exponentiale`, `eulergamma` and `imaginaryi`, and the `nums1` symbols
`pi`, `e`, `gamma` and `i`. A real constant is its exact value rounded to a
32-bit float; `i` is the complex number 0 + 1i. Other `nums1` symbols, such as
`infinity`, are refused.

### Numbers

```xml
<cn type="e-notation">12.3<sep/>5</cn>
<cn type="rational">22<sep/>7</cn>
<cn base="16">.8</cn>
<OMI>x1F</OMI>
```

An e-notation number is a decimal significand and an integer exponent. A
rational number is an integer numerator and an integer denominator. A `cn` with a
`base` attribute from 2 to 36 is an integer or a real number; either side of the
point can be empty, not both. An OpenMath integer is an optional sign, then
decimal digits, or `x` and hexadecimal digits `0-9` and `A-F`, with white space
allowed between the digits. Each value is rounded once to the nearest 32-bit
float, ties to even, and the number of digits is limited only by the size of
the document.

Refused: a value too large for a 32-bit float; a zero denominator; e-notation
or rational numbers with a base other than 10; `<sep/>` in any other type;
lowercase hexadecimal digits and the prefix `0x` in `OMI`. Matrix sizes, vertex
counts and indices are written as decimal integers.

### Symbols named by a definitionURL

```xml
<apply>
  <csymbol definitionURL="http://www.openmath.org/cd/arith1#plus">+</csymbol>
  <ci>x</ci><ci>y</ci>
</apply>
```

A `csymbol` without `cd` is named by its `definitionURL`: an OpenMath content
dictionary URL (`openmath.org`, `http` or `https`) or the relative form
`arith1#plus`. With a `cd` attribute, `cd` and the text name the symbol. An
operator element such as `<plus/>` can carry a `definitionURL` that names its
own meaning; one that names another meaning is refused.

### Refused documents

A refused document throws a `FormatException` that names the element, its line
and column, and what is accepted instead.

### Bare content elements

XML fragments may appear inside `<math>` (Content MathML) or `<OMOBJ>`
(OpenMath), or as a single bare content element with or without a namespace.
SymPy's `mathml(expression, printer='content')` writes such an element.

### Operations by name

A formula may reference any of the 675 catalog operations by identifier, with
input types declared once alongside the formula and numeric parameters (lags,
window widths, thresholds) written inline:

```xml
<apply><csymbol>statistics.pearson-correlation</csymbol><ci>prediction</ci><ci>target</ci></apply>
```

```xml
<OMA><OMS name="statistics.pearson-correlation"/><OMV name="prediction"/><OMV name="target"/></OMA>
```

Use `name@version` or `op.name.vversion` to select an explicit version; omit
the suffix for the current version. `cd` may be omitted or set to a profile's
operation dictionary. OpenMath symbols without `cd` are accepted on input only.

### Vectors and matrices

The types of the variables decide what a standard operator does. Vectors
operate element by element with no broadcasting between mismatched vector
lengths; a scalar with a vector applies to every element. One element outside a
function's domain invalidates the whole result. Use `scalarproduct` for the
inner product of two vectors. Matrix-by-vector-on-left and division by a matrix
are refused.

### Statistics, linear algebra, selector, and piecewise

- `mean`, `median`, `sdev`, `variance`, and `moment` accept one vector or
  scalar arguments (`sdev`/`variance` use population denominator N; `moment`
  accepts `degree` and optional `momentabout`, defaulting to `0`).
- `real` and `imaginary` accept a scalar or complex vector; a single complex
  value is refused.
- `determinant`, `transpose` (vector transpose yields a single-row matrix),
  `scalarproduct`, and `outerproduct`.
- `selector` is 1-based; out-of-range indices produce an invalid result.
- `vector`, `matrix`, and `matrixrow` construct values from constants and
  variables.
- `piecewise` selects the first matching branch; without `otherwise`, no match
  is invalid. Standard operators in untaken branches are guarded against domain
  errors; mismatched vector lengths and explicitly named operations are still
  evaluated as written.

## Total operation mapping

Every one of the 675 operations in `MathBlockCatalog.Standard` has an exact
interchange mapping:

- **Profile 1** (`formula/v1/`) holds the frozen MathBlocks 0.5.2 operation
  subset still supported by this release.
- **Profile 2** (`formula/v2/`) maps all 675 standard operations directly using
  either official OpenMath content-dictionary symbols or versioned symbols in
  `mathblocks_formula_operations2`.
- **Profile 3** (`formula/v3/`) maps all 675 standard operations and emits
  standard OpenMath / Content MathML operators wherever semantics match exactly.

`Export` automatically writes the oldest published profile covering every
operation reachable from the exported output. `Import` and `TryImport` accept
all three published profiles automatically. Custom operations outside
`MathBlockCatalog.Standard` cannot be exported.

## Exact semantic annotation

The visible formula is designed for mathematics software. Common operations use
familiar public content dictionaries; domain-specific operations use exact
versioned extension symbols.

The visible formula is accompanied by the canonical OpenMath program annotation
for the selected reachable graph (`mathblocks_formula{N}:profile{N}` in
OpenMath, or `annotation` with encoding
`application/vnd.supprocom.mathblocks.openmath-profile{N}+xml` in Content
MathML). This annotation is authoritative for:

- binary32 execution and negative zero;
- exact operation versions and operand order;
- value types, units, and shapes;
- structured constants;
- the selected output name.

Import rebuilds the program from the annotation, regenerates the visible
formula, and requires the complete canonical document to match. A document
whose visible expression disagrees with its exact annotation is rejected.

## Constants and graph sharing

Finite binary64 constants use exactly 16 uppercase hexadecimal digits. Content
MathML uses `cn type="hexdouble"`; OpenMath uses `OMF hex`.

Structured constants use `mathblocks_formula_values{N}`. Matrix constructors
include their row and column counts, and graph constructors include the vertex
count. Units and full types are retained in the exact annotation.

Every emitted expression node has a deterministic `n0`, `n1`, ... identifier.
Repeated nodes use backward `OMR` or `share` references. The exporter never
duplicates a shared computation.

## Canonical and security boundary

Annotated formula imports accept canonical profile documents only. Supplying
`InputTypes` enables the explicit-binding compatibility path for independent
standards-compliant expressions.

`MathBlockFormulaInterchangeOptions` sets limits for both paths:

- `MaximumDocumentCharacters`: default `100,663,296` (up to `1,073,741,791`).
- `MaximumExpressionElements`: default `16,384` (up to `2,147,483,591`).
- `MaximumExpressionDepth`: default `256` (up to `2,147,483,591`; expressions
  nesting deeper than the stack allows are refused).
- `MaximumNodes`, `MaximumOutputs`, and `MaximumValueElements`: default
  `Int32.MaxValue` (a graph constant counts its vertices and edges).
- `RequireCanonicalSource`: default `false` (enforces canonical source when
  importing full OpenMath program documents).
- `InputTypes` and `OutputName`: explicit variable types and output name
  (default `"result"`) for visible standard expressions.

XML parsing prohibits DTDs and external entity resolution and performs no
content-dictionary, schema, or network retrieval. Unknown dictionary groups are
never treated as the official OpenMath base. Both paths reject comments,
processing instructions, unknown operations, and custom operation
implementations. Annotated imports additionally reject missing or duplicate
annotations and noncanonical documents.

The API is notation only. It does not perform file access, network transport,
computer-algebra execution, formula search, or document management.

## Diagnostic codes

`TryImport` reports failures through `MathBlockFormulaDiagnostic` (`Code`,
`Message`, `Line`, `Column`) using `MathBlockFormulaDiagnosticCode`:

`SourceNull`, `SourceEmpty`, `DocumentCharacterLimitExceeded`,
`DocumentByteLimitExceeded`, `InvalidUtf8`, `InvalidXml`,
`UnsupportedDocumentContent`, `MissingExactAnnotation`,
`DuplicateExactAnnotation`, `InvalidExactAnnotation`,
`VisibleExpressionMismatch`, `NoncanonicalSource`, `ProgramNull`,
`InvalidOutputName`, `MissingOutput`, `OperationOutsideProfile`, and
`InvalidProgram`.

Diagnostic messages never include source excerpts or annotation contents.
