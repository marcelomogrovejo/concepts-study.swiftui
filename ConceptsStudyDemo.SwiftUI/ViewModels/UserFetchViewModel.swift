//
//  UserFetchViewModel.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// MAINACTOR + ACTOR + NONISOLATED example
// ============================================

import Foundation
import Combine

@MainActor
final class UserFetchViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var error: String?

    private let cache = UserCache()  // Actor
    private let apiClientType: APIClientProtocol.Type

    init(apiClientType: any APIClientProtocol.Type = APIClient.self) {
        self.apiClientType = apiClientType
    }

    func fetchUsers() async {
        isLoading = true
        error = nil

        do {
            // Try cache first (actor ensures thread safety)
            let cachedUsers = await cache.getAllUsers()
            if !cachedUsers.isEmpty {
                self.users = cachedUsers
                isLoading = false
                return
            }

            // Fetch from API (background thread automatically)
            let rawUsers = try await self.apiClientType.fetchUsers()

            let processed = self.processUsers(rawUsers)

            // Save to cache (actor)
            for user in processed {
                await cache.saveUser(user)
            }

            // Update UI (MainActor - automatically main thread)
            self.users = processed
            isLoading = false

        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    // IMPORTANT: nonisolated means this runs on background thread
    // It doesn't access @Published properties, only parameters
    nonisolated private func processUsers(_ users: [User]) -> [User] {
        // Simulate heavy computation (filtering, sorting, etc)
        // This doesn't waste the main thread!
        return users
            .filter { !$0.name.isEmpty }
            .sorted { $0.name < $1.name }
    }
}
