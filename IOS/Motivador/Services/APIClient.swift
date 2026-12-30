import Foundation

enum AppConfig {
    static let fallbackBaseURL = "https://motivador.sysdev2.serv00.net/"
    static let timeout: TimeInterval = 30

    static var userAgent: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return "MotivadorDiario/\(version ?? "1.1") (iOS)"
    }

    static var baseURL: URL {
        let raw = Bundle.main.object(forInfoDictionaryKey: "MOTIVADOR_BASE_URL") as? String
        return URL(string: raw ?? fallbackBaseURL)
            ?? URL(string: fallbackBaseURL)!
    }

    static var apiKey: String {
        let raw = Bundle.main.object(forInfoDictionaryKey: "MOTIVADOR_API_KEY") as? String
        return raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
}

enum APIError: Error, Equatable {
    case invalidResponse
    case http(Int)
    case decodingFailed
    case transport
}

struct APIClient {
    private let session: URLSession

    init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = AppConfig.timeout
        configuration.timeoutIntervalForResource = AppConfig.timeout
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.httpAdditionalHeaders = ["User-Agent": AppConfig.userAgent]
        self.session = URLSession(configuration: configuration)
    }

    func fetchPhrase(periodo: String) async throws -> PhraseDTO {
        var components = URLComponents(
            url: AppConfig.baseURL.appendingPathComponent("api/frase"),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = [URLQueryItem(name: "periodo", value: periodo)]

        guard let url = components?.url else {
            throw APIError.invalidResponse
        }

        var request = URLRequest(url: url, timeoutInterval: AppConfig.timeout)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(AppConfig.apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(DeviceIdentity.id, forHTTPHeaderField: "x-device-id")
        request.setValue(AppConfig.userAgent, forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            guard (200..<300).contains(httpResponse.statusCode) else {
                throw APIError.http(httpResponse.statusCode)
            }

            do {
                return try JSONDecoder().decode(PhraseDTO.self, from: data)
            } catch {
                throw APIError.decodingFailed
            }
        } catch let error as APIError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch let urlError as URLError {
            if urlError.code == .cancelled {
                throw CancellationError()
            }
            throw APIError.transport
        } catch {
            throw APIError.transport
        }
    }
}
