/// Intrusive singly linked list link.
pub const Node = struct {
    next: ?*Node = null,
};

/// Intrusive singly linked list of `Node`s.
pub const List = struct {
    first: ?*Node = null,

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
    pub fn len(self: List) usize {
        _ = self;
        @panic("TODO");
    }
};

/// Job stored in a `List` through its embedded `node`.
pub const Job = struct {
    name: []const u8,
    priority: u8,
    node: Node = .{},

    /// Returns the `Job` whose `node` field is `node`.
    pub fn fromNode(node: *Node) *Job {
        _ = node;
        @panic("TODO");
    }
};

/// Returns the job with the highest `priority`, the one closest to the front on ties, or `null` when the list is empty.
pub fn highestPriority(list: List) ?*Job {
    _ = list;
    @panic("TODO");
}

/// Returns the sum of the `priority` of every job in the list.
pub fn totalPriority(list: List) u32 {
    _ = list;
    @panic("TODO");
}

/// Interface embedded in concrete observers.
pub const Observer = struct {
    notifyFn: *const fn (observer: *Observer, value: i32) void,

    /// Calls `notifyFn`.
    pub fn notify(self: *Observer, value: i32) void {
        _ = self;
        _ = value;
        @panic("TODO");
    }
};

/// Observer that sums every value.
pub const SumObserver = struct {
    total: i64 = 0,
    observer: Observer,

    /// Returns an observer whose `notify` adds `value` to `total`.
    pub fn init() SumObserver {
        @panic("TODO");
    }
};

/// Observer that keeps the largest value.
pub const MaxObserver = struct {
    max: ?i32 = null,
    observer: Observer,

    /// Returns an observer whose `notify` keeps the largest value seen in `max`.
    pub fn init() MaxObserver {
        @panic("TODO");
    }
};

/// Notifies every observer in order.
pub fn broadcast(observers: []const *Observer, value: i32) void {
    _ = observers;
    _ = value;
    @panic("TODO");
}
