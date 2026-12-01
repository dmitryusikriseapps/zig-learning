const std = @import("std");

/// A one-shot message slot that one thread fills and another thread reads.
pub const Mailbox = struct {
    message: [4]u64 = undefined,
    ready: std.atomic.Value(bool) = .init(false),

    /// Stores `message` and makes it visible to `tryTake`.
    pub fn publish(self: *Mailbox, message: [4]u64) void {
        _ = self;
        _ = message;
        @panic("TODO");
    }

    /// Returns the message once it is published, otherwise `null`.
    pub fn tryTake(self: *const Mailbox) ?[4]u64 {
        _ = self;
        @panic("TODO");
    }
};

/// A lock-free bounded queue for one producer thread and one consumer thread.
pub const SpscQueue = struct {
    buffer: []u64,
    head: std.atomic.Value(usize) = .init(0),
    tail: std.atomic.Value(usize) = .init(0),

    /// Returns an empty queue that stores its elements in `buffer`.
    pub fn init(buffer: []u64) SpscQueue {
        _ = buffer;
        @panic("TODO");
    }

    /// Appends `value` unless the queue is full, and returns whether it did. Producer only.
    pub fn tryPush(self: *SpscQueue, value: u64) bool {
        _ = self;
        _ = value;
        @panic("TODO");
    }

    /// Removes and returns the oldest element, or `null` when the queue is empty. Consumer only.
    pub fn tryPop(self: *SpscQueue) ?u64 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the number of queued elements.
    pub fn len(self: *const SpscQueue) usize {
        _ = self;
        @panic("TODO");
    }
};
