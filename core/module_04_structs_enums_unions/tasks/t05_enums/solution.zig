/// A compass direction.
pub const Direction = enum(u2) {
    north,
    east,
    south,
    west,

    /// Returns the direction 90 degrees clockwise.
    pub fn turnRight(self: Direction) Direction {
        return switch (self) {
            .north => .east,
            .east => .south,
            .south => .west,
            .west => .north,
        };
    }

    /// Returns the direction 90 degrees counter-clockwise.
    pub fn turnLeft(self: Direction) Direction {
        return switch (self) {
            .north => .west,
            .east => .north,
            .south => .east,
            .west => .south,
        };
    }

    /// Returns the direction 180 degrees away.
    pub fn opposite(self: Direction) Direction {
        return switch (self) {
            .north => .south,
            .east => .west,
            .south => .north,
            .west => .east,
        };
    }

    /// Returns the heading of the direction in degrees.
    pub fn degrees(self: Direction) u16 {
        return switch (self) {
            .north => 0,
            .east => 90,
            .south => 180,
            .west => 270,
        };
    }

    /// Returns the direction for `angle` modulo `360`, or `null` when that is not a multiple of `90`.
    pub fn fromDegrees(angle: u16) ?Direction {
        return switch (angle % 360) {
            0 => .north,
            90 => .east,
            180 => .south,
            270 => .west,
            else => null,
        };
    }
};

/// A change of direction.
pub const Turn = enum {
    left,
    right,
    back,
};

/// Applies every turn in order to `start` and returns the final direction.
pub fn navigate(start: Direction, turns: []const Turn) Direction {
    var current = start;

    for (turns) |turn| {
        current = switch (turn) {
            .left => current.turnLeft(),
            .right => current.turnRight(),
            .back => current.opposite(),
        };
    }

    return current;
}
