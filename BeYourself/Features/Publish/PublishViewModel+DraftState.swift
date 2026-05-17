//
//  PublishViewModel+DraftState.swift
//  BeYourself
//
//  Created by Aymeric on 17/05/2026.
//

import Foundation
import Models

extension PublishViewModel {
    struct DraftState: Hashable, Sendable {
        var vibe: Vibe?
        var audience: Audience

        static let initial: DraftState = .init(
            vibe: nil,
            audience: .friends
        )

        /// Photo URLs are stubbed here — when real capture wires in, the
        /// camera flow will provide them. For now they reference the
        /// DesignSystem-bundled placeholder images via stable picsum seeds.
        func toBeYourselfDraft() -> BeYourselfDraft {
            BeYourselfDraft(
                photoUrl: DraftState.defaultPhotoUrl,
                pipUrl: DraftState.defaultPipUrl,
                vibe: self.vibe,
                audience: self.audience
            )
        }

        // Only force cast for the case study.
        // Otherwise I would have put a guard let + make sure the URL exist
        private static let defaultPhotoUrl = URL(string: "https://picsum.photos/seed/anyme-today-back/800/1066")!
        private static let defaultPipUrl   = URL(string: "https://picsum.photos/seed/anyme-today-front/240/320")!
    }
}
