//
//  URLSessionExtensionTests.swift
//
//  Created by Brian Munjoma.
//

import Combine
import XCTest
@testable import Poppify

// MARK: - Stub infrastructure

private let stubURL = URL(string: "https://stub.poppify.test/")!

private final class StubURLProtocol: URLProtocol {
    static var stubData: Data = Data()
    static var stubStatusCode: Int = 200
    static var stubError: Error?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        if let error = Self.stubError {
            client?.urlProtocol(self, didFailWithError: error)
        } else {
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: Self.stubStatusCode,
                httpVersion: nil,
                headerFields: nil
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Self.stubData)
            client?.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() {}
}

private func makeSession() -> URLSession {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [StubURLProtocol.self]
    return URLSession(configuration: config)
}

// MARK: - URLSessionType conformance

final class URLSessionTypeTests: XCTestCase {

    var session: URLSession!

    override func setUp() {
        super.setUp()
        StubURLProtocol.stubData = Data()
        StubURLProtocol.stubStatusCode = 200
        StubURLProtocol.stubError = nil
        session = makeSession()
    }

    override func tearDown() {
        session = nil
        super.tearDown()
    }

    func test_dataTask_callsCompletionWithDataAndResponse() {
        StubURLProtocol.stubData = "hello".data(using: .utf8)!
        StubURLProtocol.stubStatusCode = 200

        let exp = expectation(description: "dataTask completion")
        var receivedData: Data?
        var receivedResponse: URLResponse?

        let urlSessionType: URLSessionType = session
        let task = urlSessionType.dataTask(with: URLRequest(url: stubURL)) { data, response, error in
            receivedData = data
            receivedResponse = response
            exp.fulfill()
        }
        task.resume()
        wait(for: [exp], timeout: 1.0)

        XCTAssertNotNil(receivedData)
        XCTAssertNotNil(receivedResponse as? HTTPURLResponse)
    }

    func test_dataTask_callsCompletionWithError() {
        StubURLProtocol.stubError = URLError(.notConnectedToInternet)

        let exp = expectation(description: "dataTask error completion")
        var receivedError: Error?

        let urlSessionType: URLSessionType = session
        let task = urlSessionType.dataTask(with: URLRequest(url: stubURL)) { _, _, error in
            receivedError = error
            exp.fulfill()
        }
        task.resume()
        wait(for: [exp], timeout: 1.0)

        XCTAssertNotNil(receivedError)
    }
}

// MARK: - CombineURLSessionType conformance

@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
final class CombineURLSessionTypeTests: XCTestCase {

    var session: URLSession!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        StubURLProtocol.stubData = Data()
        StubURLProtocol.stubStatusCode = 200
        StubURLProtocol.stubError = nil
        session = makeSession()
        cancellables = []
    }

    override func tearDown() {
        cancellables = nil
        session = nil
        super.tearDown()
    }

    func test_sendPublisherRequest_emitsDataResponse() {
        StubURLProtocol.stubData = "world".data(using: .utf8)!

        let exp = expectation(description: "publisher value")
        var receivedResponse: DataResponse?

        let combineSession: CombineURLSessionType = session
        combineSession.sendPublisherRequest(for: URLRequest(url: stubURL))
            .sink(receiveCompletion: { _ in exp.fulfill() },
                  receiveValue: { receivedResponse = $0 })
            .store(in: &cancellables)

        wait(for: [exp], timeout: 1.0)
        XCTAssertNotNil(receivedResponse)
    }

    func test_sendPublisherRequest_completesWithURLError() {
        StubURLProtocol.stubError = URLError(.timedOut)

        let exp = expectation(description: "publisher error")
        var receivedError: URLError?

        let combineSession: CombineURLSessionType = session
        combineSession.sendPublisherRequest(for: URLRequest(url: stubURL))
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion { receivedError = error }
                exp.fulfill()
            }, receiveValue: { _ in })
            .store(in: &cancellables)

        wait(for: [exp], timeout: 1.0)
        XCTAssertEqual(receivedError?.code, .timedOut)
    }
}

// MARK: - AsyncURLSessionType conformance

@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
final class AsyncURLSessionTypeTests: XCTestCase {

    var session: URLSession!

    override func setUp() {
        super.setUp()
        StubURLProtocol.stubData = Data()
        StubURLProtocol.stubStatusCode = 200
        StubURLProtocol.stubError = nil
        session = makeSession()
    }

    override func tearDown() {
        session = nil
        super.tearDown()
    }

    func test_asyncData_returnsDataAndResponse() async {
        StubURLProtocol.stubData = "async".data(using: .utf8)!

        let asyncSession: AsyncURLSessionType = session
        await XCTAssertNoThrowsErrorAsync(
            try await asyncSession.asyncData(for: URLRequest(url: stubURL))
        )
    }

    func test_asyncData_throwsOnError() async {
        StubURLProtocol.stubError = URLError(.cannotConnectToHost)

        let asyncSession: AsyncURLSessionType = session
        do {
            _ = try await asyncSession.asyncData(for: URLRequest(url: stubURL))
            XCTFail("Expected a URLError to be thrown")
        } catch let error as URLError {
            XCTAssertEqual(error.code, .cannotConnectToHost)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
}
