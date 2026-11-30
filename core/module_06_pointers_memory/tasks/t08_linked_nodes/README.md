# T08: Linked Nodes

## Description

Build a singly linked list out of caller-owned nodes connected by optional pointers.

## Requirements

- `Node` has the fields `value: i32` and `next: ?*Node = null`.
- `List` has the field `head: ?*Node = null`; an empty list is `List{}`.
- `List.push(self: *List, node: *Node) void` inserts `node` at the front.
- `List.pop(self: *List) ?*Node` removes and returns the front node, or returns `null` when the list is empty. The removed node's `next` is `null`.
- `List.len(self: *const List) usize` returns the number of nodes.
- `List.sum(self: *const List) i64` returns the sum of all values.
- `List.find(self: *const List, value: i32) ?*Node` returns the first node holding `value`, or `null`.
- `List.remove(self: *List, node: *Node) bool` unlinks `node` and returns `true`, or returns `false` when `node` is not in the list. The removed node's `next` is `null`.
- `List.reverse(self: *List) void` reverses the order of the nodes in place.
- No function copies nodes; every returned pointer is one of the nodes passed to `push`.

## Docs

- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [while with Optionals](https://ziglang.org/documentation/0.17.1/#while-with-Optionals)

## Done When

- `zig build test -Dmodule=06 -Dtask=08` passes.
