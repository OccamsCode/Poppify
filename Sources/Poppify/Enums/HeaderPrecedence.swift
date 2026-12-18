//
//  HeaderPrecedence.swift
//  Poppify
//
//  Created by Brian Munjoma on 19/05/2026.
//
//  Copyright (c) 2023 Brian Munjoma
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.

/// Controls which headers win when `request.headers` and `environment.additionalHeaders`
/// define the same key.
///
/// The `environment.secret` header, if present, always takes the highest priority
/// regardless of this setting.
public enum HeaderPrecedence: Sendable {

    /// Environment headers are applied after request headers, overwriting any conflicting keys.
    ///
    /// Application order: request → environment → secret
    ///
    /// Use this when environment-wide concerns (e.g. API versioning headers) should always
    /// override per-request values.
    case environmentOverRequest

    /// Request headers are applied after environment headers, overwriting any conflicting keys.
    ///
    /// Application order: environment → request → secret
    ///
    /// Use this when request-specific values (e.g. a custom `Content-Type`) should take
    /// priority over environment-wide defaults.
    case requestOverEnvironment
}
