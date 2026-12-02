import Testing
@testable import AdventOfCode

struct Year2024Day19Tests {
  let day = Year2024.Day19(challengeYear: 2024)

  @Test("Day 19, Part 1") func part1() {
    #expect(day.part1() == 347)
  }

  @Test("Day 19, Part 2") func part2() {
    #expect(day.part2() == 919_219_286_602_165)
  }
}
