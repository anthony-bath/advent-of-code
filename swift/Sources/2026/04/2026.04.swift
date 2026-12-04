import Algorithms

extension Year2026 {
  struct Day04: AdventDay {
    let BLANK = UInt8(ascii: "?")
    let barcodes: [[UInt8]]

    init(data _: String, lines: [String]) {
      barcodes = lines.map { Array($0.utf8) }
    }

    func findMinInstructions(for barcode: [UInt8]) -> Int {
      guard barcode.count > 1 else { return barcode.count }

      candidate: for n in 1..<barcode.count {
        for offset in 0..<n {
          var expected = BLANK

          for i in stride(from: offset, to: barcode.count, by: n) {
            let color = barcode[i]
            if color == BLANK { continue }
            if expected != BLANK && color != expected { continue candidate }

            expected = color
          }
        }

        return n
      }

      return barcode.count
    }

    func part1() -> Int {
      barcodes.map(findMinInstructions).reduce(0, +)
    }

    func part2() -> Int {
      findMinInstructions(for: barcodes.flatMap { $0 })
    }
  }
}
