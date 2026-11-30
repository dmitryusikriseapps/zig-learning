const std = @import("std");
const solution = @import("solution.zig");
const Discount = solution.Discount;

test "Flat.apply subtracts and clamps" {
    const flat: solution.Flat = .{ .amount = 30 };
    try std.testing.expectEqual(@as(u32, 70), flat.apply(100));
    try std.testing.expectEqual(@as(u32, 0), flat.apply(20));
    try std.testing.expectEqualStrings("flat", flat.label());
}

test "Percent.apply rounds the discount down" {
    const quarter: solution.Percent = .{ .percent = 25 };
    try std.testing.expectEqual(@as(u32, 150), quarter.apply(200));
    try std.testing.expectEqual(@as(u32, 75), quarter.apply(99));
    try std.testing.expectEqualStrings("percent", quarter.label());
}

test "Percent.apply handles 0, 100 and large prices" {
    const none: solution.Percent = .{ .percent = 0 };
    const all: solution.Percent = .{ .percent = 100 };
    const half: solution.Percent = .{ .percent = 50 };
    try std.testing.expectEqual(@as(u32, 80), none.apply(80));
    try std.testing.expectEqual(@as(u32, 0), all.apply(80));
    try std.testing.expectEqual(@as(u32, 2_147_483_648), half.apply(4_294_967_295));
}

test "Threshold.apply only discounts prices at or above the minimum" {
    const rule: solution.Threshold = .{ .minimum = 100, .amount = 15 };
    try std.testing.expectEqual(@as(u32, 99), rule.apply(99));
    try std.testing.expectEqual(@as(u32, 85), rule.apply(100));
    try std.testing.expectEqualStrings("threshold", rule.label());
}

test "Threshold.apply clamps to 0" {
    const rule: solution.Threshold = .{ .minimum = 0, .amount = 50 };
    try std.testing.expectEqual(@as(u32, 0), rule.apply(10));
}

test "Discount dispatches apply and label" {
    const flat: Discount = .{ .flat = .{ .amount = 5 } };
    const percent: Discount = .{ .percent = .{ .percent = 10 } };
    const threshold: Discount = .{ .threshold = .{ .minimum = 50, .amount = 20 } };
    try std.testing.expectEqual(@as(u32, 95), flat.apply(100));
    try std.testing.expectEqual(@as(u32, 90), percent.apply(100));
    try std.testing.expectEqual(@as(u32, 80), threshold.apply(100));
    try std.testing.expectEqualStrings("flat", flat.label());
    try std.testing.expectEqualStrings("percent", percent.label());
    try std.testing.expectEqualStrings("threshold", threshold.label());
}

test "Discount.redeem counts uses of the active variant" {
    var discount: Discount = .{ .flat = .{ .amount = 5 } };
    try std.testing.expectEqual(@as(u32, 0), discount.useCount());
    try std.testing.expectEqual(@as(u32, 5), discount.redeem(10));
    try std.testing.expectEqual(@as(u32, 0), discount.redeem(3));
    try std.testing.expectEqual(@as(u32, 2), discount.useCount());
    try std.testing.expectEqual(@as(u32, 2), discount.flat.uses);
}

test "Discount.redeem works for every variant" {
    var percent: Discount = .{ .percent = .{ .percent = 50 } };
    var threshold: Discount = .{ .threshold = .{ .minimum = 10, .amount = 1, .uses = 4 } };
    try std.testing.expectEqual(@as(u32, 5), percent.redeem(10));
    try std.testing.expectEqual(@as(u32, 9), threshold.redeem(10));
    try std.testing.expectEqual(@as(u32, 1), percent.useCount());
    try std.testing.expectEqual(@as(u32, 5), threshold.useCount());
}

test "applyAll applies discounts in order" {
    const flat_first = [_]Discount{ .{ .flat = .{ .amount = 10 } }, .{ .percent = .{ .percent = 50 } } };
    const percent_first = [_]Discount{ .{ .percent = .{ .percent = 50 } }, .{ .flat = .{ .amount = 10 } } };
    try std.testing.expectEqual(@as(u32, 50), solution.applyAll(&flat_first, 110));
    try std.testing.expectEqual(@as(u32, 45), solution.applyAll(&percent_first, 110));
}

test "applyAll without discounts keeps the price" {
    try std.testing.expectEqual(@as(u32, 42), solution.applyAll(&.{}, 42));
}

test "best picks the lowest price" {
    const discounts = [_]Discount{
        .{ .flat = .{ .amount = 30 } },
        .{ .percent = .{ .percent = 25 } },
        .{ .threshold = .{ .minimum = 300, .amount = 100 } },
    };
    const winner = solution.best(&discounts, 200) orelse return error.TestExpectedValue;
    try std.testing.expectEqualStrings("percent", winner.label());
}

test "best prefers the first discount on ties" {
    const discounts = [_]Discount{
        .{ .threshold = .{ .minimum = 0, .amount = 50 } },
        .{ .flat = .{ .amount = 50 } },
    };
    const winner = solution.best(&discounts, 100) orelse return error.TestExpectedValue;
    try std.testing.expectEqualStrings("threshold", winner.label());
}

test "best returns null without discounts" {
    try std.testing.expectEqual(@as(?Discount, null), solution.best(&.{}, 100));
}

test "countOf counts active variants" {
    const discounts = [_]Discount{
        .{ .flat = .{ .amount = 1 } },
        .{ .percent = .{ .percent = 1 } },
        .{ .flat = .{ .amount = 2 } },
    };
    try std.testing.expectEqual(@as(usize, 2), solution.countOf(&discounts, .flat));
    try std.testing.expectEqual(@as(usize, 1), solution.countOf(&discounts, .percent));
    try std.testing.expectEqual(@as(usize, 0), solution.countOf(&discounts, .threshold));
    try std.testing.expectEqual(@as(usize, 0), solution.countOf(&.{}, .flat));
}
