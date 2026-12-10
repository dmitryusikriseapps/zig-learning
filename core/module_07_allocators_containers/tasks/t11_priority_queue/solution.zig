const std = @import("std");
const Allocator = std.mem.Allocator;

/// A submitted job; `seq` is its submission number.
pub const Job = struct {
    name: []const u8,
    priority: u8,
    seq: u64,
};

/// Returns `.lt` when `a` runs before `b`: higher priority first, then earlier submission.
pub fn compareJobs(context: void, a: Job, b: Job) std.math.Order {
    _ = context;
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Runs jobs by priority, first-in first-out among jobs of equal priority.
pub const Scheduler = struct {
    queue: std.PriorityQueue(Job, void, compareJobs) = .empty,
    next_seq: u64 = 0,

    /// Frees the queue.
    pub fn deinit(self: *Scheduler, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Adds a job named `name` with `priority`. Leaves the scheduler unchanged on failure.
    pub fn submit(self: *Scheduler, gpa: Allocator, name: []const u8, priority: u8) Allocator.Error!void {
        _ = self;
        _ = gpa;
        _ = name;
        _ = priority;
        @panic("TODO");
    }

    /// Removes the next job and returns its name, or returns `null` when there are no jobs.
    pub fn next(self: *Scheduler) ?[]const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the name of the next job without removing it, or `null` when there are no jobs.
    pub fn peek(self: *const Scheduler) ?[]const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the number of waiting jobs.
    pub fn count(self: *const Scheduler) usize {
        _ = self;
        @panic("TODO");
    }
};

/// Returns a caller-owned slice of the `k` largest values of `values`, largest first.
pub fn topK(gpa: Allocator, values: []const i64, k: usize) Allocator.Error![]i64 {
    _ = gpa;
    _ = values;
    _ = k;
    @panic("TODO");
}

/// Returns a caller-owned slice of the `k` values of `values` closest to `target`, closest first.
pub fn nearest(gpa: Allocator, values: []const i32, target: i32, k: usize) Allocator.Error![]i32 {
    _ = gpa;
    _ = values;
    _ = target;
    _ = k;
    @panic("TODO");
}

/// Returns a caller-owned ascending slice of all values of the ascending `lists`.
pub fn mergeSorted(gpa: Allocator, lists: []const []const i32) Allocator.Error![]i32 {
    _ = gpa;
    _ = lists;
    @panic("TODO");
}
