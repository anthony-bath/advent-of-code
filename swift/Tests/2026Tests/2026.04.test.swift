import Testing

@testable import AdventOfCode

struct Year2026Day04Tests {
  let day = Year2026.Day04(challengeYear: 2026)

  @Test("Day 4, Part 1") func part1() {
    #expect(day.part1() == 7897)
  }

  @Test("Day 4, Part 2") func part2() {
    #expect(day.part2() == 1589)
  }
}
