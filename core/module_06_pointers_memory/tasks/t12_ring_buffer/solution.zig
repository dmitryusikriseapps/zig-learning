/// A fixed-capacity byte queue backed by caller-provided storage.
pub const RingBuffer = struct {
    storage: []u8,
    start: usize,
    len: usize,

    /// Returns an empty ring that uses `storage`.
    pub fn init(storage: []u8) RingBuffer {
        _ = storage;
        @panic("TODO");
    }

    /// Returns `storage.len`.
    pub fn capacity(self: *const RingBuffer) usize {
        _ = self;
        @panic("TODO");
    }

    /// Returns the number of stored bytes.
    pub fn count(self: *const RingBuffer) usize {
        _ = self;
        @panic("TODO");
    }

    /// Appends `byte`, or returns `error.Full` when the ring is full.
    pub fn push(self: *RingBuffer, byte: u8) error{Full}!void {
        _ = self;
        _ = byte;
        @panic("TODO");
    }

    /// Removes and returns the oldest byte, or returns `null` when the ring is empty.
    pub fn pop(self: *RingBuffer) ?u8 {
        _ = self;
        @panic("TODO");
    }

    /// Returns a pointer into `storage` at the oldest byte, or `null` when the ring is empty.
    pub fn peek(self: *RingBuffer) ?*u8 {
        _ = self;
        @panic("TODO");
    }

    /// Appends as many leading bytes of `bytes` as fit and returns how many were appended.
    pub fn write(self: *RingBuffer, bytes: []const u8) usize {
        _ = self;
        _ = bytes;
        @panic("TODO");
    }

    /// Removes up to `out.len` oldest bytes into `out` and returns the filled prefix of `out`.
    pub fn read(self: *RingBuffer, out: []u8) []u8 {
        _ = self;
        _ = out;
        @panic("TODO");
    }

    /// Returns the contiguous slice of `storage` holding the oldest stored bytes.
    pub fn firstChunk(self: *const RingBuffer) []const u8 {
        _ = self;
        @panic("TODO");
    }
};
