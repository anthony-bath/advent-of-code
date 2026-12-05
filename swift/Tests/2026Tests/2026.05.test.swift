import Testing

@testable import AdventOfCode

struct Year2026Day05Tests {
  let day = Year2026.Day05(challengeYear: 2026)

  @Test("Day 5, Part 1") func part1() {
    #expect(day.part1() == 24359)
  }

  @Test("Day 5, Part 2") func part2() {
    #expect(day.part2() == 37_891_524)
  }
}
