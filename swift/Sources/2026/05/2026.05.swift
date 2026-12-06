import Algorithms

extension Year2026 {
  struct Day05: AdventDay {
    let buttons: [(Int) -> Int]

    init(data: String, lines _: [String]) {
      buttons = data.split(whereSeparator: \.isWhitespace).map(Self.makeButton)
    }

    func part1() -> Int {
      var seen: Set<Int> = []

      func dfs(from value: Int, depth: Int = 0) -> Int {
        var sum = seen.insert(value).inserted ? value : 0
        guard depth < 3 else { return sum }

        for button in buttons {
          sum += dfs(from: button(value), depth: depth + 1)
        }

        return sum
      }

      return dfs(from: 0)
    }

    func part2() -> Int {
      var seen = [Bool](repeating: false, count: 10_000)
      var sum = 0
      var stack: [Int] = [0]

      while let value = stack.popLast() {
        for button in buttons {
          let next = button(value)
          guard next < 10000, !seen[next] else { continue }

          seen[next] = true
          sum += next
          stack.append(next)

        }
      }

      return sum
    }

    static func makeButton(_ token: Substring) -> (Int) -> Int {
      let label = token.dropFirst().dropLast()

      switch label {
      case "bksp": return { $0 / 10 }
      case "oct": return Math.toOctal
      default: break
      }

      if label.first == "*" {
        let factor = Int(label.dropFirst())!
        return { $0 * factor }
      }

      if label.first == "/" {
        let divisor = Int(label.dropFirst())!
        return { $0 / divisor }
      }

      if let arrow = label.firstRange(of: "->") {
        let from = Int(label[..<arrow.lowerBound])!
        let to = Int(label[arrow.upperBound...])!

        return { Math.replace(from, with: to, in: $0) }
      }

      let digit = Int(label)!
      return { $0 * 10 + digit }
    }
  }
}
