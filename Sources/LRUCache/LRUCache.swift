// The Swift Programming Language
// https://docs.swift.org/swift-book


import Foundation

public protocol Caching {
    associatedtype K: Hashable
    associatedtype V
    
    func get(forKey: K) -> V?
    func set(value: V, forKey: K)
    var capacity: Int { get }
    var size: Int { get }
}

private final class Node<K: Hashable, V> {
    let key: K
    var value: V
    var next: Node?
    var prev: Node?
    
    init(key: K, value: V) {
        self.key = key
        self.value = value
    }
}

public final class LRUCache<K: Hashable, V>: @unchecked Sendable, Caching { // Added `public` after review
    private var dict: [K: Node<K, V>] = [:]
    private var head: Node<K, V>?
    private var tail: Node<K, V>?
    private let lock = NSLock()
    public private(set) var capacity: Int // Added `public` after review
    
    public init(capacity: Int) {
        precondition(capacity > 0) // Added after review
        self.capacity = capacity
    }
    
    public var size: Int { // Added `public` after review
        lock.lock(); defer { lock.unlock() } // Added Lock after review
        return dict.count
    }
    
    public func get(forKey key: K) -> V? { // Added `public` after review
        lock.lock(); defer { lock.unlock() }
        guard let node = dict[key] else { return nil }
        self.moveToTheFront(node)
        return node.value
    }
    
    public func set(value: V, forKey key: K) { // Added `public` after review
        lock.lock(); defer { lock.unlock() }
        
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
            if let removedNode = self.removeFromBack() {
                dict[removedNode.key] = nil
            }
        }
        
        // Create node and add to the front.
        let node = Node(key: key, value: value)
        self.updateHead(with: node)
        
        // Finally, add key to the dictionary
        dict[key] = node
    }
    
    /// Helpers - Private
    private func moveToTheFront(_ node: Node<K, V>) {
        if node === head { return }
        if node === tail { tail = tail?.prev } // Added after review
        
        node.next?.prev = node.prev
        node.prev?.next = node.next
        
        self.updateHead(with: node)
    }
    
    private func removeFromBack() -> Node<K, V>? {
        var nodeToRemove: Node<K, V>? = nil
        guard head !== tail else {
            nodeToRemove = head   // Added after review
            head = nil; tail = nil
            return nodeToRemove
        }
        
        nodeToRemove = tail
        tail = tail?.prev
        tail?.next = nil
        
        if let key = nodeToRemove?.key, let value = nodeToRemove?.value {
            print("Evicting : [\(key) : \(value)]")
            self.printCacheList()
        }
        return nodeToRemove
    }
    
    private func updateHead(with node: Node<K, V>) {
        guard head != nil else {
            head = node; tail = node
            return
        }
        node.prev = nil
        head?.prev = node
        node.next = head
        head = node // Added after review
    }
    
    /// Helpers - Public
    ///
    public func printCacheList() {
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
        print() // Added from review. This forces a new line
    }
}
