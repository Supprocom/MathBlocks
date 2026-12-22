# MathBlocks CUDA Integration

This guide describes the public device module, consumer-owned kernel
composition, managed resident programs, fingerprints, parity rules, and
performance contracts in MathBlocks 0.6.0.

## Device module

`MathBlockCudaDeviceModule` exposes the complete supported CUDA source,
dispatch table, source fingerprint, and ABI fingerprint.

`MathBlockCudaDeviceModule.Operations` contains one immutable public contract
for each of the 537 standard operations. Each entry exposes its operation
identity, family, opcode, arity, rules, execution behavior, regression cases,
and fingerprint.

`ResolveOutputType` applies the CoreCLR type contract. `PlanCUDA` applies the
same checked shape, capacity, and scratch authority used by CUDA execution.

The `ScratchBytes` of a `PlanCUDA` plan is enough only for the input shapes, the input values that set a size (such as a window width or a count) and the block size that
the plan was made for. A slot carries the scratch pointer without a size, so the caller is responsible for the memory behind it. Plan again before you launch with other
shapes, values or block sizes, and allocate at least the planned bytes.

## Slot and value ABI

`MathBlockCudaSlotDescriptor` defines the 48-byte host and device slot. The `valid` flag is at offset 4, and offset 28 is
reserved: a host writes 0 there and the dispatcher writes 0 there in every output. A kernel and a host from different
MathBlocks versions therefore refuse each other: every result is invalid, and `ReadValue` says so in the reason text.
In Double precision the scalar value fills offsets 0 to 7, and the `valid` flag stays at offset 28.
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

## Consumer transaction ownership

The external package gate compiles a consumer-owned CUDA kernel and executes
all 537 operation identities plus one nested directed acyclic graph in one
launch.

That gate performs one immutable arena upload, one kernel launch, one
synchronization, and one download. MathBlocks supplies operation contracts and
device code but does not control the consumer's transaction.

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

## Flush to zero

Every MathBlocks CUDA source text opens with a check that refuses a compile with flush-to-zero on: `--ftz=true`, or
`--use_fast_math`, which turns it on. Flushing turns a result below the smallest normal float into 0, so it no longer matches
CoreCLR. Under NVRTC the compile stops with `#error` and the message "MathBlocks: --ftz=true is on ...". nvcc does not define
`__CUDA_FTZ`, so there the check is a call to a function that does not exist, which ends the build in ptxas or in the device
link ("Unresolved extern function MathBlocks_compile_with_ftz_false_or_define_MATHBLOCKS_ALLOW_FLUSH_TO_ZERO"). Compile with
`--ftz=false` (after `--use_fast_math` if you use it), or define `MATHBLOCKS_ALLOW_FLUSH_TO_ZERO` to accept flushing, either
as a compiler option or with a `#define` line that comes before our text. A define after our text is too late: the check has
already run.

```
nvrtc/nvcc option:   --define-macro=MATHBLOCKS_ALLOW_FLUSH_TO_ZERO   (nvcc: -DMATHBLOCKS_ALLOW_FLUSH_TO_ZERO)
or in the source:    #define MATHBLOCKS_ALLOW_FLUSH_TO_ZERO          // first line, then MathBlocks' text, then your kernel
```

## Fingerprints

Each operation fingerprint binds its identity, version, family, opcode, arity,
rule identities, execution behavior, device-source fingerprint, regression
cases, performance-case inputs, performance iteration count, and maximum warm
latency.

The source fingerprint binds the exact CUDA definitions and dispatch
implementation. A package version check does not replace source or ABI
fingerprint validation.

MathBlocks 0.6.0 changes the generated CUDA source and the dispatch table. Their source, operation-table, and ABI
fingerprints differ from 0.5.2, so consumers with cached PTX or device state from 0.5.2 must rebuild them against the
loaded package.

## Performance contract

Every standard operation has a sub-millisecond target on its contract shape.
The CoreCLR gate measures warm p95 latency, while the CUDA gate measures warm
median latency.

These are test contracts rather than universal hardware claims. Results depend
on hardware, input shape, operating-system scheduling, percentile, and
measurement method.

Rolling median and rolling quantile use exact order statistics without a
semantic window limit. General probabilities use linear radix preparation and
indexed sliding heaps, with a general work bound of `O(N log W)`.

Quantile probabilities zero and one use a linear monotonic deque and do not
sort. A width of one uses a parallel copy. Checked scratch arithmetic rejects
an unrepresentable resource requirement before launch.

## Runtime prerequisites

MathBlocks composes and fingerprints the CUDA device module without any CUDA installation. Compiling and running it needs an NVIDIA device, its driver, and the NVRTC of an installed CUDA Toolkit 12.0 or later; the [development guide](development.md) lists the file names and the search order. MathBlocks does not ship NVIDIA binaries. `MathBlockCudaNvrtcLibrary.Current` reports the NVRTC version and file that compile the module, so a parity run can record them.
