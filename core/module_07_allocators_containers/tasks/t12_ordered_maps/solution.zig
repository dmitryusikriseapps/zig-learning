const std = @import("std");
const Allocator = std.mem.Allocator;

/// Settings from `key=value` lines, kept in the order their keys first appear.
pub const Settings = struct {
    map: std.array_hash_map.String([]const u8) = .empty,

    pub const ParseError = Allocator.Error || error{InvalidLine};

    /// Parses `text` into settings whose keys and values are slices of `text`.
    pub fn parse(gpa: Allocator, text: []const u8) ParseError!Settings {
        _ = gpa;
        _ = text;
        @panic("TODO");
    }

    /// Frees the map.
    pub fn deinit(self: *Settings, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Returns the number of settings.
    pub fn count(self: *const Settings) usize {
        _ = self;
        @panic("TODO");
    }

    /// Returns the value of `key`, or `null`.
    pub fn get(self: *const Settings, key: []const u8) ?[]const u8 {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Returns the position of `key`, or `null`.
    pub fn indexOf(self: *const Settings, key: []const u8) ?usize {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Returns the key at `index`.
    pub fn keyAt(self: *const Settings, index: usize) []const u8 {
        _ = self;
        _ = index;
        @panic("TODO");
    }

    /// Returns the value at `index`.
    pub fn valueAt(self: *const Settings, index: usize) []const u8 {
        _ = self;
        _ = index;
        @panic("TODO");
    }

    /// Removes `key`, keeping the order of the other settings, and returns whether it existed.
    pub fn removeKeepOrder(self: *Settings, key: []const u8) bool {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Removes `key` by moving the last setting into its place, and returns whether it existed.
    pub fn removeFast(self: *Settings, key: []const u8) bool {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Sorts the settings by key.
    pub fn sortByKey(self: *Settings) void {
        _ = self;
        @panic("TODO");
    }

    /// Returns a caller-owned string of `key=value\n` lines in the order of the settings.
    pub fn render(self: *const Settings, gpa: Allocator) Allocator.Error![]u8 {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }
};

/// Returns a caller-owned slice of the distinct values of `values` in order of first occurrence.
pub fn uniqueInOrder(gpa: Allocator, values: []const u32) Allocator.Error![]u32 {
    _ = gpa;
    _ = values;
    @panic("TODO");
}

/// Severity of a log message.
pub const Level = enum { debug, info, warn, err };

/// Returns the number of occurrences of every level in `levels`.
pub fn histogram(levels: []const Level) std.EnumArray(Level, u32) {
    _ = levels;
    @panic("TODO");
}

/// Returns the level with the highest count, the earliest declared on ties, or `null` when all are 0.
pub fn mostCommon(counts: *const std.EnumArray(Level, u32)) ?Level {
    _ = counts;
    @panic("TODO");
}

/// Returns the set of levels that occur in `levels`.
pub fn levelsPresent(levels: []const Level) std.EnumSet(Level) {
    _ = levels;
    @panic("TODO");
}

/// Returns the set of levels that do not occur in `levels`.
pub fn levelsMissing(levels: []const Level) std.EnumSet(Level) {
    _ = levels;
    @panic("TODO");
}
