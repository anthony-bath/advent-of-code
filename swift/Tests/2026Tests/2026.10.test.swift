import Testing

@testable import AdventOfCode

struct Year2026Day10Tests {
  let day = Year2026.Day10(challengeYear: 2026)

  @Test("Day 10, Part 1") func part1() {
    #expect(day.part1() == 40_848_261_120)
  }

  @Test("Day 10, Part 2") func part2() {
    #expect(day.part2() == 762_720_000)
  }
}
