extension Range {
  /// Splits at the first value of the upper half, clamping the cut to the bounds.
  func split(at cut: Bound) -> (lower: Range<Bound>, upper: Range<Bound>) {
    let boundary = Swift.min(Swift.max(cut, lowerBound), upperBound)
    return (lowerBound..<boundary, boundary..<upperBound)
  }
}

/// Returns sorted, nonempty ranges with overlapping or touching ranges combined.
func mergeRanges<Bound: Comparable>(_ ranges: [Range<Bound>]) -> [Range<Bound>] {
  let sorted = ranges.filter { !$0.isEmpty }.sorted { $0.lowerBound < $1.lowerBound }
  var merged: [Range<Bound>] = []

  for range in sorted {
    if let last = merged.last, range.lowerBound <= last.upperBound {
      merged[merged.count - 1] = last.lowerBound..<max(last.upperBound, range.upperBound)
    } else {
      merged.append(range)
    }
  }

  return merged
}
