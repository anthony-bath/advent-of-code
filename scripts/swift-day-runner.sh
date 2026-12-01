#!/bin/bash

BENCHMARK=false

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -b)
      BENCHMARK=true
      shift # Remove -b from processing
      ;;
    *)
      # Store non-flag arguments in an array
      ARGS+=("$1")
      shift
      ;;
  esac
done

cd swift || exit 1
if [ "$BENCHMARK" = true ]; then
  swift run -c release AdventOfCode "${ARGS[@]}" --benchmark
else
  swift run AdventOfCode "${ARGS[@]}"
fi
