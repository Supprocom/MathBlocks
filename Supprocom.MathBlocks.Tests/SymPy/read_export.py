"""Reads the exports of fifteen formulas with SymPy and writes the values to values.json.

Usage: python3 read_export.py DIRECTORY

DIRECTORY holds NAME.mathml.xml and NAME.openmath.xml, as MathBlockFormulaExportSymPyTests writes them. Each operator is read by the
meaning the standard gives it; an arithmetic operator on vectors is per element, as SymPy means it when a formula is evaluated for each
element. The only names outside the standard that are known are those in OWN. Anything else stops the script.

The saved files are made with sympy 1.14.0 and mpmath 1.3.0, from the repository root, after a build of the tests:

    python3 -m venv VENV && VENV/bin/pip install sympy==1.14.0 mpmath==1.3.0
    mkdir DIRECTORY
    MATHBLOCKS_SYMPY_EXPORTS=DIRECTORY dotnet test Supprocom.MathBlocks.Tests -c Release --filter FullyQualifiedName~ExportSymPy
    VENV/bin/python Supprocom.MathBlocks.Tests/SymPy/read_export.py DIRECTORY

The first test run writes the exports and fails for want of the saved files. The script writes values.json and exports/ beside itself; both
are committed as they come.
"""
import json
import pathlib
import shutil
import struct
import sys
import xml.etree.ElementTree as ElementTree

import mpmath
import sympy

VALUES = {
    "numbers": [{"x": 6, "y": 8, "z": 2}],
    "vectors": [{"x": 6, "y": 8, "z": 2}, {"x": 8, "y": 6, "z": 1}],
}

STANDARD = {
    ("arith1", "plus"): sympy.Add,
    ("arith1", "times"): sympy.Mul,
    ("arith1", "minus"): lambda a, b: a - b,
    ("arith1", "unary_minus"): lambda a: -a,
    ("arith1", "divide"): lambda a, b: a / b,
    ("arith1", "power"): sympy.Pow,
    ("arith1", "abs"): sympy.Abs,
    ("arith1", "root"): lambda a, degree: sympy.root(a, degree),
    ("transc1", "exp"): sympy.exp,
    ("transc1", "ln"): sympy.log,
    ("transc1", "log"): lambda base, a: sympy.log(a, base),
    ("transc1", "sin"): sympy.sin,
    ("set1", "set"): lambda *members: members,
    ("minmax1", "max"): lambda members: sympy.Max(*members),
    ("minmax1", "min"): lambda members: sympy.Min(*members),
}

CONSTANTS = {("nums1", "pi"): sympy.pi, ("nums1", "e"): sympy.E}

# The operations of MathBlocks without a standard operator that these exports use.
OWN = {
    # The number, once for each element.
    "op.vector.repeat.v1": lambda number, count: number,
    "op.vector.length.v1": lambda vector: sympy.Symbol("length"),
}


def local(element):
    return element.tag.rsplit("}", 1)[-1]


def number(element):
    tag = local(element)
    if tag == "OMI":
        return sympy.Integer(element.text.strip())
    if tag == "OMF":
        if "hex" in element.attrib:
            return exact(element.attrib["hex"])
        return sympy.Rational(element.attrib["dec"])
    if element.attrib.get("type") == "hexdouble":
        return exact(element.text.strip())
    return sympy.Integer(element.text.strip())


def exact(hexadecimal):
    value = struct.unpack(">d", bytes.fromhex(hexadecimal))[0]
    return sympy.Integer(int(value)) if value.is_integer() else sympy.Float(value, 17)


def symbol(element):
    name = element.attrib["name"] if local(element) == "OMS" else element.text.strip()
    return element.attrib["cd"], name


def read(element, known):
    tag = local(element)
    if tag in ("share", "OMR"):
        return known[element.attrib.get("src", element.attrib.get("href"))[1:]]
    if tag in ("ci", "OMV"):
        result = sympy.Symbol(element.attrib["name"] if tag == "OMV" else element.text.strip())
    elif tag in ("cn", "OMI", "OMF"):
        result = number(element)
    elif tag in ("csymbol", "OMS"):
        result = CONSTANTS[symbol(element)]
    elif tag in ("apply", "OMA"):
        head, *arguments = list(element)
        dictionary, name = symbol(head)
        operands = [read(argument, known) for argument in arguments]
        if dictionary.startswith("mathblocks_formula_operations"):
            result = OWN[name](*operands)
        else:
            result = STANDARD[(dictionary, name)](*operands)
    else:
        raise ValueError("unknown element " + tag)
    if "id" in element.attrib:
        known[element.attrib["id"]] = result
    return result


def expression(path):
    root = ElementTree.parse(path).getroot()
    body = root[0]
    if local(body) == "semantics":
        body = body[0]
    elif local(body) == "OMATTR":
        body = body[-1]
    return read(body, {})


def main(directory):
    if (sympy.__version__, mpmath.__version__) != ("1.14.0", "1.3.0"):
        raise SystemExit(f"sympy 1.14.0 and mpmath 1.3.0 are pinned, found {sympy.__version__} and {mpmath.__version__}")
    saved = pathlib.Path(__file__).with_name("exports")
    saved.mkdir(exist_ok=True)
    results = {}
    for path in sorted(pathlib.Path(directory).glob("*.xml")):
        kind = path.name.split("-", 1)[0]
        read_expression = expression(path)
        results[path.name] = [
            float(read_expression.subs({sympy.Symbol(name): value for name, value in row.items()}).evalf(20))
            for row in VALUES[kind]
        ]
        shutil.copyfile(path, saved / path.name)
    header = {
        "command": "python read_export.py DIRECTORY (see the comment at the top of read_export.py)",
        "sympy": sympy.__version__,
        "mpmath": mpmath.__version__,
    }
    target = pathlib.Path(__file__).with_name("values.json")
    target.write_text(json.dumps({**header, "values": results}, indent=1) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
