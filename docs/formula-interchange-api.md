# MathBlocks Formula Interchange API

This guide applies to MathBlocks 0.7.5 and Formula Interchange Profiles 1 and 2.

The formula API projects one named `MathBlockProgram` output. It includes only
nodes reachable from that output and preserves operand order and shared nodes.
It does not simplify, reorder, evaluate, or infer formulas.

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
published profile group and does not retrieve arbitrary groups. A symbol under
an unknown group is undefined unless an explicit supported `cdbase` resolves it
on compatibility input.

MathML 4 is not the normative target for Profile 1. Documents remain within
the compatible Strict Content MathML core.

## Export and import

```csharp
var source = MathBlockFormulaInterchange.Export(
    program,
    "result",
    MathBlockFormulaFormat.ContentMathMl);

var imported = MathBlockFormulaInterchange.Import(
    source,
    MathBlockFormulaFormat.ContentMathMl);

Console.WriteLine(imported.OutputName);
Console.WriteLine(imported.Program.Fingerprint);
```

`ExportUtf8` returns canonical UTF-8. `GetUtf8ByteCount` and `TryWriteUtf8`
support caller-managed buffers. Character, byte-stream, buffer-writer, and
asynchronous output methods leave caller-owned destinations open.

`ImportUtf8` accepts contiguous or segmented UTF-8. Malformed UTF-8 and a byte
order mark are noncanonical.

To import a formula produced by independent mathematics software, provide the
MathBlocks type of every free variable and choose the output name. This reads
the visible OpenMath or Content MathML expression and does not require the
MathBlocks annotation:

```csharp
var bindings = new Dictionary<string, MathBlockType>
{
    ["x"] = MathBlockType.Scalar()
};

var external = MathBlockFormulaInterchange.Import(
    externalMathMl,
    MathBlockFormulaFormat.ContentMathMl,
    bindings,
    "result");
```

The corresponding contiguous `ImportUtf8` overload accepts the same bindings.
The visible-expression path recognizes strict `csymbol` applications and the
standard Content MathML operator elements used by common producers. It also
accepts decimal or hexadecimal OpenMath floats, resolves local backward `share`
or `OMR` references, and deterministically left-folds n-ary standard
`plus`, `times`, `and`, `or`, and `xor` applications. Unannotated numeric and
structured constants are dimensionless; exact units and types require explicit
input bindings or a verified MathBlocks annotation.

`Read` and `ReadAsync` consume a complete document from a caller-owned
`TextReader`. `ReadUtf8` and `ReadUtf8Async` consume UTF-8 from a caller-owned
stream. All reader and stream methods leave the caller-owned endpoint open.
The asynchronous methods use asynchronous endpoint I/O and accept a
`CancellationToken`.

`TryImport`, `TryImportUtf8`, `TryRead`, and `TryReadUtf8` convert document
`FormatException` failures into one `MathBlockFormulaDiagnostic`. Invalid
formats, cancellation, I/O failures, allocation failures, and implementation
errors still throw.

`Validate` and `ValidateUtf8` perform complete import and annotation
verification without exposing an imported program. `ValidateProgram` verifies
that one named output can be projected and that every reachable operation is
an exact standard-catalog instance.

## Notation read by the explicit-type import

The `Import` and `ImportUtf8` overloads that take input types read the notation
below. The annotation-based APIs accept canonical Profile documents only, and
`Export` writes the canonical form.

```csharp
var types = new Dictionary<string, MathBlockType> { ["x"] = MathBlockType.Scalar() };
var area = MathBlockFormulaInterchange.Import(
    "<math xmlns=\"http://www.w3.org/1998/Math/MathML\">" +
    "<apply><times/><pi/><ci>x</ci><ci>x</ci></apply></math>",
    MathBlockFormulaFormat.ContentMathMl,
    types,
    "result");
```

The XML fragments below stand inside `<math>` (Content MathML) or `<OMOBJ>`
(OpenMath), or alone: one content element is a complete formula, with or
without its namespace. SymPy's `mathml(expression, printer='content')` output
imports as it is.

### Operations by name

A formula can name any operation of the standard catalog. The variables get
their types once, next to the formula; numbers such as lags, window widths and
thresholds are written in the formula. A variable without a unit is a plain
number.

```xml
<apply><csymbol>statistics.pearson-correlation</csymbol><ci>prediction</ci><ci>target</ci></apply>
```

```xml
<OMA><OMS name="statistics.pearson-correlation"/><OMV name="prediction"/><OMV name="target"/></OMA>
```

The name is the identifier; `name@1` or `op.name.v1` picks a version, and
without one the current version is used. A `cd` can be left out, or be the
operation dictionary of a profile. An OpenMath symbol without `cd` is accepted
on input only.

### Vectors and matrices

The types of the variables decide what a standard operator does. For example,
with `x` and `y` declared as `MathBlockType.Vector()` and `s` as
`MathBlockType.Scalar()`, this is the mean of the elementwise sum of `x` scaled
by `s` and `y`:

