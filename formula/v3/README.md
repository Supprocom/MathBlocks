# MathBlocks Formula Interchange Profile 3

This directory defines the formula-interchange profile introduced by
MathBlocks 0.7.7. It does not modify Profile 1 or Profile 2.

Profile 3 maps the same 675 operations as Profile 2. It writes a standard
operator wherever that operator means exactly the same as the operation, per
element for vectors of one length; every other operation keeps a symbol from
`mathblocks_formula_operations3`. An entry of the mapping manifest whose
standard form is more than the operator on the same arguments is classified
`canonical-pattern-mapping`:

- the square root writes the degree 2;
- the logarithms to base 2 and 10 write the base first;
- `max` and `min` take the `set1:set` of the two numbers;
- `s_data1:moment` takes the degree, the point (0, or `s_data1:mean`) and the
  data.

An elementwise function of vectors that is invalid as a whole when one element
is outside the domain, which is how a standard function of a vector is
imported, is written as that function.

`MathBlockFormulaInterchange.Export` does not choose Profile 3 by itself in
0.7.7; the overloads that take a profile write it. The import reads all three
profiles without being told which.

The canonical form, the exact annotation (the MathBlocks OpenMath Profile 2
program, under `mathblocks_formula3:profile3`, in Content MathML with the
encoding `application/vnd.supprocom.mathblocks.openmath-profile3+xml`), the
constants and the security rules are those of Profile 2.

## Artifacts

- `mathblocks_formula3.ocd` defines the exact annotation key.
- `mathblocks_formula_operations3.ocd` defines exact extension operations.
- `mathblocks_formula_values3.ocd` defines structured constants.
- `mathblocks_formula_profile3.cdg` binds the profile and public dictionaries.
- `mathblocks_formula_mappings3.xml` maps all 675 operations.
- `mathblocks_formula_mappings3.rnc` defines the mapping-manifest grammar.
- `mathblocks_formula_openmath3.rnc` restricts the OpenMath vocabulary.
- `mathblocks_formula_mathml3.rnc` restricts the Content MathML vocabulary.
