const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Person = solution.Person;
const Product = solution.Product;

test "sortNumbers sorts ascending" {
    var values = [_]i32{ 5, -3, 9, 0, 5, -10, 2 };
    solution.sortNumbers(&values, false);
    try std.testing.expectEqualSlices(i32, &.{ -10, -3, 0, 2, 5, 5, 9 }, &values);
}

test "sortNumbers sorts descending" {
    var values = [_]i32{ 5, -3, 9, 0, 5, -10, 2 };
    solution.sortNumbers(&values, true);
    try std.testing.expectEqualSlices(i32, &.{ 9, 5, 5, 2, 0, -3, -10 }, &values);
}

test "sortNumbers handles empty and single-item slices" {
    var empty = [_]i32{};
    solution.sortNumbers(&empty, false);
    var one = [_]i32{42};
    solution.sortNumbers(&one, true);
    try std.testing.expectEqualSlices(i32, &.{42}, &one);
}

test "sortNumbers sorts a long slice" {
    var values: [200]i32 = undefined;
    for (&values, 0..) |*value, i| value.* = @intCast((i * 37) % 101);
    solution.sortNumbers(&values, false);
    for (values[1..], values[0 .. values.len - 1]) |current, previous| {
        try std.testing.expect(previous <= current);
    }
    solution.sortNumbers(&values, true);
    for (values[1..], values[0 .. values.len - 1]) |current, previous| {
        try std.testing.expect(previous >= current);
    }
}

test "sortByAge sorts youngest first" {
    var people = [_]Person{
        .{ .name = "Cleo", .age = 41 },
        .{ .name = "Ana", .age = 19 },
        .{ .name = "Bo", .age = 30 },
    };
    solution.sortByAge(&people);
    try std.testing.expectEqualStrings("Ana", people[0].name);
    try std.testing.expectEqualStrings("Bo", people[1].name);
    try std.testing.expectEqualStrings("Cleo", people[2].name);
}

test "sortByAge keeps the order of people of the same age" {
    var names: [96][3]u8 = undefined;
    var people: [96]Person = undefined;
    for (&people, &names, 0..) |*person, *name, i| {
        name.* = .{ 'p', '0' + @as(u8, @intCast(i / 10)), '0' + @as(u8, @intCast(i % 10)) };
        person.* = .{ .name = name, .age = @intCast(20 + (i * 7) % 3 * 10) };
    }
    const original = people;
    solution.sortByAge(&people);

    var index: usize = 0;
    for ([_]u32{ 20, 30, 40 }) |age| {
        for (original) |person| {
            if (person.age != age) continue;
            try std.testing.expectEqual(age, people[index].age);
            try std.testing.expectEqualStrings(person.name, people[index].name);
            index += 1;
        }
    }
    try std.testing.expectEqual(people.len, index);
}

test "olderFirst orders by age, then by name" {
    const ana: Person = .{ .name = "Ana", .age = 30 };
    const bo: Person = .{ .name = "Bo", .age = 30 };
    const cleo: Person = .{ .name = "Cleo", .age = 52 };
    try std.testing.expect(solution.olderFirst({}, cleo, ana));
    try std.testing.expect(!solution.olderFirst({}, ana, cleo));
    try std.testing.expect(solution.olderFirst({}, ana, bo));
    try std.testing.expect(!solution.olderFirst({}, bo, ana));
    try std.testing.expect(!solution.olderFirst({}, ana, ana));
}

test "olderFirst compares names bytewise and by length" {
    const short: Person = .{ .name = "Al", .age = 30 };
    const long: Person = .{ .name = "Alan", .age = 30 };
    const lower: Person = .{ .name = "al", .age = 30 };
    try std.testing.expect(solution.olderFirst({}, short, long));
    try std.testing.expect(!solution.olderFirst({}, long, short));
    try std.testing.expect(solution.olderFirst({}, long, lower));
}

test "sortOlderFirst sorts by age descending, then by name" {
    var people = [_]Person{
        .{ .name = "Dan", .age = 30 },
        .{ .name = "Eve", .age = 52 },
        .{ .name = "Ana", .age = 30 },
        .{ .name = "Bo", .age = 19 },
        .{ .name = "Cleo", .age = 52 },
    };
    solution.sortOlderFirst(&people);
    const expected = [_][]const u8{ "Cleo", "Eve", "Ana", "Dan", "Bo" };
    for (expected, people) |name, person| try std.testing.expectEqualStrings(name, person.name);
}

