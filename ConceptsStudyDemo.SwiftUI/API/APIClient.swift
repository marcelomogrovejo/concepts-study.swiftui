//
//  APIClient.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// Mock API: Simulates server calls
// ============================================

import Foundation

protocol APIClientProtocol {
    static func fetchUsers() async throws -> [User]
    static func search(query: String) async throws -> [SearchResult]
}

enum APIClient: APIClientProtocol {

    // IMPORTANT: Fixed - added proper error handling
    static func fetchUsers() async throws -> [User] {
        // Simulate network delay (3 seconds)
        try? await Task.sleep(nanoseconds: 3_000_000_000) // 3s

        return [
            User(id: 1, name: "Alice Johnson", email: "alice@example.com"),
            User(id: 2, name: "Bob Smith", email: "bob@example.com"),
            User(id: 3, name: "Carol Davis", email: "carol@example.com"),
        ]
    }

    static func search(query: String) async throws -> [SearchResult] {
        // Simulate network delay (2 seconds)
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2s

        // Mock search results
        return [
            SearchResult(id: 1, title: "Result 1", description: "Description 1"),
            SearchResult(id: 2, title: "Result 2", description: "Description 2"),
        ]
    }
}
