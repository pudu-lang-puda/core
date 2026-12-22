---
type: program
path: "website/Examples.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [program, website, examples, check]
aliases: [Examples, Examples.pudu]
---

# Examples

## Purpose

Checks the programs printed in the learning section and the blog. Each program that declares a module is run, and its output is compared with the output printed after it in the same document. A printed program that does not run as written, or whose output has changed, stops the check.

## Public surface

- Command `pudu run website/Examples.pudu`, from the repository's root, so that the `Kit` module resolves. Page names given as arguments limit the check to those documents. With no arguments every document is checked.
- Reads: every Markdown file under `website/docs/learn/` and `website/docs/blog/`.
- Writes: `.build/examples/`, one `.pudu` file per checked block, named by its document and its position in the document. The `.build/` folder is ignored at the repository root, so these files are never committed.
- Prints one line per checked program, `ok` with its name, and then `checked N programs`. On failure it prints the document and the program's name, then the first line that differs or the run's error, and exits with 1.

## Behaviour

- A checked block is a fenced block whose language is `pudu` and whose first declaration is a `module` line. Blocks without a module line are fragments and are not run.
- The output block of a checked block is the next fenced `text` block before the next program in the document. It must exist.
- The program is written to `.build/examples/`, then run from the repository's root.
- The run's standard output is compared with the output block line by line. Lines must be equal in order and in count.

## Invariants

- A checked block with no output block, a failed run, or a line that differs stops the check. The message names the document and the program.
- Timings are never printed in a checked block. A program that prints a time is not checked.
- The check writes only into `.build/`. No document is changed.

## Grill Log

- **Q:** Why are outputs compared exactly?
  **A:** Random numbers come from seeded streams, so a tutorial prints the same digits on every run, and an exact comparison is a real test. _Rationale:_ a printed result that drifts is a change the reader would see. _Rejected:_ comparing with a tolerance, which would accept a changed digit. **Status:** RESOLVED

- **Q:** Why are timings kept out of checked blocks?
  **A:** A time differs on every run and on every machine, so it can never match. _Rationale:_ a checked output must be the same on every run. _Rejected:_ masking the time before the comparison, which would hide other changes. **Status:** RESOLVED

- **Q:** Why must a checked program have an output block?
  **A:** A program with no printed output is checked only for running, and a changed result would pass unseen. _Rationale:_ every printed program states what it should print. _Rejected:_ running a program without a comparison. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
