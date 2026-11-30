# T09: Field Parent Pointer

## Description

Recover containing structs from pointers to their embedded fields, for an intrusive job list and for observers with an embedded interface.

## Requirements

- `Node` has field `next: ?*Node = null`.
- `List` has field `first: ?*Node = null` and these methods:
  - `push(self: *List, node: *Node) void` inserts `node` at the front.
  - `pop(self: *List) ?*Node` removes and returns the front node, or returns `null` when the list is empty.
  - `len(self: List) usize` returns the number of nodes.
- `Job` has fields `name: []const u8`, `priority: u8` and `node: Node = .{}`; `fromNode(node: *Node) *Job` returns the `Job` whose `node` field is `node`.
- `highestPriority(list: List) ?*Job` returns the job with the highest `priority`, the one closest to the front on ties, or `null` when the list is empty.
- `totalPriority(list: List) u32` returns the sum of the `priority` of every job in the list.
- `Observer` has field `notifyFn: *const fn (observer: *Observer, value: i32) void`; `notify(self: *Observer, value: i32) void` calls `notifyFn`.
- `SumObserver` has fields `total: i64 = 0` and `observer: Observer`; `init() SumObserver` returns an observer whose `notify` adds `value` to `total`.
- `MaxObserver` has fields `max: ?i32 = null` and `observer: Observer`; `init() MaxObserver` returns an observer whose `notify` keeps the largest value seen in `max`.
- `broadcast(observers: []const *Observer, value: i32) void` notifies every observer in order.
- Containers are recovered with `@fieldParentPtr`.

## Docs

- [@fieldParentPtr](https://ziglang.org/documentation/0.17.1/#fieldParentPtr)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [std.SinglyLinkedList](https://ziglang.org/documentation/0.17.1/std/#std.SinglyLinkedList)

## Done When

- `zig build test -Dmodule=09 -Dtask=09` passes.
