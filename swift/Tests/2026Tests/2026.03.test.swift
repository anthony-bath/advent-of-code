import Testing

@testable import AdventOfCode

struct Year2026Day03Tests {
  let day = Year2026.Day03(challengeYear: 2026)

  @Test("Day 3, Part 1") func part1() {
    #expect(day.part1() == 371)
  }

  @Test("Day 3, Part 2") func part2() {
    #expect(day.part2() == 1907)
  }
}
