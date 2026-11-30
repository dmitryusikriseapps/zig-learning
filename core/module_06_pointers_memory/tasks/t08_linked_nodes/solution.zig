/// A list node owned by the caller.
pub const Node = struct {
    value: i32,
    next: ?*Node = null,
};

/// A singly linked list of caller-owned nodes.
pub const List = struct {
    head: ?*Node = null,

    /// Inserts `node` at the front.
    pub fn push(self: *List, node: *Node) void {
        _ = self;
        _ = node;
        @panic("TODO");
    }

    /// Removes and returns the front node, or returns `null` when the list is empty.
    pub fn pop(self: *List) ?*Node {
        _ = self;
        @panic("TODO");
    }

    /// Returns the number of nodes.
    pub fn len(self: *const List) usize {
        _ = self;
        @panic("TODO");
    }

    /// Returns the sum of all values.
    pub fn sum(self: *const List) i64 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the first node holding `value`, or `null`.
    pub fn find(self: *const List, value: i32) ?*Node {
        _ = self;
        _ = value;
        @panic("TODO");
    }

    /// Unlinks `node` and returns `true`, or returns `false` when `node` is not in the list.
    pub fn remove(self: *List, node: *Node) bool {
        _ = self;
        _ = node;
        @panic("TODO");
    }

    /// Reverses the order of the nodes in place.
    pub fn reverse(self: *List) void {
        _ = self;
        @panic("TODO");
    }
};
