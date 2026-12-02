import Algorithms

extension Year2026 {
  struct Day02: AdventDay {
    let program: String
    let lookup: [Character: Int] = ["r": 0, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5]

    init(data _: String, lines: [String]) {
      program = lines.first!
    }

    func part1() -> Int {
      var current = lookup["r"]!
      var wraps = 0

      for instruction in program {
        let next = lookup[instruction]!

        if next <= current {
          wraps += 1
        }

        current = next
      }

      return 6 * wraps + current
    }

    func part2() -> Int {
      let best = 6 * program.count
      var diff = 0

      for instruction in program {
        let forward = lookup[instruction]!
        let reverse = (6 - forward) % 6

        diff = max(diff, reverse)
      }

      return best - diff
    }
  }
}
