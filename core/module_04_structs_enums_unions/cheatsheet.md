# Module 04 cheat sheet: Structs, Enums and Unions

Zig 0.17.1 · [Language reference](https://ziglang.org/documentation/0.17.1/)

## Structs

```zig
const Size = struct {
    w: u32,
    h: u32 = 1, // default: comptime-known, used when a literal omits the field
};
const a = Size{ .w = 4 }; // typed literal
const b: Size = .{ .w = 4, .h = 2 }; // anonymous literal: takes the result type
const c = .{ .w = 4 }; // no result type: an anonymous struct that doesn't coerce to Size
```

- Omitting a field that has no default fails with `missing struct field: w`.
- `a == b` doesn't compile for structs. Compare fields; `expectEqual` compares field by field.
- `expectEqual(.{ .w = 4 }, a)` fails with `incompatible types`. Give the expected value a type:
  `Size{ .w = 4 }`.
- Give a default only when omitting the field can't break an invariant. Otherwise offer a named
  value: `pub const square: Size = .{ .w = 1, .h = 1 };`.
- `v = .{ .x = v.y, .y = v.x };` writes `v.x` before it reads it for `.y`, so both end up as the old
  `v.y`. Copy the old values into `const`s first.

## Methods and namespaces

```zig
const Counter = struct {
    pub const max: u32 = 100; // a declaration: belongs to the type, not to each value

    n: u32 = 0,

    pub fn init(n: u32) Counter { // no receiver: Counter.init(5)
        return .{ .n = n };
    }
    pub fn isFull(self: Counter) bool { // by value: read-only
        return self.n >= max; // names in the container need no prefix
    }
    pub fn bump(self: *Counter) void { // by pointer: can modify
        self.n += 1; // fields auto-dereference; `self.*` is the whole value
    }
};

var c = Counter.init(5);
c.bump(); // passes &c: same as Counter.bump(&c)
const full = c.isFull(); // same as Counter.isFull(c)
const m = Counter.max; // `c.max` fails: no field named 'max'
```

- A `*T` method on a `const` value fails with `expected type '*Counter', found '*const Counter'`.
  Declare the value with `var`.
- Assigning a field of a by-value receiver fails with `cannot assign to constant`.
- Structs, enums and unions are all namespaces: they can nest types (`Http.Method`), constants and
  functions. Fields must be contiguous: no declarations between them.

## Files as structs

```zig
// Timer.zig: a file with top-level fields is a struct type
const Timer = @This(); // the innermost struct, enum or union: here, the file

elapsed: u64 = 0,

pub fn reset(self: *Timer) void {
    self.elapsed = 0;
}

// main.zig
const Timer = @import("Timer.zig"); // returns the file's struct type
var t: Timer = .{};
```

- Name a file with fields in TitleCase (`Timer.zig`), a file with only declarations in snake_case.

## Tuples and destructuring

```zig
fn divmod(a: u32, b: u32) struct { u32, u32 } { // tuple type: fields named "0", "1"
    return .{ a / b, a % b };
}
const t = divmod(7, 2);
t[0] // 3: the index must be comptime-known
t.@"1" // 1
t.len // 2
const q, const r = divmod(7, 2); // destructure into new constants
const q2, _ = divmod(7, 2); // `_` skips an element
x, var y: u32 = divmod(7, 2); // mix existing variables and new declarations
const sum, const carry = @addWithOverflow(a, b); // builtins that return tuples
```

- The count must match: `expected 3 elements for destructure, found 2`. Destructuring works only in
  a block, not at file scope.
- `x, y = .{ y, x };` doesn't swap: `x` is written first, so both end up as the old `y`.

## Enums

```zig
const Suit = enum(u2) { clubs, diamonds, hearts, spades }; // values 0..3
const Level = enum(u8) { low = 10, mid, high = 50 }; // mid is 11
const Color = enum { red, green, blue }; // tag type inferred: u2
const s: Suit = .hearts; // enum literal: the type comes from the result type
s == .hearts // compare with a literal
@backingInt(Level.mid) // 11, as a u8
const l: Level = @fromBackingInt(50); // .high; a value without a tag panics: invalid enum value
const next: Suit = @fromBackingInt(@backingInt(s) +% 1); // cycles, since 4 tags fill a u2
```

- A `switch` without `else` must list every tag. Avoid `else` so a new tag breaks the build at each
  switch that misses it.
- An inferred tag type changes when tags are added. Write `enum(uN)` when the numbers matter.
- `@intFromEnum` and `@enumFromInt` are deprecated: use `@backingInt` and `@fromBackingInt`.
  `@bitCast` also converts.

## Non-exhaustive enums

```zig
const Port = enum(u16) { http = 80, https = 443, _ }; // `_`: every unnamed u16
const p: Port = @fromBackingInt(8080); // never panics
const named = switch (p) {
    .http, .https => true,
    _ => false, // unnamed values only; every named tag must still be listed
};
const secure = switch (p) {
    .https => true,
    else => false, // named and unnamed alike: no completeness check
};
```

- Needs an explicit tag type and at least one unnamed value. A `switch` on it needs `_`, `else` or
  both.

## Unions

```zig
const Value = union(enum) { // tagged union: its tag enum is generated
    none, // same as `none: void`
    int: i64,
    float: f64,
};
const Kind = enum { a, b };
const AorB = union(Kind) { a: u8, b: f32 }; // tagged with an existing enum

var v: Value = .{ .int = 3 }; // exactly one field is active
v == .int // compare the active tag
v.int // the payload; the wrong field panics: access of union field 'int' while field 'none' is active
v = .none; // an enum literal works only for void fields
const k: Kind = AorB{ .b = 1.5 }; // a tagged union coerces to its tag: .b
@backingInt(v) // integer value of the active tag
```

- A bare `union { … }` has no tag: a `switch` on it doesn't compile. Use `union(enum)`.
- To change the active field, assign the whole union. `v = .{ .float = @floatFromInt(v.int) };`
  panics, because the tag switches before `v.int` is read. Read the payload into a `const` first.
- `expectEqual` compares the tag, then the payload.

## Switching on unions

```zig
const area = switch (shape) {
    .circle => |r| std.math.pi * r * r, // capture: a copy of the payload
    .square, .diamond => |side| side * side, // shared prong: same payload type required
    .point => 0,
};
switch (self.*) { // self: *Value
    .int => |*n| n.* +%= 1, // pointer capture: modifies the payload in place
    .float => |*f| f.* += 1,
    .none => {},
}
switch (v) {
    .int => |n, tag| use(n, tag), // second capture: the tag, comptime-known in the prong
    else => {},
}
if (maybe) |*x| x.* += 1; // pointer captures work on optionals too
```

- A pointer capture needs a mutable operand (a `var`, or `ptr.*`). Otherwise it fails with
  `cannot assign to constant`.

## Packed structs

```zig
const Style = packed struct(u8) { // the field widths must add up to exactly 8
    bold: bool = false, // bit 0: fields go from the least significant bit up
    italic: bool = false, // bit 1
    size: u4 = 0, // bits 2-5
    reserved: u2 = 0, // bits 6-7
};
const f = Style{ .italic = true, .size = 3 };
@backingInt(f) // 0b0000_1110, as a u8
const g: Style = @fromBackingInt(0b0000_1110);
f == g // true: compares the backing integers
const h: Style = @bitCast(@as(u8, 1)); // .bold set
```

- Each `bool` takes 1 bit. A nested packed struct takes its backing integer's bits. An enum field
  needs an explicit tag type: `enum(u2)`.
- With an inferred backing integer (`packed struct { … }`), `@backingInt` is ambiguous and doesn't
  compile, but `@bitCast` works. Prefer writing the backing integer.
- `==` and `!=` are the only operators that work on packed structs.
