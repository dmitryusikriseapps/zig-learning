# T05: Auto Hash Map Graph

## Description

Store a directed graph as a hash map from node id to an `ArrayList` of neighbours, and free the nested containers correctly.

## Requirements

- `Graph` has the field `adjacency: std.AutoHashMapUnmanaged(u32, std.ArrayList(u32)) = .empty`, and every list in it is allocated with the same `gpa`.
- `deinit(self: *Graph, gpa: Allocator) void` frees every neighbour list and the map.
- `addEdge(self: *Graph, gpa: Allocator, from: u32, to: u32) Allocator.Error!void` adds the edge `from -> to`; an existing edge is ignored. On `error.OutOfMemory`, the graph is unchanged and nothing leaks.
- `neighbors(self: *const Graph, node: u32) []const u32` returns the targets of `node` in insertion order, or an empty slice for a node without outgoing edges.
- `edgeCount(self: *const Graph) usize` returns the number of edges.
- `removeNode(self: *Graph, gpa: Allocator, node: u32) void` removes every edge from and to `node` and keeps the order of the remaining neighbours.
- `reachableCount(self: *const Graph, gpa: Allocator, start: u32) Allocator.Error!usize` returns the number of distinct nodes reachable from `start` by following edges, including `start`. It frees all temporary memory and returns `error.OutOfMemory` when an allocation fails.

## Docs

- [std.AutoHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMapUnmanaged)
- [std.HashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.HashMapUnmanaged)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.array_list.Aligned](https://ziglang.org/documentation/0.17.1/std/#std.array_list.Aligned)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)

## Done When

- `zig build test -Dmodule=07 -Dtask=05` passes.
