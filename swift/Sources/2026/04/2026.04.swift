import Algorithms

extension Year2026 {
  struct Day04: AdventDay {
    var data: String
    var lines: [String]

    func part1() -> Int {
      var total = 0

      for line in lines {
        let chars = line.map { $0 }
        var colors: Set<String.Element> = []
        var blanks = 0

        for char in chars {
          if char == "?" {
            blanks += 1
          } else {
            colors.insert(char)
          }
        }

        if colors.count <= 1 {
          total += 1
          continue
        }

        var n = colors.count

        while n <= 8 {
          let parts = chars.chunked(into: n)
          var satisfied = true

          for i in stride(from: 0, to: n, by: 1) {
            let result = parts.allSatisfy { p1 in
              return parts.allSatisfy { p2 in
                return i >= p1.count || i >= p2.count || p2[i] == p1[i] || p2[i] == "?"
                  || p1[i] == "?"
              }
            }

            if !result {
              satisfied = false
              break
            }
          }

          if satisfied {
            break
          } else {
            n += 1
          }
        }

        total += n
      }

      return total
    }

    func part2() -> Int {
      var n = 10
      let chars = lines.joined().map { $0 }

      while n < 2000 {
        let parts = chars.chunked(into: n)
        var satisfied = true

        for i in stride(from: 0, to: n, by: 1) {
          let result = parts.allSatisfy { p1 in
            return parts.allSatisfy { p2 in
              return i >= p1.count || i >= p2.count || p2[i] == p1[i] || p2[i] == "?"
                || p1[i] == "?"
            }
          }

          if !result {
            satisfied = false
            break
          }
        }

        if satisfied {
          return n
        } else {
          n += 1
        }
      }

      return 0
    }
  }
}
