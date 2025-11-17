//
//  UserCache.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// ACTOR: Safe mutable state
// ============================================

import Foundation

actor UserCache {
    private var cachedUsers: [Int: User] = [:]

    // Only one task can access this at a time (actor ensures this)
    func saveUser(_ user: User) {
        cachedUsers[user.id] = user
    }

    func getUser(id: Int) -> User? {
        return cachedUsers[id]
    }

    func getAllUsers() -> [User] {
        return Array(cachedUsers.values)
    }

    func saveUsers(_ users: [User]) {
        for user in users {
            cachedUsers[user.id] = user
        }
    }
}
