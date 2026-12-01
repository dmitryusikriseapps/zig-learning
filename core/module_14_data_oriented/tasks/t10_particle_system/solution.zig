const std = @import("std");

/// Per-particle options packed into one byte.
pub const Flags = packed struct(u8) {
    frozen: bool = false,
    bounce: bool = false,
    glow: bool = false,
    padding: u5 = 0,
};

/// Identifies a particle: its slot index and the slot's generation when the particle was spawned.
pub const Handle = packed struct(u32) {
    index: u16,
    generation: u16,
};

/// One particle; stored field by field in `System.particles`.
pub const Particle = struct {
    x: f32,
    y: f32,
    vx: f32,
    vy: f32,
    flags: Flags = .{},
};

/// Number of particles moved together as one vector by `System.step`.
pub const lanes = 8;

/// The number of slots a `System` can hold.
pub const max_particles = 1 << 16;

/// Particles stored densely as a struct of arrays and addressed through generational handles. `.{}` is empty.
pub const System = struct {
    /// Live particles, densely packed.
    particles: std.MultiArrayList(Particle) = .empty,
    /// The slot index of each particle, in the same order as `particles`.
    owners: std.ArrayList(u16) = .empty,
    /// One entry per slot ever used.
    slots: std.ArrayList(Slot) = .empty,
    /// Indices of dead slots.
    free: std.ArrayList(u16) = .empty,

    pub const Error = std.mem.Allocator.Error || error{TooManyParticles};

    /// Where the particle of a slot lives, and the slot's generation.
    pub const Slot = struct {
        dense: u32,
        generation: u16,
        alive: bool,
    };

    /// Frees all memory of the system.
    pub fn deinit(self: *System, gpa: std.mem.Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Adds `particle` and returns its handle.
    pub fn spawn(self: *System, gpa: std.mem.Allocator, particle: Particle) Error!Handle {
        _ = self;
        _ = gpa;
        _ = particle;
        @panic("TODO");
    }

    /// Returns whether `handle` refers to a live particle.
    pub fn contains(self: *const System, handle: Handle) bool {
        _ = self;
        _ = handle;
        @panic("TODO");
    }

    /// Returns a copy of the particle of `handle`, or `null` when the handle is stale.
    pub fn get(self: *const System, handle: Handle) ?Particle {
        _ = self;
        _ = handle;
        @panic("TODO");
    }

    /// Removes the particle of `handle`. Returns `false` and changes nothing when the handle is stale.
    pub fn despawn(self: *System, handle: Handle) bool {
        _ = self;
        _ = handle;
        @panic("TODO");
    }

    /// Returns the number of live particles.
    pub fn count(self: *const System) usize {
        _ = self;
        @panic("TODO");
    }

    /// Moves every particle that is not frozen by its velocity times `dt`, then applies the area bounds.
    pub fn step(self: *System, dt: f32, width: f32, height: f32) void {
        _ = self;
        _ = dt;
        _ = width;
        _ = height;
        @panic("TODO");
    }

    /// Returns the number of particles whose flags include every flag set in `mask`.
    pub fn countWithFlags(self: *const System, mask: Flags) usize {
        _ = self;
        _ = mask;
        @panic("TODO");
    }

    /// Returns the average position of all particles, or `null` when there are none.
    pub fn centroid(self: *const System) ?[2]f32 {
        _ = self;
        @panic("TODO");
    }
};
