import Algorithms

extension Year2026 {
  struct Day01: AdventDay {
    var counts: [(Int, Int)] = []

    init(data _: String, lines: [String]) {
      var freq: [String: Int] = [:]

      for num in lines {
        if !freq.keys.contains(num) {
          freq[num] = 0
        }

        freq[num]! += 1
      }

      counts = freq.enumerated()
        .map { (Int($1.key)!, $1.value) }
        .sorted { $0.1 > $1.1 }
    }

    func part1() -> Any {
      return
        counts.prefix(3)
        .reduce(1, { $0 * $1.0 })
    }

    func part2() -> Any {
      return
        counts.suffix(3)
        .reduce(1, { $0 * $1.0 })
    }
  }
}
