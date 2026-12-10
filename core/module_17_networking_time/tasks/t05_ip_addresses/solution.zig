const std = @import("std");
const net = std.Io.net;
const Writer = std.Io.Writer;

pub const ParseError = error{ InvalidAddress, InvalidPort };

/// Parses `ipv4`, `ipv4:port`, bare `ipv6`, `[ipv6]` or `[ipv6]:port`.
pub fn parseEndpoint(text: []const u8, default_port: u16) ParseError!net.IpAddress {
    _ = text;
    _ = default_port;
    @panic("TODO");
}

/// Writes the address without its port: dotted IPv4 or compressed IPv6.
pub fn writeHost(w: *Writer, addr: net.IpAddress) Writer.Error!void {
    _ = w;
    _ = addr;
    @panic("TODO");
}

/// The range an address belongs to.
pub const Scope = enum { unspecified, loopback, private, link_local, multicast, global };

/// Returns the range of `addr`; IPv4-mapped IPv6 addresses are classified as IPv4.
pub fn classify(addr: net.IpAddress) Scope {
    _ = addr;
    @panic("TODO");
}

/// A network given in CIDR notation, such as `10.0.0.0/8`.
pub const Subnet = struct {
    network: net.IpAddress,
    prefix_len: u8,

    pub const ParseError = error{ InvalidAddress, InvalidPrefix };

    /// Parses `<address>/<prefix length>` and clears the host bits of the address.
    pub fn parse(text: []const u8) Subnet.ParseError!Subnet {
        _ = text;
        @panic("TODO");
    }

    /// Returns whether `addr` has the same family and the same first `prefix_len` bits; ports are ignored.
    pub fn contains(self: Subnet, addr: net.IpAddress) bool {
        _ = self;
        _ = addr;
        @panic("TODO");
    }

    /// Writes `<host>/<prefix length>`.
    pub fn format(self: Subnet, w: *Writer) Writer.Error!void {
        _ = self;
        _ = w;
        @panic("TODO");
    }
};
