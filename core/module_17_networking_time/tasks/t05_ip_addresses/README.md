# T05: IP Addresses

## Description

Parse endpoints into `std.Io.net.IpAddress` values, print them with `{f}` and without ports,
classify addresses into ranges, and match them against CIDR subnets, without any network access.

## Requirements

- `ParseError` is `error{ InvalidAddress, InvalidPort }`.
- `parseEndpoint(text: []const u8, default_port: u16) ParseError!std.Io.net.IpAddress` accepts five
  forms: `a.b.c.d`, `a.b.c.d:port`, a bare IPv6 address (text with two or more `:`), `[ipv6]` and
  `[ipv6]:port`. Forms without a port use `default_port`. Addresses are parsed with
  `std.Io.net.Ip4Address.parse` and `std.Io.net.Ip6Address.parse`.
- A port is 1 to 5 ASCII digits whose value fits in a `u16`; anything else after the `:` (empty,
  signs, `_`, spaces, letters) returns `error.InvalidPort`. Every other problem returns
  `error.InvalidAddress`: an address the std parsers reject (including IPv6 scopes like `%lo0`), a
  missing `]`, text after `]` that does not start with `:`, or an IPv4 address in brackets.
- `writeHost(w: *std.Io.Writer, addr: std.Io.net.IpAddress) std.Io.Writer.Error!void` writes the
  address without its port: IPv4 as `a.b.c.d`, IPv6 in the compressed form printed by
  `std.Io.net.Ip6Address.Unresolved` with `{f}`, without brackets.
- `Scope` is `enum { unspecified, loopback, private, link_local, multicast, global }`.
- `classify(addr: std.Io.net.IpAddress) Scope` ignores the port. IPv4: `0.0.0.0` is `unspecified`,
  `127.0.0.0/8` `loopback`, `10.0.0.0/8`, `172.16.0.0/12` and `192.168.0.0/16` `private`,
  `169.254.0.0/16` `link_local`, `224.0.0.0/4` `multicast`, everything else `global`. IPv4-mapped
  IPv6 addresses (`::ffff:a.b.c.d`) are classified as their IPv4 address. Other IPv6: `::` is
  `unspecified`, `::1` (all 16 bytes compared) `loopback`, `fc00::/7` `private`, `fe80::/10`
  `link_local`, `ff00::/8` `multicast`, everything else `global`.
- `Subnet` has fields `network: std.Io.net.IpAddress` and `prefix_len: u8`, and declares
  `ParseError = error{ InvalidAddress, InvalidPrefix }`.
- `Subnet.parse(text: []const u8) Subnet.ParseError!Subnet` parses `<address>/<prefix length>` where
  the address is IPv4 or bare IPv6 without a port. The prefix length is 1 to 3 ASCII digits and at
  most `32` for IPv4 or `128` for IPv6. A missing `/` or a bad prefix returns `error.InvalidPrefix`,
  a bad address `error.InvalidAddress`. The returned `network` has port `0` and every bit after the
  first `prefix_len` bits cleared.
- `Subnet.contains(self: Subnet, addr: std.Io.net.IpAddress) bool` returns whether `addr` has the
  same family as `network` and the same first `prefix_len` bits; ports are ignored and IPv4-mapped
  IPv6 addresses do not match IPv4 subnets. Prefix lengths `0` and the full width work without
  illegal shifts.
- `Subnet.format(self: Subnet, w: *std.Io.Writer) std.Io.Writer.Error!void` writes the host of
  `network` as `writeHost` does, then `/<prefix_len>`, so a subnet prints with `{f}`.
- The writing functions return `error.WriteFailed` when `w` cannot accept all bytes.

## Docs

- [std.Io.net](https://ziglang.org/documentation/0.17.1/std/#std.Io.net)
- [std.Io.net.IpAddress](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress)
- [std.Io.net.IpAddress.format](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress.format)
- [std.Io.net.Ip4Address](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip4Address)
- [std.Io.net.Ip4Address.parse](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip4Address.parse)
- [std.Io.net.Ip4Address.fromAny](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip4Address.fromAny)
- [std.Io.net.Ip6Address](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip6Address)
- [std.Io.net.Ip6Address.parse](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip6Address.parse)
- [std.Io.net.Ip6Address.Unresolved](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip6Address.Unresolved)
- [std.mem.readInt](https://ziglang.org/documentation/0.17.1/std/#std.mem.readInt)
- [std.mem.writeInt](https://ziglang.org/documentation/0.17.1/std/#std.mem.writeInt)
- [std.mem.count](https://ziglang.org/documentation/0.17.1/std/#std.mem.count)
- [std.mem.findScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.findScalar)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)

## Done When

- `zig build test -Dmodule=17 -Dtask=05` passes.
