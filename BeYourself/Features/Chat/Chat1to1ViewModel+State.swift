//
//  Chat1to1ViewModel+State.swift
//  BeYourself
//
//  Created by Aymeric on 17/05/2026.
//

import Foundation
import Models

extension Chat1to1ViewModel {
    
    enum State: Equatable {
        case idle
        case loading
        case loaded([ChatMessage])
        case error(String)

        static func == (lhs: State, rhs: State) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.loading, .loading): return true
            case (.loaded(let a), .loaded(let b)):     return a.map(\.id) == b.map(\.id)
            case (.error(let a), .error(let b)):       return a == b
            default: return false
            }
        }
    }
}
