import Testing

@testable import AdventOfCode

struct Year2026Day07Tests {
  let day = Year2026.Day07(challengeYear: 2026)

  @Test("Day 7, Part 1") func part1() {
    #expect(day.part1() == "16535,17531")
  }

  @Test("Day 7, Part 2") func part2() throws {
    #expect(try day.part2() == "13630,11827")
  }
}
