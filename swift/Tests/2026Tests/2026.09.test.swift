import Testing

@testable import AdventOfCode

struct Year2026Day09Tests {
  let day = Year2026.Day09(challengeYear: 2026)

  @Test("Day 9, Part 1") func part1() {
    #expect(day.part1() == 8_001_818_878)
  }

  @Test("Day 9, Part 2") func part2() {
    #expect(day.part2() == 8_771_151_624)
  }
}
