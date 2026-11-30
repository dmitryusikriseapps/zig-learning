const std = @import("std");
const solution = @import("solution.zig");
const StatusCode = solution.StatusCode;

test "fromCode maps named codes" {
    try std.testing.expectEqual(StatusCode.ok, StatusCode.fromCode(200));
    try std.testing.expectEqual(StatusCode.not_found, StatusCode.fromCode(404));
    try std.testing.expectEqual(StatusCode.gateway_timeout, StatusCode.fromCode(504));
}

test "code returns the numeric value" {
    try std.testing.expectEqual(@as(u16, 404), StatusCode.not_found.code());
    try std.testing.expectEqual(@as(u16, 301), StatusCode.moved_permanently.code());
}

test "unnamed codes round-trip" {
    try std.testing.expectEqual(@as(u16, 418), StatusCode.fromCode(418).code());
    try std.testing.expectEqual(@as(u16, 0), StatusCode.fromCode(0).code());
    try std.testing.expectEqual(@as(u16, 65_535), StatusCode.fromCode(65_535).code());
}

test "isKnown accepts named tags" {
    try std.testing.expect(StatusCode.ok.isKnown());
    try std.testing.expect(StatusCode.fromCode(429).isKnown());
}

test "isKnown rejects unnamed codes" {
    try std.testing.expect(!StatusCode.fromCode(418).isKnown());
    try std.testing.expect(!StatusCode.fromCode(100).isKnown());
    try std.testing.expect(!StatusCode.fromCode(0).isKnown());
}

test "class covers every range" {
    try std.testing.expectEqual(StatusCode.Class.informational, StatusCode.fromCode(100).class());
    try std.testing.expectEqual(StatusCode.Class.success, StatusCode.no_content.class());
    try std.testing.expectEqual(StatusCode.Class.redirection, StatusCode.found.class());
    try std.testing.expectEqual(StatusCode.Class.client_error, StatusCode.fromCode(418).class());
    try std.testing.expectEqual(StatusCode.Class.server_error, StatusCode.fromCode(599).class());
}

test "class uses the range bounds" {
    try std.testing.expectEqual(StatusCode.Class.informational, StatusCode.fromCode(199).class());
    try std.testing.expectEqual(StatusCode.Class.success, StatusCode.fromCode(299).class());
    try std.testing.expectEqual(StatusCode.Class.client_error, StatusCode.fromCode(400).class());
}

test "class reports invalid codes" {
    try std.testing.expectEqual(StatusCode.Class.invalid, StatusCode.fromCode(0).class());
    try std.testing.expectEqual(StatusCode.Class.invalid, StatusCode.fromCode(99).class());
    try std.testing.expectEqual(StatusCode.Class.invalid, StatusCode.fromCode(600).class());
    try std.testing.expectEqual(StatusCode.Class.invalid, StatusCode.fromCode(65_535).class());
}

test "isError covers client and server errors" {
    try std.testing.expect(StatusCode.bad_request.isError());
    try std.testing.expect(StatusCode.internal_server_error.isError());
    try std.testing.expect(StatusCode.fromCode(451).isError());
    try std.testing.expect(!StatusCode.ok.isError());
    try std.testing.expect(!StatusCode.not_modified.isError());
    try std.testing.expect(!StatusCode.fromCode(600).isError());
}

test "isRetryable accepts only the three retryable statuses" {
    try std.testing.expect(StatusCode.too_many_requests.isRetryable());
    try std.testing.expect(StatusCode.service_unavailable.isRetryable());
    try std.testing.expect(StatusCode.gateway_timeout.isRetryable());
    try std.testing.expect(!StatusCode.internal_server_error.isRetryable());
    try std.testing.expect(!StatusCode.ok.isRetryable());
    try std.testing.expect(!StatusCode.fromCode(599).isRetryable());
}
