# MathBlocks CUDA Integration

This guide describes the public device module, consumer-owned kernel
composition, fingerprints, parity rules, and
performance contracts.

## Device module

`MathBlockCudaDeviceModule` exposes the complete supported CUDA source,
dispatch table, source fingerprint, and ABI fingerprint.

`MathBlockCudaDeviceModule.Operations` contains one immutable public contract
for each of the 675 standard operations. Each entry exposes its operation
identity, family, opcode, arity, rules, execution behavior, regression cases,
and fingerprint.

`ResolveOutputType` applies the CoreCLR type contract. `PlanCUDA` applies the
same checked shape, capacity, and scratch authority used by CUDA execution.

A `PlanCUDA` plan is made for its prototype inputs: their shapes, the input values that set a size (such as a window width or a count) and the block size. Plan again
before you launch with others, and allocate at least the planned `ScratchBytes`.

When a result needs more elements than its slot was planned with, or the dispatcher finds that a slot holds less working memory than its
operation needs, `MathBlockCudaValueCodec.ReadValue` throws an `InvalidOperationException` that says which, with the needed and the planned
size. A result that depends on one that did not fit throws too, with the needed
amount, and says that an earlier operation may be the one that needs it. Plan
with prototype inputs that cover the largest shapes you launch.

## Slot and value ABI

`MathBlockCudaSlotDescriptor` defines the 56-byte host and device slot. The `valid` flag is at offset 4, and offset 28 is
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

A consumer appends its kernel with `ComposeSource` and compiles the text with
every option in `MathBlockCudaDeviceModule.CompileOptions`. The supported dispatcher signature is:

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

## One window over several blocks

`MathBlockCudaDeviceModule.WindowRunSignature` is the function that evaluates a window operation (family 11) on one block
or on several, with the bits and validity of the dispatcher and of CoreCLR. Its arguments are those of the dispatcher
without `family`, then this block's number, the number of blocks and the phase. The blocks have 128 threads, and every
thread of a block calls it.

Your program provides the slots, as for the dispatcher. The output slot's scratch holds `ScratchBytes` of `PlanCUDA` times
the number of blocks, at most 2,147,483,647 bytes, and its scratch size says so; with less the result is refused. Phase 2
starts once phase 1 has ended, has `blocks` blocks, and gets the same starts once phase 1 has ended, has `blocks` blocks, and gets the same number of blocks as phase 1. With fewer blocks some
rows aren't written, and `valid` doesn't show it. In the kernels below
`slots[0..input_count - 1]` are the inputs and `slots[input_count]` is the output.

Phase 0 writes the header and all rows in one block, as the dispatcher does:

```cuda
extern "C" __global__ void window_one_block(MathBlockSlot* slots, int opcode, int input_count)
{
    const MathBlockSlot* inputs[8];
    for (int index = 0; index < input_count; ++index)
        inputs[index] = &slots[index];
    mathblocks_window_run(opcode, inputs, input_count, &slots[input_count], 0, 1, 0);
}
```

Phase 1 runs in one block and writes the header only:

```cuda
extern "C" __global__ void window_header(MathBlockSlot* slots, int opcode, int input_count, int blocks)
{
    const MathBlockSlot* inputs[8];
    for (int index = 0; index < input_count; ++index)
        inputs[index] = &slots[index];
    mathblocks_window_run(opcode, inputs, input_count, &slots[input_count], 0, blocks, 1);
}
```

Phase 2 evaluates the rows in `blocks` blocks:

```cuda
extern "C" __global__ void window_rows(MathBlockSlot* slots, int opcode, int input_count, int blocks)
{
    const MathBlockSlot* inputs[8];
    for (int index = 0; index < input_count; ++index)
        inputs[index] = &slots[index];
    mathblocks_window_run(opcode, inputs, input_count, &slots[input_count], blockIdx.x, blocks, 2);
}
```

`block` and `blocks` need not be those of the grid: a grid of four blocks can hold two windows with two blocks each.

## Consumer transaction ownership

MathBlocks supplies operation contracts and device code. Your program controls uploads, launches and downloads.

Before a launch, write every slot (`WriteValue` for an input or a constant, `WriteHeader` for an output) and the payloads of the inputs and constants,
and zero the non-convergence counts. The payloads of the outputs and the scratch need no initial content.

The parity policy requires CUDA results to match CoreCLR results, including data
bits, shape, type, unit, and invalid state.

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

Rolling median and rolling quantile use exact order statistics without a
semantic window limit. Each group of rows is sorted once, and a set of ranks
follows the window over it, for every probability and width. Checked scratch
arithmetic rejects an unrepresentable resource requirement before launch.

## Runtime prerequisites

MathBlocks composes and fingerprints the CUDA device module without any CUDA installation. Compiling and running it needs an NVIDIA device, its driver, and the NVRTC of an installed CUDA Toolkit 12.0 or later; your program loads and calls them. MathBlocks does not ship NVIDIA binaries.
