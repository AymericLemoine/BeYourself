import Foundation

/// Public handle on the DesignSystem package's resource bundle so app-target
/// code can load illustrations shipped with the package via
/// `Image("BeYourself/Back", bundle: DesignSystemBundle.bundle)`.
public enum DesignSystemBundle {
    public static let bundle: Bundle = .module
}
