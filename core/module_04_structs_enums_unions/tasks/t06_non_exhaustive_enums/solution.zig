/// An HTTP status code; codes without a name are represented by `_`.
pub const StatusCode = enum(u16) {
    ok = 200,
    created = 201,
    no_content = 204,
    moved_permanently = 301,
    found = 302,
    not_modified = 304,
    bad_request = 400,
    unauthorized = 401,
    forbidden = 403,
    not_found = 404,
    too_many_requests = 429,
    internal_server_error = 500,
    bad_gateway = 502,
    service_unavailable = 503,
    gateway_timeout = 504,
    _,

    /// The range a status code belongs to.
    pub const Class = enum {
        informational,
        success,
        redirection,
        client_error,
        server_error,
        invalid,
    };

    /// Returns the status for `value`, named or not.
    pub fn fromCode(value: u16) StatusCode {
        _ = value;
        @panic("TODO");
    }

    /// Returns the numeric code.
    pub fn code(self: StatusCode) u16 {
        _ = self;
        @panic("TODO");
    }

    /// Returns whether `self` is one of the named tags.
    pub fn isKnown(self: StatusCode) bool {
        _ = self;
        @panic("TODO");
    }

    /// Returns the class of the numeric code.
    pub fn class(self: StatusCode) Class {
        _ = self;
        @panic("TODO");
    }

    /// Returns whether the class is `client_error` or `server_error`.
    pub fn isError(self: StatusCode) bool {
        _ = self;
        @panic("TODO");
    }

    /// Returns `true` only for `too_many_requests`, `service_unavailable` and `gateway_timeout`.
    pub fn isRetryable(self: StatusCode) bool {
        _ = self;
        @panic("TODO");
    }
};
