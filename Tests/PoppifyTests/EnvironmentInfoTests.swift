//
//  EnvironmentInfoTests.swift
//
//  Created by Brian Munjoma.
//

import XCTest
@testable import Poppify

final class EnvironmentInfoTests: XCTestCase {

    func test_init_storesAllProperties() {
        let secret = Secret.header("X-API-KEY", value: "abc123")
        let sut = EnvironmentInfo(
            scheme: .secure,
            endpoint: "api.example.com",
            additionalHeaders: ["Accept": "application/json"],
            port: 8080,
            basePath: "/v2",
            secret: secret
        )

        XCTAssertEqual(sut.scheme, .secure)
        XCTAssertEqual(sut.endpoint, "api.example.com")
        XCTAssertEqual(sut.additionalHeaders, ["Accept": "application/json"])
        XCTAssertEqual(sut.port, 8080)
        XCTAssertEqual(sut.basePath, "/v2")
        if case let .header(key, value) = sut.secret {
            XCTAssertEqual(key.rawValue, "X-API-KEY")
            XCTAssertEqual(value.rawValue, "abc123")
        } else {
            XCTFail("Expected secret to be .header")
        }
    }

    func test_init_defaultsAreNilOrEmpty() {
        let sut = EnvironmentInfo(scheme: .unsecure, endpoint: "api.example.com")

        XCTAssertEqual(sut.additionalHeaders, [:])
        XCTAssertNil(sut.port)
        XCTAssertNil(sut.basePath)
        XCTAssertNil(sut.secret)
    }

    // MARK: debugDescription branches

    func test_debugDescription_noPortNoBasePath() {
        let sut = EnvironmentInfo(scheme: .secure, endpoint: "api.example.com")
        XCTAssertEqual(sut.debugDescription, "https-api.example.com")
    }

    func test_debugDescription_withPort_noBasePath() {
        let sut = EnvironmentInfo(scheme: .secure, endpoint: "api.example.com", port: 443)
        XCTAssertEqual(sut.debugDescription, "https-api.example.com:443")
    }

    func test_debugDescription_noPort_withBasePath() {
        let sut = EnvironmentInfo(scheme: .secure, endpoint: "api.example.com", basePath: "v1")
        XCTAssertEqual(sut.debugDescription, "https-api.example.com/v1")
    }

    func test_debugDescription_withPortAndBasePath() {
        let sut = EnvironmentInfo(scheme: .secure, endpoint: "api.example.com", port: 443, basePath: "v1")
        XCTAssertEqual(sut.debugDescription, "https-api.example.com:443/v1")
    }

    func test_debugDescription_omitsAdditionalHeaders() {
        let sut = EnvironmentInfo(
            scheme: .secure,
            endpoint: "api.example.com",
            additionalHeaders: ["Authorization": "Bearer secret-token"]
        )
        XCTAssertFalse(sut.debugDescription.contains("Authorization"))
        XCTAssertFalse(sut.debugDescription.contains("Bearer secret-token"))
    }

    func test_debugDescription_omitsSecret() {
        let sut = EnvironmentInfo(
            scheme: .secure,
            endpoint: "api.example.com",
            secret: .header("X-API-KEY", value: "super-secret-value")
        )
        XCTAssertFalse(sut.debugDescription.contains("super-secret-value"))
    }
}
