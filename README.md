# MathBlocks

MathBlocks is a .NET 10 library for immutable, typed computation graphs with
deterministic CoreCLR and CUDA execution. Its standard catalog contains 675
versioned mathematical operations, and every operation can be exchanged through
both OpenMath 2.0 and Strict Content MathML 3.0.

## Install

Install the `Supprocom.MathBlocks` package from NuGet.org. CoreCLR evaluation
and formula exchange require no CUDA installation. Running CUDA requires an
NVIDIA driver and an installed CUDA Toolkit 12.0 or later: your program composes
the device source with `MathBlockCudaDeviceModule.ComposeSource`, compiles it
with `MathBlockCudaDeviceModule.CompileOptions` using the toolkit's NVRTC, and
launches it. MathBlocks ships no NVIDIA binaries. See the
[development guide](https://github.com/Supprocom/MathBlocks/blob/main/docs/development.md).

```text
dotnet add package Supprocom.MathBlocks
```

## Build a program

Use `MathBlockProgramBuilder` to create a type-checked directed acyclic graph,
then evaluate it with named inputs; the
[programming model](https://github.com/Supprocom/MathBlocks/blob/main/docs/programming-model.md)
explains contracts, versions, values, execution, and scope boundaries.

```csharp
using Supprocom.MathBlocks;

var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
var width = builder.Input("width", MathBlockType.Scalar());
var height = builder.Input("height", MathBlockType.Scalar());
var area = builder.Apply("scalar.multiply", inputs: [width, height]);
var program = builder.Output("area", area).Build();

var result = program.Evaluate(new Dictionary<string, MathBlockValue>
{
    ["width"] = MathBlockValue.Scalar(6f),
    ["height"] = MathBlockValue.Scalar(4f)
});

Console.WriteLine(result["area"].AsScalar());
```

## Exchange formulas

`MathBlockFormulaInterchange` exports a complete typed program as OpenMath or
one selected output as OpenMath or Strict Content MathML, and imports either
format back into a `MathBlockProgram`.

```csharp
var mathMl = MathBlockFormulaInterchange.Export(
    program,
    MathBlockFormulaFormat.ContentMathMl,
    "area");

var imported = MathBlockFormulaInterchange.Import(mathMl);
```

## Choose an API

Each public entry point has one focused responsibility, so consumers can use
notation, managed execution, batch evaluation, or low-level CUDA composition
independently.

| Goal | Entry point | Guide |
| --- | --- | --- |
| Build and evaluate a typed graph | `MathBlockProgramBuilder`, `MathBlockProgram`, `MathBlocksCoreCLRWorker` | [Programming model](https://github.com/Supprocom/MathBlocks/blob/main/docs/programming-model.md) |
| Batch-evaluate row and window formulas | `MathBlockBatchEvaluator`, `MathBlockSharedPairEvaluator` | [Programming model](https://github.com/Supprocom/MathBlocks/blob/main/docs/programming-model.md) |
| Export and import programs or formulas | `MathBlockFormulaInterchange` | [Formula interchange API](https://github.com/Supprocom/MathBlocks/blob/main/docs/formula-interchange-api.md) |
| Compose CUDA device source | `MathBlockCudaDeviceModule.ComposeSource`, `CompileOptions` | [CUDA integration](https://github.com/Supprocom/MathBlocks/blob/main/docs/cuda-integration.md) |

## Documentation

The README is intentionally brief; detailed contracts, limits, dependencies,
security rules, performance targets, and build commands live in the guides
below.

| Topic | Document |
| --- | --- |
| Operations, values, programs, and CoreCLR execution | [Programming model](https://github.com/Supprocom/MathBlocks/blob/main/docs/programming-model.md) |
| Canonical full-program OpenMath | [OpenMath API](https://github.com/Supprocom/MathBlocks/blob/main/docs/openmath-api.md) |
| OpenMath and Content MathML formula exchange | [Formula interchange API](https://github.com/Supprocom/MathBlocks/blob/main/docs/formula-interchange-api.md) |
| Device dispatch, ABI, and performance | [CUDA integration](https://github.com/Supprocom/MathBlocks/blob/main/docs/cuda-integration.md) |
| Prerequisites, dependencies, build, and test | [Development guide](https://github.com/Supprocom/MathBlocks/blob/main/docs/development.md) |

## Build from source

Install the .NET 10 SDK before restoring the repository; see the
[development guide](https://github.com/Supprocom/MathBlocks/blob/main/docs/development.md)
for CUDA test prerequisites.

```text
dotnet restore Supprocom.MathBlocks.Tests/Supprocom.MathBlocks.Tests.csproj
dotnet build Supprocom.MathBlocks.Tests/Supprocom.MathBlocks.Tests.csproj --configuration Release
dotnet test Supprocom.MathBlocks.Tests/Supprocom.MathBlocks.Tests.csproj --configuration Release
```

## Commercial license

You can already use and fork everything for free under the AGPL-3.0.
The Supprocom Commercial License: use every Supprocom .NET library in closed-source products, while your subscription is ongoing.
Tiers, prices and checkout: https://supprocom.mkn8rn.com/

## License

MathBlocks is available under your choice of the Supprocom Commercial License 4.1 (see the COMMERCIAL-LICENSE file) or the [AGPL-3.0-only](https://github.com/Supprocom/MathBlocks/blob/main/LICENSE). The [NOTICE](https://github.com/Supprocom/MathBlocks/blob/main/NOTICE)
file contains the project notice and source offer. Dependency notices and
separate license terms are in [THIRD-PARTY-NOTICES.md](https://github.com/Supprocom/MathBlocks/blob/main/THIRD-PARTY-NOTICES.md).
