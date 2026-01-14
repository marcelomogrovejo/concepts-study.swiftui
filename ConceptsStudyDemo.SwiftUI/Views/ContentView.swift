//
//  ContentView.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// SwiftUI View - Putting it all together
// ============================================

import SwiftUI

struct ContentView: View {
    @StateObject private var userViewModel = UserFetchViewModel()
    @StateObject private var searchViewModel = SearchViewModel()
    @State private var selectedTab = 0
    @State private var searchQuery = ""

    var body: some View {
        TabView(selection: $selectedTab) {
            // Tab 1: User Fetch
            userFetchTab
                .tabItem {
                    Label("Fetch Users", systemImage: "person.2.fill")
                }
                .tag(0)

            // Tab 2: Search
            searchTab
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
                .tag(1)
        }
    }

    // MARK: - Fetch Users Tab
    var userFetchTab: some View {
        VStack(spacing: 20) {
            Text("User Fetch Demo")
                .font(.title2)
                .fontWeight(.bold)

            // Controls
            HStack(spacing: 12) {
                Button(action: {
                    Task {
                        await userViewModel.fetchUsers()
                    }
                }) {
                    Label("Fetch", systemImage: "arrow.down.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(userViewModel.isLoading)

                Button(action: {
                    userViewModel.users = []
                    userViewModel.error = nil
                }) {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding()

            // Loading indicator
            if userViewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.blue)
                    Text("Fetching users...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            }

            // Error
            if let error = userViewModel.error {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Error")
                        .fontWeight(.bold)
                    Text(error)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
            }

            // Results
            List(userViewModel.users) { user in
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.name)
                        .fontWeight(.bold)
                    Text(user.email)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Search Tab
    var searchTab: some View {
        VStack(spacing: 20) {
            Text("Search Demo")
                .font(.title2)
                .fontWeight(.bold)

            // Search field
            HStack {
                TextField("Enter search query...", text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: searchQuery) { _, newQuery in
                        _ = searchViewModel.search(query: newQuery)
                    }

                Button(action: {
                    searchViewModel.cancelSearch()
                }) {
                    Image(systemName: "xmark.circle.fill")
                }
                .opacity(searchViewModel.isSearching ? 1 : 0.3)
                .disabled(!searchViewModel.isSearching)
            }
            .padding()

            // Searching indicator
            if searchViewModel.isSearching {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.green)
                    Text("Searching...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
            }

            // Error
            if let error = searchViewModel.error {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Error")
                        .fontWeight(.bold)
                    Text(error)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
            }

            // Results
            List(searchViewModel.results) { result in
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.title)
                        .fontWeight(.bold)
                    Text(result.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
