#!/bin/bash
set -e

# Check if year and day arguments are provided
if [ $# -lt 2 ]; then
  echo "Error: Year and day arguments are required"
  echo "Usage: $0 <year> <day>"
  exit 1
fi

YEAR=$1
DAY=$2
BRANCH=main

# Run from the repo root regardless of where the script is invoked
cd "$(dirname "$0")/.."

cd problems

# `git submodule update` leaves the submodule on a detached HEAD.
# Get back onto the branch (uncommitted changes carry over) so the commit lands on it.
if ! git symbolic-ref -q HEAD > /dev/null; then
  echo "problems submodule is detached; switching to ${BRANCH}"
  git checkout "${BRANCH}"
fi

if [ -n "$(git status --porcelain)" ]; then
  git add .
  git commit -m "feat: ${YEAR} day ${DAY}"
  git push
  echo "Committed and pushed changes in problems submodule"
else
  echo "No changes to commit in problems submodule"
fi

cd ..

# The submodule pointer change is left unstaged on purpose: GitHub Desktop
# treats an already-staged submodule pointer as uncommittable, so tick
# `problems` in Desktop (or `git add problems`) when committing advent-of-code.
