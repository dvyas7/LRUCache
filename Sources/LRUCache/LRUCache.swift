// The Swift Programming Language
// https://docs.swift.org/swift-book


import Foundation

public protocol Caching {
    associatedtype K: Hashable
    associatedtype V
    
    var capacity: Int { get }
    var size: Int { get }
    
    subscript(_ key: K) -> V? { get set }
}

private final class Node<K: Hashable, V> {
    let key: K
    var value: V?
    var next: Node?
    var prev: Node?
    
    init(key: K, value: V) {
        self.key = key
        self.value = value
    }
}

public final class LRUCache<K: Hashable, V>: @unchecked Sendable, Caching {
    
    private var dict: [K: Node<K, V>] = [:]
    private var head: Node<K, V>?
    private var tail: Node<K, V>?
    private let lock = NSLock()
    public private(set) var capacity: Int
    
    public var size: Int {
        lock.lock(); defer { lock.unlock() }
        return dict.count
    }
    
    public init(capacity: Int) {
        precondition(capacity > 0)
        self.capacity = capacity
    }
    
    public subscript(key: K) -> V? {
        get {
            lock.lock(); defer { lock.unlock() }
            return self.get(forKey: key)
        }
        set {
            lock.lock(); defer { lock.unlock() }
            guard let value = newValue else {
                self.removeKeyFromCache(key) // Cache[key] = nil called, remove the key-value from Cache
                return
            }
            self.set(value: value, forKey: key)
        }
    }
    
    /// Helpers - Private Methods
    private func get(forKey key: K) -> V? {
        guard let node = dict[key] else {
            return nil
        }
        self.moveToTheFront(node)
        return node.value
    }
    
    private func set(value: V, forKey key: K) {
        // Check if the key already exits.
        // If it does then move at the front
        if let node = dict[key] {
            node.value = value
            self.moveToTheFront(node)
            return
        }
        
        // Key does not exist. Check for Capacity.
        // If Cache is at Capacity, then evict (remove tail)
        if dict.count == capacity {
            self.triggerCacheEviction()
        }
        
        // Create node and add to the front.
        let node = Node(key: key, value: value)
        self.resetHead(with: node)
        
        // Finally, add key to the dictionary
        dict[key] = node
    }
    
    private func triggerCacheEviction() {
        // This could be capacity-forced eviction due to cache being full.
        // Detach the tail node and remove the key from the dict.
        if let node = tail {
            self.detach(node: node)
            dict[node.key] = nil
            return
        }
    }
    
    private func removeKeyFromCache(_ key: K) {
        // Key was passed in. This means the key is getting removed.
        // Detach the corresponding node and remove the key from dict.
        if let node = dict[key] {
            self.detach(node: node)
            dict[key] = nil
            return
        }
    }
    
    private func moveToTheFront(_ node: Node<K, V>) {
        if node === head { return }
        self.detach(node: node)
        self.resetHead(with: node)
    }
    
    private func detach(node: Node<K, V>) {
        // Reseat endpoint first, while
        // node's links are intact
        if node === head { head = node.next }
        if node === tail { tail = node.prev }
        
        // Re-link node's neighbours
        node.next?.prev = node.prev
        node.prev?.next = node.next
        
        // De-link node itself from neighbours
        node.next = nil; node.prev = nil
    }
    
    private func resetHead(with node: Node<K, V>) {
        guard head != nil else {
            head = node; tail = node
            return
        }
        node.prev = nil
        head?.prev = node
        node.next = head
        head = node
    }
    
    /// Helpers - Public
    ///
    public func printCacheList() {
        lock.lock(); defer { lock.unlock() }
        
        var current = head
        while current != nil {
            defer { current = current?.next }
            if current !== head {
                print(" -> ", terminator: "")
            }
            if let key = current?.key, let value = current?.value {
                print("[\(key) : \(value)]", terminator: "")
            }
        }
        print()
    }
}
