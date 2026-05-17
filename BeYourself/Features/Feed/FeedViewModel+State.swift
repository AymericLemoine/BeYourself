//
//  FeedViewModel+State.swift
//  BeYourself
//
//  Created by Aymeric on 17/05/2026.
//

import Foundation

extension FeedViewModel {
    
    enum State: Equatable {
        case idle
        case loading
        case loaded(rows: [PostRowDisplayViewModel])
        case empty
        case error(String)

        static func == (lhs: FeedViewModel.State, rhs: FeedViewModel.State) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle):       return true
            case (.loading, .loading): return true
            case (.loaded, .loaded):   return true
            case (.empty, .empty):     return true
            case (.error, .error):     return true
            default:                   return false
            }
        }
    }
}
