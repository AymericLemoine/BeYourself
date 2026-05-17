//
//  VibeRoomViewModel+State.swift
//  BeYourself
//
//  Created by Aymeric on 17/05/2026.
//

import Foundation
import Models

extension VibeRoomViewModel {
    
    enum State: Equatable {
        case loaded(VibeRoom)

        static func == (lhs: State, rhs: State) -> Bool {
            switch (lhs, rhs) {
            case let (.loaded(a), .loaded(b)): return a.id == b.id
            }
        }
    }
}
