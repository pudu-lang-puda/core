---
type: host
path: "website/edge/worker.mjs"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [host, website, edge, wasm]
aliases: [Edge host, Worker, runtime.c, program.mjs]
---

# Edge host

## Purpose

The Cloudflare Worker and the freestanding C runtime that run the compiled [[website/programs/Edge]] for each explorer or not-found request. The same program and the same catalogue run in the browser, in the search dialog's worker, so the search answers at once while the page is open. Published files are served without starting the program. Decision: [[decisions/ADR-0007-website-edge-rendering]].

## Files

- `website/edge/worker.mjs`: the Worker. It imports the compiled module `../.build/edge.wasm`, the catalogue `../.build/catalogue.tsv` as data, and `render` from `program.mjs`.
- `website/edge/program.mjs`: the shared request code. It creates one instance for each request, copies the request and the catalogue in, and reads the answer. The browser's search worker uses the same file. [[website/programs/Publish]] concatenates it with `assets/search.js` into one script.
- `website/edge/runtime.c`: the host surface. It provides `malloc` and its size classes, the stdio streams, `snprintf` and `fprintf`, `exit`, `abort`, and `atexit`, the catalogue file, and the two exports.
- `website/edge/libc/`: fourteen small headers that the emitted C includes: `dirent.h`, `errno.h`, `fcntl.h`, `inttypes.h`, `poll.h`, `pthread.h`, `signal.h`, `stdio.h`, `stdlib.h`, `string.h`, `sys/stat.h`, `sys/types.h`, `time.h`, and `unistd.h`.
- `website/edge/build.sh`: compiles the program and links the module. See [[website/build]].
- `website/edge/_headers`: the response headers. See [[website/assets]].

## Host surface

- Import `edge.write(descriptor, from, count)`. Only descriptor 1 (standard output) is collected. Other descriptors are ignored.
- Export `edge_reserve(length)`: returns a buffer in the instance's memory, for the request and for the catalogue.
- Export `edge_render(request, requestLength, catalogue, catalogueLength)`: runs the program and returns its exit status. A non-zero status makes `program.mjs` throw.
- The catalogue is the one file. `open` answers only for the path `.build/catalogue.tsv`, with read-only access. `fstat` gives its size, and `read` copies from the buffer. Any other path fails with `ENOENT`.
- There is no clock, environment, or second thread. `getenv` returns null, `clock_gettime` returns zero, and `poll` reports every descriptor ready.

## Request protocol

1. `program.mjs` encodes `route<TAB>text<LF>`, with tabs and line breaks in `text` replaced by spaces.
2. For `/explore`, the Worker sends the route `explore` and the query string, cut at 512 characters. For any other address it sends the route `missing` and the decoded path, cut at 200 characters.
3. The browser's search worker sends the route `suggest` and the typed text, as a query string with `q`.
4. The program is instantiated once, the request and catalogue are copied in, and `edge_render` runs.
5. The first line of standard output is the status. The rest is the markup.

## Routes

The Worker holds a `Map` from path to handler. Only `/explore` is in it. Every other path goes to the `missing` handler.

| Path | Route | Status | Shell | Cache-Control |
| --- | --- | --- | --- | --- |
| `/explore` | `explore` | from the program (200) | `/explore` | `public, max-age=0, must-revalidate` |
| any other path | `missing` | from the program (404) | `/404` | `no-store` |

The `suggest` route is not reached through the Worker. It serves the search dialog only.

`GET` and `HEAD` are answered. A `HEAD` request gets the same status and headers with no body. Other methods get `405` with `Allow: GET, HEAD`.

## Warm-up

At isolate start, the Worker renders three requests: an explorer query, a misspelled explorer query, and a not-found path. The first runs of a compiled program cost several times the later ones, so they happen while the isolate starts and not in a visitor's request.

## Shells

A shell is a published page with one slot, `<div data-edge=""></div>`. The Worker fetches it once per isolate from `env.ASSETS`, cuts it at the slot, and keeps its headers. It drops `ETag`, `Content-Length`, `Content-Encoding`, and `CF-Cache-Status`. The response headers therefore come from the published shell, and the content policy has one source.

## Invariants

- One WebAssembly instance serves one request. Memory is reclaimed when the instance is dropped.
- The runtime follows the host surface the compiler emits. A compiler change that alters the import name or the exports requires a change to `runtime.c`, `program.mjs`, and `worker.mjs` in the same commit.
- The `SLOT` text in `worker.mjs` equals `Site.View.Shell.SLOT`. [[website/test/Site/ViewTest]] checks it.
- The free plan allows 10 ms of CPU per request. The catalogue is read in one piece, and results are paged, 40 to a page, so only one page is decoded.
- The Worker's `run_worker_first` list is `/explore` and `/404`. Every other published file is answered without the program.

## Grill Log

- **Q:** Why one instance per request and not a pooled instance?
  **A:** A fresh instance cannot leak state from one request into the next. _Rationale:_ the explorer's output depends only on the request. _Rejected:_ a pooled instance with a reset, since a reset would have to clear every global. **Status:** RESOLVED

- **Q:** Why does the runtime keep its own small C library?
  **A:** A freestanding module has no C library, and only a few functions are needed. _Rationale:_ a full library adds size and a host dependency. _Rejected:_ linking a complete libc. **Status:** RESOLVED

- **Q:** Why is the shell fetched once per isolate?
  **A:** Every explorer answer uses the same shell. _Rationale:_ one asset request per isolate, not per visitor. _Rejected:_ a fetch per request. **Status:** RESOLVED

- **Q:** Why is the catalogue read in one piece?
  **A:** A search scans every line, so the program needs the whole catalogue at once. _Rationale:_ one copy in and one read serve the scan, and the free plan's 10 ms CPU limit favours it over many small reads. _Rejected:_ reads of the catalogue by byte range. **Status:** RESOLVED

- **Q:** Why are explorer answers never cached by the browser?
  **A:** An answer depends on the query, and a catalogue change must reach the next search at once. _Rationale:_ `max-age=0` with revalidation keeps the answer current. _Rejected:_ a cache lifetime for explorer pages. **Status:** RESOLVED

- **Q:** Why do the browser and the Worker run one program?
  **A:** A search that answers in the page and on the server must give the same results. _Rationale:_ one compiled program and one shared request file keep both equal. _Rejected:_ a second search in the browser's script. **Status:** RESOLVED

## Referenced by

- [[decisions/ADR-0007-website-edge-rendering]]
- [[website/_MOC]]
- [[website/assets]]
- [[website/build]]
- [[website/programs/Edge]]
- [[website/programs/Publish]]
- [[website/src/Site/Constants]]
- [[website/src/Site/View/Shell]]
- [[website/test/Site/ViewTest]]
