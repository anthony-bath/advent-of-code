import Algorithms
import Collections

extension Year2026 {
  struct Day12: AdventDay {
    let rooms: [String: Room]
    let roomSize: Int
    let openings: [Geometry.Point]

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

        var mLengths: [[Int]] = Array(repeating: Array(repeating: Int.max, count: 4), count: 4)

        for (from, point) in openings.enumerated() {
          let distances = Grid.getDistances(in: mundaneTemplate, from: point)
          for (to, target) in openings.enumerated() where from != to {
            mLengths[from][to] = distances[target.y][target.x]
          }
        }

        rooms[name] = Room(recursiveTemplate: recursiveTemplate, mLengths: mLengths)
      }

      self.openings = openings
      self.rooms = rooms
      self.roomSize = roomSize
    }

    func part1() -> Int {
      var distances = rooms.mapValues(\.mLengths)

      for _ in 1...9 {
        distances = rooms.mapValues { room in
          getRecursiveDistances(for: room.recursiveTemplate, with: distances)
        }
      }

      return distances["T"]![Direction.west.rawValue][Direction.east.rawValue]
    }

    struct QueueItem: Comparable {
      let distance: Int
      let point: Geometry.Point
      let entry: Direction

      static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.distance, lhs.point.y, lhs.point.x, lhs.entry.rawValue)
          < (rhs.distance, rhs.point.y, rhs.point.x, rhs.entry.rawValue)
      }
    }

    func getRecursiveDistances(for template: [[String]], with openingLengths: [String: [[Int]]])
      -> [[Int]]
    {
      var rLengths = Array(repeating: Array(repeating: Int.max, count: 4), count: 4)

      for start in Direction.allCases {
        let from = start.rawValue
        let point = openings[from]

        var distance = Array(
          repeating: Array(
            repeating: Array(repeating: Int.max, count: roomSize),
            count: roomSize
          ),
          count: 4
        )

        var queue = Heap<QueueItem>()
        distance[from][point.y][point.x] = 0
        queue.insert(QueueItem(distance: 0, point: point, entry: start))

        while let next = queue.popMin() {
          let point = next.point
          let entry = next.entry.rawValue
          guard next.distance == distance[entry][point.y][point.x] else { continue }

          let lengths = openingLengths[template.at(point)!]![entry]
          let neighbors = [
            point.topNeighbor, point.rightNeighbor, point.bottomNeighbor, point.leftNeighbor,
          ]

          for exit in Direction.allCases where exit != next.entry {
            let to = exit.rawValue
            guard lengths[to] != Int.max else { continue }

            let total = next.distance + lengths[to]
            if point == openings[to] {
              // Stop at the outer opening. Only crossing into another subroom costs a step.
              if from != to {
                rLengths[from][to] = min(rLengths[from][to], total)
              }

              continue
            }

            let neighbor = neighbors[to]
            guard template.at(neighbor) != nil else { continue }

            let side = exit.opposite()
            let newDistance = total + 1
            guard newDistance < distance[side.rawValue][neighbor.y][neighbor.x] else { continue }

            distance[side.rawValue][neighbor.y][neighbor.x] = newDistance
            queue.insert(QueueItem(distance: newDistance, point: neighbor, entry: side))
          }
        }
      }

      return rLengths
    }

    struct Room {
      let recursiveTemplate: [[String]]
      let mLengths: [[Int]]
    }
  }
}
