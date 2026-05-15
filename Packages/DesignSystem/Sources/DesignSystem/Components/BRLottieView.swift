import SwiftUI
import Lottie

#if canImport(UIKit)
import UIKit
public typealias BRLottieContentMode = UIView.ContentMode
#else
public enum BRLottieContentMode { case scaleAspectFit, scaleAspectFill, scaleToFill }
#endif

/// Plays a Lottie animation bundled inside the `DesignSystem` package.
///
/// Drop the `*.json` file into
/// `Packages/DesignSystem/Sources/DesignSystem/Resources/Animations/` and
/// reference it by file name (without extension):
///
/// ```swift
/// BRLottieView(name: "vibe-pulse", loopMode: .loop)
///     .frame(width: 160, height: 160)
/// ```
public struct BRLottieView: View {
    private let name: String
    private let loopMode: LottieLoopMode

    public init(
        name: String,
        loopMode: LottieLoopMode = .playOnce
    ) {
        self.name = name
        self.loopMode = loopMode
    }

    public var body: some View {
        LottieView(animation: .named(self.name, bundle: .module))
            .playing(loopMode: self.loopMode)
    }
}
