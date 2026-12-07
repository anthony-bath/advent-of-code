import Algorithms
import Z3

extension Year2026 {
  struct Day07: AdventDay {
    var lines: [String]
    var clues: [String: Clue]

    init(data _: String, lines: [String]) {
      var clues: [String: Clue] = [:]

      for line in lines {
        let parts = line.components(separatedBy: " ").filter { !["is", "and"].contains($0) }
        let id = parts[0]

        if parts.contains("at") {
          let coords = parts.last!.split(separator: ",").map { Int($0)! }
          clues[id] = Clue(id: id, coords: coords)
        } else if parts.contains("from") {
          let deltas = parts[1].split(separator: ",").map { Int($0)! }
          let baseId = parts.last!

          clues[id] = Clue(id: id, deltas: deltas, baseId: baseId)
        } else if parts.contains("between") {
          let betweenIds: [String] = parts.suffix(2)
          clues[id] = Clue(id: id, betweenIds: betweenIds)
        }
      }

      self.clues = clues
      self.lines = lines
    }

    func part1() -> String {
      let point = clues["SHOVEL"]!.resolve(for: clues)
      return "\(point.x),\(point.y)"
    }

    func part2() throws -> String {
      let clues = lines.map { $0.split(separator: " ") }
      var coordinates: [String] = []

      for axis in [0, 1] {
        var solver = Solver()

        func component(_ pair: Substring) -> Z3.Expression {
          let value = Int64(pair.split(separator: ",")[axis])!
          return Z3.Expression(Rational(value))
        }

        for parts in clues {
          let point = Z3.Expression.real(String(parts[0]))
          switch parts[2] {
          case "at":
            solver.add(point == component(parts[3]))
          case "between":
            let a = Z3.Expression.real(String(parts[3]))
            let b = Z3.Expression.real(String(parts[5]))
            solver.add(2 * point == a + b)
          default:  // A is dx,dy from B
            let base = Z3.Expression.real(String(parts[4]))
            solver.add(point == base + component(parts[2]))
          }
        }

        let target = Z3.Expression.real("X")

        switch solver.check(workLimit: 2_000_000) {
        case .satisfiable(let model):
          coordinates.append(try model.evaluate(target).description)
        case .unsatisfiable:
          return "Unresolved"
        case .unknown(let reason):
          throw reason
        }
      }

      return coordinates.joined(separator: ",")
    }
  }

  struct Clue {
    var id: String
    var point: Geometry.Point? = nil
    var dx: Int? = nil
    var dy: Int? = nil
    var baseId: String? = nil
    var betweenIds: [String]? = nil

    init(id: String, coords: [Int]) {
      self.id = id
      self.point = Geometry.Point(coords)
    }

    init(id: String, deltas: [Int], baseId: String) {
      self.id = id
      self.dx = deltas[0]
      self.dy = deltas[1]
      self.baseId = baseId
    }

    init(id: String, betweenIds: [String]) {
      self.id = id
      self.betweenIds = betweenIds
    }

    func resolve(for clues: [String: Clue]) -> Geometry.Point {
      if let point {
        return point
      }

      if let dx, let dy, let baseId, let baseStep = clues[baseId] {
        return baseStep.resolve(for: clues).add((dx: dx, dy: dy))
      }

      if let betweenIds {
        let p1 = clues[betweenIds[0]]!.resolve(for: clues)
        let p2 = clues[betweenIds[1]]!.resolve(for: clues)

        return Geometry.Point.between(p1, p2)
      }

      fatalError()
    }
  }
}
