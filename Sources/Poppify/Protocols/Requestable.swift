//
//    Requestable.swift
//    Poppify
//
//    Created by Brian Munjoma on 21/08/2023.
//
//    Copyright (c) 2023 Brian Munjoma
//
//    Permission is hereby granted, free of charge, to any person obtaining a copy
//    of this software and associated documentation files (the "Software"), to deal
//    in the Software without restriction, including without limitation the rights
//    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//    copies of the Software, and to permit persons to whom the Software is
//    furnished to do so, subject to the following conditions:
//
//    The above copyright notice and this permission notice shall be included in all
//    copies or substantial portions of the Software.
//
//    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//    SOFTWARE.

import Foundation

/// A type that is used to create a `URLRequest` with a given environment
public protocol Requestable: CustomDebugStringConvertible {
    
    /// The HTTP method used in the request
    ///
    /// When not specified, defaults to `GET`
    var method: HTTP.Method { get }
    
    /// The path component of the request URL, relative to the environment's `basePath`
    ///
    /// Must begin with a `/`, e.g. `"/posts"`. The final URL path is `basePath + path`.
    var path: String { get }
    
    /// The parameters used in the request
    ///
    /// When not specified, defaults to an empty array
    ///
    ///     var parameters: [URLQueryItem] { return [] }
    var parameters: [URLQueryItem] { get }

    /// The headers specific to the request
    ///
    /// When not specified, defaults to an empty dictionary
    ///
    ///     var headers: [String: String] { return [:] }
    var headers: [String: String] { get }

    /// The optional body for the request
    ///
    /// When not specified, defaults to `nil`
    ///
    ///     var body: Data? { return nil }
    var body: Data? { get }

    /// Attempts to create a URL for this `Requestable` within the given environment.
    /// - Parameter environment: The environment used to construct the base URL
    /// - Returns: A valid URL if all components are well-formed, otherwise `nil`
    func url(using environment: EnvironmentType) -> URL?
}

public extension Requestable {
    var method: HTTP.Method { .GET }
    var parameters: [URLQueryItem] { return [] }
    var headers: [String: String] { return [:] }
    var body: Data? { return nil }
    
    func url(using environment: EnvironmentType) -> URL? {
        var urlComponents = URLComponents()

        urlComponents.scheme = environment.scheme.rawValue
        urlComponents.host = environment.endpoint
        urlComponents.port = environment.port
        // An empty path means the base path itself, so it mustn't gain a trailing slash.
        let normalizedPath = path.isEmpty || path.hasPrefix("/") ? path : "/\(path)"
        urlComponents.path = [environment.basePath, normalizedPath].compactMap { $0 }.joined()

        if !parameters.isEmpty {
            urlComponents.queryItems = parameters
        }

        if case let .queryItem(item) = environment.secret {
            urlComponents.queryItems = (urlComponents.queryItems ?? []) + [item]
        }

        return urlComponents.url
    }

    var debugDescription: String {
        return """

        ⌜--------------------
        Request: \(method) - \(path)
        Headers: \(headers.sorted(by: <).map { "\($0.key): \($0.value)" }.joined(separator: ","))
        Date: \(Date())
        Parameters: \(parameters.map { $0.description }.joined(separator: ", "))
        ⌞--------------------
        """
    }

}
