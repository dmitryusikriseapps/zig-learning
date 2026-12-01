const std = @import("std");
const Io = std.Io;

pub const Error = error{Closed} || Io.Cancelable;

/// A bounded FIFO queue shared by any number of producer and consumer threads.
pub const BlockingQueue = struct {
    buffer: []u32,
    start: usize = 0,
    len: usize = 0,
    closed: bool = false,
    mutex: Io.Mutex = .init,
    not_empty: Io.Condition = .init,
    not_full: Io.Condition = .init,

    /// Returns an open, empty queue that stores its elements in `buffer`.
    pub fn init(buffer: []u32) BlockingQueue {
        _ = buffer;
        @panic("TODO");
    }

    /// Appends `value`, waiting while the queue is full. Fails once the queue is closed.
    pub fn put(self: *BlockingQueue, io: Io, value: u32) Error!void {
        _ = self;
        _ = io;
        _ = value;
        @panic("TODO");
    }

    /// Removes and returns the oldest element, waiting while the queue is empty and open.
    pub fn get(self: *BlockingQueue, io: Io) Error!u32 {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Closes the queue and wakes every waiter.
    pub fn close(self: *BlockingQueue, io: Io) void {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Returns the number of queued elements.
    pub fn count(self: *BlockingQueue, io: Io) usize {
        _ = self;
        _ = io;
        @panic("TODO");
    }
};
