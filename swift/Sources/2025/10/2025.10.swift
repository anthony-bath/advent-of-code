import Foundation
import Z3

extension Year2025 {
  struct Day10: AdventDay {
    let machines: [Machine]

    init(data _: String, lines: [String]) {
      var machines: [Machine] = []

      for line in lines {
        let parts = line.replacing(#/[\[\]\(\)\{\}]/#, with: "").split(separator: " ")
        let indicator = Int(parts[0].reversed().map { $0 == "." ? "0" : "1" }.joined(), radix: 2)!
        var buttons: [[Int]] = []

        for part in parts[1..<parts.count - 1] {
          buttons.append(part.matches(of: #/\d+/#).map { Int($0.output)! })
        }

        let targets = parts.last!.split(separator: ",").map { Int($0)! }
        machines.append(Machine(indicator: indicator, buttons: buttons, targets: targets))
      }

      self.machines = machines
    }

    func part1() -> Int {
      var total = 0

      for machine in machines {
        var best = Int.max
        var queue = [(indicator: 0, presses: 0)]
        var seen = Set<Int>()

        while queue.count > 0 {
          let state = queue.removeFirst()

          if state.indicator == machine.indicator {
            if state.presses < best {
              best = state.presses
            }

            continue
          }

          if state.presses >= best {
            continue
          }

          for toggles in machine.buttons {
            var next = state.indicator

            for toggle in toggles {
              next ^= 1 << toggle
            }

            if !seen.contains(next) {
              queue.append((indicator: next, presses: state.presses + 1))
              seen.insert(next)
            }
          }
        }

        total += best
      }

      return total
    }

    func part2() throws -> Int {
      try machines.reduce(0) { try $0 + $1.minimumPresses() }
    }
  }

  struct Machine {
    let indicator: Int
    let buttons: [[Int]]
    let targets: [Int]

    enum ConfigurationError: Error { case unreachable, noMinimum }

    func minimumPresses() throws -> Int {
      let presses = buttons.indices.map { Z3.Expression.integer("b\($0)") }
      var solver = Solver(presses.map { $0 >= 0 })
      var counters = [Z3.Expression](repeating: 0, count: targets.count)

      for (index, button) in buttons.enumerated() {
        for counter in button {
          counters[counter] = counters[counter] + presses[index]
        }
      }

      for (counter, target) in zip(counters, targets) {
        solver.add(counter == Z3.Expression(Rational(Int64(target))))
      }

      switch solver.minimize(presses.reduce(0, +)) {
      case .minimum(let count, _):
        return Int(count.numerator)
      case .unsatisfiable:
        throw ConfigurationError.unreachable
      case .unknown(let reason):
        throw reason
      case .unbounded, .infimum:
        throw ConfigurationError.noMinimum
      }
    }
  }
}
