//
//  Models.swift
//  ConceptsStudyDemo.SwiftUI
//
//  Created by Marcelo Mogrovejo on 17/11/2025.
//

// ============================================
// SENDABLE: Data safe to pass between tasks
// ============================================

import Foundation

struct User: Sendable, Codable, Identifiable {
    let id: Int
    let name: String
    let email: String
}

struct SearchResult: Identifiable, Sendable {
    let id: Int
    let title: String
    let description: String
}
