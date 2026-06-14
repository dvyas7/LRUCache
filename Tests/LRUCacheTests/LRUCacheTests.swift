import Testing
@testable import LRUCache

@Test
func example() async throws {
    // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    
    let cache = LRUCache<Int, Int>(capacity: 3)
    
    #expect(cache[1] == nil)
    
    cache[1] = 10
    cache[1] = 20
    cache[1] = 30
    
    #expect(cache.size == 1)
    #expect(cache[1] == 30)
    
    
    cache[2] = 40
    cache[3] = 56
    cache[4] = 6
    cache[5] = 17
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
                cache[1] = i
            }
        }
    }
    // Invariants that hold regardless of write order:
    #expect(cache.size == 1)
    
    let value = cache[1]
    #expect(value != nil)
    #expect((0..<5).contains(value!))  // some writer's value won, don't care which
}

@Test
func testCacheWorksWithStringTypes() async throws {
    let cache = LRUCache<String, String>(capacity: 3)
    cache["1"] = "one"
    cache["2"] = "two"
    cache["3"] = "three"
    
    #expect(cache["1"] == "one")
    
    cache["4"] = "four"
    cache["6"] = "six"
    
    #expect(cache.size == 3)
    #expect(cache["2"] == nil)
    #expect(cache["3"] == nil)
    
}

@Test("Subscripting Example")
func testUsingCacheBySubscript() async throws {
    let cache = LRUCache<Int, Int>(capacity: 3)
    
    #expect(cache[1] == nil)
    
    cache[1] = 10
    cache[1] = 20
    cache[1] = 30
    
    #expect(cache.size == 1)
    #expect(cache[1] == 30)
    
    
    cache[2] = 40
    cache[3] = 56
    cache[4] = 6
    cache[5] = 17
    cache.printCacheList()
    #expect(cache.size == 3)
}
