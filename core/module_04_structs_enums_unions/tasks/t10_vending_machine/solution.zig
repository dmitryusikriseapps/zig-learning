/// A coin accepted by the machine, backed by its value in cents.
pub const Coin = enum(u8) {
    nickel = 5,
    dime = 10,
    quarter = 25,
    dollar = 100,

    /// Returns the value of the coin in cents.
    pub fn cents(self: Coin) u8 {
        _ = self;
        @panic("TODO");
    }
};

/// A product sold by the machine.
pub const Product = enum {
    cola,
    chips,
    candy,

    /// Returns the price in cents.
    pub fn price(self: Product) u16 {
        _ = self;
        @panic("TODO");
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
        _ = self;
        _ = product;
        @panic("TODO");
    }

    /// Adds `amount` to the stock of `product`, clamped to `255`.
    pub fn restock(self: *Machine, product: Product, amount: u8) void {
        _ = self;
        _ = product;
        _ = amount;
        @panic("TODO");
    }

    /// Applies `event` and returns its outcome.
    pub fn handle(self: *Machine, event: Event) Error!Outcome {
        _ = self;
        _ = event;
        @panic("TODO");
    }

    /// Returns `revenue` and `sold`.
    pub fn totals(self: Machine) struct { u32, u16 } {
        _ = self;
        @panic("TODO");
    }
};
