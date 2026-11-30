const std = @import("std");
const solution = @import("solution.zig");
const Machine = solution.Machine;
const Outcome = solution.Outcome;

test "cents returns the coin value" {
    try std.testing.expectEqual(@as(u8, 5), solution.Coin.nickel.cents());
    try std.testing.expectEqual(@as(u8, 10), solution.Coin.dime.cents());
    try std.testing.expectEqual(@as(u8, 25), solution.Coin.quarter.cents());
    try std.testing.expectEqual(@as(u8, 100), solution.Coin.dollar.cents());
}

test "price returns the product price" {
    try std.testing.expectEqual(@as(u16, 125), solution.Product.cola.price());
    try std.testing.expectEqual(@as(u16, 75), solution.Product.chips.price());
    try std.testing.expectEqual(@as(u16, 60), solution.Product.candy.price());
}

test "restock adds to one product" {
    var machine = Machine{};
    machine.restock(.chips, 3);
    machine.restock(.chips, 2);
    try std.testing.expectEqual(@as(u8, 5), machine.stockOf(.chips));
    try std.testing.expectEqual(@as(u8, 0), machine.stockOf(.cola));
    try std.testing.expectEqual(@as(u8, 0), machine.stockOf(.candy));
}

test "restock clamps to 255" {
    var machine = Machine{ .stock = .{ .candy = 250 } };
    machine.restock(.candy, 10);
    try std.testing.expectEqual(@as(u8, 255), machine.stockOf(.candy));
}

test "insert accumulates credit" {
    var machine = Machine{};
    try std.testing.expectEqual(Outcome{ .credit = 25 }, try machine.handle(.{ .insert = .quarter }));
    try std.testing.expectEqual(Outcome{ .credit = 125 }, try machine.handle(.{ .insert = .dollar }));
    try std.testing.expectEqual(@as(u16, 125), machine.credit);
}

test "insert accepts exactly the credit limit" {
    var machine = Machine{ .credit = 200 };
    try std.testing.expectEqual(Outcome{ .credit = Machine.max_credit }, try machine.handle(.{ .insert = .dollar }));
}

test "insert rejects credit above the limit" {
    var machine = Machine{ .credit = 296 };
    try std.testing.expectError(error.CreditLimitExceeded, machine.handle(.{ .insert = .nickel }));
    try std.testing.expectEqual(@as(u16, 296), machine.credit);
}

test "select dispenses with change" {
    var machine = Machine{ .credit = 100, .stock = .{ .chips = 2 } };
    const outcome = try machine.handle(.{ .select = .chips });
    try std.testing.expectEqual(Outcome{ .dispensed = .{ .product = .chips, .change = 25 } }, outcome);
    try std.testing.expectEqual(@as(u16, 0), machine.credit);
    try std.testing.expectEqual(@as(u8, 1), machine.stockOf(.chips));
}

test "select with exact credit returns no change" {
    var machine = Machine{ .credit = 60, .stock = .{ .candy = 1 } };
    const outcome = try machine.handle(.{ .select = .candy });
    try std.testing.expectEqual(Outcome{ .dispensed = .{ .product = .candy, .change = 0 } }, outcome);
    try std.testing.expectEqual(@as(u8, 0), machine.stockOf(.candy));
}

test "select reports sold out before insufficient credit" {
    var machine = Machine{ .credit = 10 };
    try std.testing.expectError(error.SoldOut, machine.handle(.{ .select = .cola }));
    try std.testing.expectEqual(@as(u16, 10), machine.credit);
}

test "select rejects insufficient credit" {
    var machine = Machine{ .credit = 120, .stock = .{ .cola = 1 } };
    try std.testing.expectError(error.InsufficientCredit, machine.handle(.{ .select = .cola }));
    try std.testing.expectEqual(@as(u16, 120), machine.credit);
    try std.testing.expectEqual(@as(u8, 1), machine.stockOf(.cola));
    try std.testing.expectEqual(@as(u16, 0), machine.totals()[1]);
}

test "cancel refunds the credit" {
    var machine = Machine{ .credit = 85 };
    try std.testing.expectEqual(Outcome{ .refund = 85 }, try machine.handle(.cancel));
    try std.testing.expectEqual(@as(u16, 0), machine.credit);
    try std.testing.expectEqual(Outcome{ .refund = 0 }, try machine.handle(.cancel));
}

test "totals track revenue and items sold" {
    var machine = Machine{};
    machine.restock(.cola, 1);
    machine.restock(.candy, 1);
    _ = try machine.handle(.{ .insert = .dollar });
    _ = try machine.handle(.{ .insert = .quarter });
    _ = try machine.handle(.{ .select = .cola });
    _ = try machine.handle(.{ .insert = .dollar });
    _ = try machine.handle(.{ .select = .candy });
    const revenue, const sold = machine.totals();
    try std.testing.expectEqual(@as(u32, 185), revenue);
    try std.testing.expectEqual(@as(u16, 2), sold);
}

test "totals of a new machine are zero" {
    const revenue, const sold = (Machine{}).totals();
    try std.testing.expectEqual(@as(u32, 0), revenue);
    try std.testing.expectEqual(@as(u16, 0), sold);
}
