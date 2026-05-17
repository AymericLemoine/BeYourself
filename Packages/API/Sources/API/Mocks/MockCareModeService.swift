import Foundation
import Models

/// Mock Care Mode service — reads `care_mode.json` and returns the
/// scripted list of friends in pattern. The seed file ships with two
/// friends (ana, noa) so the `friends=multi` variant of the banner is
/// the default demo state.
public final class MockCareModeService: CareModeService {
    private let latency: Duration
    private let fileName: String

    public init(
        latency: Duration = .milliseconds(150),
        fileName: String = "care_mode.json"
    ) {
        self.latency = latency
        self.fileName = fileName
    }

    public func fetchCareModeSignal() async throws -> CareModeSignal {
        try await Task.sleep(for: self.latency)
        return (try? Bundle.module.decode(self.fileName)) ?? CareModeSignal()
    }
}
