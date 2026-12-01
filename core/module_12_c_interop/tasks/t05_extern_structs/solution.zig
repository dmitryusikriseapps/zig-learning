/// Matches `struct Point` in `c/shapes.c`.
pub const Point = extern struct {
    x: i32,
    y: i32,
};

/// Matches `struct Rect` in `c/shapes.c`.
pub const Rect = extern struct {
    min: Point,
    max: Point,
};

/// Matches `struct Record` in `c/shapes.c`.
pub const Record = extern struct {
    tag: u8,
    id: u32,
    flags: u16,
    name: [8]u8,
};

/// Returns the area of `rect` computed by C.
pub fn area(rect: Rect) i64 {
    _ = rect;
    @panic("TODO");
}

/// Returns the center of `rect` computed by C.
pub fn center(rect: Rect) Point {
    _ = rect;
    @panic("TODO");
}

/// Moves `rect` by `dx` and `dy` with C.
pub fn translate(rect: *Rect, dx: i32, dy: i32) void {
    _ = rect;
    _ = dx;
    _ = dy;
    @panic("TODO");
}

/// Returns a record initialized by C.
pub fn makeRecord(tag: u8, id: u32, name: [:0]const u8) Record {
    _ = tag;
    _ = id;
    _ = name;
    @panic("TODO");
}

/// Sets bit `bit` of `record.flags` with C.
pub fn setFlag(record: *Record, bit: u4) void {
    _ = record;
    _ = bit;
    @panic("TODO");
}

/// Returns the bytes of `record.name` before its first `0` byte.
pub fn recordName(record: *const Record) []const u8 {
    _ = record;
    @panic("TODO");
}

/// Returns whether the size of `Record` and the offsets of its fields equal the C layout.
pub fn layoutMatchesC() bool {
    @panic("TODO");
}
