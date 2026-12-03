import Algorithms

extension Year2026 {
  struct Day03: AdventDay {
    var map: [[String]]

    init(data _: String, lines: [String]) {
      map = lines.map { $0.map { String($0) } }
    }

    func part1() -> Int {
      let H = map.count
      let W = map[0].count

      var squares = 0

      for y in (0..<(H - 1)) {
        for x in (0..<(W - 1)) {
          guard map[y][x] == "#" else { continue }

          let size = min(H - y - 1, W - x - 1)

          for s in (1...size) {
            guard map[y][x + s] == "#" else { continue }
            guard map[y + s][x] == "#" else { continue }
            guard map[y + s][x + s] == "#" else { continue }

            squares += 1
          }
        }
      }

      return squares
    }

    func part2() -> Int {
      let trees = map.map { $0.map { $0 == "#" } }

      let H = map.count
      let W = map[0].count

      var treePoints: [(x: Int, y: Int)] = []

      for y in (0..<H) {
        for x in (0..<W) {
          if trees[y][x] {
            treePoints.append((x: x, y: y))
          }
        }
      }

      var squares = 0

      for (i, a) in treePoints.enumerated() {
        for b in treePoints[(i + 1)...] {
          let dy = b.y - a.y
          if dy > a.x { break }

          let dx = b.x - a.x
          guard dx > 0, b.y + dx < H else { continue }

          if trees[a.y + dx][a.x - dy] && trees[b.y + dx][b.x - dy] {
            squares += 1
          }
        }
      }

      return squares
    }
  }
}
