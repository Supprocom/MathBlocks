namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that the block loops give the bits of the scalar functions.</summary>
public sealed class MathBlockSimdTests
{
    private static readonly float[] Pool =
    [
        0f, -0f, float.Epsilon, -float.Epsilon, 1.1754943e-38f, -1.1754943e-38f,
        1f, -1f, 0.5f, -0.5f, float.MaxValue, -float.MaxValue, 1.03e-37f, -1.03e-37f, 3f, 3f, 1.5f,
    ];

    /// <summary>Verifies the vector arithmetic equals the scalar loop bit for bit, including overflowing rows.</summary>
    [Fact]
    public void VectorArithmeticMatchesTheScalarLoopBitForBit()
    {
        const float Fill = -777f;
        var fill = MathBlockValue.Scalar(Fill);
        var binaryOps = new (MathBlockOperation VectorOp, MathBlockOperation Form, MathBlockOperation Valid, Func<float, float, float> Function)[]
        {
            (MathBlockCatalog.Standard.Get("vector.add"), MathBlockCatalog.Standard.Get("elementwise.scalar.add"), MathBlockCatalog.Standard.Get("elementwise-valid.scalar.add"), (a, b) => a + b),
            (MathBlockCatalog.Standard.Get("vector.subtract"), MathBlockCatalog.Standard.Get("elementwise.scalar.subtract"), MathBlockCatalog.Standard.Get("elementwise-valid.scalar.subtract"), (a, b) => a - b),
            (MathBlockCatalog.Standard.Get("vector.multiply"), MathBlockCatalog.Standard.Get("elementwise.scalar.multiply"), MathBlockCatalog.Standard.Get("elementwise-valid.scalar.multiply"), (a, b) => a * b),
            (MathBlockCatalog.Standard.Get("vector.divide"), MathBlockCatalog.Standard.Get("elementwise.scalar.divide"), MathBlockCatalog.Standard.Get("elementwise-valid.scalar.divide"), (a, b) => a / b),
        };
        var scaleOp = MathBlockCatalog.Standard.Get("vector.scale");
        var scaleForm = MathBlockCatalog.Standard.Get("elementwise.scalar.multiply");
        var scaleValid = MathBlockCatalog.Standard.Get("elementwise-valid.scalar.multiply");
        var random = new Random(11);
        for (var length = 0; length <= 37; length++)
        {
            var leftValues = Enumerable.Range(0, length).Select(_ => Pool[random.Next(Pool.Length)] * (0.5f + 0.5f * random.NextSingle())).ToArray();
            var rightValues = Enumerable.Range(0, length).Select(_ => Pool[random.Next(Pool.Length)] * (0.5f + 0.5f * random.NextSingle())).ToArray();
            var left = MathBlockValue.Vector(leftValues);
            var right = MathBlockValue.Vector(rightValues);
            var scalar = Pool[random.Next(Pool.Length)];
            var scalarValue = MathBlockValue.Scalar(scalar);

            foreach (var (vectorOp, form, valid, function) in binaryOps)
                AssertVectorOperation(vectorOp, form, valid, [left, right], [left, right, fill], length, row => function(leftValues[row], rightValues[row]), Fill);

            AssertVectorOperation(scaleOp, scaleForm, scaleValid, [left, scalarValue], [left, scalarValue, fill], length, row => leftValues[row] * scalar, Fill);
        }
    }

    private static void AssertVectorOperation(
        MathBlockOperation vectorOp,
        MathBlockOperation form,
        MathBlockOperation valid,
        MathBlockValue[] inputs,
        MathBlockValue[] formInputs,
        int length,
        Func<int, float> expectedAt,
        float fill)
    {
        var formValues = form.Evaluate(formInputs).AsVector();
        var validFlags = valid.Evaluate(inputs).AsBooleanVector();
        Assert.Equal(length, formValues.Count);
        Assert.Equal(length, validFlags.Count);

        var allFinite = true;
        for (var row = 0; row < length; row++)
        {
            var expected = expectedAt(row);
            var isFinite = float.IsFinite(expected);
            allFinite &= isFinite;
            Assert.Equal(isFinite, validFlags[row]);
            Assert.Equal(
                BitConverter.SingleToInt32Bits(isFinite ? expected : fill),
                BitConverter.SingleToInt32Bits(formValues[row]));
        }

        var whole = vectorOp.Evaluate(inputs);
        Assert.Equal(allFinite, whole.IsValid);
        if (allFinite)
        {
            var actual = whole.AsVector();
            Assert.Equal(length, actual.Count);
            for (var row = 0; row < length; row++)
                Assert.Equal(BitConverter.SingleToInt32Bits(expectedAt(row)), BitConverter.SingleToInt32Bits(actual[row]));
        }
    }

    /// <summary>Verifies a vector operation refuses mismatched input lengths and accepts matching lengths.</summary>
    [Fact]
    public void ShortRightVectorStillThrowsIndexOutOfRange()
    {
        var add = MathBlockCatalog.Standard.Get("vector.add");
        var left = MathBlockValue.Vector([1f, 2f, 3f, 4f, 5f]);
        var right = MathBlockValue.Vector([1f, 2f]);
        Assert.Throws<InvalidOperationException>(() => add.Evaluate([left, right]));
        Assert.Throws<InvalidOperationException>(() => add.Evaluate([MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([1f, 2f, 3f])]));
        Assert.Equal([2f, 4f], add.Evaluate([MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([1f, 2f])]).AsVector().ToArray());
    }

    /// <summary>Verifies the finiteness pass of a vector result finds a nonfinite value at every position and length.</summary>
    [Fact]
    public void VectorResultFinitenessFindsEveryNonfiniteValue()
    {
        var divide = MathBlockCatalog.Standard.Get("vector.divide", 1);
        float[] numerators = [1f, -1f, 0f];
        for (var length = 1; length <= 37; length++)
        {
            var ones = Enumerable.Repeat(1f, length).ToArray();
            Assert.True(divide.Evaluate([MathBlockValue.Vector(ones), MathBlockValue.Vector(ones)]).IsValid);
            for (var position = 0; position < length; position++)
                foreach (var numerator in numerators)
                {
                    var top = (float[])ones.Clone();
                    top[position] = numerator;
                    var bottom = (float[])ones.Clone();
                    bottom[position] = 0f;
                    Assert.False(divide.Evaluate([MathBlockValue.Vector(top), MathBlockValue.Vector(bottom)]).IsValid);
                }
            var huge = Enumerable.Repeat(float.MaxValue, length).ToArray();
            var scale = MathBlockCatalog.Standard.Get("vector.scale", 1);
            Assert.False(scale.Evaluate([MathBlockValue.Vector(huge), MathBlockValue.Scalar(2f)]).IsValid);
        }
    }
}
