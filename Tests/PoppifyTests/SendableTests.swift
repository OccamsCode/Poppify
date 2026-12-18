//
//  SendableTests.swift
//
//
//  Created by Brian Munjoma.
//

import XCTest
import Poppify

/// The compiler does most of the checking here: a type that isn't `Sendable` gives a concurrency
/// warning in Swift 5 mode, and an error in Swift 6 mode.
final class SendableTests: XCTestCase {

    func testEnvironmentInfo_canBeUsedInAnotherTask() async {
        let environment = EnvironmentInfo(
            scheme: .secure,
            endpoint: "example.com",
            secret: .header("apiKey", value: "secret")
        )

        let endpoint = await Task.detached { environment.endpoint }.value

        XCTAssertEqual(endpoint, "example.com")
    }

    func testValueTypes_areSendable() {
        requireSendable(EnvironmentInfo.self)
        requireSendable(Secret.self)
        requireSendable(HeaderPrecedence.self)
        requireSendable(HTTP.Scheme.self)
        requireSendable(HTTP.Method.self)
        requireSendable(HTTP.Header.Key.self)
        requireSendable(HTTP.Header.Value.self)
    }

    private func requireSendable<T: Sendable>(_ type: T.Type) {}
}
