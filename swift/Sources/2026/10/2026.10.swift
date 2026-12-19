import Algorithms
import Collections

extension Year2026 {
  struct Day10: AdventDay {
    var regions: [Region]

    init(data _: String, lines: [String]) {
      var regions: [Region] = []
      var layout: [[String]] = []
      var robots: [Geometry.Point] = []
      var shelters: [Geometry.Point] = []

      for line in lines {
        if line.isEmpty {
          regions.append(Region(layout, robots, shelters))
          layout = []
          robots = []
          shelters = []
          continue
        }

        let cells = line.map { String($0) }
        let y = layout.count

        for (x, cell) in cells.enumerated() {
          switch cell {
          case "@":
            robots.append(Geometry.Point(x: x, y: y))
          case "S":
            shelters.append(Geometry.Point(x: x, y: y))
          default:
            break
          }
        }

        layout.append(cells)
      }

      regions.append(Region(layout, robots, shelters))

      self.regions = regions
    }

    func part1() -> Int {
      var distances: [Int] = []

      for region in regions {
        var total = 0

        for (i, robot) in region.robots.enumerated() {
          let distance = bfs(from: robot, in: region.layout)
          let shelter = region.shelters[i]
          total += distance[shelter.y][shelter.x]
        }

        distances.append(total)
      }

      return distances.reduce(1, *)
    }

    func part2() -> Int {
      var counts: [Int] = []

      for region in regions {
        let grid = region.layout
        var distances: [[[Int]]] = []

        for shelter in region.shelters {
          distances.append(bfs(from: shelter, in: grid))
        }

        func h(_ positions: [Geometry.Point]) -> Int {
          positions.enumerated().map { distances[$0][$1.y][$1.x] }.max()!
        }

        var queue: Heap<State> = []
        var bestCost: [[Geometry.Point]: Int] = [region.robots: 0]
        let initial = State(positions: region.robots, g: 0, h: h(region.robots))

        queue.insert(initial)

        while let state = queue.popMin() {
          guard state.g == bestCost[state.positions] else { continue }  // stale entries

          if state.positions.enumerated().allSatisfy({ $1 == region.shelters[$0] }) {
            counts.append(state.g)
            break
          }

          for command in ["L", "R", "U", "D"] {
            var dy = 0
            var dx = 0

            switch command {
            case "L": dx = -1
            case "R": dx = 1
            case "U": dy = -1
            case "D": dy = 1
            default: break
            }

            let np = state.positions.map { pos in
              let next = pos.add((dx: dx, dy: dy))
              guard let cell = grid.at(next), cell != "#" else { return pos }
              return next
            }

            let ng = state.g + 1

            if !bestCost.keys.contains(np) || (ng < bestCost[np]!) {
              queue.insert(State(positions: np, g: ng, h: h(np)))
              bestCost[np] = ng
            }
          }
        }
      }

      return counts.reduce(1, *)
    }

    private func bfs(from start: Geometry.Point, in grid: [[String]]) -> [[Int]] {
      var distance = Array(
        repeating: Array(repeating: Int.max, count: grid[0].count),
        count: grid.count
      )
      var queue: Deque<Geometry.Point> = [start]
      distance[start.y][start.x] = 0

      while let next = queue.popFirst() {
        for neighbor in next.cardinalNeighbors {
          guard let cell = grid.at(neighbor), cell != "#" else { continue }
          guard distance[neighbor.y][neighbor.x] == Int.max else { continue }

          distance[neighbor.y][neighbor.x] = distance[next.y][next.x] + 1
          queue.append(neighbor)
        }
      }

      return distance
    }

    struct Region {
      var layout: [[String]]
      var robots: [Geometry.Point]
      var shelters: [Geometry.Point]

      init(_ layout: [[String]], _ robots: [Geometry.Point], _ shelters: [Geometry.Point]) {
        self.layout = layout
        self.robots = robots
        self.shelters = shelters
      }
    }

    struct State: Comparable {
      var positions: [Geometry.Point]
      var g: Int
      var h: Int

      var f: Int { g + h }

      static func < (lhs: State, rhs: State) -> Bool {
        (lhs.f, lhs.h) < (rhs.f, rhs.h)
      }

      static func == (lhs: State, rhs: State) -> Bool {
        (lhs.f, lhs.h) == (rhs.f, rhs.h)
      }
    }
  }
}
