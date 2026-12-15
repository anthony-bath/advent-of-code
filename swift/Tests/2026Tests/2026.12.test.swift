import Testing

@testable import AdventOfCode

struct Year2026Day12Tests {
  let day = Year2026.Day12(challengeYear: 2026)

  @Test("Day 12, Part 1") func part1() {
    #expect(day.part1() == 0)
  }

  @Test("Day 12, Part 2") func part2() {
    #expect(day.part2() == 0)
  }
}
