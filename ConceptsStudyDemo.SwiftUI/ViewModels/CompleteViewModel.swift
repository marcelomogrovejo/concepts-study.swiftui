//
//  CompleteViewModel.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// COMPLETE EXAMPLE: All concepts together
// ============================================

import Foundation
import Combine

@MainActor
final class CompleteViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var error: String?

    private let cache = UserCache()  // 🔒 Actor for safe state

    private var fetchTask: Task<Void, Never>?
    private var apiClientType: APIClientProtocol.Type

    init(apiClientType: any APIClientProtocol.Type = APIClient.self) {
        self.apiClientType = apiClientType
    }

    // Main async function
    func loadUsers() async {
        // Cancel previous if running
        fetchTask?.cancel()

        fetchTask = Task<Void, Never> {
            isLoading = true
            error = nil

            do {
                // 1. Try actor cache first
                let cachedUsers = await cache.getAllUsers()
                if !cachedUsers.isEmpty {
                    self.users = cachedUsers
                    self.isLoading = false
                    return
                }

                // 2. Fetch from API (background thread)
                let rawUsers = try await self.apiClientType.fetchUsers()

                let processed = self.parseAndFilterUsers(rawUsers)

                // 3. Save to actor cache
                await cache.saveUsers(processed)

                // 4. Update UI (MainActor - main thread)
                self.users = processed
                self.isLoading = false

            } catch is CancellationError {
                self.isLoading = false
                self.error = "Load cancelled"
                print("Load cancelled")

            } catch {
                self.error = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func cancelLoad() {
        fetchTask?.cancel()
    }

    // IMPORTANT: Heavy work - doesn't need main thread
    // Because it's nonisolated, it can run in background
    nonisolated private func parseAndFilterUsers(_ users: [User]) -> [User] {
        // Simulate heavy computation (parsing, filtering, sorting)
        // This doesn't access any @Published properties
        // So it can run off the main thread!
        return users.filter { !$0.name.isEmpty }
    }
}