```xml
<apply><mean/><apply><plus/><apply><times/><ci>s</ci><ci>x</ci></apply><ci>y</ci></apply></apply>
```

| Operator | Meaning |
|---|---|
| `plus`, `minus`, unary `minus` | numbers, or elementwise on vectors of one length or matrices of one shape |
| elementary functions, `abs`, `floor`, `ceiling`, `root`, `log` | elementwise on a vector or a matrix |
| `max`, `min` of two or more | elementwise on vectors |
| `times` | a number scales a number, vector or matrix; two vectors elementwise; matrix by matrix or vector is the matrix product |
| `divide` | numbers and vectors, elementwise; a matrix by a number only |
| `power` | a number or a vector as base and as exponent, elementwise; a square matrix with a whole exponent that is not negative |
| relations | numbers; two vectors give a Boolean vector |

Vectors are calculated per element, as software such as SymPy means `x*y` when
`x` and `y` are vectors: `times`, `divide`, `plus`, `minus` and `power` of two
vectors of one length work element by element, and a number with a vector is
used for each element. Vectors of different lengths are invalid; a shorter one
is never repeated. One number from two vectors is `scalarproduct`:

```xml
<apply><times/><ci>x</ci><ci>y</ci></apply>
<apply><scalarproduct/><ci>x</ci><ci>y</ci></apply>
```

For `x = (6, 8)` and `y = (8, 6)` the first is `(48, 48)` and the second is 96.
One element outside the domain of a function makes the whole result invalid.
Refused: a vector times a matrix, and division by a matrix.

### Statistics, linear algebra, selector and piecewise

- `mean`, `median`, `sdev`, `variance` and `moment` take one vector or a list of
  numbers. `sdev` and `variance` divide by the number of values. `moment` reads
  `degree` and `momentabout` (0 when it is left out).
- `real` and `imaginary` take a real number or a complex vector. One complex
  number is refused.
- `determinant`, `transpose` (the transpose of a vector is a matrix of one
  row), `scalarproduct` and `outerproduct`.
- `selector` counts from 1: a vector with one index, a matrix with a row (which
  gives the row) or a row and a column. An index outside gives an invalid result.
- `vector`, `matrix` and `matrixrow` build values from numbers and variables.
- `piecewise` takes the first true piece. Without `otherwise`, no true piece
  gives an invalid result. A value outside the domain of a standard operator in
  a piece that is not chosen does not make the result invalid. All pieces are
  calculated, so vectors of different lengths are invalid also in a piece that
  is not chosen, and so is an invalid result of an operation that the piece
  names itself; its operands are calculated as written.

### Standard operators

```xml
<apply><max/><ci>x</ci><ci>y</ci><ci>z</ci></apply>
<apply><root/><ci>x</ci></apply>
<apply><log/><logbase><cn>2</cn></logbase><ci>x</ci></apply>
<apply><rem/><ci>x</ci><ci>y</ci></apply>
<apply><factorial/><ci>x</ci></apply>
```

`max` and `min` take numbers, or two or more vectors. As `csymbol` or `OMS`
symbols (`minmax1`) they take one `set1:set` of the values, or one value. `root` is the
square root: it takes no `degree`, or the degree 2. `log` without `logbase` is
the logarithm to base 10; `logbase` can be 10, 2 or e. The symbol forms take
their arguments in the order of the content dictionary: `arith1:root` the value
and the degree, `transc1:log` the base and the value. The remainder
(`integer1:remainder`) has the sign of the dividend. The factorial is valid for
the integers 0 to 34.

Refused: the maximum or minimum of no values, of an empty set or of the elements of one vector;
every other root degree, including the cube root; every other logarithm base,
and a base that is not a number written in the formula or e.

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
rational number is an integer numerator and an integer denominator. A `cn`
with a `base` attribute from 2 to 36 is an integer or a real number; either
side of the point can be empty, not both. An OpenMath integer is an optional
sign, then decimal digits, or `x` and hexadecimal digits `0-9` and `A-F`, with
white space allowed between the digits. Each value is rounded once to the
nearest 32-bit float, ties to even, and the number of digits is limited only by
the size of the document.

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

The import throws `FormatException`. The message names what is wrong, the
element with its line and column, and what is accepted instead, for
example the root element that was found, or the operator, the variable and its
type when they do not fit. It can quote text from the document.

## Total operation mapping

Profile 1 holds the 337 operations of MathBlocks 0.5.2. Profile 2
(`MathBlockFormulaInterchange.Profile2`) holds all 573 operations of the
standard catalog. Export writes the lowest profile that holds every operation
of the formula, and `SelectProfile` returns it. A Profile 2 document uses the
names ending in 2 where this guide shows names ending in 1. The rest of this
section describes Profile 1.

### Profile 3: the standard's operators

