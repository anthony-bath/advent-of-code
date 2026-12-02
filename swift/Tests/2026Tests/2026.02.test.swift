import Testing

@testable import AdventOfCode

struct Year2026Day02Tests {
  let day = Year2026.Day02(challengeYear: 2026)

  @Test("Day 2, Part 1") func part1() {
    #expect(day.part1() == 3268)
  }

  @Test("Day 2, Part 2") func part2() {
    #expect(day.part2() == 5575)
  }
}
