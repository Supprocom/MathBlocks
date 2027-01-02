# MathBlocks Development Guide

This guide covers prerequisites, source builds, tests, package boundaries, and
repository hygiene.

## Source-only repository

The Git repository contains source text and project metadata only. Neither the
repository nor the package contains or redistributes NVIDIA or CUDA binaries.

NuGet downloads declared dependencies into the user package cache outside the
repository. Build and restore outputs must remain ignored and must not be
committed or redistributed as repository content.

## Prerequisites

MathBlocks targets .NET 10. CoreCLR development needs only the .NET 10 SDK.
CUDA development and CUDA tests also need an NVIDIA device, its driver, and an
installed CUDA Toolkit 12.0 or later. The tests load the driver and NVRTC at
run time; MathBlocks does not load, install, or ship either.

| Environment | Requirement |
| --- | --- |
| CoreCLR build and portable tests | .NET 10 SDK |
| Windows CUDA | x64 Windows; tests load `nvcuda.dll` and `nvrtc64_130_0.dll` or `nvrtc64_120_0.dll` by name. |
| Linux CUDA | x64 Linux; tests load `libcuda.so.1` and `libnvrtc.so.13`, then `libnvrtc.so.12`, then `libnvrtc.so` from the loader path (for example through `ldconfig` or `LD_LIBRARY_PATH`). |

The package declares no dependencies. Use an NVRTC version new enough for your
device's compute capability, and a driver that supports that CUDA version: a
newer NVRTC can generate PTX that an older driver rejects. Recorded third-party
identities and terms are in [THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md).

## Restore

Restore the root solution to acquire the production, test, generator, and
analyzer packages.

```text
dotnet restore MathBlocks.slnx --force-evaluate -p:NuGetAuditMode=all
```

Security-sensitive CI restores use `NuGetAuditMode=all` and isolated artifact
paths.

## Build and test

Build warnings are treated as errors. The standard local commands are:

```text
dotnet build MathBlocks.slnx --configuration Release --no-restore --no-incremental --warnaserror
dotnet test Supprocom.MathBlocks.Tests/Supprocom.MathBlocks.Tests.csproj --configuration Release --no-build --no-restore
```

Portable tests do not require a CUDA device. CUDA execution and performance
tests require the CUDA prerequisites above on x64 Windows or Linux.

## Analyzer policy

The solution build runs the .NET SDK `latest-all` rules, enforced code style,
Meziantou, Roslynator, Visual Studio Threading, Banned API, Hyperlinq, the
library Public API analyzer, and xUnit's test analyzer. Analyzer packages are
build-only (`PrivateAssets=all`) and are not runtime package dependencies.

`.editorconfig` records narrow exceptions where a rule conflicts with the
published public API, versioned ABI or fingerprint bytes, or intentional test
semantics. The checked `BannedSymbols.txt` rejects obsolete crypto and unsafe
deserialization. `PublicAPI.Shipped.txt` freezes the previously published API,
and `PublicAPI.Unshipped.txt` tracks API changes for the active version.

## Generated CUDA source

The production build runs the checked source generator over the direct CUDA
translation units and compares generated device source with the committed
golden contract.

Generated source, binaries, restored packages, native libraries, and test
results belong in ignored output or temporary directories. Do not commit them.

## Documentation and profile artifacts

The package readme links the detailed guides under `docs/`. Versioned OpenMath
artifacts live under `openmath/v1/` and `openmath/v2/`, and formula-interchange
artifacts live under `formula/v1/`, `formula/v2/`, and `formula/v3/`.

Profile artifacts have exact byte identities. Do not change their line endings
or content without regenerating their embedded authority and running the tests.

## Licensing

MathBlocks is available under your choice of the Supprocom Commercial License or the AGPL-3.0-only.

The project license does not replace or modify the licenses of third-party
components.
