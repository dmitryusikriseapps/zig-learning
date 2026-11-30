# T10: Vending Machine

## Description

Drive a vending machine with tagged-union events and report each result as a tagged-union outcome.

## Requirements

- `Coin` is `enum(u8)` with `nickel = 5`, `dime = 10`, `quarter = 25` and `dollar = 100`; `cents(self: Coin) u8` returns its value.
- `Product` is an enum with the tags `cola`, `chips`, `candy`; `price(self: Product) u16` returns `125`, `75` and `60` cents respectively.
- `Event` is `union(enum)` with `insert: Coin`, `select: Product` and `cancel: void`.
- `Dispensed` is a struct with fields `product: Product` and `change: u16`.
- `Outcome` is `union(enum)` with `credit: u16`, `dispensed: Dispensed` and `refund: u16`.
- `Error` is `error{ CreditLimitExceeded, SoldOut, InsufficientCredit }`.
- `Stock` is a struct with fields `cola: u8 = 0`, `chips: u8 = 0` and `candy: u8 = 0`.
- `Machine` is a struct with `pub const max_credit: u16 = 300;` and the fields `credit: u16 = 0`, `stock: Stock = .{}`, `revenue: u32 = 0` and `sold: u16 = 0`.
- `stockOf(self: Machine, product: Product) u8` returns the stock of `product`.
- `restock(self: *Machine, product: Product, amount: u8) void` adds `amount` to the stock of `product`, clamped to `255`.
- `handle(self: *Machine, event: Event) Error!Outcome` applies `event`:
  - `insert` adds the coin to `credit` and returns `.{ .credit = credit }`; it returns `error.CreditLimitExceeded` when the new credit would exceed `max_credit`.
  - `select` returns `error.SoldOut` when the product's stock is `0`, otherwise `error.InsufficientCredit` when `credit` is below the price; otherwise it removes one item from stock, adds the price to `revenue`, adds `1` to `sold`, sets `credit` to `0` and returns `.{ .dispensed = .{ .product = product, .change = credit - price } }`.
  - `cancel` sets `credit` to `0` and returns `.{ .refund = credit }` with the previous credit.
  - An event that returns an error leaves the machine unchanged.
- `totals(self: Machine) struct { u32, u16 }` returns `revenue` and `sold`.

## Docs

- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Namespace](https://ziglang.org/documentation/0.17.1/#Namespace)
- [enum](https://ziglang.org/documentation/0.17.1/#enum)
- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [Tuples](https://ziglang.org/documentation/0.17.1/#Tuples)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)

## Done When

- `zig build test -Dmodule=04 -Dtask=10` passes.
