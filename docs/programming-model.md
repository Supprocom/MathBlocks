# MathBlocks Programming Model

This guide describes the standard operation catalog, typed program model,
CoreCLR execution, batch evaluation, and scope boundaries.

## Operation contracts

`MathBlockCatalog.Standard` provides 675 immutable operations. Each operation
has a stable identifier and a positive version that binds operand rules, output
rules, units, shapes, capacity, scratch requirements, validity behavior, and
execution semantics.

Every standard operation runs on CoreCLR and on CUDA with one direct
implementation. Invalid inputs, domain errors, or non-finite outputs yield an
invalid result (never a substituted fallback); CoreCLR and CUDA produce
identical bits, types, shapes, units, and invalid states.

Unknown versions, unknown operation identifiers, incompatible input types, and
invalid shapes fail before execution. To evaluate one operation directly, pass a
list of values to `MathBlockOperation.Evaluate`:

```csharp
var add = MathBlockCatalog.Standard.Get("scalar.add");
var sum = add.Evaluate([MathBlockValue.Scalar(2f), MathBlockValue.Scalar(3f)]);
```

| Contract field | Purpose |
| --- | --- |
| Identifier and version | Select one immutable operation contract |
| Arity and input rules | Validate operands before execution |
| Output rule | Resolve the exact output type |
| Capacity and scratch rules | Bound storage and temporary resources |
| CoreCLR and CUDA behavior | Define bit-identical execution semantics |
| Regression and performance cases | Bind correctness and latency evidence |

## Program construction

`MathBlockProgramBuilder` creates a typed program without reflection or
internal type names. Inputs, constants, operation applications, and named
outputs become immutable program nodes.

```csharp
using Supprocom.MathBlocks;

var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
var width = builder.Input("width", MathBlockType.Scalar());
var height = builder.Input("height", MathBlockType.Scalar());
var area = builder.Apply("scalar.multiply", inputs: [width, height]);
var program = builder.Output("area", area).Build();
```

The builder validates each application against the selected catalog operation.
Nodes may be shared by multiple later operations, and a program may expose more
than one named output.

## CoreCLR execution

`MathBlockProgram.Evaluate` evaluates a program from named `MathBlockValue`
inputs. To configure concurrency or `MathBlockDomainOptions` and inspect
non-converged counts, construct `MathBlocksCoreCLRWorker` and call `Execute`,
which returns a `MathBlockExecutionResult` (`Outputs` and
`NonConvergedEvaluations`).

```csharp
var executor = new MathBlocksCoreCLRWorker();
var execution = executor.Execute(
    program,
    new Dictionary<string, MathBlockValue>
    {
        ["width"] = MathBlockValue.Scalar(6f),
        ["height"] = MathBlockValue.Scalar(4f)
    });

Console.WriteLine(execution.Outputs["area"].AsScalar());
```

`MathBlocksCoreCLRWorker` executes independent nodes in parallel by graph level
while preserving dependency order. The program remains a deterministic
operation graph: execution does not rewrite, simplify, or reorder it. Input and
output values are explicit, and type incompatibilities are rejected rather than
coerced.

## CPU batch evaluation

For high-throughput row and trailing-window evaluation over shared `float`
columns without per-call allocations, use `MathBlockBatchEvaluator` and
`MathBlockSharedPairEvaluator`.

- `MathBlockBatchFormula` compiles an ordered sequence of `MathBlockBatchStep`
  values (`FromColumn`, `FromConstant`, `Unary`, `Binary`, `Ternary`,
  `WindowUnary`, `WindowBinary`, and parameterized variants).
- `MathBlockBatchEvaluator` evaluates one formula or a batch into caller-supplied
  value/validity spans (`Evaluate`, `EvaluateBatch`) or packed 64-bit fire
  bitsets (`EvaluateFireBits`, `EvaluateBatchFireBits`, sized with
  `RequiredBitsetWords`). Valid rows match CoreCLR and CUDA bits identically;
  prefix, gap, and invalid rows write canonical quiet `NaN` (`0x7fc00000`) and
  clear their validity bit. Call `EnsureCapacity` once to reuse scratch buffers
  with zero allocations.
- `MathBlockSharedPairEvaluator` evaluates all `(left, right)` child pairs of a
  `MathBlockSharedPairOperation` directly into fire bitsets
  (`EvaluatePairsToFireBits`), and computes the twelve paired trailing-window
  statistics (`MathBlockPairStatistic`) matching CUDA's
  `mathblocks_window_pair_series` and `mathblocks_window_pair_values`
  (`PrecomputeSeriesWindows`, `EvaluateWindowPairAll`, `ComputeWindowPairSeries`,
  `ComputeWindowPairValues`).

## CoreCLR and CUDA parity

The same operation contract drives CoreCLR type resolution, CoreCLR execution,
CUDA planning, and CUDA dispatch. CUDA parity includes value bits, type, shape,
unit, and invalid state.

The device-level CUDA path is documented in
[CUDA integration](cuda-integration.md).

## Assembly boundary

CoreCLR and CUDA APIs live in the single `Supprocom.MathBlocks` production
assembly. `Supprocom.MathBlocks.Cuda` is a namespace in that assembly, not a
second package or production binary.

The public contract exposes MathBlocks and system types. Consumers do not need
internal implementation types or reflection to build and run programs.

## Scope boundary

MathBlocks evaluates supplied operation graphs and batch formulas. It does not
propose formulas and does not perform mutation, crossover, selection, archives,
cursors, or checkpoints.

Full-program OpenMath serialization is documented in
[the OpenMath API guide](openmath-api.md). Single-output formula projection and
external Content MathML / OpenMath import are documented in
[the formula interchange guide](formula-interchange-api.md).
