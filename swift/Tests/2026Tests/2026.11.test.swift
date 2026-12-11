import Testing

@testable import AdventOfCode

struct Year2026Day11Tests {
  let day = Year2026.Day11(challengeYear: 2026)

  @Test("Day 11, Part 1") func part1() {
    #expect(day.part1() == 21_287_311)
  }

  @Test("Day 11, Part 2") func part2() {
    #expect(day.part2() == 163_773_742_155_016)
  }
}
