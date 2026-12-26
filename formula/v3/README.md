# MathBlocks Formula Interchange Profile 3

Profile 3 maps the same 675 operations as Profile 2 and emits a standard
OpenMath / Content MathML operator wherever its exact meaning matches the
operation (element by element for vectors of equal length). Operations without
an exact standard operator use `mathblocks_formula_operations3`.

Entries whose standard form differs from direct application are marked
`canonical-pattern-mapping`:

- `scalar.square-root` and `vector.square-root` write `arith1:root` with degree `2`.
- `scalar.binary-logarithm` and `scalar.common-logarithm` write `transc1:log` with base `2` or `10`.
- `scalar.maximum` and `scalar.minimum` pass `set1:set` to `minmax1:max` / `minmax1:min`.
- `statistics.raw-moment` and `statistics.central-moment` pass degree, point (`0` or `s_data1:mean`), and data to `s_data1:moment`.

Elementwise vector functions whose validity requires every element to be in
domain are exported as the corresponding standard operator.

Select Profile 3 explicitly via the export overloads accepting a profile
descriptor. Automatic profile selection does not choose Profile 3; import
accepts all three profiles without specifying one.

Canonical form, exact embedded annotation (OpenMath Profile 2 under
`mathblocks_formula3:profile3` with media type
`application/vnd.supprocom.mathblocks.openmath-profile3+xml`), constants, and
security rules match Profile 2.

## Artifacts

- `mathblocks_formula3.ocd` — exact annotation key.
- `mathblocks_formula_operations3.ocd` — extension operation symbols.
- `mathblocks_formula_values3.ocd` — structured constants.
- `mathblocks_formula_profile3.cdg` — profile dictionary group.
- `mathblocks_formula_mappings3.xml` — mapping manifest for all 675 operations.
- `mathblocks_formula_mappings3.rnc` — mapping manifest schema.
- `mathblocks_formula_openmath3.rnc` — OpenMath vocabulary restriction.
- `mathblocks_formula_mathml3.rnc` — Content MathML vocabulary restriction.
