/*
 * Copyright 2026 Async-IO.org
 *
 * Licensed under the Apache License, Version 2.0 (the "License"); you may not
 * use this file except in compliance with the License. You may obtain a copy of
 * the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
 * WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
 * License for the specific language governing permissions and limitations under
 * the License.
 */
// ABOUTME: Tells whether a text on screen matches one of the skip patterns, for the explorer and for live taps alike.
// ABOUTME: A plain pattern matches as a case-insensitive substring, a /pattern/ as a case-insensitive regular expression.

import Foundation

/// Skip patterns, compiled once. An entry wrapped in slashes whose regular
/// expression does not compile matches literally, slashes included.
struct SkipPatternMatcher: Sendable {
    private let regexes: [NSRegularExpression]
    private let substrings: [String]

    init(_ patterns: [String]) {
        var regexes: [NSRegularExpression] = []
        var substrings: [String] = []
        for pattern in patterns {
            if pattern.count > 2, pattern.hasPrefix("/"), pattern.hasSuffix("/"),
               let regex = try? NSRegularExpression(
                   pattern: String(pattern.dropFirst().dropLast()),
                   options: [.caseInsensitive]) {
                regexes.append(regex)
            } else {
                substrings.append(pattern.lowercased())
            }
        }
        self.regexes = regexes
        self.substrings = substrings
    }

    func matches(_ text: String) -> Bool {
        let lowered = text.lowercased()
        if substrings.contains(where: { lowered.contains($0) }) { return true }
        let range = NSRange(text.startIndex..., in: text)
        return regexes.contains { $0.firstMatch(in: text, range: range) != nil }
    }
}
