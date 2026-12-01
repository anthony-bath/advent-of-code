func generateCombinations(of length: Int, for sum: Int) -> [[Int]] {
  // Base case: only 1 variable left, it must equal the remaining sum
  if length == 1 {
    return [[sum]]
  }

  var results: [[Int]] = []

  // Try each possible value for the first variable (0 to sum)
  for value in 0 ... sum {
    let remaining = sum - value

    // Recursively get all combinations for the remaining variables
    let subCombinations = generateCombinations(
      of: length - 1,
      for: remaining
    )

    // Prepend the current value to each sub-combination
    for subCombo in subCombinations {
      results.append([value] + subCombo)
    }
  }

  return results
}
