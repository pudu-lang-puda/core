---
type: module
path: "website/src/Site/View/Home.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, home]
aliases: [Home page, Landing]
---

# Home

## Purpose

The home page: what the package is, how it is installed and measured, the newest post and the tutorials, and where to go next.

Depends on [[website/src/Site/Blog/Post]], [[website/src/Site/Constants]], and [[website/src/Site/View/Parts]]. [[website/programs/Publish]] draws it.

## Exports

- `page(posts: &Array[Post]) -> Html`: the page, from the posts.

## Sections, in order

1. **Notice.** An aside that says no release is published yet and that the package installs from source, with a link to the project status.
2. **Hero.** The title, a lead, and two buttons: Get started and API reference. The position-encoding picture is its background.
3. **Start.** A line for a new reader, and a button to the first tutorial.
4. **Stories.** The newest post, with its date as its origin, and the two tutorials in the constant `TUTORIALS`: `Train a small model` and `Generate text from a model`. Each tutorial card is labelled `Tutorial`. The stories row holds no example programs.
5. **Invitation.** A band that asks for help, with a link to the community page.
6. **Features.** Four items: one package, gradients to any order, CPU and Apple GPU, and errors you can read.
7. **Install.** A panel on its own, with no program beside it. Two questions: the system (macOS, Linux, Windows) and where the kernels run (CPU, Apple GPU). Each backend shows its own commands and a note.
8. **Measurements.** A table of four measured rows, with the columns Workload, Interpreted, Native, and Apple GPU. The Apple GPU cell is a dash where the GPU is not measured. The table is headed `Measured on an Apple M1`, with the conditions, and links to the measurements page.
9. **Onward.** Three items: the reference, the tutorials, and the repository.

## Invariants

- The four measurements are constants in the module. Nothing runs a benchmark while the site is built.
- The page holds no unit list and no first program. No rank or layer count is used as a label, here or in the docs.
- The newest post is the first post in the list the publisher gives. The publisher sorts them newest first.

## Grill Log

- **Q:** Why are the measurements constants and not computed at build time?
  **A:** Computing them needs the native toolchain and the hardware they were taken on. _Rationale:_ the page quotes a fixed result with its conditions. _Rejected:_ running the benchmarks during the build. **Status:** RESOLVED

- **Q:** Why does the install panel have two questions and not a single list?
  **A:** The system and the backend choose different commands. _Rationale:_ the reader answers both and gets one set of commands. _Rejected:_ a list of every combination. **Status:** RESOLVED

- **Q:** Why does the stories row show one post and not the whole list?
  **A:** The blog index holds the whole list, one click away. _Rationale:_ the home page shows the newest post and two tutorials. _Rejected:_ every post on the home page. **Status:** RESOLVED

- **Q:** Why does the install panel stand alone?
  **A:** The panel answers one question, how to install. _Rationale:_ a program beside the commands competed with them. _Rejected:_ a first program beside the panel. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Constants]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
