import Algorithms

extension Year2026 {
  struct Day05: AdventDay {
    let buttons: [(Int) -> Int]

    init(data: String, lines _: [String]) {
      func backspace(_ input: Int) -> Int {
        (input - (input % 10)) / 10
      }

      func octal(_ input: Int) -> Int {
        var n = input
        var result = 0
        var place = 1

        while n != 0 {
          result += (n % 8) * place
          n /= 8
          place *= 10
        }

        return result > 9999 ? input : result
      }

      func buildReplaceFunction(from: Int, to: Int) -> (Int) -> Int {
        return {
          let result = Int(String($0).replacing("\(from)", with: "\(to)"))!
          return result > 9999 ? $0 : result
        }
      }

      func buildAppendFunction(with: Int) -> (Int) -> Int {
        return {
          if $0 == 0 {
            return with
          }

          let result = $0 * 10 + with
          return result > 9999 ? $0 : result
        }
      }

      func buildDivideFunction(with: Int) -> (Int) -> Int {
        return { $0 / with }
      }

      func buildMultiplyFunction(with: Int) -> (Int) -> Int {
        return {
          let result = $0 * with
          return result > 9999 ? $0 : result
        }
      }

      var buttons: [(Int) -> Int] = [backspace, octal]
      let labels =
        data
        .trimmingCharacters(in: .whitespacesAndNewlines)
        .split(separator: " ")
        .map(String.init)

      for label in labels {
        guard !["[bksp]", "[oct]"].contains(label) else { continue }
        let raw = label.replacing(#/[\[\]]/#, with: "")

        if raw.contains("->") {
          let parts =
            raw
            .split(separator: "->")
            .compactMap { Int($0) }

          buttons.append(buildReplaceFunction(from: parts[0], to: parts[1]))
        } else if raw.contains("/") {
          let divisor = Int(raw.suffix(1))!
          buttons.append(buildDivideFunction(with: divisor))
        } else if raw.contains("*") {
          let multiplier = Int(raw.suffix(1))!
          buttons.append(buildMultiplyFunction(with: multiplier))
        } else {
          let replacement = Int(raw.suffix(1))!
          buttons.append(buildAppendFunction(with: replacement))
        }
      }

      self.buttons = buttons
    }

    func part1() -> Int {
      var seen: Set<Int> = [0]

      func dfs(from: Int, depth: Int = 0) {
        if depth > 2 {
          return
        }

        for button in buttons {
          let next = button(from)
          seen.insert(next)

          dfs(from: next, depth: depth + 1)
        }
      }

      dfs(from: 0)

      return seen.reduce(0, +)
    }

    func part2() -> Int {
      var seen: Set<Int> = []
      var queue: [Int] = [0]

      while queue.count > 0 {
        let next = queue.popLast()!

        if !seen.contains(next) {
          seen.insert(next)

          for button in buttons {
            queue.append(button(next))
          }
        }
      }

      return seen.reduce(0, +)
    }
  }
}
