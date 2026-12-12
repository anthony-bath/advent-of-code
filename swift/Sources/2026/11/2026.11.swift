import Algorithms

extension Year2026 {
  struct Day11: AdventDay {
    var instructions: [Instruction]

    init(data _: String, lines: [String]) {
      var instructions: [Instruction] = []

      for line in lines {
        let parts = line.components(separatedBy: " ")
        let operation: Operation
        var condition: Condition?

        if parts[2] == "acc" {
          operation = .add(Int(parts[4])!)
        } else {
          operation = .subtractFrom(Int(parts[2])!)
        }

        if parts.count == 9 {
          let threshold = Int(parts[8])!
          condition = parts[7] == ">" ? .greaterThan(threshold) : .lessThan(threshold)
        }

        instructions.append(Instruction(condition: condition, operation: operation))
      }

      self.instructions = instructions
    }

    func part1() -> Int {
      instructions.reduce(2026) { $1.execute($0) }
    }

    func part2() -> Int {
      var inputs = [2026..<2027]

      for instruction in instructions.reversed() {
        inputs = instruction.values(leadingTo: inputs)
      }

      return inputs.reduce(0) { $0 + $1.count }
    }

    enum Operation {
      case add(Int)
      case subtractFrom(Int)

      func apply(_ acc: Int) -> Int {
        switch self {
        case .add(let k): acc + k
        case .subtractFrom(let k): k - acc
        }
      }

      func inverseRange(_ target: Range<Int>) -> Range<Int> {
        switch self {
        case .add(let k):
          (target.lowerBound - k)..<(target.upperBound - k)
        case .subtractFrom(let k):
          (k - (target.upperBound - 1))..<(k - target.lowerBound + 1)
        }
      }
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
        switch self {
        case .lessThan(let threshold):
          let halves = range.split(at: threshold)
          return SplitResult(executed: halves.lower, skipped: halves.upper)

        case .greaterThan(let threshold):
          let cut = threshold < range.upperBound ? threshold + 1 : range.upperBound
          let halves = range.split(at: cut)

          return SplitResult(executed: halves.upper, skipped: halves.lower)
        }
      }
    }

    struct SplitResult {
      let executed: Range<Int>
      let skipped: Range<Int>
    }

    struct Instruction {
      let condition: Condition?
      let operation: Operation

      func execute(_ acc: Int) -> Int {
        if let condition {
          return condition.satisfies(acc) ? operation.apply(acc) : acc
        }

        return operation.apply(acc)
      }

      func values(leadingTo targets: [Range<Int>]) -> [Range<Int>] {
        var candidates: [Range<Int>] = []

        for target in targets {
          let before = operation.inverseRange(target)

          if let condition {
            candidates.append(condition.split(before).executed)
            candidates.append(condition.split(target).skipped)
          } else {
            candidates.append(before)
          }
        }

        return mergeRanges(candidates)
      }
    }
  }
}
