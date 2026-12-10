/// A coin accepted by the machine, backed by its value in cents.
pub const Coin = enum(u8) {
    nickel = 5,
    dime = 10,
    quarter = 25,
    dollar = 100,

    /// Returns the value of the coin in cents.
    pub fn cents(self: Coin) u8 {
        return @backingInt(self);
    }
};

/// A product sold by the machine.
pub const Product = enum {
    cola,
    chips,
    candy,

    /// Returns the price in cents.
    pub fn price(self: Product) u16 {
        return switch (self) {
            .cola => 125,
            .chips => 75,
            .candy => 60,
        };
    }
};

/// An input to the machine.
pub const Event = union(enum) {
    insert: Coin,
    select: Product,
    cancel: void,
};

/// A sold product and the change returned with it.
pub const Dispensed = struct {
    product: Product,
    change: u16,
};

/// The result of a successful event.
pub const Outcome = union(enum) {
    credit: u16,
    dispensed: Dispensed,
    refund: u16,
};

/// Reasons an event is rejected.
pub const Error = error{ CreditLimitExceeded, SoldOut, InsufficientCredit };

/// Number of items per product.
pub const Stock = struct {
    cola: u8 = 0,
    chips: u8 = 0,
    candy: u8 = 0,
};

/// A vending machine.
pub const Machine = struct {
    /// Largest credit the machine accepts.
    pub const max_credit: u16 = 300;

    credit: u16 = 0,
    stock: Stock = .{},
    revenue: u32 = 0,
    sold: u16 = 0,

    /// Returns the stock of `product`.
    pub fn stockOf(self: Machine, product: Product) u8 {
        return switch (product) {
            .cola => self.stock.cola,
            .chips => self.stock.chips,
            .candy => self.stock.candy,
        };
    }

    /// Adds `amount` to the stock of `product`, clamped to `255`.
    pub fn restock(self: *Machine, product: Product, amount: u8) void {
        switch (product) {
            .cola => self.stock.cola +|= amount,
            .chips => self.stock.chips +|= amount,
            .candy => self.stock.candy +|= amount,
        }
    }

    /// Applies `event` and returns its outcome.
    pub fn handle(self: *Machine, event: Event) Error!Outcome {
        return switch (event) {
            .insert => |coin| blk: {
                const updated_credit = self.credit +| coin.cents();

                if (updated_credit > max_credit) {
                    break :blk Error.CreditLimitExceeded;
                }

                self.credit = updated_credit;

                break :blk .{
                    .credit = updated_credit,
                };
            },
            .select => |product| blk: {
                switch (product) {
                    .cola => if (self.stock.cola == 0) break :blk Error.SoldOut,
                    .chips => if (self.stock.chips == 0) break :blk Error.SoldOut,
                    .candy => if (self.stock.candy == 0) break :blk Error.SoldOut,
                }

                if (self.credit < product.price()) {
                    break :blk Error.InsufficientCredit;
                }

                switch (product) {
                    .cola => self.stock.cola -= 1,
                    .chips => self.stock.chips -= 1,
                    .candy => self.stock.candy -= 1,
                }

                const change = self.credit - product.price();

                self.revenue += product.price();
                self.sold += 1;
                self.credit = 0;

                break :blk .{
                    .dispensed = .{
                        .product = product,
                        .change = change,
                    },
                };
            },
            .cancel => blk: {
                const last_credit = self.credit;

                self.credit = 0;

                break :blk .{
                    .refund = last_credit,
                };
            },
        };
    }

    /// Returns `revenue` and `sold`.
    pub fn totals(self: Machine) struct { u32, u16 } {
        return .{
            self.revenue,
            self.sold,
        };
    }
};
