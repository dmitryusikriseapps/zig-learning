/// One octal permission digit.
pub const Rwx = packed struct(u3) {
    execute: bool = false,
    write: bool = false,
    read: bool = false,
};

/// A permission class.
pub const Who = enum {
    owner,
    group,
    other,
};

/// A kind of access.
pub const Access = enum {
    read,
    write,
    execute,
};

/// Unix permission bits; `0o754` gives the owner `7`, the group `5` and others `4`.
pub const Mode = packed struct(u9) {
    other: Rwx = .{},
    group: Rwx = .{},
    owner: Rwx = .{},

    /// Returns the mode with the bit pattern `bits`.
    pub fn fromBits(bits: u9) Mode {
        _ = bits;
        @panic("TODO");
    }

    /// Returns the bit pattern of `self`.
    pub fn toBits(self: Mode) u9 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the permissions of `who`.
    pub fn get(self: Mode, who: Who) Rwx {
        _ = self;
        _ = who;
        @panic("TODO");
    }

    /// Replaces the permissions of `who`.
    pub fn set(self: *Mode, who: Who, rwx: Rwx) void {
        _ = self;
        _ = who;
        _ = rwx;
        @panic("TODO");
    }

    /// Returns whether `who` has `access`.
    pub fn allows(self: Mode, who: Who, access: Access) bool {
        _ = self;
        _ = who;
        _ = access;
        @panic("TODO");
    }

    /// Returns a copy of `self` with every write bit cleared.
    pub fn withoutWrite(self: Mode) Mode {
        _ = self;
        @panic("TODO");
    }
};
