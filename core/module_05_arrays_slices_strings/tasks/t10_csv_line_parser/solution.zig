/// Errors returned by `parseLine`.
pub const ParseError = error{ UnterminatedQuote, InvalidQuote, TooManyFields, NoSpaceLeft };

/// Splits `line` into fields stored in `storage` and returns `fields[0..count]`.
pub fn parseLine(line: []const u8, storage: []u8, fields: [][]const u8) ParseError![]const []const u8 {
    _ = line;
    _ = storage;
    _ = fields;
    @panic("TODO");
}

/// Returns the index of the first header entry equal to `name`, ignoring surrounding whitespace and ASCII case.
pub fn findColumn(header: []const []const u8, name: []const u8) ?usize {
    _ = header;
    _ = name;
    @panic("TODO");
}

/// Writes `fields` as one CSV line into `out` and returns the written part.
pub fn writeLine(fields: []const []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    _ = fields;
    _ = out;
    @panic("TODO");
}
