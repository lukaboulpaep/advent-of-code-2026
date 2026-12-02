# Advent of Code 2026

My solutions to [Advent of Code 2026](https://adventofcode.com/2026), written in Zig while learning the language.

## Setup

You need [Nix](https://nixos.org/download/) with flakes enabled. The dev shell provides Zig 0.17 and ZLS 0.17, the Zig language server:

```sh
nix develop
```

## Puzzle inputs

Each day reads its input from `src/input/dayNN.txt`, for example `src/input/day01.txt`. Download yours from the puzzle page and save it there.

Advent of Code asks people not to share their inputs, so keep `src/input/` out of version control.

## Running a day

Pick the day with `-Dday`:

```sh
zig build run -Dday=1     # solve day 1 with your input
zig build test -Dday=1    # run day 1's tests against the puzzle examples
```

`zig build test` prints nothing when all tests pass. Add `--summary all` to see what ran.

