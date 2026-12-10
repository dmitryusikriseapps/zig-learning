const std = @import("std");
const solution = @import("solution.zig");

const net = std.Io.net;

fn ip4(a: u8, b: u8, c: u8, d: u8, port: u16) net.IpAddress {
    return .{ .ip4 = .{ .bytes = .{ a, b, c, d }, .port = port } };
}

fn ip6(text: []const u8, port: u16) net.IpAddress {
    return .{ .ip6 = net.Ip6Address.parse(text, port) catch unreachable };
}

fn expectEndpoint(expected: []const u8, text: []const u8, default_port: u16) !void {
    const addr = try solution.parseEndpoint(text, default_port);
    try std.testing.expectFmt(expected, "{f}", .{addr});
}

fn expectHost(expected: []const u8, addr: net.IpAddress) !void {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeHost(&w, addr);
    try std.testing.expectEqualStrings(expected, w.buffered());
}

fn expectScope(expected: solution.Scope, text: []const u8) !void {
    const addr = net.IpAddress.parse(text, 80) catch unreachable;
    std.testing.expectEqual(expected, solution.classify(addr)) catch |err| {
        std.debug.print("address: {s}\n", .{text});
        return err;
    };
}

test "parseEndpoint reads IPv4 with and without a port" {
    try expectEndpoint("192.168.1.20:8080", "192.168.1.20:8080", 80);
    try expectEndpoint("10.0.0.1:80", "10.0.0.1", 80);
    try expectEndpoint("0.0.0.0:0", "0.0.0.0:0", 9);
    try expectEndpoint("255.255.255.255:65535", "255.255.255.255:65535", 1);
    const addr = try solution.parseEndpoint("127.0.0.1:443", 0);
    try std.testing.expect(addr == .ip4);
    try std.testing.expectEqual([4]u8{ 127, 0, 0, 1 }, addr.ip4.bytes);
    try std.testing.expectEqual(@as(u16, 443), addr.getPort());
}

test "parseEndpoint reads IPv6 with brackets and bare" {
    try expectEndpoint("[::1]:8080", "[::1]:8080", 80);
    try expectEndpoint("[::1]:80", "[::1]", 80);
    try expectEndpoint("[::1]:80", "::1", 80);
    try expectEndpoint("[2001:db8::1]:443", "2001:0db8:0000:0000:0000:0000:0000:0001", 443);
    try expectEndpoint("[fe80::1:2]:7", "[FE80::1:2]:7", 1);
    try expectEndpoint("[::ffff:192.0.2.1]:53", "[::ffff:192.0.2.1]:53", 1);
    try expectEndpoint("[::]:0", "[::]:0", 5);
    const addr = try solution.parseEndpoint("[::1]:9", 0);
    try std.testing.expect(addr == .ip6);
    try std.testing.expect(addr.eql(&ip6("::1", 9)));
}

test "parseEndpoint rejects malformed addresses" {
    const bad = [_][]const u8{ "", "1.2.3", "1.2.3.4.5", "256.0.0.1", "01.2.3.4", "1.2.3.4x", "localhost", "[::1", "::1]", "[::1]80", "[1.2.3.4]:80", "[]", "fe80::1%lo0", "1:2:3:4:5:6:7:8:9", ":80" };
    for (bad) |text| {
        std.testing.expectError(error.InvalidAddress, solution.parseEndpoint(text, 80)) catch |err| {
            std.debug.print("input: \"{s}\"\n", .{text});
            return err;
        };
    }
}

test "parseEndpoint rejects malformed ports" {
    const bad = [_][]const u8{ "1.2.3.4:", "1.2.3.4:65536", "1.2.3.4:-1", "1.2.3.4:+80", "1.2.3.4:8_0", "1.2.3.4: 80", "1.2.3.4:80 ", "[::1]:", "[::1]:99999", "[::1]:http" };
    for (bad) |text| {
        std.testing.expectError(error.InvalidPort, solution.parseEndpoint(text, 80)) catch |err| {
            std.debug.print("input: \"{s}\"\n", .{text});
            return err;
        };
    }
}

test "writeHost writes addresses without ports" {
    try expectHost("127.0.0.1", ip4(127, 0, 0, 1, 80));
    try expectHost("0.0.0.0", ip4(0, 0, 0, 0, 0));
    try expectHost("::1", ip6("::1", 80));
    try expectHost("::", ip6("::", 80));
    try expectHost("2001:db8::8a2e:370:7334", ip6("2001:0db8:0000:0000:0000:8a2e:0370:7334", 1));
    try expectHost("::ffff:10.1.2.3", ip6("::ffff:10.1.2.3", 1));
    try expectHost("1:0:2::3", ip6("1:0:2:0:0:0:0:3", 1));
}

test "writeHost reports a full writer" {
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeHost(&w, ip4(10, 0, 0, 1, 1)));
    w = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeHost(&w, ip6("2001:db8::1", 1)));
}

test "classify recognizes IPv4 ranges" {
    try expectScope(.unspecified, "0.0.0.0");
    try expectScope(.global, "0.0.0.1");
    try expectScope(.loopback, "127.0.0.1");
    try expectScope(.loopback, "127.255.0.9");
    try expectScope(.private, "10.0.0.1");
    try expectScope(.private, "10.255.255.255");
    try expectScope(.private, "172.16.0.1");
    try expectScope(.private, "172.31.255.255");
    try expectScope(.global, "172.15.255.255");
    try expectScope(.global, "172.32.0.0");
    try expectScope(.private, "192.168.0.1");
    try expectScope(.global, "192.169.0.1");
    try expectScope(.link_local, "169.254.10.20");
    try expectScope(.global, "169.255.0.1");
    try expectScope(.multicast, "224.0.0.1");
    try expectScope(.multicast, "239.255.255.250");
    try expectScope(.global, "240.0.0.1");
    try expectScope(.global, "8.8.8.8");
    try expectScope(.global, "11.0.0.1");
}

