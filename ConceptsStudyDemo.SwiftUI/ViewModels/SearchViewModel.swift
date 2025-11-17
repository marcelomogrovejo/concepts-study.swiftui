//
//  SearchViewModel.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// TASK CANCELLATION example
// ============================================

import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var results: [SearchResult] = []
    @Published var isSearching = false
    @Published var error: String?

    private var searchTask: Task<Void, Never>?
    private let apiClientType: APIClientProtocol.Type

    // Dependency injection
    init(apiClientType: any APIClientProtocol.Type = APIClient.self) {
        self.apiClientType = apiClientType
    }

    func search(query: String) -> Task<Void, Never> {
        // Cancel previous search if any
        searchTask?.cancel()

        let task = Task<Void, Never> {
            isSearching = true
            error = nil

            do {
                // Debounce: wait 0.3 seconds before searching
                try await Task.sleep(nanoseconds: 300_000_000) // 0.3s

                // Check if cancelled (cooperative cancellation)
                try Task.checkCancellation()

                let searchResults = try await self.apiClientType.search(query: query)

                // Check if cancelled before updating UI
                try Task.checkCancellation()

                // Update UI (on main thread because of @MainActor)
                self.results = searchResults
                isSearching = false

            } catch is CancellationError {
                // User cancelled (typed again or navigated away)
                print("Search cancelled for query: \(query)")
                isSearching = false
                // Don't update error, just stop
            } catch {
                self.error = error.localizedDescription
                isSearching = false
            }
        }
        searchTask = task
        return task
    }

    func cancelSearch() {
        searchTask?.cancel()
    }
}
