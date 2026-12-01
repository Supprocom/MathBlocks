#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;
using Supprocom.MathBlocks;

// The CUDA entry points of the bit-level primitives (MathBlockBits32, MathBlockBits64) and the hardware candidates they are measured against.
// Only MathBlocks.CudaSourceGenerator and the tests compile this file, next to MathBlockBits32.cs, MathBlockBits64.cs and MathBlockBitsSweep.cs, so the
// CSharp2CUDA attributes never reach Supprocom.MathBlocks.
//
// Each kernel folds the checksum of one function over a sweep: the single-precision sweeps cover every one of the 2^32 patterns, the double-precision
// sweeps the patterns of MathBlockBitsSweep.Pattern64. The thread's partial sum goes to partial[thread]; the host adds them, and a result that equals
// the CoreCLR checksum of the same function is a result that equals the CoreCLR bits for every operand of the sweep. reps repeats the evaluation as
// a chain: the next repetition's operand is made from the previous result, so a launch is a dependent compute-bound sequence long enough to time; reps = 1 is the
// parity sweep. The _probe kernels run one function over operands the host supplies and store the result bits, to show a mismatch.
//   bits32_<function>_ref: the bit-level reference; bits32_<function>_hw: the device instruction (floorf and so on); bits32_<function>_hy: the hybrid, which returns the
//   reference's result for a NaN operand and the instruction's for every other (the instruction alone differs from the reference only on a NaN; scaleb has no device
//   candidate because scalbnf compiles to ex2.approx.ftz).
[TranspileToCUDA]
internal static unsafe class MathBlockBitsDevice
{
    [CudaGlobal(Name = "bits32_abs_ref")]
    private static void Abs32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.Abs(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_abs_ref_probe")]
    private static void Abs32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.Abs(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_abs_hw")]
    private static void Abs32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathF.Abs(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_abs_hy")]
    private static void Abs32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.IsNaN(x) ? MathBlockBits32.Abs(x) : MathF.Abs(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_abs_hw_probe")]
    private static void Abs32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathF.Abs(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_abs_hy_probe")]
    private static void Abs32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.IsNaN(x) ? MathBlockBits32.Abs(x) : MathF.Abs(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_neg_ref")]
    private static void Neg32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.Negate(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_neg_ref_probe")]
    private static void Neg32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.Negate(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_neg_hw")]
    private static void Neg32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = -x;
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_neg_hy")]
    private static void Neg32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.IsNaN(x) ? MathBlockBits32.Negate(x) : -x;
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_neg_hw_probe")]
    private static void Neg32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = -x;
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_neg_hy_probe")]
    private static void Neg32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.IsNaN(x) ? MathBlockBits32.Negate(x) : -x;
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_trunc_ref")]
    private static void Trunc32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.Truncate(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_trunc_ref_probe")]
    private static void Trunc32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.Truncate(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_trunc_hw")]
    private static void Trunc32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathF.Truncate(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_trunc_hy")]
    private static void Trunc32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.IsNaN(x) ? x : MathF.Truncate(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_trunc_hw_probe")]
    private static void Trunc32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathF.Truncate(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_trunc_hy_probe")]
    private static void Trunc32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.IsNaN(x) ? x : MathF.Truncate(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_floor_ref")]
    private static void Floor32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.Floor(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_floor_ref_probe")]
    private static void Floor32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.Floor(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_floor_hw")]
    private static void Floor32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathF.Floor(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_floor_hy")]
    private static void Floor32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.IsNaN(x) ? x : MathF.Floor(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_floor_hw_probe")]
    private static void Floor32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathF.Floor(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_floor_hy_probe")]
    private static void Floor32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.IsNaN(x) ? x : MathF.Floor(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_ceil_ref")]
    private static void Ceil32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.Ceiling(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_ceil_ref_probe")]
    private static void Ceil32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.Ceiling(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_ceil_hw")]
    private static void Ceil32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathF.Ceiling(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_ceil_hy")]
    private static void Ceil32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.IsNaN(x) ? x : MathF.Ceiling(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_ceil_hw_probe")]
    private static void Ceil32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathF.Ceiling(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_ceil_hy_probe")]
    private static void Ceil32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.IsNaN(x) ? x : MathF.Ceiling(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_round_ref")]
    private static void Round32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.Round(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_round_ref_probe")]
    private static void Round32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.Round(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_round_hw")]
    private static void Round32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathF.Round(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_round_hy")]
    private static void Round32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float y = MathBlockBits32.IsNaN(x) ? x : MathF.Round(x);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_round_hw_probe")]
    private static void Round32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathF.Round(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_round_hy_probe")]
    private static void Round32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float y = MathBlockBits32.IsNaN(x) ? x : MathF.Round(x);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_copysign_ref")]
    private static void Copysign32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
                float y = MathBlockBits32.CopySign(x, z);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_copysign_ref_probe")]
    private static void Copysign32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
            float y = MathBlockBits32.CopySign(x, z);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_copysign_hw")]
    private static void Copysign32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
                float y = MathF.CopySign(x, z);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_copysign_hw_probe")]
    private static void Copysign32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
            float y = MathF.CopySign(x, z);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_min_ref")]
    private static void Min32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
                float y = MathBlockBits32.Min(x, z);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_min_ref_probe")]
    private static void Min32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
            float y = MathBlockBits32.Min(x, z);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_max_ref")]
    private static void Max32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
                float y = MathBlockBits32.Max(x, z);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_max_ref_probe")]
    private static void Max32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            float z = MathBlockBits32.FromBits(MathBlockBitsSweep.Second32(operand));
            float y = MathBlockBits32.Max(x, z);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_ilogb_ref")]
    private static void Ilogb32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                int y = MathBlockBits32.ILogB(x);
                uint resultBits = (uint)y;
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_ilogb_ref_probe")]
    private static void Ilogb32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            int y = MathBlockBits32.ILogB(x);
            results[i] = (uint)y;
        }
    }

    [CudaGlobal(Name = "bits32_ilogb_hw")]
    private static void Ilogb32Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                int y = MathF.ILogB(x);
                uint resultBits = (uint)y;
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_ilogb_hy")]
    private static void Ilogb32Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                int y = MathBlockBits32.IsNaN(x) ? int.MaxValue : MathF.ILogB(x);
                uint resultBits = (uint)y;
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_ilogb_hw_probe")]
    private static void Ilogb32HwProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            int y = MathF.ILogB(x);
            results[i] = (uint)y;
        }
    }

    [CudaGlobal(Name = "bits32_ilogb_hy_probe")]
    private static void Ilogb32HyProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            int y = MathBlockBits32.IsNaN(x) ? int.MaxValue : MathF.ILogB(x);
            results[i] = (uint)y;
        }
    }

    [CudaGlobal(Name = "bits32_scaleb_ref")]
    private static void Scaleb32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                float x = MathBlockBits32.FromBits(operand);
                int n = MathBlockBitsSweep.ScaleExponent32(operand);
                float y = MathBlockBits32.ScaleB(x, n);
                uint resultBits = MathBlockBits32.ToBits(y);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_scaleb_ref_probe")]
    private static void Scaleb32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            float x = MathBlockBits32.FromBits(operand);
            int n = MathBlockBitsSweep.ScaleExponent32(operand);
            float y = MathBlockBits32.ScaleB(x, n);
            results[i] = MathBlockBits32.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits32_other_ref")]
    private static void Other32Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            uint chain = (uint)i;
            for (int rep = 0; rep < reps; rep++)
            {
                uint operand = chain;
                uint resultBits = MathBlockBitsSweep.Fold32(operand);
                sum += MathBlockBitsSweep.Mix32(operand, resultBits);
                chain = (operand * 0x9e3779b1u) + resultBits + 1u;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_other_ref_probe")]
    private static void Other32RefProbe(uint* operands, uint* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = operands[i];
            results[i] = MathBlockBitsSweep.Fold32(operand);
        }
    }

    [CudaGlobal(Name = "bits64_abs_ref")]
    private static void Abs64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.Abs(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_abs_ref_probe")]
    private static void Abs64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.Abs(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_abs_hw")]
    private static void Abs64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = Math.Abs(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_abs_hy")]
    private static void Abs64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.IsNaN(x) ? MathBlockBits64.Abs(x) : Math.Abs(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_abs_hw_probe")]
    private static void Abs64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = Math.Abs(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_abs_hy_probe")]
    private static void Abs64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.IsNaN(x) ? MathBlockBits64.Abs(x) : Math.Abs(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_neg_ref")]
    private static void Neg64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.Negate(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_neg_ref_probe")]
    private static void Neg64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.Negate(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_neg_hw")]
    private static void Neg64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = -x;
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_neg_hy")]
    private static void Neg64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.IsNaN(x) ? MathBlockBits64.Negate(x) : -x;
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_neg_hw_probe")]
    private static void Neg64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = -x;
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_neg_hy_probe")]
    private static void Neg64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.IsNaN(x) ? MathBlockBits64.Negate(x) : -x;
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_trunc_ref")]
    private static void Trunc64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.Truncate(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_trunc_ref_probe")]
    private static void Trunc64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.Truncate(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_trunc_hw")]
    private static void Trunc64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = Math.Truncate(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_trunc_hy")]
    private static void Trunc64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.IsNaN(x) ? x : Math.Truncate(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_trunc_hw_probe")]
    private static void Trunc64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = Math.Truncate(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_trunc_hy_probe")]
    private static void Trunc64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.IsNaN(x) ? x : Math.Truncate(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_floor_ref")]
    private static void Floor64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.Floor(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_floor_ref_probe")]
    private static void Floor64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.Floor(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_floor_hw")]
    private static void Floor64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = Math.Floor(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_floor_hy")]
    private static void Floor64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.IsNaN(x) ? x : Math.Floor(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_floor_hw_probe")]
    private static void Floor64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = Math.Floor(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_floor_hy_probe")]
    private static void Floor64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.IsNaN(x) ? x : Math.Floor(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_ceil_ref")]
    private static void Ceil64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.Ceiling(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_ceil_ref_probe")]
    private static void Ceil64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.Ceiling(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_ceil_hw")]
    private static void Ceil64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = Math.Ceiling(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_ceil_hy")]
    private static void Ceil64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.IsNaN(x) ? x : Math.Ceiling(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_ceil_hw_probe")]
    private static void Ceil64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = Math.Ceiling(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_ceil_hy_probe")]
    private static void Ceil64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.IsNaN(x) ? x : Math.Ceiling(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_round_ref")]
    private static void Round64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.Round(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_round_ref_probe")]
    private static void Round64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.Round(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_round_hw")]
    private static void Round64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = Math.Round(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_round_hy")]
    private static void Round64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double y = MathBlockBits64.IsNaN(x) ? x : Math.Round(x);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_round_hw_probe")]
    private static void Round64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = Math.Round(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_round_hy_probe")]
    private static void Round64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double y = MathBlockBits64.IsNaN(x) ? x : Math.Round(x);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_copysign_ref")]
    private static void Copysign64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
                double y = MathBlockBits64.CopySign(x, z);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_copysign_ref_probe")]
    private static void Copysign64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
            double y = MathBlockBits64.CopySign(x, z);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_copysign_hw")]
    private static void Copysign64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
                double y = Math.CopySign(x, z);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_copysign_hw_probe")]
    private static void Copysign64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
            double y = Math.CopySign(x, z);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_min_ref")]
    private static void Min64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
                double y = MathBlockBits64.Min(x, z);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_min_ref_probe")]
    private static void Min64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
            double y = MathBlockBits64.Min(x, z);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_max_ref")]
    private static void Max64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
                double y = MathBlockBits64.Max(x, z);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_max_ref_probe")]
    private static void Max64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            double z = MathBlockBits64.FromBits(MathBlockBitsSweep.Second64(operand));
            double y = MathBlockBits64.Max(x, z);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_ilogb_ref")]
    private static void Ilogb64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                int y = MathBlockBits64.ILogB(x);
                ulong resultBits = (ulong)y;
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_ilogb_ref_probe")]
    private static void Ilogb64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            int y = MathBlockBits64.ILogB(x);
            results[i] = (ulong)y;
        }
    }

    [CudaGlobal(Name = "bits64_ilogb_hw")]
    private static void Ilogb64Hw(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                int y = Math.ILogB(x);
                ulong resultBits = (ulong)y;
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_ilogb_hy")]
    private static void Ilogb64Hy(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                int y = MathBlockBits64.IsNaN(x) ? int.MaxValue : Math.ILogB(x);
                ulong resultBits = (ulong)y;
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_ilogb_hw_probe")]
    private static void Ilogb64HwProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            int y = Math.ILogB(x);
            results[i] = (ulong)y;
        }
    }

    [CudaGlobal(Name = "bits64_ilogb_hy_probe")]
    private static void Ilogb64HyProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            int y = MathBlockBits64.IsNaN(x) ? int.MaxValue : Math.ILogB(x);
            results[i] = (ulong)y;
        }
    }

    [CudaGlobal(Name = "bits64_scaleb_ref")]
    private static void Scaleb64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                double x = MathBlockBits64.FromBits(operand);
                int n = MathBlockBitsSweep.ScaleExponent64(operand);
                double y = MathBlockBits64.ScaleB(x, n);
                ulong resultBits = MathBlockBits64.ToBits(y);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_scaleb_ref_probe")]
    private static void Scaleb64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            double x = MathBlockBits64.FromBits(operand);
            int n = MathBlockBitsSweep.ScaleExponent64(operand);
            double y = MathBlockBits64.ScaleB(x, n);
            results[i] = MathBlockBits64.ToBits(y);
        }
    }

    [CudaGlobal(Name = "bits64_other_ref")]
    private static void Other64Ref(ulong* partial, ulong start, ulong count, int reps)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = start + index; i < start + count; i += stride)
        {
            ulong chain = MathBlockBitsSweep.Pattern64(i);
            for (int rep = 0; rep < reps; rep++)
            {
                ulong operand = chain;
                ulong resultBits = MathBlockBitsSweep.Fold64(operand);
                sum += MathBlockBitsSweep.Mix64(operand, resultBits);
                chain = (operand * 0x9e3779b97f4a7c15ul) + resultBits + 1ul;
            }
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits64_other_ref_probe")]
    private static void Other64RefProbe(ulong* operands, ulong* results, ulong count)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
        {
            ulong operand = operands[i];
            results[i] = MathBlockBitsSweep.Fold64(operand);
        }
    }

}
