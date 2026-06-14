# LRUCache

A thread-safe, generic **Least Recently Used (LRU) cache** written in Swift.

The cache evicts the least-recently-used entry when it grows past its capacity.
Both reads and writes count as "use", so any access promotes an entry to
most-recently-used. All operations are **O(1)**, backed by a dictionary for
lookups and an intrusive doubly-linked list for recency ordering.

## Features

- **Generic** over any `Hashable` key and any value type: `LRUCache<K, V>`.
- **O(1)** `get`, `set`, and remove.
- **Thread-safe** — all public access is serialized with an `NSLock`.
- **Ergonomic subscript API**, mirroring `Dictionary` (assigning `nil` removes a key).
- **Protocol-oriented** — conforms to a small `Caching` protocol.

## Requirements

- Swift 6.2+ (the package builds in the Swift 6 language mode).

## Installation

Add the package to your `Package.swift` dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/<your-username>/LRUCache.git", from: "1.0.0")
]
```

Then add `"LRUCache"` to your target's dependencies.

## Usage

```swift
import LRUCache

// Create a cache that holds at most 3 entries.
let cache = LRUCache<Int, String>(capacity: 3)

// Insert / update via subscript.
cache[1] = "one"
cache[2] = "two"
cache[3] = "three"

// Read. A hit promotes the key to most-recently-used.
print(cache[1])          // Optional("one")  — key 1 is now most-recently-used

// Inserting a 4th key evicts the least-recently-used entry (key 2).
cache[4] = "four"
print(cache[2])          // nil — evicted

// Remove a key explicitly.
cache[1] = nil
print(cache.size)        // 2

// Inspect ordering (most-recently-used first), handy for debugging.
cache.printCacheList()   // [4 : four] -> [3 : three]
```

### API

| Member | Description |
| --- | --- |
| `init(capacity:)` | Creates a cache with a fixed capacity (must be `> 0`). |
| `subscript(key:)` | Get / set a value. Setting `nil` removes the key. Any access marks the key most-recently-used. |
| `capacity` | The maximum number of entries (read-only). |
| `size` | The current number of entries. |
| `printCacheList()` | Prints the entries from most- to least-recently-used. |

## Thread safety

Every public entry point (`subscript`, `size`, `printCacheList`) acquires a
single `NSLock` before touching shared state. Note that in an LRU cache a read
*mutates* the recency order, so reads and writes are both serialized — a
reader-writer lock would not help. For high-concurrency workloads, shard the
cache across multiple instances keyed by `hash(key) % N`.

## Testing

```bash
swift test
```

To check for data races, run the suite under ThreadSanitizer:

```bash
swift test --sanitize=thread
```

## License

MIT
