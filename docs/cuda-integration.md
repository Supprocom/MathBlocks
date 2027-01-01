# MathBlocks CUDA Integration

This guide describes the public device module, consumer-owned kernel
composition, managed resident programs, fingerprints, parity rules, and
performance contracts.

## Device module

`MathBlockCudaDeviceModule` exposes the complete supported CUDA source,
dispatch table, source fingerprint, and ABI fingerprint.

`MathBlockCudaDeviceModule.Operations` contains one immutable public contract
for each standard operation. Each entry exposes its operation
identity, family, opcode, arity, rules, execution behavior, regression cases,
and fingerprint.

`ResolveOutputType` applies the CoreCLR type contract. `PlanCUDA` applies the
same checked shape, capacity, and scratch authority used by CUDA execution.

A `PlanCUDA` plan is made for its prototype inputs: their shapes, the input values that set a size (such as a window width or a count) and the block size. Plan again
before you launch with others, and allocate at least the planned `ScratchBytes`.

## Slot and value ABI

`MathBlockCudaSlotDescriptor` defines the 48-byte host and device slot. The `valid` flag is at offset 4, and offset 28 is
reserved: a host writes 0 there and the dispatcher writes 0 there in every output. A kernel and a host from different
MathBlocks versions therefore refuse each other: every result is invalid, and `ReadValue` says so in the reason text.
`MathBlockCudaValueCodec` writes and reads every supported value kind without
using internal types. Mark a slot as valid only if its data holds finite numbers: not every kernel checks the elements it reads.

The ABI fingerprint binds the dispatcher signature, slot layout, graph-edge
layout, run layout, versioned value-codec schema, codec implementation, device
source, and complete operation table. Consumers must reject stored state when
its ABI fingerprint differs from the loaded package.

Before the first launch, look up the module global `mathblocks_abi_version` (`MathBlockCudaDeviceModule.AbiVersionSymbol`)
with `cuModuleGetGlobal` in the loaded module and compare its value with `MathBlockCudaDeviceModule.AbiVersion`. A kernel
compiled from an older version has no such symbol.

## Consumer-owned kernels

A consumer can append its kernel with `ComposeSource` or compile the complete
source with `CompilePtx`. The supported dispatcher signature is:

```cuda
__device__ void mathblocks_operation_dispatch(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
```

Every thread in one 128-thread block must call the dispatcher uniformly. One
operation must complete before the consumer calls the next operation.

```cuda
extern "C" __global__ void rectangle_area(MathBlockSlot* slots)
{
    if (blockIdx.x != 0)
        return;

    const MathBlockSlot* sum_inputs[2] = { &slots[0], &slots[1] };
    mathblocks_operation_dispatch(
        ADD_FAMILY,
        ADD_OPCODE,
        sum_inputs,
        2,
        &slots[2]);

    const MathBlockSlot* area_inputs[2] = { &slots[2], &slots[3] };
    mathblocks_operation_dispatch(
        MULTIPLY_FAMILY,
        MULTIPLY_OPCODE,
        area_inputs,
        2,
        &slots[4]);
}
```

Generate family and opcode constants from
`MathBlockCudaDeviceModule.GetOperation`; do not hardcode their numeric
values in production code.

A kernel with its own loop over rows can evaluate one row of an operation at a
time, without slots (`MathBlockCudaDeviceModule.OperationRowSignature`):

```cuda
__device__ bool mathblocks_operation_row(
    int family, int opcode, float a, float b, float c, float fill, float* result)
```

It takes the elementwise operations and `vector.equal`, `vector.greater-than`,
`vector.less-than`, `vector.select`, `boolean-vector.and`, `boolean-vector.not`,
`boolean-vector.or` and `boolean-vector.xor`. A Boolean argument is false for 0
and true for any other value, and a Boolean result is 1 or 0. The function
returns whether the row is valid and writes the row's value, or `fill` when the
row is invalid. Any other operation writes `fill` and returns false. Every
thread can call it, for a row of its own.

A comparison with a NaN is a valid 0, and a NaN used as a Boolean is true. If
NaN means "no value" to you, check the arguments first.

```cuda
extern "C" __global__ void larger_of_two(
    const float* a, const float* b, float* values, int count)
{
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    if (row >= count)
        return;
    float is_greater;
    mathblocks_operation_row(
        GREATER_THAN_FAMILY, GREATER_THAN_OPCODE, a[row], b[row], 0.0f, 0.0f, &is_greater);
    mathblocks_operation_row(
        SELECT_FAMILY, SELECT_OPCODE, is_greater, a[row], b[row], 0.0f, &values[row]);
}
```

