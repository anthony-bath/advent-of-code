import Algorithms
import Foundation

extension Year2026 {
  struct Day08: AdventDay {
    var seed: String
    var passwordStart: Int
    var passwordLength: Int

    init(data _: String, lines: [String]) {
      seed = String(lines[0].split(separator: " ").last!)
      passwordStart = Int(lines[1].split(separator: " ").last!)!
      passwordLength = Int(lines[2].split(separator: " ").last!)!
    }

    func part1() -> String {
      func extend(_ value: String, by: Int) -> String {
        let start = value.index(value.startIndex, offsetBy: by - 1)
        let end = value.index(start, offsetBy: by - 1)
        let copied = String(value[start...end].reversed())

        return "\(value)\(copied)"
      }

      var current = seed
      var n = 1

      while current.count < (passwordStart + passwordLength) {
        current = extend(current, by: n)
        n += 1
      }

      let start = current.index(current.startIndex, offsetBy: passwordStart - 1)
      let end = current.index(start, offsetBy: passwordLength - 1)

      return String(current[start...end])
    }

    func part2() -> String {
      func length(after step: Int) -> Int {
        seed.count + step * (step + 1) / 2
      }

      func stepContaining(_ position: Int) -> Int {
        var low = 1
        var high = 1

        while length(after: high) < position {
          high *= 2
        }

        while low < high {
          let mid = low + (high - low) / 2
          if length(after: mid) < position {
            low = mid + 1
          } else {
            high = mid
          }
        }

        return low
      }

      let start = 100_000_000_000_000 + passwordStart
      var password = ""
      let seedLetters = seed.map(String.init)

      for position in start..<(start + passwordLength) {
        var p = position

        while p > seed.count {
          let step = stepContaining(p)
          let lastPositionAdded = length(after: step)

          p = step + lastPositionAdded - p
        }

        password += seedLetters[p - 1]
      }

      return password
    }
  }
}
