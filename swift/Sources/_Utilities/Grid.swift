import Collections

enum Grid {

  static func getDistances(in grid: [[String]], from point: Geometry.Point) -> [[Int]] {
    var queue: Deque<Geometry.Point> = []
    var visited: Set<Geometry.Point> = []
    var distance = Array(
      repeating: Array(repeating: Int.max, count: grid[0].count), count: grid.count)

    queue.append(point)
    distance[point.y][point.x] = 0

    while queue.count > 0 {
      let next = queue.popFirst()!

      visited.insert(next)

      for neighbor in next.cardinalNeighbors {
        guard !visited.contains(neighbor) else { continue }
        guard grid.at(neighbor) == "." else { continue }

        if distance[neighbor.y][neighbor.x] > distance[next.y][next.x] + 1 {
          distance[neighbor.y][neighbor.x] = distance[next.y][next.x] + 1
          queue.append(neighbor)
        }
      }
    }

    return distance
  }
}
