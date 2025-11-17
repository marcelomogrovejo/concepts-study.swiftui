//
//  SearchViewModelTests.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

import XCTest
@testable import ConceptsStudyDemo_SwiftUI

@MainActor
class SearchViewModelTests: XCTestCase {
    override func tearDown() {
        super.tearDown()
        MockAPIClient.reset()
    }

    func testSearchSuccess() async {
        // Arrange
        MockAPIClient.mockResults = [
            SearchResult(id: 1, title: "Swift", description: "Language"),
            SearchResult(id: 2, title: "SwiftUI", description: "UI Framework"),
        ]
        let viewModel = SearchViewModel(apiClientType: MockAPIClient.self)

        // Act
        let searchTask = viewModel.search(query: "swift")
        await searchTask.value

        // Assert
        XCTAssertEqual(viewModel.results.count, 2)
        XCTAssertFalse(viewModel.isSearching)
    }

    func testSearchNetworkError() async {
        // Arrange
        MockAPIClient.shouldThrowError = true
        let viewModel = SearchViewModel(apiClientType: MockAPIClient.self)

        // Act
        let searchTask = viewModel.search(query: "swift")
        await searchTask.value

        // Assert
        XCTAssertNotNil(viewModel.error)
        XCTAssertTrue(viewModel.results.isEmpty)
    }

    func testSearchCancel() async {
        // Arrange
        MockAPIClient.delay = 2_000_000_000  // 2 seconds
        MockAPIClient.shouldDelay = true
        MockAPIClient.mockResults = [
            SearchResult(id: 1, title: "Test", description: "Result"),
        ]
        let viewModel = SearchViewModel(apiClientType: MockAPIClient.self)

        // Act
        let searchTask = viewModel.search(query: "swift")

        do {
            // Cancel after 100ms
            try await Task.sleep(nanoseconds: 100_000_000)
        } catch {
            // Ignore
        }
        viewModel.cancelSearch()

        // Let cancel complete
        await searchTask.value

        // Assert
        XCTAssertFalse(viewModel.isSearching)
        XCTAssertTrue(viewModel.results.isEmpty)  // Results weren't updated
    }
}