Profile 3 (`MathBlockFormulaInterchange.Profile3`) holds the same operations as
Profile 2 and writes a standard operator wherever it means exactly the same as
the operation, so that other software reads the export: `plus`, `minus`,
`times`, `divide` and `power` on vectors (element by element) and matrices,
`abs`, `root`, `ln`, `exp`, `log`, `max`, `min`, `scalarproduct`,
`outerproduct`, `determinant`, `transpose`, `mean`, `median`, `sdev`,
`variance` and `moment`. Every other operation keeps its own name. Ask for it
with the export overload that takes a profile; without one, the export does not
choose it. The import reads all three profiles without being told which.

`MathBlockFormulaInterchange.Profile.Operations` contains exactly 337 entries
in standard-catalog order. Every entry has an explicit mapping classification:

- `DirectMapping` maps one operation application to one content-dictionary
  symbol application.
- `CanonicalPatternMapping` would map one operation to a fixed normative
  expression pattern.
- `Unsupported` identifies a failed vocabulary mapping.

Profile 1 contains 337 `DirectMapping` entries and zero entries in the other
two classifications. Symbol provenance is reported independently by
`MathBlockFormulaMappingKind`:

- `OfficialContentDictionary` uses an established OpenMath symbol whose
  application is exact for the formula projection.
- `MathBlocksExtension` uses the exact, versioned operation symbol from
  `mathblocks_formula_operations1`.

There is no unsupported mapping. If a later standard vocabulary cannot
represent every catalog operation, that vocabulary cannot be advertised as
supported by this profile.

`TryGetOperationMapping` accepts only the exact operation instance from
`MathBlockCatalog.Standard`. A custom operation with a copied identity is not a
standard mapping. `TryGetOperation` performs the reverse symbol lookup.

## Exact semantic annotation

The visible formula is designed for mathematics software. Common operations
use familiar public content dictionaries; domain-specific operations remain
unambiguous extension symbols.

The visible formula is also accompanied by the canonical OpenMath Profile 1
program for the selected reachable graph. This annotation is authoritative for
MathBlocks-specific details that abstract mathematical notation cannot safely
imply:

- binary32 execution and negative zero;
- exact operation versions and operand order;
- value types, units, and shapes;
- structured constants;
- the selected output name.

OpenMath carries this value as the `mathblocks_formula1:profile1` attribution.
Content MathML carries it in an `annotation` with encoding
`application/vnd.supprocom.mathblocks.openmath-profile1+xml`.

Import rebuilds the program from the annotation, regenerates the visible
formula, and requires the complete canonical document to match. A document
whose visible expression disagrees with its exact annotation is rejected.

## Constants and graph sharing

Finite binary64 constants use exactly 16 uppercase hexadecimal digits.
Content MathML uses `cn type="hexdouble"`; OpenMath uses `OMF hex`.

Structured constants use `mathblocks_formula_values1`. Matrix constructors
include their row and column counts, and graph constructors include the vertex
count. Units and full types are retained in the exact annotation.

Every emitted expression node has a deterministic `n0`, `n1`, ... identifier.
Repeated nodes use backward `OMR` or `share` references. The exporter never
duplicates a shared computation.

## Canonical and security boundary

The annotation-based `Import`, `Normalize`, validation, and try-import APIs
accept canonical Profile 1 documents only. `Normalize` therefore verifies and
returns the same canonical representation; `NormalizeUtf8` provides the
corresponding byte path. The explicit-binding `Import` overload is the
compatibility path for independent standards-compliant expressions.

`MathBlockFormulaInterchangeOptions` sets the size limits of both import paths.
The defaults are 100,663,296 characters and 301,989,891 UTF-8 bytes, and for
the visible expression 16,384 XML elements and 256 expression levels. The
limits can be raised up to the .NET limits: 1,073,741,791 characters and
2,147,483,591 bytes, elements or levels. An expression that nests deeper than
the stack allows is refused. The exact annotation also has the limits of
`MathBlockOpenMathImportOptions`, by default 16,777,216 characters. XML parsing prohibits DTDs and external entity resolution,
and performs no content-dictionary, schema, or network retrieval. Unknown
dictionary groups are never treated as the official OpenMath base. Both paths
reject comments, processing instructions, unknown operations, and custom
operation implementations. The annotation-based path additionally rejects
missing or duplicate annotations and every noncanonical document. The
explicit-binding path accepts compatible external serialization but still
requires one supported, type-correct expression.

The API is notation only. It does not own file access, network transport,
computer-algebra execution, formula search, or document management.

## Diagnostic codes

Stable codes distinguish null or empty sources, character and byte limits,
malformed UTF-8 or XML, unsupported XML content, missing or duplicate exact
annotations, invalid annotations, visible-expression disagreement, null or
invalid programs, missing outputs, and operations outside the profile.

Diagnostic messages never include source excerpts or annotation contents.
