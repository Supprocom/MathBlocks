# Precision proof tooling (chunk I)

Cost-matrix harness, choice-table builder, speed table and the strict real-data loader for the 0.9.0 proof. Everything is in the test project `Supprocom.MathBlocks.Tests`, folder `PrecisionProof`, namespace `Supprocom.MathBlocks.Tests.PrecisionProof`. No library code changed. Nothing here has been built or run by its author (worker rules); the estimates below are guesses, to be replaced by the first measured run.

All runs: `dotnet test Supprocom.MathBlocks.Tests --filter "<filter>"`. Output folder: `MATHBLOCKS_PROOF_OUT` when set, else the experiments proof folder, else `bin/.../proof`.

## 1. Unit tests of the rule, the builder, the speed table, the Double classes and the loader (normal category)

- Filter: `FullyQualifiedName~Tests.PrecisionProof&Category!=Performance`
- Classes: ChoiceRuleTests, ChoiceTableBuilderTests, SpeedTableTests, CostDoubleClassesTests, RealDataLoaderTests. No env vars, no device. About 1 minute with the build.

## 2. Cost matrix (Category=Performance; the device routes need a device slot)

- Filter: `FullyQualifiedName~CostMatrixRunTests&Category=Performance`
- Output: the TSV `cost-matrix-<candidate>.tsv` (or `MATHBLOCKS_COST_OUT`): `op precision route class rows best_ms median_ms ns_per_row target candidate timer`. `ns_per_row` is the fastest evaluation. `timer` is `events` (CUDA events on the program's stream) or `wall` (CoreCLR, or a device run whose stream could not be read).
- Env vars (all optional):
  - `MATHBLOCKS_COST_OPS`: comma-separated operation identities, default `scalar.absolute,scalar.add,scalar.subtract,scalar.multiply,scalar.divide,scalar.square-root`. Any elementwise source works (`MathBlockElementwiseTestSupport.SourceIdentifiers`).
  - `MATHBLOCKS_COST_PRECISIONS`: `single,double` (default both).
  - `MATHBLOCKS_COST_ROUTES`: `coreclr,device,device-soft` (default all). `device` is the device's own arithmetic (Double: native fp64); `device-soft` is Double with `MathBlockDoubleRoute.Emulated` and exists for Double only.
  - `MATHBLOCKS_COST_ROWS` (default 1000000), `MATHBLOCKS_COST_WARMUPS` (3), `MATHBLOCKS_COST_REPEATS` (9 timed evaluations per cell; the device times a batch of 8 per repeat and divides).
  - `MATHBLOCKS_COST_CANDIDATE`: label written to the candidate column, default `ref`. A candidate comparison is one run per candidate label (each run uses the library as built, so a candidate is a build or a switch); the runs of one pass are listed together in the choice-table step.
  - `MATHBLOCKS_DEVICE_NAME`: target name for the device rows, e.g. `RTX 3060 Ti sm_86` (default `device`). The CoreCLR target is the CPU model string from `MathBlockImplementationChoices.DetectTarget()`.
  - `MATHBLOCKS_COST_REAL=1`: add the Real class (see 4).
  - `MATHBLOCKS_COST_OUT`: output path.
- Classes timed: Typical, Counts, Extreme, NearOverflow, Subnormal, Invalid, DomainEdge, Mixed (all seven base classes in every 32-row warp); for Double also Subnormal64, BeyondFloat, Halfway, Typical64 and MixedDouble (those four in every warp); Real when asked.
- Clean skips: no CUDA device, an operation or precision the library does not support yet (`NotSupportedException`), or a class whose values the vector type refuses (`ArgumentException`) is listed in the test output as `Skipped ...` and the run goes on. Double rows appear as soon as the library accepts Double for the operation; nothing here needs to change.
- Expected: CoreCLR about 2 to 5 minutes for the default list; device 5 to 20 minutes, most of it `device-soft`. Unmeasured. Shorten with `MATHBLOCKS_COST_ROWS=262144`, fewer ops or `REPEATS=5`.

## 3. Choice table (Category=Performance, no device)

- Filter: `FullyQualifiedName~ChoiceTableRunTests&Category=Performance`
- Env vars: `MATHBLOCKS_CHOICE_PASS_A`, `MATHBLOCKS_CHOICE_PASS_B` (comma-separated timing TSVs of the two passes, reference rows and candidate rows, with the columns op, precision, route, target, candidate, ns_per_row; the cost-matrix TSV qualifies, and a class column is reduced to its slowest class), `MATHBLOCKS_CHOICE_PARITY` (comma-separated parity TSVs: op, precision, route, target, candidate, result; `equal` means identical, anything else is a mismatch), `MATHBLOCKS_CHOICE_OUT` (default `choice-table.tsv`). Without PASS_A and PASS_B the test says so and passes.
- Output columns: `op precision route target chosen margin_a margin_b spread reason`.
- The rule (`ChoiceRule`): a candidate is chosen only if it is bit-identical (a parity row says equal) AND its margin (reference ns minus candidate ns) is positive in both passes AND the smaller margin is larger than the spread. The spread is the largest of the pass-to-pass differences of the reference time, of the candidate time and of the margin. Otherwise the reference (`ref`) is chosen and the reason lists each candidate's rejection. This reading of "larger than the pass-to-pass spread" is the worker's; say if the Supervisor wants another.
- About 1 second.

## 4. Speed table (Category=Performance, no device)

- Filter: `FullyQualifiedName~SpeedTableRunTests&Category=Performance`
- Env vars: `MATHBLOCKS_SPEED_INPUT` (comma-separated cost-matrix TSVs), `MATHBLOCKS_SPEED_CANDIDATE` (default `ref`), `MATHBLOCKS_SPEED_OUT` (default `speed-table.md`).
- Output: Markdown, per target and route, Single / Double native / Double soft with the ratios (device) or Single / Double (CoreCLR), once for the slowest class and once for Typical. Missing cells show n/a. About 1 second.

## 5. Real-data class

- `RealDataLoader` reads only `/home/claude/data/patternresearcher` and `/home/claude/data/cbtf` (links followed), only rows dated before 2024-12-20, and throws on: a path outside those folders, a path segment below them naming 2025 or 2026, a file named for 2024-12-20 or later, any row dated 2025 or later, and any row without a readable date. Rows dated 2024-12-20 to 2024-12-31 inside an earlier-named file are dropped. Listing reads names only.
- Format implemented: the cbtf frames `cbtf/frames-1s/CBTF-1s-yyyy-MM-dd.jsonl`, one JSON object per line with `OpenTimeUtc`, `UsdtSpotClosePrice`, `UsdtSpotBaseVolume` (the same fields as `Proof/ProofRealData.cs`, which stays as it is). The default load takes the first two files in name order, 60000 rows each.
- Open: `/home/claude/data/patternresearcher` holds 2026-dated run folders, `clean`, caches and logs; the layout of PatternResearcher's own column files is not clear from the names. `IRealColumnSource` is the typed interface; the PatternResearcher source is a TODO until the Supervisor names the files and their format.
