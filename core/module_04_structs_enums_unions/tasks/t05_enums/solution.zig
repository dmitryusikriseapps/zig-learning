/// A compass direction.
pub const Direction = enum(u2) {
    north,
    east,
    south,
    west,

    /// Returns the direction 90 degrees clockwise.
    pub fn turnRight(self: Direction) Direction {
        _ = self;
        @panic("TODO");
    }

    /// Returns the direction 90 degrees counter-clockwise.
    pub fn turnLeft(self: Direction) Direction {
        _ = self;
        @panic("TODO");
    }

    /// Returns the direction 180 degrees away.
    pub fn opposite(self: Direction) Direction {
        _ = self;
        @panic("TODO");
    }

    /// Returns the heading of the direction in degrees.
    pub fn degrees(self: Direction) u16 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the direction for `angle` modulo `360`, or `null` when that is not a multiple of `90`.
    pub fn fromDegrees(angle: u16) ?Direction {
        _ = angle;
        @panic("TODO");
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
    _ = start;
    _ = turns;
    @panic("TODO");
}
