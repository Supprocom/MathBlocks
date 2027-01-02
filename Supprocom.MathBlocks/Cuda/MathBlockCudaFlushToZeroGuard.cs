namespace Supprocom.MathBlocks.Cuda;

// The text that opens every CUDA source a consumer can compile (the device source, the row functions, a fused expression's source), so that no
// such text compiles with flush-to-zero on. Flushing turns a result below the smallest normal float into 0, and CoreCLR's result is not 0.
// Two checks, because each compiler can only be stopped by its own: NVRTC defines __CUDA_FTZ, so #error stops it; nvcc does not define it, so
// there a kernel that calls a function that is never defined stops it (ptxas: "Unresolved extern function", or an nvlink error with -rdc=true) when
// the reflection value __CUDA_FTZ is 1, and the branch is removed when flushing is off (__nvvm_reflect, "Reflection Parameters" in LLVM's NVPTX usage
// guide). The kernel is a template so that two files that both include this text link together. Both checks sit behind one macro, so a second copy of the text in the same file
// repeats neither the message nor the template, and MATHBLOCKS_ALLOW_FLUSH_TO_ZERO, given as an option or a #define, accepts flushing.
internal static class MathBlockCudaFlushToZeroGuard
{
#pragma warning disable MA0136
    internal const string Text = """
        // MathBlocks: this source does not compile with flush-to-zero on (--ftz=true, or --use_fast_math, which turns it on).
        #if !defined(MATHBLOCKS_ALLOW_FLUSH_TO_ZERO) && !defined(MATHBLOCKS_FLUSH_CHECK)
        #define MATHBLOCKS_FLUSH_CHECK
        #if defined(__CUDA_FTZ) && __CUDA_FTZ
        #error "MathBlocks: --ftz=true is on (--use_fast_math turns it on too). It turns very small results into 0, so they no longer match the CPU. Compile with --ftz=false, or define MATHBLOCKS_ALLOW_FLUSH_TO_ZERO to accept that."
        #endif
        extern "C" __device__ int __nvvm_reflect(const char*);
        extern "C" __device__ void MathBlocks_compile_with_ftz_false_or_define_MATHBLOCKS_ALLOW_FLUSH_TO_ZERO();
        template <int N> __global__ void mathblocks_flush_check_t() { if (__nvvm_reflect("__CUDA_FTZ")) MathBlocks_compile_with_ftz_false_or_define_MATHBLOCKS_ALLOW_FLUSH_TO_ZERO(); }
        template __global__ void mathblocks_flush_check_t<0>();
        #endif

        """;
#pragma warning restore MA0136
}
