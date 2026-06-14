import Testing
@testable import LRUCache

@Test
func example() async throws {
    // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    
    let cache = LRUCache<Int, Int>(capacity: 3)
    
    #expect(cache.get(forKey: 1) == nil)
    
    cache.set(value: 10, forKey: 1)
    cache.set(value: 20, forKey: 1)
    cache.set(value: 30, forKey: 1)
    
    #expect(cache.size == 1)
    #expect(cache.get(forKey: 1) == 30)
    
    
    cache.set(value: 40, forKey: 2)
    cache.set(value: 56, forKey: 3)
    cache.set(value: 6, forKey: 4)
    cache.set(value: 17, forKey: 5)
    cache.printCacheList()
    #expect(cache.size == 3)
    
}

@Test
func testCacheConcurrency() async throws {
    // `nonisolated(unsafe)` opts this binding out of Swift 6 data-race checking
    // so we can deliberately exercise concurrent access. The cache is NOT
    // thread-safe, so this test is intentionally racy.
    let cache = LRUCache<Int, Int>(capacity: 3)
    await withTaskGroup(of: Void.self) { group in
        for i in 0..<5 {
            print("i = \(i)")
            group.addTask {
                cache.set(value: i, forKey: 1)
            }
        }
    }
    // Invariants that hold regardless of write order:
    #expect(cache.size == 1)
    
    let value = cache.get(forKey: 1)
    #expect(value != nil)
    #expect((0..<5).contains(value!))  // some writer's value won, don't care which
}

@Test
func testCacheWorksWithStringTypes() async throws {
    let cache = LRUCache<String, String>(capacity: 3)
    cache.set(value: "one", forKey: "1")
    cache.set(value: "two", forKey: "2")
    cache.set(value: "three", forKey: "3")
    
    #expect(cache.get(forKey: "1") == "one")
    
    cache.set(value: "four", forKey: "4")
    cache.set(value: "six", forKey: "6")
    
    #expect(cache.size == 3)
    #expect(cache.get(forKey: "2") == nil)
    #expect(cache.get(forKey: "3") == nil)
    
}
