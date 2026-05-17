//
//  FeedViewModel+FeedFilter.swift
//  BeYourself
//
//  Created by Aymeric on 17/05/2026.
//

import Foundation

extension FeedViewModel {
    
    /// Top-of-feed segmented control. V1 renders the same content for both
    /// tabs; lives on the ViewModel so the View stays a pure function of
    /// state and the active filter survives view rebuilds.
    enum FeedFilter: Hashable, Sendable {
        case mesAmis
        case amisDamis
    }
}
