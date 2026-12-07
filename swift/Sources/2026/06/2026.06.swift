import Algorithms
import Foundation

extension Year2026 {
  struct Day06: AdventDay {
    var graph: [Int: Set<Int>] = [:]

    init(data _: String, lines: [String]) {
      for line in lines {
        let parts = line.components(separatedBy: "-")

        if let from = Int(parts[0]) {
          let tos = parts[1].components(separatedBy: ",")

          for to in tos {
            if let to = Int(to) {
              graph[from, default: []].insert(to)
              graph[to, default: []].insert(from)
            }
          }
        }
      }
    }

    func part1() -> Int {
      let corners = graph.keys.filter { graph[$0]!.count == 2 }
      let cornerDistances = corners.map { distances(graph: graph, source: $0) }
      guard let firstCorner = cornerDistances.first else { fatalError("No corners found") }

      for (id, distance) in firstCorner {
        if cornerDistances.dropFirst().allSatisfy({ $0[id] == distance }) {
          return id
        }
      }

      fatalError("No center node found")
    }

    func part2() -> String {
      let point = coordinates(
        of: 2026,
        anchors: [
          1: .init(x: 47, y: 30),
          2: .init(x: 29, y: 59),
          3: .init(x: 56, y: 35),
        ])

      return "\(point.x),\(point.y)"
    }

    func coordinates(of target: Int, anchors: [Int: Geometry.Point]) -> Geometry.Point {
      let WIDTH = 40
      let corners = graph.keys.filter { graph[$0]!.count == 2 }
      let distanceFromCorner = Dictionary(
        uniqueKeysWithValues: corners.map {
          ($0, distances(graph: graph, source: $0))
        })

      for leftCornerId in corners {
        // treat this left corner as (0,0) and adjacent right corner as (WIDTH, 0)
        let distanceFromLeft = distanceFromCorner[leftCornerId]!
        let adjacentCorners = corners.filter { distanceFromLeft[$0] == WIDTH }

        for rightCornerId in adjacentCorners {
          let distanceFromRight = distanceFromCorner[rightCornerId]!

          func localPoint(_ id: Int) -> Geometry.Point {
            // calculates the coordinate for the given light id
            // in this local coordinate system using the distances
            // from the selected left and right corners
            guard let leftDist = distanceFromLeft[id], let rightDist = distanceFromRight[id] else {
              fatalError("Distance(s) not found for: \(id)")
            }

            let x = (leftDist - rightDist + WIDTH) / 2
            return .init(x: x, y: leftDist - x)
          }

          // get the offset for light 1 between it's local coordinate
          // and actual coordinate, and then compare all anchors
          // by adding the offset to their local point
          let offset = anchors[1]!.diff(localPoint(1))
          if anchors.allSatisfy({ localPoint($0.key).add(offset) == $0.value }) {
            return localPoint(target).add(offset)
          }
        }
      }

      fatalError("No grid orientation matches the anchor lights")
    }

    func distances(graph: [Int: Set<Int>], source: Int) -> [Int: Int] {
      var dist = [source: 0]
      var queue = [source]
      var head = 0

      while head < queue.count {
        let id = queue[head]
        head += 1

        let nextDistance = dist[id]! + 1
        for to in graph[id, default: []] {
          guard dist[to] == nil else { continue }
          dist[to] = nextDistance
          queue.append(to)
        }
      }

      return dist
    }
  }
}
