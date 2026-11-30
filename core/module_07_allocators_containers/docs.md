# Module 07: Allocators and Containers

## Read Before

- [Memory](https://ziglang.org/documentation/0.17.1/#Memory)
- [Choosing an Allocator](https://ziglang.org/documentation/0.17.1/#Choosing-an-Allocator)
- [Where are the bytes?](https://ziglang.org/documentation/0.17.1/#Where-are-the-bytes)
- [Heap Allocation Failure](https://ziglang.org/documentation/0.17.1/#Heap-Allocation-Failure)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [Report Memory Leaks](https://ziglang.org/documentation/0.17.1/#Report-Memory-Leaks)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Reference While Coding

- [std.mem.Allocator](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.HashMap](https://ziglang.org/documentation/0.17.1/std/#std.HashMap)
- [std.HashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.HashMapUnmanaged)
- [std.AutoHashMap](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMap)
- [std.AutoHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMapUnmanaged)
- [std.StringHashMap](https://ziglang.org/documentation/0.17.1/std/#std.StringHashMap)
- [std.StringHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.StringHashMapUnmanaged)
- [std.heap](https://ziglang.org/documentation/0.17.1/std/#std.heap)
- [std.heap.ArenaAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.ArenaAllocator)
- [std.heap.FixedBufferAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.FixedBufferAllocator)
- [std.heap.BufferFirstAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.BufferFirstAllocator)
- [std.heap.SafeAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.SafeAllocator)
- [std.testing.allocator](https://ziglang.org/documentation/0.17.1/std/#std.testing.allocator)
- [std.testing.FailingAllocator](https://ziglang.org/documentation/0.17.1/std/#std.testing.FailingAllocator)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)
