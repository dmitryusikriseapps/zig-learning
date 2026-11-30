const std = @import("std");
const Allocator = std.mem.Allocator;

/// Directed graph stored as node id -> outgoing neighbours.
pub const Graph = struct {
    adjacency: std.AutoHashMapUnmanaged(u32, std.ArrayList(u32)) = .empty,

    /// Frees every neighbour list and the map.
    pub fn deinit(self: *Graph, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Adds the edge `from -> to`; an existing edge is ignored. Leaves the graph unchanged on failure.
    pub fn addEdge(self: *Graph, gpa: Allocator, from: u32, to: u32) Allocator.Error!void {
        _ = self;
        _ = gpa;
        _ = from;
        _ = to;
        @panic("TODO");
    }

    /// Returns the targets of `node` in insertion order, or an empty slice.
    pub fn neighbors(self: *const Graph, node: u32) []const u32 {
        _ = self;
        _ = node;
        @panic("TODO");
    }

    /// Returns the number of edges.
    pub fn edgeCount(self: *const Graph) usize {
        _ = self;
        @panic("TODO");
    }

    /// Removes every edge from and to `node`, keeping the order of the remaining neighbours.
    pub fn removeNode(self: *Graph, gpa: Allocator, node: u32) void {
        _ = self;
        _ = gpa;
        _ = node;
        @panic("TODO");
    }

    /// Returns the number of distinct nodes reachable from `start`, including `start`.
    pub fn reachableCount(self: *const Graph, gpa: Allocator, start: u32) Allocator.Error!usize {
        _ = self;
        _ = gpa;
        _ = start;
        @panic("TODO");
    }
};
