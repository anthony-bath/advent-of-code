import Algorithms

extension Year2026 {
  struct Day11: AdventDay {
    var instructions: [Instruction]

    init(data _: String, lines: [String]) {
      var instructions: [Instruction] = []

      for line in lines {
        let parts = line.components(separatedBy: " ")
        let operation: (Int) -> Int
        var condition: Condition?
        let opValue = Int(parts[parts[2] == "acc" ? 4 : 2])!
        let inverseOperation: (Int) -> Int

        if parts[2] == "acc" {
          operation = { $0 + opValue }
          inverseOperation = { $0 - opValue }
        } else {
          operation = { opValue - $0 }
          inverseOperation = { opValue - $0 }
        }

        if parts.count == 9 {
          let threshold = Int(parts[8])!
          condition = parts[7] == ">" ? .greaterThan(threshold) : .lessThan(threshold)
        }

        instructions.append(
          Instruction(
            condition: condition,
            operation: operation,
            inverseOperation: inverseOperation
          )
        )
      }

      self.instructions = instructions
    }

    func part1() -> Int {
      instructions.reduce(2026) { $1.execute($0) }
    }

    func part2() -> Int {
      var inputs = RangeSet(2026..<2027)

      for instruction in instructions.reversed() {
        var nextInputs = RangeSet<Int>()

        for range in inputs.ranges {
          let a = instruction.inverseOperation(range.lowerBound)
          let b = instruction.inverseOperation(range.upperBound - 1)
          let before = min(a, b)..<(max(a, b) + 1)

          if let condition = instruction.condition {
            nextInputs.insert(contentsOf: condition.split(before).executed)
            nextInputs.insert(contentsOf: condition.split(range).skipped)
          } else {
            nextInputs.insert(contentsOf: before)
          }
        }

        inputs = nextInputs
      }

      return inputs.ranges.reduce(0) { $0 + $1.count }
    }

    enum Condition {
      case lessThan(Int)
      case greaterThan(Int)

      func satisfies(_ value: Int) -> Bool {
        switch self {
        case .lessThan(let threshold): value < threshold
        case .greaterThan(let threshold): value > threshold
        }
      }

      func split(_ range: Range<Int>) -> SplitResult {
        let low = range.lowerBound
        let high = range.upperBound

        switch self {
        case .lessThan(let threshold):
          let cut = min(max(threshold, low), high)
          return SplitResult(executed: low..<cut, skipped: cut..<high)

        case .greaterThan(let threshold):
          let cut = threshold >= high ? high : max(threshold + 1, low)
          return SplitResult(executed: cut..<high, skipped: low..<cut)
        }
      }
    }

    struct SplitResult {
      let executed: Range<Int>
      let skipped: Range<Int>
    }

    struct Instruction {
      let condition: Condition?
      let operation: (Int) -> Int
      let inverseOperation: (Int) -> Int

      func execute(_ acc: Int) -> Int {
        if let condition {
          return condition.satisfies(acc) ? operation(acc) : acc
        }

        return operation(acc)
      }
    }
  }
}
