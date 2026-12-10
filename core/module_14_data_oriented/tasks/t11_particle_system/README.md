# T11: Particle System

## Description

Build a particle system that keeps live particles densely packed as a struct of arrays, addresses
them through generational handles, stores options as packed flags, and moves them with vector math.

## Requirements

- `Flags` is `packed struct(u8)` with the fields `frozen: bool = false`, `bounce: bool = false`,
  `glow: bool = false`, `padding: u5 = 0` in this order.
- `Handle` is `packed struct(u32)` with the fields `index: u16` and `generation: u16`.
- `Particle` is a struct with the fields `x: f32`, `y: f32`, `vx: f32`, `vy: f32`,
  `flags: Flags = .{}`.
- `lanes` is `8`, and `max_particles` is `65536`, the number of slot indices a `u16` can hold.
- `System` is a struct with these fields, so `.{}` is an empty system:
  - `particles: std.MultiArrayList(Particle) = .empty` holds the live particles with no gaps.
  - `owners: std.ArrayList(u16) = .empty` holds the slot index of each particle, in the same order.
  - `slots: std.ArrayList(Slot) = .empty`, where `Slot` is the public struct
    `{ dense: u32, generation: u16, alive: bool }` and `dense` is the particle's index in
    `particles`.
  - `free: std.ArrayList(u16) = .empty` holds the indices of dead slots.
- `Error` is `std.mem.Allocator.Error || error{TooManyParticles}`.
- `deinit(self: *System, gpa: std.mem.Allocator) void` frees all memory.
- `spawn(self: *System, gpa: std.mem.Allocator, particle: Particle) Error!Handle` appends `particle`
  to `particles` and returns its handle:
  - It reuses the most recently freed slot with that slot's current generation, otherwise it adds a
    slot with generation `0`.
  - It returns `error.TooManyParticles` when all `max_particles` slots are alive.
  - On any error the system is unchanged.
- `contains(self: *const System, handle: Handle) bool` returns whether the slot exists, is alive,
  and has generation `handle.generation`. `get(self: *const System, handle: Handle) ?Particle`
  returns a copy of the particle, or `null` for a stale handle.
- `despawn(self: *System, handle: Handle) bool` removes the particle and returns `true`:
  - It swaps the last particle into the gap and updates the moved particle's slot, so all other
    handles stay valid.
  - It marks the slot dead, adds `1` to its generation (wrapping), and records the index as free.
  - A stale handle returns `false` and changes nothing.
  - It never allocates.
- `count(self: *const System) usize` returns the number of live particles.
- `step(self: *System, dt: f32, width: f32, height: f32) void` updates the particles:
  - First, every particle that is not `frozen` moves: `x += vx * dt`, `y += vy * dt`. The `x` and
    `y` columns are updated in chunks of `lanes` as `@Vector(lanes, f32)`, with `@select` keeping
    frozen particles in place, and the tail one by one.
  - Then, every particle that is not `frozen` and lies outside the area `0...width` by `0...height`
    (the edges are inside) is handled. With `bounce`, each axis that is out of range is set to the
    crossed edge and its velocity is negated. Without `bounce`, the particle is despawned.
  - Frozen particles are never moved, bounced or despawned.
- `countWithFlags(self: *const System, mask: Flags) usize` returns the number of particles whose
  flags include every flag set in `mask`, comparing the flags as `u8` values. An empty mask counts
  every particle.
- `centroid(self: *const System) ?[2]f32` returns the average `x` and `y` of all particles, or
  `null` when there are none.
- `spawn` and `despawn` use `std.debug.assert` to check that a reused slot is dead and that `owners`
  and `particles` have the same length.

## Docs

- [std.MultiArrayList](https://ziglang.org/documentation/0.17.1/std/#std.MultiArrayList)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [Vectors](https://ziglang.org/documentation/0.17.1/#Vectors)
- [@select](https://ziglang.org/documentation/0.17.1/#select)
- [@splat](https://ziglang.org/documentation/0.17.1/#splat)
- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [std.debug.assert](https://ziglang.org/documentation/0.17.1/std/#std.debug.assert)
- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)

## Done When

- `zig build test -Dmodule=14 -Dtask=11` passes.
