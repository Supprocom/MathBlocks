#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

[TranspileToCUDA]
internal static unsafe class GraphModule
{
    [CudaExternal]
    private static bool mathblocks_result_fits(MathBlockSlot* output, long count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_limit_iteration_count() => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_limit_jacobi_policy() => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_nonconvergence_record_graph(int opcode) => throw new NotSupportedException();

    [CudaExternal]
    public struct MathBlockSlot
    {
        public float scalar_value;
        public CudaInt32 valid;
        public ulong data_pointer;
        public ulong scratch_pointer;
        public CudaInt32 boolean_value;
        public int reserved;
        public int rows;
        public int columns;
        public int count;
        public int capacity;
    }

    [CudaExternal]
    private static float mathblocks_matrix_power_of_two_scale(float largest, int limit) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_matrix_symmetric_eigenvalues([CudaReadOnly] float* source, int size, float* work, float* eigenvalues, float* buffer) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_matrix_try_solve([CudaReadOnly] float* matrix, [CudaReadOnly] float* right, int size, float* augmented, float* solution) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_nonnegative_integer(float value, int* result) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_positive_infinity() => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_positive_integer(float value, int* result) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_set_matrix_shape(MathBlockSlot* output, int rows, int columns) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_root(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_scale(float largest, int high_exponent) => throw new NotSupportedException();
    public struct MathBlockGraphKernelEdge
    {
        public int from;
        public int to;
        public float weight;
    }

    // The count edges in the stable order of mathblocks_graph_edge_less (a strict total order: weight, then from, then to),
    // merged between edges and buffer (count edges each). The sorted edges end in edges.
    [CudaDevice]
    private static void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count)
    {
        MathBlockGraphKernelEdge* source = edges;
        MathBlockGraphKernelEdge* target = buffer;
        for (int width = 1; width < count; width += width)
        {
            for (int start = 0; start < count; start += width + width)
            {
                int middle = start + width < count ? start + width : count;
                int end = middle + width < count ? middle + width : count;
                int left = start;
                int right = middle;
                int position = start;
                while (left < middle && right < end)
                {
                    if (mathblocks_graph_edge_less(source[right], source[left]))
                        target[position++] = source[right++];
                    else
                        target[position++] = source[left++];
                }
                while (left < middle)
                    target[position++] = source[left++];
                while (right < end)
                    target[position++] = source[right++];
            }
            MathBlockGraphKernelEdge* sorted = target;
            target = source;
            source = sorted;
        }
        if (source != edges)
            for (int index = 0; index < count; index++)
                edges[index] = source[index];
    }

    // The count keys ascending, merged between keys and buffer (count keys each). The sorted keys end in keys.
    [CudaDevice]
    private static void mathblocks_graph_sort_keys(long* keys, long* buffer, int count)
    {
        long* source = keys;
        long* target = buffer;
        for (int width = 1; width < count; width += width)
        {
            for (int start = 0; start < count; start += width + width)
            {
                int middle = start + width < count ? start + width : count;
                int end = middle + width < count ? middle + width : count;
                int left = start;
                int right = middle;
                int position = start;
                while (left < middle && right < end)
                {
                    if (source[right] < source[left])
                        target[position++] = source[right++];
                    else
                        target[position++] = source[left++];
                }
                while (left < middle)
                    target[position++] = source[left++];
                while (right < end)
                    target[position++] = source[right++];
            }
            long* sorted = target;
            target = source;
            source = sorted;
        }
        if (source != keys)
            for (int index = 0; index < count; index++)
                keys[index] = source[index];
    }

    // The position of a value that is among the count ascending ids.
    [CudaDevice]
    private static int mathblocks_graph_id_position([CudaReadOnly] int* ids, int count, int value)
    {
        int low = 0;
        int high = count - 1;
        while (low < high)
        {
            int middle = low + (high - low) / 2;
            if (ids[middle] < value)
                low = middle + 1;
            else
                high = middle;
        }
        return low;
    }

    // Each pair of connected vertices once, without direction, repeats or loops, as (first << 32) + second, ascending.
    [CudaDevice]
    private static int mathblocks_graph_connected_pairs(
        [CudaReadOnly] MathBlockGraphKernelEdge* edges,
        int edge_count,
        long* pairs,
        long* buffer)
    {
        int count = 0;
        for (int index = 0; index < edge_count; index++)
        {
            int from = edges[index].from;
            int to = edges[index].to;
            if (from == to)
                continue;
            long low = from < to ? from : to;
            long high = from < to ? to : from;
            pairs[count++] = (low << 32) + high;
        }
        mathblocks_graph_sort_keys(pairs, buffer, count);
        int distinct = 0;
        for (int index = 0; index < count; index++)
        {
            long pair = pairs[index];
            if (distinct == 0 || pairs[distinct - 1] != pair)
                pairs[distinct++] = pair;
        }
        return distinct;
    }

    // The vertices that have an edge, ascending: the first ends of the pairs merged with the second ends, which swapped holds sorted.
    [CudaDevice]
    private static int mathblocks_graph_end_ids(
        [CudaReadOnly] long* pairs,
        [CudaReadOnly] long* swapped,
        int pair_count,
        int* ids)
    {
        int count = 0;
        int left = 0;
        int right = 0;
        while (left < pair_count || right < pair_count)
        {
            int low = left < pair_count ? (int)(pairs[left] >> 32) : 2147483647;
            int high = right < pair_count ? (int)(swapped[right] >> 32) : 2147483647;
            int next = low < high ? low : high;
            ids[count++] = next;
            while (left < pair_count && (int)(pairs[left] >> 32) == next)
                left++;
            while (right < pair_count && (int)(swapped[right] >> 32) == next)
                right++;
        }
        return count;
    }

    // As on CoreCLR: each edge points from the vertex with fewer neighbours to the one with more (a tie from the lower to the higher), and
    // the triangles of an edge are the neighbours its two ends share. The scratch has 3 * edge_count + 1 units of eight bytes: the pairs,
    // the merge buffer (then the ids), and the pairs with their ends swapped (then the degrees and the list starts).
    [CudaDevice]
    private static long mathblocks_graph_triangle_count(
        [CudaReadOnly] MathBlockGraphKernelEdge* edges,
        int edge_count,
        long* scratch)
    {
        long* pairs = scratch;
        long* buffer = pairs + edge_count;
        long* swapped = buffer + edge_count;
        int pair_count = mathblocks_graph_connected_pairs(edges, edge_count, pairs, buffer);
        for (int index = 0; index < pair_count; index++)
            swapped[index] = ((pairs[index] & 4294967295L) << 32) + (pairs[index] >> 32);
        mathblocks_graph_sort_keys(swapped, buffer, pair_count);
        int* ids = (int*)buffer;
        int id_count = mathblocks_graph_end_ids(pairs, swapped, pair_count, ids);

        int* degrees = (int*)swapped;
        for (int vertex = 0; vertex <= id_count; vertex++)
            degrees[vertex] = 0;
        for (int index = 0; index < pair_count; index++)
        {
            int one = mathblocks_graph_id_position(ids, id_count, (int)(pairs[index] >> 32));
            int two = mathblocks_graph_id_position(ids, id_count, (int)(pairs[index] & 4294967295L));
            pairs[index] = ((long)one << 32) + two;
            degrees[one]++;
            degrees[two]++;
        }
        for (int index = 0; index < pair_count; index++)
        {
            int one = (int)(pairs[index] >> 32);
            int two = (int)(pairs[index] & 4294967295L);
            if (degrees[one] > degrees[two])
                pairs[index] = ((long)two << 32) + one;
        }
        // Sorted again, the neighbours of a vertex stand together and ascend.
        mathblocks_graph_sort_keys(pairs, buffer, pair_count);

        int* starts = degrees;
        for (int vertex = 0; vertex <= id_count; vertex++)
            starts[vertex] = 0;
        for (int index = 0; index < pair_count; index++)
            starts[(int)(pairs[index] >> 32) + 1]++;
        for (int vertex = 0; vertex < id_count; vertex++)
            starts[vertex + 1] += starts[vertex];

        long count = 0L;
        for (int index = 0; index < pair_count; index++)
        {
            int one = (int)(pairs[index] >> 32);
            int two = (int)(pairs[index] & 4294967295L);
            int left = starts[one];
            int left_end = starts[one + 1];
            int right = starts[two];
            int right_end = starts[two + 1];
            while (left < left_end && right < right_end)
            {
                int left_neighbor = (int)(pairs[left] & 4294967295L);
                int right_neighbor = (int)(pairs[right] & 4294967295L);
                if (left_neighbor == right_neighbor)
                    count++;
                if (left_neighbor <= right_neighbor)
                    left++;
                if (left_neighbor >= right_neighbor)
                    right++;
            }
        }
        return count;
    }

    [CudaDevice]
    private static int mathblocks_graph_component_count(
        [CudaReadOnly] MathBlockGraphKernelEdge* edges,
        int edge_count,
        int vertex_count,
        int* visited,
        int* queue)
    {
        for (int index = 0; index < vertex_count; index++)
            visited[index] = 0;
        int components = 0;
        for (int start = 0; start < vertex_count; start++)
        {
            if (Cuda.Bool(visited[start]))
                continue;
            components++;
            int head = 0;
            int tail = 0;
            queue[tail++] = start;
            visited[start] = 1;
            while (head < tail)
            {
                int vertex = queue[head++];
                for (int edge_index = 0; edge_index < edge_count; edge_index++)
                {
                    int neighbor = edges[edge_index].from == vertex
                        ? edges[edge_index].to
                        : edges[edge_index].to == vertex
                            ? edges[edge_index].from
                            : -1;
                    if (neighbor < 0 || Cuda.Bool(visited[neighbor]))
                        continue;
                    visited[neighbor] = 1;
                    queue[tail++] = neighbor;
                }
            }
        }
        return components;
    }

    [CudaDevice]
    private static bool mathblocks_graph_edge_less(
        in MathBlockGraphKernelEdge left,
        in MathBlockGraphKernelEdge right)
    {
        if (left.weight < right.weight)
            return true;
        if (right.weight < left.weight)
            return false;
        if (left.from < right.from)
            return true;
        if (right.from < left.from)
            return false;
        return left.to < right.to;
    }

    [CudaDevice]
    private static int mathblocks_graph_find(int* parent, int vertex)
    {
        while (parent[vertex] != vertex)
        {
            parent[vertex] = parent[parent[vertex]];
            vertex = parent[vertex];
        }
        return vertex;
    }

    [CudaDevice(Name = "mathblocks_graph_dispatch")]
    private static void mathblocks_graph(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        int thread = (int)Cuda.ThreadIdx.X;
        MathBlockSlot* first = Cuda.ReadOnly(input_count > 0 ? inputs[0] : null);
        MathBlockSlot* second = Cuda.ReadOnly(input_count > 1 ? inputs[1] : null);
        MathBlockSlot* third = Cuda.ReadOnly(input_count > 2 ? inputs[2] : null);
        if (thread == 0)
        {
            output->scalar_value = 0.0f;
            output->boolean_value = 0;
            output->rows = 0;
            output->count = 0;
            output->valid = first == null || first->valid;
            if (second != null)
                output->valid = output->valid && second->valid;
            if (third != null)
                output->valid = output->valid && third->valid;
        }
        Cuda.SyncThreads();
        if (!output->valid)
            return;

        MathBlockGraphKernelEdge* edges =
            Cuda.ReadOnly(first == null ? null : (MathBlockGraphKernelEdge*)first->data_pointer);
        float* matrix = Cuda.ReadOnly(first == null ? null : (float*)first->data_pointer);
        int* boolean_values = Cuda.ReadOnly(second == null ? null : (int*)second->data_pointer);
        float* vector = Cuda.ReadOnly(second == null ? null : (float*)second->data_pointer);
        float* result = (float*)output->data_pointer;
        float* scratch = (float*)output->scratch_pointer;

        if (thread == 0)
        {
            int vertex_count = first->rows;
            switch (opcode)
            {
                case 0:
                    if (vertex_count <= 1)
                    {
                        output->scalar_value = 0.0f;
                        break;
                    }
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    float* laplacian = scratch;
                    float* work = laplacian + vertex_count * vertex_count;
                    float* eigenvalues = work + vertex_count * vertex_count;
                    for (int index = 0; index < vertex_count * vertex_count; index++)
                        laplacian[index] = 0.0f;
                    // The scale is chosen from the weights.
                    float largest_weight = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        float magnitude = MathF.Abs(edges[index].weight);
                        if (magnitude > largest_weight || float.IsNaN(magnitude))
                            largest_weight = magnitude;
                    }
                    // UGG override: UGG7001
                    // Why: the device copy of MathBlockLinearAlgebra.SymmetricScaleLimit: a chosen margin far below the largest single, about 2^128.
                    const int symmetric_scale_limit = 60;
                    float scale = mathblocks_matrix_power_of_two_scale(largest_weight, symmetric_scale_limit);
                    for (int index = 0; index < first->count; index++)
                    {
                        int from = edges[index].from;
                        int to = edges[index].to;
                        float weight = scale == 1.0f ? edges[index].weight : edges[index].weight * scale;
                        laplacian[from * vertex_count + from] += weight;
                        laplacian[to * vertex_count + to] += weight;
                        laplacian[from * vertex_count + to] -= weight;
                        laplacian[to * vertex_count + from] -= weight;
                    }
                    bool converged = mathblocks_matrix_symmetric_eigenvalues(
                        laplacian,
                        vertex_count,
                        work,
                        eigenvalues,
                        eigenvalues + vertex_count);
                    if (!converged)
                    {
                        mathblocks_nonconvergence_record_graph(opcode);
                        if (mathblocks_limit_jacobi_policy() == 1)
                        {
                            output->valid = 0;
                            break;
                        }
                    }
                    output->scalar_value = eigenvalues[1] / scale;
                    break;
                }
                case 1:
                    if (second->count != vertex_count)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    bool all = true;
                    bool none = true;
                    for (int index = 0; index < second->count; index++)
                    {
                        all = all && boolean_values[index] != 0;
                        none = none && boolean_values[index] == 0;
                    }
                    float cut = 0.0f;
                    float left_volume = 0.0f;
                    float right_volume = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        if (edges[index].weight < 0.0f)
                        {
                            output->valid = 0;
                            break;
                        }
                        if (Cuda.Bool(boolean_values[edges[index].from]))
                            left_volume += edges[index].weight;
                        else
                            right_volume += edges[index].weight;
                        if (Cuda.Bool(boolean_values[edges[index].to]))
                            left_volume += edges[index].weight;
                        else
                            right_volume += edges[index].weight;
                        if (boolean_values[edges[index].from] != boolean_values[edges[index].to])
                            cut += edges[index].weight;
                    }
                    if (all || none)
                        output->valid = 0;
                    else
                        output->scalar_value = cut /
                            (left_volume < right_volume ? left_volume : right_volume);
                    break;
                }
                case 2:
                case 7:
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    int* visited = (int*)scratch;
                    int* queue = visited + vertex_count;
                    int components = mathblocks_graph_component_count(
                        edges,
                        first->count,
                        vertex_count,
                        visited,
                        queue);
                    if (opcode == 2)
                        output->scalar_value = (float)components;
                    else
                        output->boolean_value = components == 1 ? 1 : 0;
                    break;
                }
                case 3:
                case 15:
                    if (!mathblocks_sequence_set_vector_shape(output, vertex_count))
                        break;
                    for (int index = 0; index < vertex_count; index++)
                        result[index] = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        float amount = opcode == 3 ? 1.0f : edges[index].weight;
                        result[edges[index].from] += amount;
                        result[edges[index].to] += amount;
                    }
                    break;
                case 4:
                    if (first->rows != first->columns)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    MathBlockGraphKernelEdge* graph =
                        (MathBlockGraphKernelEdge*)output->data_pointer;
                    int edge_count = 0;
                    for (int row = 0; row < first->rows; row++)
                        for (int column = 0; column < first->columns; column++)
                            if (row != column && matrix[row * first->columns + column] != 0.0f)
                            {
                                if (!mathblocks_result_fits(output, (long)edge_count + 1))
                                {
                                    output->count = output->capacity == 2147483647
                                        ? -1
                                        : output->capacity + 1;
                                    output->valid = 0;
                                    break;
                                }
                                graph[edge_count].from = row;
                                graph[edge_count].to = column;
                                graph[edge_count].weight = matrix[row * first->columns + column];
                                edge_count++;
                            }
                    output->rows = first->rows;
                    if (output->valid)
                        output->count = edge_count;
                    break;
                }
                case 5:
                    if (vertex_count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, vertex_count))
                        break;
                    // One vertex needs no scratch (the plan gives it none): the potential is 0.
                    if (vertex_count == 1)
                    {
                        result[0] = 0.0f;
                        break;
                    }
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    result[0] = 0.0f;
                {
                    int size = vertex_count - 1;
                    float* reduced_matrix = scratch;
                    float* right = reduced_matrix + size * size;
                    float* augmented = right + size;
                    for (int index = 0; index < size * size; index++)
                        reduced_matrix[index] = 0.0f;
                    for (int index = 0; index < size; index++)
                        right[index] = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        int from = edges[index].from;
                        int to = edges[index].to;
                        if (from != 0)
                        {
                            reduced_matrix[(from - 1) * size + from - 1] += 1.0f;
                            right[from - 1] -= edges[index].weight;
                        }
                        if (to != 0)
                        {
                            reduced_matrix[(to - 1) * size + to - 1] += 1.0f;
                            right[to - 1] += edges[index].weight;
                        }
                        if (from != 0 && to != 0)
                        {
                            reduced_matrix[(from - 1) * size + to - 1] -= 1.0f;
                            reduced_matrix[(to - 1) * size + from - 1] -= 1.0f;
                        }
                    }
                    if (!mathblocks_matrix_try_solve(
                        reduced_matrix,
                        right,
                        size,
                        augmented,
                        result + 1))
                    {
                        output->valid = 0;
                    }
                    break;
                }
                case 6:
                    // A length of 0 passes the type rule, so the potential's length is checked here.
                    if (second->count != vertex_count)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    float largest = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        float magnitude = MathF.Abs(vector[edges[index].to] -
                                                    vector[edges[index].from] -
                                                    edges[index].weight);
                        if (magnitude > largest || float.IsNaN(magnitude))
                            largest = magnitude;
                    }
                    float scale = mathblocks_square_scale(largest, 16);
                    float sum_squares = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        float residual = (vector[edges[index].to] -
                                          vector[edges[index].from] -
                                          edges[index].weight) * scale;
                        sum_squares += residual * residual;
                    }
                    output->scalar_value = mathblocks_square_root(sum_squares) / scale;
                    break;
                }
                case 8:
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    MathBlockGraphKernelEdge* work = (MathBlockGraphKernelEdge*)scratch;
                    for (int index = 0; index < first->count; index++)
                        work[index] = edges[index];
                    mathblocks_graph_sort_edges(work, work + first->count, first->count);
                    int* parent = (int*)(work + 2 * first->count);
                    byte* rank = (byte*)(parent + vertex_count);
                    for (int index = 0; index < vertex_count; index++)
                    {
                        parent[index] = index;
                        rank[index] = 0;
                    }
                    MathBlockGraphKernelEdge* selected =
                        (MathBlockGraphKernelEdge*)output->data_pointer;
                    int selected_count = 0;
                    for (int index = 0; index < first->count; index++)
                    {
                        int left = mathblocks_graph_find(parent, work[index].from);
                        int right = mathblocks_graph_find(parent, work[index].to);
                        if (left == right)
                            continue;
                        if (rank[left] < rank[right])
                            parent[left] = right;
                        else if (rank[left] > rank[right])
                            parent[right] = left;
                        else
                        {
                            parent[right] = left;
                            rank[left]++;
                        }
                        // The count is the size of the whole result.
                        if (mathblocks_result_fits(output, (long)selected_count + 1))
                            selected[selected_count] = work[index];
                        selected_count++;
                    }
                    output->rows = vertex_count;
                    output->count = selected_count;
                    if (!mathblocks_result_fits(output, selected_count))
                        output->valid = 0;
                    break;
                }
                case 9:
                    if (vertex_count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    float damping = second->scalar_value;
                    int iterations = 0;
                    if (damping < 0.0f || damping > 1.0f ||
                        !mathblocks_sequence_positive_integer(third->scalar_value, &iterations) ||
                        iterations > mathblocks_limit_iteration_count())
                    {
                        output->valid = 0;
                        break;
                    }
                    for (int index = 0; output->valid && index < first->count; index++)
                        if (edges[index].weight < 0.0f) output->valid = 0;
                    if (!output->valid)
                        break;
                    if (!mathblocks_sequence_set_vector_shape(output, vertex_count))
                        break;
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    float* outgoing = scratch;
                    float* next = scratch + vertex_count;
                    for (int vertex = 0; vertex < vertex_count; vertex++)
                    {
                        result[vertex] = 1.0f / vertex_count;
                        outgoing[vertex] = 0.0f;
                    }
                    for (int index = 0; index < first->count; index++)
                        outgoing[edges[index].from] += edges[index].weight;
                    for (int iteration = 0; output->valid && iteration < iterations; iteration++)
                    {
                        for (int vertex = 0; vertex < vertex_count; vertex++)
                            next[vertex] = (1.0f - damping) / vertex_count;
                        float dangling = 0.0f;
                        for (int vertex = 0; vertex < vertex_count; vertex++)
                            if (outgoing[vertex] == 0.0f)
                                dangling += result[vertex];
                        float dangling_share = damping * dangling / vertex_count;
                        for (int vertex = 0; vertex < vertex_count; vertex++)
                            next[vertex] += dangling_share;
                        for (int index = 0; index < first->count; index++)
                            next[edges[index].to] += damping * result[edges[index].from] *
                                edges[index].weight / outgoing[edges[index].from];
                        for (int vertex = 0; vertex < vertex_count; vertex++)
                            result[vertex] = next[vertex];
                    }
                    break;
                }
                case 10:
                case 12:
                case 13:
                    if (!mathblocks_sequence_set_matrix_shape(output, vertex_count, vertex_count))
                        break;
                    for (int index = 0; index < vertex_count * vertex_count; index++)
                        result[index] = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        int from = edges[index].from;
                        int to = edges[index].to;
                        float weight = edges[index].weight;
                        if (opcode == 10)
                        {
                            result[from * vertex_count + to] += weight;
                        }
                        else if (opcode == 12)
                        {
                            result[from * vertex_count + to] += weight;
                            result[to * vertex_count + from] += weight;
                        }
                        else
                        {
                            result[from * vertex_count + from] += weight;
                            result[to * vertex_count + to] += weight;
                            result[from * vertex_count + to] -= weight;
                            result[to * vertex_count + from] -= weight;
                        }
                    }
                    break;
                case 11:
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                {
                    long count = mathblocks_graph_triangle_count(edges, first->count, (long*)scratch);
                    if (count > 2147483647L)
                        output->valid = 0;
                    else
                        output->scalar_value = (float)count;
                    break;
                }
                case 14:
                {
                    int source = 0;
                    if (!mathblocks_nonnegative_integer(second->scalar_value, &source) || source >= vertex_count)
                    {
                        output->valid = 0;
                        break;
                    }
                    for (int index = 0; output->valid && index < first->count; index++)
                        if (edges[index].weight < 0.0f) output->valid = 0;
                    if (!output->valid)
                        break;
                    if (!mathblocks_sequence_set_vector_shape(output, vertex_count))
                        break;
                    if (scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    int* visited = (int*)scratch;
                    for (int vertex = 0; vertex < vertex_count; vertex++)
                    {
                        result[vertex] = mathblocks_positive_infinity();
                        visited[vertex] = 0;
                    }
                    result[source] = 0.0f;
                    for (int iteration = 0; iteration < vertex_count; iteration++)
                    {
                        int vertex = -1;
                        float best = mathblocks_positive_infinity();
                        for (int candidate = 0; candidate < vertex_count; candidate++)
                            if (!Cuda.Bool(visited[candidate]) && result[candidate] < best)
                            {
                                best = result[candidate];
                                vertex = candidate;
                            }
                        if (vertex < 0)
                            break;
                        visited[vertex] = 1;
                        for (int index = 0; index < first->count; index++)
                        {
                            int neighbor = edges[index].from == vertex
                                ? edges[index].to
                                : edges[index].to == vertex
                                    ? edges[index].from
                                    : -1;
                            if (neighbor < 0)
                                continue;
                            float candidate = result[vertex] + edges[index].weight;
                            result[neighbor] = result[neighbor] < candidate
                                ? result[neighbor]
                                : candidate;
                        }
                    }
                    break;
                }
            }

            if (output->valid &&
                opcode != 3 && opcode != 4 && opcode != 5 && opcode != 7 && opcode != 8 &&
                opcode != 9 && opcode != 10 && opcode != 12 && opcode != 13 && opcode != 14 &&
                opcode != 15 && !float.IsFinite(output->scalar_value))
            {
                output->valid = 0;
            }
            if (output->valid &&
                (opcode == 3 || opcode == 5 || opcode == 9 || opcode == 10 || opcode == 12 ||
                 opcode == 13 || opcode == 14 || opcode == 15))
            {
                for (int index = 0; index < output->count; index++)
                    if (!float.IsFinite(result[index])) output->valid = 0;
            }
        }
    }
}
