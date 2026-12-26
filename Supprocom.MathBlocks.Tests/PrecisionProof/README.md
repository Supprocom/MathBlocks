# Precision proof tooling (chunk I)

Cost-matrix harness, choice-table builder, speed table for the 0.9.0 proof. Everything is in the test project `Supprocom.MathBlocks.Tests`, folder `PrecisionProof`, namespace `Supprocom.MathBlocks.Tests.PrecisionProof`. No library code changed. Nothing here has been built or run by its author (worker rules); the estimates below are guesses, to be replaced by the first measured run.

All runs: `dotnet test Supprocom.MathBlocks.Tests --filter "<filter>"`. Output folder: `MATHBLOCKS_PROOF_OUT` when set, else the experiments proof folder, else `bin/.../proof`.

## 1. Unit tests of the rule, the builder, the speed table, the Double classes (normal category)

- Filter: `FullyQualifiedName~Tests.PrecisionProof&Category!=Performance`
- Classes: ChoiceRuleTests, ChoiceTableBuilderTests, SpeedTableTests, CostDoubleClassesTests. No env vars, no device. About 1 minute with the build.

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
