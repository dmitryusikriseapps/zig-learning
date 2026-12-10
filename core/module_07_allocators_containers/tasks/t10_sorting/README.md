# T10: Sorting

## Description

Sort and search slices with `std.mem.sort` and `std.sort`, passing comparator functions and a
context.

## Requirements

- Comparators are ordinary functions passed by name, e.g.
  `std.mem.sort(Person, people, {}, olderFirst)`. The sort calls `olderFirst(context, a, b)` with
  the `context` argument it was given, so the first parameter of a comparator has the type of
  `context`: `void` for `{}`, or another type such as `[]const u32` when the comparator needs data
  outside the items. A sort comparator returns whether `a` must come before `b`. A search comparator
  (`std.sort.binarySearch`, `lowerBound`, `upperBound`) receives the searched key as `context` and
  an item, and returns the `std.math.Order` of the key relative to the item.
- `sortNumbers(values: []i32, descending: bool) void` sorts `values` ascending, or descending when
  `descending` is true, with `std.mem.sortUnstable` and the comparators returned by
  `std.sort.asc(i32)` and `std.sort.desc(i32)`.
- `sortByAge(people: []Person) void` sorts `people` youngest first with `std.mem.sort`, which is
  stable: people of the same age keep their order.
- `olderFirst(context: void, a: Person, b: Person) bool` returns whether `a` comes before `b`: the
  higher `age` first, and on equal ages the bytewise smaller `name` (`std.mem.lessThan`, so a prefix
  comes first).
- `sortOlderFirst(people: []Person) void` sorts `people` with `olderFirst`.
- `sortIgnoringCase(words: [][]const u8) void` sorts `words` comparing them with ASCII case ignored;
  words that differ only in case keep their order.
- `isSortedIgnoringCase(words: []const []const u8) bool` returns whether `words` is already in the
  order of `sortIgnoringCase`, using `std.sort.isSorted`; neighbours that differ only in case count
  as sorted.
- `rankByScore(gpa: Allocator, scores: []const u32) Allocator.Error![]usize` returns a caller-owned
  slice of the indices `0..scores.len` ordered by their score, highest first, with the lower index
  first on equal scores. It sorts the indices with a comparator whose context is `scores`, leaves
  `scores` unchanged, and returns `error.OutOfMemory` when the allocation fails.
- `compareId(id: u32, product: Product) std.math.Order` returns the order of `id` relative to
  `product.id`.
- `findById(products: []const Product, id: u32) ?usize` returns the index of the product with `id`,
  or `null`, using `std.sort.binarySearch` with `compareId`. Callers guarantee that `products` is
  sorted by `id` ascending and that ids are unique.
- `countInRange(sorted: []const i32, low: i32, high: i32) usize` returns the number of values `v` of
  the ascending `sorted` with `low <= v <= high`, in `O(log n)` with `std.sort.lowerBound` and
  `std.sort.upperBound`. `low > high` gives `0`.

## Docs

- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [std.mem.sort](https://ziglang.org/documentation/0.17.1/std/#std.mem.sort)
- [std.mem.sortUnstable](https://ziglang.org/documentation/0.17.1/std/#std.mem.sortUnstable)
- [std.sort.asc](https://ziglang.org/documentation/0.17.1/std/#std.sort.asc)
- [std.sort.desc](https://ziglang.org/documentation/0.17.1/std/#std.sort.desc)
- [std.sort.isSorted](https://ziglang.org/documentation/0.17.1/std/#std.sort.isSorted)
- [std.sort.binarySearch](https://ziglang.org/documentation/0.17.1/std/#std.sort.binarySearch)
- [std.sort.lowerBound](https://ziglang.org/documentation/0.17.1/std/#std.sort.lowerBound)
- [std.sort.upperBound](https://ziglang.org/documentation/0.17.1/std/#std.sort.upperBound)
- [std.math.Order](https://ziglang.org/documentation/0.17.1/std/#std.math.Order)
- [std.math.order](https://ziglang.org/documentation/0.17.1/std/#std.math.order)
- [std.mem.lessThan](https://ziglang.org/documentation/0.17.1/std/#std.mem.lessThan)
- [std.ascii.lessThanIgnoreCase](https://ziglang.org/documentation/0.17.1/std/#std.ascii.lessThanIgnoreCase)

## Done When

- `zig build test -Dmodule=07 -Dtask=10` passes.
