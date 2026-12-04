import ArgumentParser
import Foundation

let allChallenges: [any AdventYear] = [
  Year2023(),
  Year2024(),
  Year2025(),
  Year2026(),
]

@main
struct AdventOfCode: AsyncParsableCommand {
  @Argument(help: "The year of the challenge. For 2023, use '2023'.")
  var year: Int

  @Argument(help: "The day of the challenge. For December 1st, use '1'.")
  var day: Int

  @Flag(help: "Benchmark the time taken by the solution")
  var benchmark: Bool = false

  var selectedChallenge: any AdventDay {
    allChallenges.first(where: { $0.year == year })!.days.first(where: { $0.day == day })!
  }

  func run<T>(part: () async throws -> T, named: String) async {
    var result: Result<T, Error>?
    let timing = await ContinuousClock().measure {
      do {
        result = try .success(await part())
      } catch {
        result = .failure(error)
      }
    }
    let style = Duration.UnitsFormatStyle(
      allowedUnits: [.seconds, .milliseconds, .microseconds],
      width: .narrow,
      maximumUnitCount: 1,
      fractionalPart: .show(length: 3)
    )
    let label = "\(named) (\(timing.formatted(style)))"
    switch result! {
    case .success(let success):
      print("\(label): \(success)")
    case .failure(let failure as PartUnimplemented):
      print("\(label): Day \(failure.day) part \(failure.part) unimplemented")
    case .failure(let failure):
      print("\(label): Failed with error: \(failure)")
    }
  }

  func run() async throws {
    let challenges = [selectedChallenge]
    #if DEBUG
      let configuration = "DEBUG"
    #else
      let configuration = "RELEASE"
    #endif

    for challenge in challenges {
      print("\n[\(configuration)] Advent of Code \(year) Day \(challenge.day)\n")

      await run(part: challenge.part1, named: "Part 1")
      await run(part: challenge.part2, named: "Part 2")

      #if DEBUG
        if benchmark {
          print("Looks like you're benchmarking debug code. Try swift run -c release")
        }
      #endif
    }
  }
}