test "classify recognizes IPv6 ranges" {
    try expectScope(.unspecified, "::");
    try expectScope(.loopback, "::1");
    try expectScope(.global, "::2");
    try expectScope(.global, "0:0:0:1::1");
    try expectScope(.global, "1::1");
    try expectScope(.private, "fc00::1");
    try expectScope(.private, "fdab:cdef::1");
    try expectScope(.global, "fe00::1");
    try expectScope(.link_local, "fe80::1");
    try expectScope(.link_local, "febf::1");
    try expectScope(.global, "fec0::1");
    try expectScope(.multicast, "ff02::1");
    try expectScope(.global, "2001:4860::8888");
}

test "classify treats IPv4-mapped IPv6 as IPv4" {
    try expectScope(.loopback, "::ffff:127.0.0.1");
    try expectScope(.private, "::ffff:192.168.1.1");
    try expectScope(.unspecified, "::ffff:0.0.0.0");
    try expectScope(.global, "::ffff:1.1.1.1");
    try expectScope(.global, "::fffe:127.0.0.1");
}

test "Subnet.parse clears host bits" {
    const a = try solution.Subnet.parse("10.1.2.3/8");
    try std.testing.expectEqual(@as(u8, 8), a.prefix_len);
    try std.testing.expect(a.network.eql(&ip4(10, 0, 0, 0, 0)));
    try std.testing.expectFmt("10.0.0.0/8", "{f}", .{a});
    try std.testing.expectFmt("172.16.0.0/12", "{f}", .{try solution.Subnet.parse("172.31.200.1/12")});
    try std.testing.expectFmt("192.168.1.77/32", "{f}", .{try solution.Subnet.parse("192.168.1.77/32")});
    try std.testing.expectFmt("0.0.0.0/0", "{f}", .{try solution.Subnet.parse("203.0.113.9/0")});
    try std.testing.expectFmt("fe80::/10", "{f}", .{try solution.Subnet.parse("fe80::1234/10")});
    try std.testing.expectFmt("2001:db8::/32", "{f}", .{try solution.Subnet.parse("2001:db8:ffff::1/32")});
    try std.testing.expectFmt("::/0", "{f}", .{try solution.Subnet.parse("ffff::1/0")});
    try std.testing.expectFmt("::1/128", "{f}", .{try solution.Subnet.parse("::1/128")});
    try std.testing.expectFmt("2001:db8::80/121", "{f}", .{try solution.Subnet.parse("2001:db8::ff/121")});
}

test "Subnet.parse rejects bad input" {
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("10.0.0.0"));
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("10.0.0.0/"));
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("10.0.0.0/33"));
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("10.0.0.0/256"));
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("10.0.0.0/+8"));
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("10.0.0.0/8a"));
    try std.testing.expectError(error.InvalidPrefix, solution.Subnet.parse("::/129"));
    try std.testing.expectError(error.InvalidAddress, solution.Subnet.parse("10.0.0/8"));
    try std.testing.expectError(error.InvalidAddress, solution.Subnet.parse("/8"));
    try std.testing.expectError(error.InvalidAddress, solution.Subnet.parse("[::1]/8"));
    try std.testing.expectError(error.InvalidAddress, solution.Subnet.parse("10.0.0.0:80/8"));
}

test "Subnet.contains matches prefixes" {
    const ten = try solution.Subnet.parse("10.0.0.0/8");
    try std.testing.expect(ten.contains(ip4(10, 200, 3, 4, 8080)));
    try std.testing.expect(!ten.contains(ip4(11, 0, 0, 0, 0)));
    try std.testing.expect(!ten.contains(ip6("::ffff:10.0.0.1", 0)));
    const narrow = try solution.Subnet.parse("192.168.1.128/25");
    try std.testing.expect(narrow.contains(ip4(192, 168, 1, 200, 1)));
    try std.testing.expect(!narrow.contains(ip4(192, 168, 1, 127, 1)));
    const host = try solution.Subnet.parse("1.2.3.4/32");
    try std.testing.expect(host.contains(ip4(1, 2, 3, 4, 5)));
    try std.testing.expect(!host.contains(ip4(1, 2, 3, 5, 5)));
    const everything = try solution.Subnet.parse("0.0.0.0/0");
    try std.testing.expect(everything.contains(ip4(255, 255, 255, 255, 1)));
    try std.testing.expect(!everything.contains(ip6("::", 1)));
    const link = try solution.Subnet.parse("fe80::/10");
    try std.testing.expect(link.contains(ip6("febf:ffff::1", 1)));
    try std.testing.expect(!link.contains(ip6("fec0::1", 1)));
    try std.testing.expect(!link.contains(ip4(254, 128, 0, 0, 1)));
    const v6_host = try solution.Subnet.parse("2001:db8::1/128");
    try std.testing.expect(v6_host.contains(ip6("2001:db8::1", 9)));
    try std.testing.expect(!v6_host.contains(ip6("2001:db8::2", 9)));
    const all6 = try solution.Subnet.parse("::/0");
    try std.testing.expect(all6.contains(ip6("ffff::", 1)));
}

test "Subnet.format reports a full writer" {
    var buffer: [9]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, w.print("{f}", .{try solution.Subnet.parse("10.0.0.0/8")}));
}
