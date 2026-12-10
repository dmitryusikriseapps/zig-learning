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
        return @fromBackingInt(bits);
    }

    /// Returns the bit pattern of `self`.
    pub fn toBits(self: Mode) u9 {
        return @backingInt(self);
    }

    /// Returns the permissions of `who`.
    pub fn get(self: Mode, who: Who) Rwx {
        return switch (who) {
            .owner => self.owner,
            .group => self.group,
            .other => self.other,
        };
    }

    /// Replaces the permissions of `who`.
    pub fn set(self: *Mode, who: Who, rwx: Rwx) void {
        switch (who) {
            .owner => self.owner = rwx,
            .group => self.group = rwx,
            .other => self.other = rwx,
        }
    }

    /// Returns whether `who` has `access`.
    pub fn allows(self: Mode, who: Who, access: Access) bool {
        const rwx = self.get(who);

        return switch (access) {
            .read => rwx.read,
            .write => rwx.write,
            .execute => rwx.execute,
        };
    }

    /// Returns a copy of `self` with every write bit cleared.
    pub fn withoutWrite(self: Mode) Mode {
        var self_copy = self;

        self_copy.other.write = false;
        self_copy.group.write = false;
        self_copy.owner.write = false;

        return self_copy;
    }
};
