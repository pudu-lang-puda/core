---
type: program
path: "website/Edge.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [program, website, edge]
aliases: [Edge program, Edge.pudu]
---

# Edge

## Purpose

Answers one request over the catalogue: the explorer, the search suggestions, or the not-found page. It is compiled to C11 by `pudu build --native` in [[website/build]] and linked to WebAssembly by the runtime in [[website/edge]]. The same compiled program runs in the Worker and in the search dialog's worker in the browser, so both give the same answer.

## Public surface

- Standard input, one line: `route<TAB>text`. The route is `explore`, `suggest`, or `missing`. The text is a query string for the first two, and the missing address for the third.
- Reads the catalogue as the file `.build/catalogue.tsv`, through the ordinary file read of the runtime. The runtime serves that one path and no other.
- Standard output: the HTTP status on the first line, then the markup.
- Exit status 0 on an answer. Exit status 2 for a malformed request, a missing catalogue file, or a catalogue text with fewer than two lines. The host treats any other status as a failure.

## Routes

- `explore`: [[website/src/Site/Catalog/Filter]] reads the text as a request, and [[website/src/Site/View/Explorer]] draws one page. Status 200.
- `suggest`: the same search, drawn by [[website/src/Site/View/Suggest]] for the dialog. Status 200. Only the browser uses it.
- `missing`: the last name of the path is the search words, and [[website/src/Site/View/Explorer]] draws the not-found page with close matches. Status 404.
- The route table is a `Map` from name to handler. Adding a route adds one entry.

## Invariants

- The program opens no network connection and reads no file other than the catalogue.
- It imports the explorer, the suggestions, the filter, and the store. It does not import the documentation generator, so the compiled artifact stays small.
- Output is escaped by `Std.Html`. No request text reaches the output unescaped.

## Grill Log

- **Q:** Why read the catalogue as a file and not from standard input?
  **A:** The same runtime serves the Worker and the browser, and it gives the program one read of one path. _Rationale:_ the program's ordinary file read works in both places, so the program does not hold a second input format. _Rejected:_ the catalogue sent on standard input after the request, which is a second protocol to keep equal. **Status:** RESOLVED

- **Q:** Why must the program not import the documentation generator?
  **A:** The generator is a build tool, and importing it would bring its dependencies into the compiled artifact. _Rationale:_ the artifact stays small and fits the 10 ms budget. _Rejected:_ sharing the generator's renderer. **Status:** RESOLVED

- **Q:** Why put the route on the first line?
  **A:** One line selects the handler, and the handler table keeps selection out of an if-ladder. _Rationale:_ the program stays one entry point. _Rejected:_ a second request format or a command argument. **Status:** RESOLVED

## Referenced by

- [[decisions/ADR-0007-website-edge-rendering]]
- [[website/_MOC]]
- [[website/build]]
- [[website/edge]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Suggest]]
