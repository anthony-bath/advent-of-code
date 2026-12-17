import Algorithms

extension Year2026 {
  struct Day09: AdventDay {
    var board: [[String]]

    init(data _: String, lines: [String]) {
      board = lines.map { $0.map(String.init) }
    }

    func part1() -> Int {
      var options = initialOptions()
      guard resolve(&options) != nil else { return -1 }
      return getPrintCost(for: options)
    }

    func part2() -> Int {
      var options = initialOptions()
      var updated = false

      repeat {
        updated = false
        let unresolved =
          options
          .filter { $0.value.count > 1 }
          .sorted { $0.value.count < $1.value.count }

        for (point, _) in unresolved {
          // An earlier choice may have settled this point already.
          guard let tiles = options[point], tiles.count > 1 else { continue }
          var remaining: [String] = []

          for tile in tiles {
            var attempt = options
            attempt[point] = [tile]

            guard let settled = resolve(&attempt, from: point) else { continue }
            if hasSmallLoop(in: attempt, from: settled) { continue }

            remaining.append(tile)
          }

          guard remaining.count < tiles.count else { continue }
          options[point] = remaining
          updated = true

          guard let settled = resolve(&options, from: point) else { return -1 }
          if hasSmallLoop(in: options, from: settled) { return -1 }
        }
      } while updated

      guard options.values.allSatisfy({ $0.count == 1 }) else { return -1 }
      return getPrintCost(for: options)
    }

    private func initialOptions() -> [Geometry.Point: [String]] {
      let allTiles = trace.keys.filter { $0 != "#" }
      var options: [Geometry.Point: [String]] = [:]

      for (y, row) in board.enumerated() {
        for (x, tile) in row.enumerated() where tile != "#" {
          let point = Geometry.Point(x: x, y: y)
          options[point] = tile == "." ? allTiles : [tile]
        }
      }

      return options
    }

    // Return the points settled in this pass, or nil if a point runs out of options.
    private func resolve(
      _ options: inout [Geometry.Point: [String]], from changed: Geometry.Point? = nil
    ) -> [Geometry.Point]? {
      var settled: [Geometry.Point] = []
      var pending: Set<Geometry.Point>

      if let changed {
        pending = [changed]
      } else {
        pending = Set(options.keys)
      }

      while let point = pending.popFirst() {
        let tiles = options[point]!
        let adjacent = neighbors(of: point)
        var remaining = tiles

        for neighbor in adjacent {
          let otherTiles = options[neighbor.point] ?? ["#"]

          remaining = remaining.filter { tile in
            guard let trace1 = trace[tile] else { return false }

            return otherTiles.contains { other in
              guard let trace2 = trace[other] else { return false }
              return fits(trace1, beside: trace2, facing: neighbor.direction)
            }
          }
        }

        guard !remaining.isEmpty else { return nil }
        if remaining.count == 1 { settled.append(point) }

        guard point == changed || remaining.count < tiles.count else { continue }
        options[point] = remaining

        for neighbor in adjacent where (options[neighbor.point]?.count ?? 0) > 1 {
          pending.insert(neighbor.point)
        }
      }

      return settled
    }

    private func getPrintCost(for options: [Geometry.Point: [String]]) -> Int {
      let baseCost = ["|": 2, "-": 3, "F": 5, "7": 7, "L": 11, "J": 13]
      var cost = 0

      for (point, tiles) in options where tiles.count == 1 {
        cost += (1 + point.y + 1000 * point.x) * baseCost[tiles[0]]!
      }

      return cost
    }

    private func neighbors(of point: Geometry.Point) -> [Neighbor] {
      [
        Neighbor(point: point.leftNeighbor, direction: .west),
        Neighbor(point: point.topNeighbor, direction: .north),
        Neighbor(point: point.rightNeighbor, direction: .east),
        Neighbor(point: point.bottomNeighbor, direction: .south),
      ]
    }

    private func fits(_ candidate: Dir, beside neighbor: Dir, facing: Dir) -> Bool {
      return candidate.contains(facing) == neighbor.contains(facing.opposite)
    }

    private func hasSmallLoop(
      in options: [Geometry.Point: [String]], from points: [Geometry.Point]
    ) -> Bool {
      var visited: Set<Geometry.Point> = []

      for start in points where !visited.contains(start) {
        var point = start
        var previous: Geometry.Point?
        var length = 0

        while let tiles = options[point], tiles.count == 1 {
          guard visited.insert(point).inserted else { break }
          guard let directions = trace[tiles[0]] else { break }
          guard
            let next = neighbors(of: point).first(where: {
              $0.point != previous && directions.contains($0.direction)
            })
          else { break }

          previous = point
          point = next.point
          length += 1

          if point == start { return length < options.count }
        }
      }

      return false
    }

    let trace: [String: Dir] = [
      "-": [.east, .west],
      "|": [.north, .south],
      "L": [.north, .east],
      "J": [.north, .west],
      "F": [.south, .east],
      "7": [.south, .west],
      "#": [],
    ]

    struct Dir: OptionSet, Hashable {
      let rawValue: UInt8

      static let north = Dir(rawValue: 1)
      static let east = Dir(rawValue: 2)
      static let south = Dir(rawValue: 4)
      static let west = Dir(rawValue: 8)

      var opposite: Dir {
        Dir(rawValue: ((rawValue << 2) | (rawValue >> 2)) & 0b1111)
      }
    }

    struct Neighbor {
      let point: Geometry.Point
      let direction: Dir
    }
  }
}
