import Testing

@testable import AdventOfCode

struct Year2026Day01Tests {
  let day = Year2026.Day01(challengeYear: 2026)

  @Test("Day 1, Part 1") func part1() {
    #expect(day.part1() as? Int == 114_404_778)
  }

  @Test("Day 1, Part 2") func part2() {
    #expect(day.part2() as? Int == 301_848_182)
  }
}
