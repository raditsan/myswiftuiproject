//
//  APIClient.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol APIClient: Sendable {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
}

public final class URLSessionAPIClient: APIClient, @unchecked Sendable {
    private let session: URLSession
    private let requestBuilder: RequestBuilder

    public init(session: URLSession = .shared, requestBuilder: RequestBuilder = DefaultRequestBuilder()) {
        self.session = session
        self.requestBuilder = requestBuilder
    }

    public func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let request: URLRequest
        do {
            request = try requestBuilder.build(from: endpoint)
        } catch {
            AppLogger.shared.error("Failed to build request: \(error.localizedDescription)", category: .network)
            throw NetworkError.invalidURL
        }

        var attempts = 0
        let maxRetries = 2

        while true {
            attempts += 1
            do {
                return try await executeSingleRequest(request)
            } catch {
                let shouldRetry = isRetryable(error: error) && attempts <= maxRetries
                if shouldRetry {
                    let delay = UInt64(pow(2.0, Double(attempts - 1)) * 500_000_000)
                    AppLogger.shared.info("Retrying request (\(attempts)/\(maxRetries)) after error: \(error.localizedDescription)", category: .network)
                    try? await Task.sleep(nanoseconds: delay)
                    continue
                }
                throw error
            }
        }
    }

    private func executeSingleRequest<T: Decodable>(_ request: URLRequest) async throws -> T {
        logRequest(request)

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                // swiftlint:disable:next line_length
                throw NetworkError.unknown(NSError(domain: "URLSessionAPIClient", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response metadata."]))
            }

            logResponse(httpResponse, data: data)

            switch httpResponse.statusCode {
            case 200...299:
                // Handle empty response mapping safely
                if T.self is EmptyResponseDTO.Type {
                    return EmptyResponseDTO() as! T
                }
                do {
                    let decoded = try JSONDecoder().decode(T.self, from: data)
                    return decoded
                } catch {
                    AppLogger.shared.error("JSON parsing error: \(error.localizedDescription)", category: .network)
                    throw NetworkError.decodingError(error)
                }
            case 400: throw NetworkError.badRequest
            case 401: throw NetworkError.unauthorized
            case 403: throw NetworkError.forbidden
            case 404: throw NetworkError.notFound
            case 500...599: throw NetworkError.serverError(statusCode: httpResponse.statusCode)
            default: throw NetworkError.serverError(statusCode: httpResponse.statusCode)
            }
        } catch {
            AppLogger.shared.error("Connection failed: \(error.localizedDescription)", category: .network)
            if let networkError = error as? NetworkError {
                throw networkError
            }
            throw NetworkError.unknown(error)
        }
    }

    private func isRetryable(error: Error) -> Bool {
        if let networkError = error as? NetworkError {
            switch networkError {
            case .serverError(let status):
                return status == 503 || status == 429 || status == 504
            default:
                return false
            }
        }
        let nsError = error as NSError
        return nsError.domain == NSURLErrorDomain && (nsError.code == NSURLErrorTimedOut || nsError.code == NSURLErrorCannotConnectToHost)
    }

    private func logRequest(_ request: URLRequest) {
        var logMsg = "--> \(request.httpMethod ?? "GET") \(request.url?.absoluteString ?? "")\n"
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            logMsg += "Headers: \(headers)\n"
        }
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            logMsg += "Body: \(bodyString)\n"
        }
        logMsg += "--> END \(request.httpMethod ?? "GET")"
        AppLogger.shared.debug(logMsg, category: .network)
    }

    private func logResponse(_ response: HTTPURLResponse, data: Data) {
        var logMsg = "<-- \(response.statusCode) \(response.url?.absoluteString ?? "")\n"
        if let bodyString = String(data: data, encoding: .utf8) {
            let maxLogLength = 1000
            let trimmedBody = bodyString.count > maxLogLength ? String(bodyString.prefix(maxLogLength)) + "... (truncated)" : bodyString
            logMsg += "Body: \(trimmedBody)\n"
        }
        logMsg += "<-- END HTTP"
        AppLogger.shared.debug(logMsg, category: .network)
    }
}
