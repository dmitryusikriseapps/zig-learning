/// Text builder that writes into a caller-provided buffer.
pub const Builder = struct {
    /// Storage for the text.
    buffer: []u8,
    /// Number of bytes written; `buffer[0..len]` is the text.
    len: usize = 0,

    /// Errors returned by every append.
    pub const Error = error{NoSpaceLeft};

    /// Returns an empty builder over `buffer`.
    pub fn init(buffer: []u8) Builder {
        _ = buffer;
        @panic("TODO");
    }

    /// Writes `text` after the current text.
    pub fn append(self: *Builder, text: []const u8) Error!void {
        _ = self;
        _ = text;
        @panic("TODO");
    }

    /// Writes `byte` after the current text.
    pub fn appendByte(self: *Builder, byte: u8) Error!void {
        _ = self;
        _ = byte;
        @panic("TODO");
    }

    /// Writes `count` copies of `byte` after the current text.
    pub fn appendRepeated(self: *Builder, byte: u8, count: usize) Error!void {
        _ = self;
        _ = byte;
        _ = count;
        @panic("TODO");
    }

    /// Returns the text written so far.
    pub fn written(self: *const Builder) []const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the number of bytes that can still be written.
    pub fn remaining(self: Builder) usize {
        _ = self;
        @panic("TODO");
    }

    /// Discards the written text and keeps the buffer.
    pub fn reset(self: *Builder) void {
        _ = self;
        @panic("TODO");
    }
};
