import Testing

@testable import AdventOfCode

struct Year2026Day08Tests {
  let day = Year2026.Day08(challengeYear: 2026)

  @Test("Day 8, Part 1") func part1() {
    #expect(day.part1() == "rdmrwmhvrwbqhvrd")
  }

  @Test("Day 8, Part 2") func part2() {
    #expect(day.part2() == "dmbqrvrdmbqhvwrd")
  }
}
