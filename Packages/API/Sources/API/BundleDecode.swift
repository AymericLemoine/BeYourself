import Foundation

extension Bundle {
    /// Decode a JSON file shipped inside the package's resource bundle.
    ///
    /// Use `Bundle.module.decode("feed.json")` from inside this package.
    func decode<T: Decodable>(_ filename: String, as type: T.Type = T.self) throws -> T {
        guard let url = url(forResource: filename, withExtension: nil) else {
            throw APIError.notFound
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed("\(filename): \(error)")
        }
    }
}