Two functions give twelve statistics of a pair of series over one window:

```cuda
__device__ int mathblocks_window_pair_series(
    const float* values, int count, float* kept, int capacity)

__device__ void mathblocks_window_pair_values(
    const float* a, const float* b, int count,
    const float* a_kept, const float* b_kept, int capacity, float* values)
```

Call the first one once for the window of each series. `values` points to the
first row of the window, and `count` is its width. It writes the numbers that
the second function needs to `kept`, if `capacity`, the room there in numbers,
is large enough, and it always returns how many it needs. Ask for that number
with a capacity of 0, because it can change between versions.

Call the second one for each pair, with the same windows, their kept numbers
and the same capacity. It writes twelve numbers:

| Index | Value |
| --- | --- |
| 0 | `statistics.pearson-correlation` of `a` and `b` |
| 1 | `statistics.linear-r-squared` of `a` and `b` |
| 2 | `statistics.population-covariance` of `a` and `b` |
| 3 | `statistics.sample-covariance` of `a` and `b` |
| 4 | `statistics.linear-slope` of `a` and `b` |
| 5 | `statistics.linear-intercept` of `a` and `b` |
| 6 | `statistics.weighted-mean` of `a`, with `b` as the weights |
| 7 | `statistics.weighted-population-variance` of `a`, with `b` as the weights |
| 8 | `statistics.linear-slope` of `b` and `a` |
| 9 | `statistics.linear-intercept` of `b` and `a` |
| 10 | `statistics.weighted-mean` of `b`, with `a` as the weights |
| 11 | `statistics.weighted-population-variance` of `b`, with `a` as the weights |

Each number has the bits of the window operation on that window, and is NaN
where the operation gives no valid result. There is one exception: the operations
scale very large and very small numbers, and this function doesn't. Where a sum
or product leaves the range of a `float`, it gives NaN or a less accurate number.
All twelve are NaN if the capacity is too small or `count` is below 1.

## Consumer transaction ownership

MathBlocks supplies operation contracts and device code. Your program controls uploads, launches and downloads.

## Managed CUDA programs

`MathBlocksCUDAWorker` compiles a typed `MathBlockProgram` into one resident
CUDA graph while remaining a stateless operation utility.

The first input update performs one upload. A resident execution performs one
graph launch, one synchronization, and one output download. Callers may queue
resident executions before synchronization, and the compiled program
serializes state changes for safe concurrent calls.

The parity policy requires CUDA results to match CoreCLR results, including data
bits, shape, type, unit, and invalid state.

A compiled CUDA program sizes its outputs from its prototype inputs; an execution whose result needs more than that planned capacity returns an invalid value, where CoreCLR computes it. Compile with a prototype that covers the largest shapes you'll execute.

On CUDA, a slot says whether it holds a vector: a vector, empty or not, has `columns` = 1, and a scalar has `columns` = 0 and `count` = 0. An elementwise form takes the kinds of its arguments from the `columns` of the input slots, so an empty vector gives the result CoreCLR gives (an empty vector, or an invalid result when the other vector is not empty). `MathBlockCudaValueCodec` writes `columns` = 1 for every vector. A slot you fill yourself for a vector must set `columns` = 1; an empty vector without it describes a scalar and is read as one, and a vector with elements and `columns` = 0 gives an invalid result.

## Fingerprints

Each operation fingerprint binds its identity, version, family, opcode, arity,
rule identities, execution behavior, device-source fingerprint, regression
cases, performance-case inputs, performance iteration count, and maximum warm
latency.

The source fingerprint binds the exact CUDA definitions and dispatch
implementation. A package version check does not replace source or ABI
fingerprint validation.

## Performance contract

Every standard operation has a sub-millisecond target on its contract shape, measured warm: the 95th percentile on CoreCLR, the median on CUDA. Your times depend on hardware, input shape and operating system.

Rolling median and rolling quantile are exact at every width. On the card,
scratch memory limits the width: 16,986,086 at the default block size. A wider
window is refused before launch.

## Runtime prerequisites

MathBlocks composes and fingerprints the CUDA device module without any CUDA installation. Compiling and running it needs an NVIDIA device, its driver, and the NVRTC of an installed CUDA Toolkit 12.0 or later; the [development guide](development.md) lists the file names and the search order. MathBlocks does not ship NVIDIA binaries. `MathBlockCudaNvrtcLibrary.Current` reports the NVRTC version and file that compile the module, so a parity run can record them.
