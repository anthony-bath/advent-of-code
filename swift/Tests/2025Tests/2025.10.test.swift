import Testing
@testable import AdventOfCode

struct Year2025Day10Tests {
  let day = Year2025.Day10(challengeYear: 2025)

  @Test("Day 10, Part 1") func part1() {
    #expect(day.part1() == 491)
  }

  @Test("Day 10, Part 2") func part2() throws {
    #expect(try day.part2() == 20617)
  }

  @Test("Fewest joltage presses", arguments: [
    ("[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}", 10),
    ("[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}", 12),
    ("[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}", 11),
    ("[..] (0) (1) (0,1) {2,2}", 2),
    ("[#] (0) {0}", 0),
  ])
  func minimumPresses(line: String, expected: Int) throws {
    let example = Year2025.Day10(data: line, lines: [line])
    #expect(try example.part2() == expected)
  }

  @Test("Unreachable joltage") func unreachable() {
    let line = "[..] (0,1) {1,2}"
    let example = Year2025.Day10(data: line, lines: [line])
    #expect(throws: Year2025.Machine.ConfigurationError.self) { try example.part2() }
  }
}
