import Testing

@testable import AdventOfCode

struct Year2026Day06Tests {
  let day = Year2026.Day06(challengeYear: 2026)

  @Test("Day 6, Part 1") func part1() {
    #expect(day.part1() == 215)
  }

  @Test("Day 6, Part 2") func part2() {
    #expect(day.part2() == "37,52")
  }
}
