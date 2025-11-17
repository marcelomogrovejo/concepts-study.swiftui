//
//  MockAPIClient.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

import Foundation
@testable import ConceptsStudyDemo_SwiftUI

enum MockAPIClient: APIClientProtocol {
    static var mockUsers: [User] = []
    static var mockResults: [SearchResult] = []
    static var shouldThrowError = false
//    static var delay: UInt64 = 0 // NO delay!
    static var delay: UInt64 = 100_000_000
    static var shouldDelay = false  // Control delay separately

    static func fetchUsers() async throws -> [User] {
        if shouldThrowError {
            throw URLError(.networkConnectionLost)
        }

        // Only delay if explicitly requested
        if shouldDelay {
            try await Task.sleep(nanoseconds: delay)
        }

        return mockUsers
    }

    static func search(query: String) async throws -> [SearchResult] {
        if shouldThrowError {
            throw URLError(.networkConnectionLost)
        }

        if shouldDelay {
            try await Task.sleep(nanoseconds: delay)
        }

        return mockResults
    }

    static func reset() {
        mockUsers = []
        mockResults = []
        shouldThrowError = false
        shouldDelay = false
        delay = 0
    }
}
