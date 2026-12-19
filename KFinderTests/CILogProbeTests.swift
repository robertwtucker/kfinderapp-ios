// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT

import Testing

struct CILogProbeTests {
  @Test func ciLogProbeFails() {
    Issue.record("deliberate CI log probe")
  }

  @Test func ciLogProbeExpectFails() {
    #expect(Bool(false), "deliberate expect probe")
  }
}
