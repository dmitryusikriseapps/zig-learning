const std = @import("std");

/// Takes a fixed amount off the price.
pub const Flat = struct {
    amount: u32,
    uses: u32 = 0,

    /// Returns `price - amount`, clamped to `0`.
    pub fn apply(self: Flat, price: u32) u32 {
        _ = self;
        _ = price;
        @panic("TODO");
    }

    /// Returns `"flat"`.
    pub fn label(self: Flat) []const u8 {
        _ = self;
        @panic("TODO");
    }
};

/// Takes a percentage off the price.
pub const Percent = struct {
    percent: u7,
    uses: u32 = 0,

    /// Returns `price` minus `price * percent / 100` rounded down.
    pub fn apply(self: Percent, price: u32) u32 {
        _ = self;
        _ = price;
        @panic("TODO");
    }

    /// Returns `"percent"`.
    pub fn label(self: Percent) []const u8 {
        _ = self;
        @panic("TODO");
    }
};

/// Takes a fixed amount off prices of at least `minimum`.
pub const Threshold = struct {
    minimum: u32,
    amount: u32,
    uses: u32 = 0,

    /// Returns `price - amount`, clamped to `0`, when `price >= minimum`, otherwise `price`.
    pub fn apply(self: Threshold, price: u32) u32 {
        _ = self;
        _ = price;
        @panic("TODO");
    }

    /// Returns `"threshold"`.
    pub fn label(self: Threshold) []const u8 {
        _ = self;
        @panic("TODO");
    }
};

/// Any discount rule.
pub const Discount = union(enum) {
    flat: Flat,
    percent: Percent,
    threshold: Threshold,

    /// Returns the price after the active variant's discount.
    pub fn apply(self: Discount, price: u32) u32 {
        _ = self;
        _ = price;
        @panic("TODO");
    }

    /// Returns the label of the active variant.
    pub fn label(self: Discount) []const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Increments `uses` of the active variant and returns `apply(price)`.
    pub fn redeem(self: *Discount, price: u32) u32 {
        _ = self;
        _ = price;
        @panic("TODO");
    }

    /// Returns `uses` of the active variant.
    pub fn useCount(self: Discount) u32 {
        _ = self;
        @panic("TODO");
    }
};

/// Applies every discount in order, each to the result of the previous one.
pub fn applyAll(discounts: []const Discount, price: u32) u32 {
    _ = discounts;
    _ = price;
    @panic("TODO");
}

/// Returns the discount giving the lowest price, the first one on ties, or `null` when `discounts` is empty.
pub fn best(discounts: []const Discount, price: u32) ?Discount {
    _ = discounts;
    _ = price;
    @panic("TODO");
}

/// Returns the number of discounts with the active variant `tag`.
pub fn countOf(discounts: []const Discount, tag: std.meta.Tag(Discount)) usize {
    _ = discounts;
    _ = tag;
    @panic("TODO");
}
