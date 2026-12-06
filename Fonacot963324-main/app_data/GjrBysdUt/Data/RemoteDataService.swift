import Foundation

enum RemoteDataError: Error {
    case invalidURL
    case invalidResponse
    case decodingFailed
}

final class RemoteDataService {
    static let shared = RemoteDataService()

    private init() {}

    func fetch<T: Decodable>(endpointKey: String, fallbackJSON: String) async -> (T, DataOrigin) {
        if let urlString = Bundle.main.object(forInfoDictionaryKey: endpointKey) as? String,
           let url = URL(string: urlString) {
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode) else {
                    throw RemoteDataError.invalidResponse
                }
                if let decoded = try? JSONDecoder().decode(T.self, from: data) {
                    return (decoded, .remote)
                }
            } catch {
                // Fall through to local JSON.
            }
        }

        let localData = Data(fallbackJSON.utf8)
        let decoded = try! JSONDecoder().decode(T.self, from: localData)
        return (decoded, .local)
    }
}
