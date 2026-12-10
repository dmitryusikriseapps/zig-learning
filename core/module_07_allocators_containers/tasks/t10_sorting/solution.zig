const std = @import("std");
const Allocator = std.mem.Allocator;

/// A person with a name and an age in years.
pub const Person = struct {
    name: []const u8,
    age: u32,
};

/// A product with a unique id and a price in cents.
pub const Product = struct {
    id: u32,
    price: u32,
};

/// Sorts `values` ascending, or descending when `descending` is true.
pub fn sortNumbers(values: []i32, descending: bool) void {
    _ = values;
    _ = descending;
    @panic("TODO");
}

/// Sorts `people` youngest first, keeping the order of people of the same age.
pub fn sortByAge(people: []Person) void {
    _ = people;
    @panic("TODO");
}

/// Returns whether `a` comes before `b`: older first, then by name.
pub fn olderFirst(context: void, a: Person, b: Person) bool {
    _ = context;
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Sorts `people` with `olderFirst`.
pub fn sortOlderFirst(people: []Person) void {
    _ = people;
    @panic("TODO");
}

/// Sorts `words` ignoring ASCII case, keeping the order of words that differ only in case.
pub fn sortIgnoringCase(words: [][]const u8) void {
    _ = words;
    @panic("TODO");
}

/// Returns whether `words` is sorted ignoring ASCII case.
pub fn isSortedIgnoringCase(words: []const []const u8) bool {
    _ = words;
    @panic("TODO");
}

/// Returns caller-owned indices of `scores`, highest score first, lower index first on ties.
pub fn rankByScore(gpa: Allocator, scores: []const u32) Allocator.Error![]usize {
    _ = gpa;
    _ = scores;
    @panic("TODO");
}

/// Returns the order of `id` relative to `product.id`.
pub fn compareId(id: u32, product: Product) std.math.Order {
    _ = id;
    _ = product;
    @panic("TODO");
}

/// Returns the index of the product with `id` in `products`, which is sorted by id, or `null`.
pub fn findById(products: []const Product, id: u32) ?usize {
    _ = products;
    _ = id;
    @panic("TODO");
}

/// Returns how many values of the ascending `sorted` lie between `low` and `high`, both included.
pub fn countInRange(sorted: []const i32, low: i32, high: i32) usize {
    _ = sorted;
    _ = low;
    _ = high;
    @panic("TODO");
}
