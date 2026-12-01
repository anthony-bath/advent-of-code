import Algorithms

extension Year2026 {
  struct Day01: AdventDay {
    let rankedIds: [Int]

    init(data _: String, lines: [String]) {
      var freq: [Int: Int] = [:]

      for num in lines {
        guard let id = Int(num) else { continue }
        freq[id, default: 0] += 1
      }

      rankedIds = freq.sorted { $0.value > $1.value }.map(\.key)
    }

    func part1() -> Any {
      return rankedIds.prefix(3).reduce(1, *)
    }

    func part2() -> Any {
      return rankedIds.suffix(3).reduce(1, *)
    }
  }
}