test "sortIgnoringCase ignores ASCII case" {
    var words = [_][]const u8{ "pear", "Apple", "banana", "apricot", "Cherry" };
    solution.sortIgnoringCase(&words);
    const expected = [_][]const u8{ "Apple", "apricot", "banana", "Cherry", "pear" };
    for (expected, words) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "sortIgnoringCase puts a prefix first" {
    var words = [_][]const u8{ "ABC", "ab", "abcd", "A" };
    solution.sortIgnoringCase(&words);
    const expected = [_][]const u8{ "A", "ab", "ABC", "abcd" };
    for (expected, words) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "sortIgnoringCase keeps the order of words that differ only in case" {
    const bases = [_][]const u8{ "abce", "abcd", "abcf" };
    var storage: [48][4]u8 = undefined;
    var words: [48][]const u8 = undefined;
    for (&storage, &words, 0..) |*word, *slot, i| {
        const pattern = i / 3;
        for (word, bases[i % 3], 0..) |*c, base_c, bit| {
            const upper = (pattern >> @intCast(bit)) & 1 == 1;
            c.* = if (upper) std.ascii.toUpper(base_c) else base_c;
        }
        slot.* = word;
    }
    const original = words;
    solution.sortIgnoringCase(&words);

    var index: usize = 0;
    for ([_][]const u8{ "abcd", "abce", "abcf" }) |base| {
        for (original) |word| {
            if (!std.ascii.eqlIgnoreCase(word, base)) continue;
            try std.testing.expectEqualStrings(word, words[index]);
            index += 1;
        }
    }
    try std.testing.expectEqual(words.len, index);
}

test "isSortedIgnoringCase" {
    try std.testing.expect(solution.isSortedIgnoringCase(&.{}));
    try std.testing.expect(solution.isSortedIgnoringCase(&.{"x"}));
    try std.testing.expect(solution.isSortedIgnoringCase(&.{ "Apple", "apricot", "BANANA" }));
    try std.testing.expect(solution.isSortedIgnoringCase(&.{ "abc", "ABC", "aBc" }));
    try std.testing.expect(!solution.isSortedIgnoringCase(&.{ "banana", "Apple" }));
    try std.testing.expect(!solution.isSortedIgnoringCase(&.{ "a", "b", "C", "B" }));
}

test "rankByScore returns indices, highest score first" {
    const scores = [_]u32{ 40, 95, 10, 70 };
    const ranking = try solution.rankByScore(gpa, &scores);
    defer gpa.free(ranking);
    try std.testing.expectEqualSlices(usize, &.{ 1, 3, 0, 2 }, ranking);
    try std.testing.expectEqualSlices(u32, &.{ 40, 95, 10, 70 }, &scores);
}

test "rankByScore puts the lower index first on ties" {
    var scores: [64]u32 = undefined;
    for (&scores, 0..) |*score, i| score.* = @intCast((i * 5) % 4);
    const ranking = try solution.rankByScore(gpa, &scores);
    defer gpa.free(ranking);
    try std.testing.expectEqual(scores.len, ranking.len);

    var position: usize = 0;
    var score: u32 = 4;
    while (score > 0) {
        score -= 1;
        for (scores, 0..) |s, i| {
            if (s != score) continue;
            try std.testing.expectEqual(i, ranking[position]);
            position += 1;
        }
    }
}

test "rankByScore of no scores is empty" {
    const ranking = try solution.rankByScore(gpa, &.{});
    defer gpa.free(ranking);
    try std.testing.expectEqual(@as(usize, 0), ranking.len);
}

test "rankByScore reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.rankByScore(std.testing.failing_allocator, &.{ 1, 2 }));
}

test "compareId orders the id against the product id" {
    const product: Product = .{ .id = 20, .price = 999 };
    try std.testing.expectEqual(std.math.Order.lt, solution.compareId(10, product));
    try std.testing.expectEqual(std.math.Order.eq, solution.compareId(20, product));
    try std.testing.expectEqual(std.math.Order.gt, solution.compareId(30, product));
}

test "findById finds products in a sorted slice" {
    const products = [_]Product{
        .{ .id = 3, .price = 100 },
        .{ .id = 8, .price = 250 },
        .{ .id = 15, .price = 75 },
        .{ .id = 16, .price = 500 },
        .{ .id = 42, .price = 120 },
    };
    for (products, 0..) |product, i| {
        try std.testing.expectEqual(@as(?usize, i), solution.findById(&products, product.id));
    }
    try std.testing.expectEqual(@as(?usize, null), solution.findById(&products, 0));
    try std.testing.expectEqual(@as(?usize, null), solution.findById(&products, 9));
    try std.testing.expectEqual(@as(?usize, null), solution.findById(&products, 100));
    try std.testing.expectEqual(@as(?usize, null), solution.findById(&.{}, 3));
}

test "countInRange counts values between the bounds" {
    const sorted = [_]i32{ -5, 1, 3, 3, 3, 7, 9, 9, 12 };
    try std.testing.expectEqual(@as(usize, 6), solution.countInRange(&sorted, 2, 9));
    try std.testing.expectEqual(@as(usize, 3), solution.countInRange(&sorted, 3, 3));
    try std.testing.expectEqual(@as(usize, 9), solution.countInRange(&sorted, -100, 100));
    try std.testing.expectEqual(@as(usize, 2), solution.countInRange(&sorted, -5, 1));
    try std.testing.expectEqual(@as(usize, 1), solution.countInRange(&sorted, 10, 12));
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&sorted, 4, 6));
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&sorted, 13, 20));
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&sorted, -10, -6));
}

test "countInRange with low above high is zero" {
    const sorted = [_]i32{ 1, 2, 3, 4, 5 };
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&sorted, 4, 2));
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&.{}, 0, 10));
}

test "countInRange handles extreme bounds" {
    const sorted = [_]i32{ std.math.minInt(i32), 0, std.math.maxInt(i32) };
    try std.testing.expectEqual(@as(usize, 3), solution.countInRange(&sorted, std.math.minInt(i32), std.math.maxInt(i32)));
    try std.testing.expectEqual(@as(usize, 1), solution.countInRange(&sorted, std.math.maxInt(i32), std.math.maxInt(i32)));
}
