import Algorithms
import Collections

extension Year2026 {
  struct Day12: AdventDay {
    var rooms: [String: Room]
    var roomSize: Int

    let westOpening: Geometry.Point
    let northOpening: Geometry.Point
    let eastOpening: Geometry.Point
    let southOpening: Geometry.Point

    enum Direction: Int, CaseIterable {
      case north = 0
      case east = 1
      case south = 2
      case west = 3

      func opposite() -> Direction {
        Direction(rawValue: (self.rawValue + 2) % 4)!
      }
    }

    init(data: String, lines: [String]) {
      let expr = #/"(?<name>[A-Za-z0-9])"/#
      let roomCount = data.ranges(of: "Room").count
      let stepSize = (lines.count + 2) / roomCount
      let roomSize = (stepSize - 5) / 2

      let westOpening = Geometry.Point(x: 0, y: roomSize / 2)
      let northOpening = Geometry.Point(x: roomSize / 2, y: 0)
      let eastOpening = Geometry.Point(x: roomSize - 1, y: roomSize / 2)
      let southOpening = Geometry.Point(x: roomSize / 2, y: roomSize - 1)
      let openings = [northOpening, eastOpening, southOpening, westOpening]

      var rooms: [String: Room] = [:]

      for i in stride(from: 0, to: lines.count, by: stepSize) {
        guard let name = try? expr.firstMatch(in: lines[i]).map({ String($0.output.name) }) else {
          continue
        }

        let recursiveTemplate = lines[(i + 2)...(i + 1 + roomSize)].map { $0.map(String.init) }
        let mundaneTemplate = lines[(i + 3 + roomSize)...(i + 2 + roomSize + roomSize)].map {
          $0.map(String.init)
        }

        var pathLengths: [[Int]] = Array(repeating: Array(repeating: Int.max, count: 4), count: 4)

        for (dir, point) in openings.enumerated() {
          let distances = Grid.getDistances(in: mundaneTemplate, from: point)
          let from: Direction = Direction(rawValue: dir)!

          for to in Direction.allCases {
            guard from != to else { continue }

            let toPoint = openings[to.rawValue]

            pathLengths[from.rawValue][to.rawValue] = distances[toPoint.y][toPoint.x]
            pathLengths[to.rawValue][from.rawValue] = distances[toPoint.y][toPoint.x]
          }
        }

        var lines: [String] = []

        for row in pathLengths {
          var line: String = ""

          for dist in row {
            if dist == Int.max {
              line += "-"
            } else {
              line += "\(dist)"
            }
          }

          lines.append(line)
        }

        print("Room \(name)")
        print(lines.joined(separator: "\n"))
        print()

        rooms[name] = Room(
          name: name,
          recursiveTemplate: recursiveTemplate,
          mundaneTemplate: mundaneTemplate,
          pathLengths: pathLengths
        )

      }

      self.westOpening = westOpening
      self.northOpening = northOpening
      self.eastOpening = eastOpening
      self.southOpening = southOpening
      self.rooms = rooms
      self.roomSize = roomSize
    }

    func part1() -> Int {
      var distanceByDepthByRoom: [Int: [String: Int]] = [:]

      for y in (0..<roomSize) {
        print("Start: x = \(0), y = \(y), Room: \(rooms["T"]!.recursiveTemplate[y][0])")

        let distance = getRecursiveDistances(
          from: Geometry.Point(x: 0, y: y),
          in: rooms["T"]!.recursiveTemplate
        )

        printDistance(distance)
        print()
      }

      return 0
    }

    func part2() -> Int {
      0
    }

    struct QueueItem: Hashable {
      var point: Geometry.Point
      var from: Direction
    }

    func getRecursiveDistances(from point: Geometry.Point, in template: [[String]]) -> [[Int]] {
      var queue: Deque<QueueItem> = []
      var visited: Set<QueueItem> = []
      var distance = Array(repeating: Array(repeating: Int.max, count: roomSize), count: roomSize)

      queue.append(QueueItem(point: point, from: .west))
      distance[point.y][point.x] = 0

      while queue.count > 0 {
        let next = queue.popFirst()!

        visited.insert(next)

        let neighbors = [
          next.point.topNeighbor,
          next.point.rightNeighbor,
          next.point.bottomNeighbor,
          next.point.leftNeighbor,
        ]

        print("At (\(next.point.x),\(next.point.y)) [\(template.at(next.point)!)]")
        for to in Direction.allCases {
          guard to != next.from else { continue }

          let room = rooms[template.at(next.point)!]!
          let steps = room.pathLengths[next.from.rawValue][to.rawValue]

          if steps == Int.max {
            print("  🅧 \(next.from) -> \(to)")
            continue
          }

          let neighbor = neighbors[to.rawValue]
          let neighborQueueItem = QueueItem(point: neighbor, from: to.opposite())
          guard template.at(neighbor) != nil, !visited.contains(neighborQueueItem) else { continue }

          print(
            "  ✔ \(next.from) -> \(to) [\(template.at(neighbor)!)] (\(neighbor.x),\(neighbor.y)) {\(steps)}"
          )

          if distance[neighbor.y][neighbor.x] > distance[next.point.y][next.point.x] + steps + 1 {
            distance[neighbor.y][neighbor.x] = distance[next.point.y][next.point.x] + steps + 1
          }

          queue.append(neighborQueueItem)
        }
      }

      return distance
    }

    func printDistance(_ distance: [[Int]]) {
      let maxValue = distance.joined().filter { $0 != Int.max }.max() ?? 0
      let width = String(maxValue).count + 1  // +1 leaves a space between cells

      func pad(_ s: String) -> String {
        String(repeating: " ", count: max(0, width - s.count)) + s
      }

      let output = distance.map { row in
        row.map { $0 == Int.max ? pad("#") : pad(String($0)) }.joined()
      }

      print()
      print(output.joined(separator: "\n"))
      print()
    }

    struct Room {
      let name: String
      let recursiveTemplate: [[String]]
      let mundaneTemplate: [[String]]
      let pathLengths: [[Int]]
    }
  }
}
