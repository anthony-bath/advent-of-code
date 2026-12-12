import Testing

@testable import AdventOfCode

struct RangeTests {
  @Test func splitAtCut() {
    let range = 2..<9
    let middle = range.split(at: 5)
    #expect(middle.lower == 2..<5)
    #expect(middle.upper == 5..<9)

    let below = range.split(at: Int.min)
    #expect(below.lower == 2..<2)
    #expect(below.upper == range)

    let above = range.split(at: Int.max)
    #expect(above.lower == range)
    #expect(above.upper == 9..<9)
  }

  @Test func mergeUnsortedRanges() {
    let ranges = [12..<14, 4..<7, 2..<5, 3..<4, 7..<9, 11..<11]
    #expect(mergeRanges(ranges) == [2..<9, 12..<14])
    #expect(mergeRanges([3..<3]).isEmpty)
  }
}
