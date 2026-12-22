---
type: module
path: "@root/src/Kit/Serving/Answers/Desk.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, answers, desk, admission]
aliases: [Desk, Kit.Serving.Answers.Desk]
---

# Desk (Answers)

> `@Kit.Serving.Answers.Desk`: admits, checks, and runs one generation at a time, and merges an adapter only when a request needs it.

## Purpose

The desk is the one place where a request becomes a generation. It counts the admitted requests, checks each one before any byte is sent, and holds one lock so that only one generation runs at a time. It keeps the last merged adapter, so a run of requests for one adapter does not merge again.

## Interface

### Signatures

```pudu
export type Desk = { catalog: Catalog, admitted: Int, tokens: Int, turn: Sync.Mutex, adapted: Sync.Cell[Option[Adapted]], active: Sync.AtomicInt }
export type Adapted = { name: Str, weights: Store }
export type Plan = { choice: Choice, prompt: Array[Int], config: GenerationConfig, stops: Array[Str] }
export type Ending = Finished | Limited | Gone derives Show, Ord, Encode, Decode
export type Answer = { text: Str, ending: Ending, promptTokens: Int, answerTokens: Int } derives Show, Ord, Encode, Decode

export fn desk(catalog: Catalog, admitted: Int, tokens: Int) -> Desk
export fn endingName(ending: Ending) -> Str
export fn activeCount(held: &Desk) -> Int
export fn admit[T](held: &Desk, work: fn() -> Answerable[T]) -> Answerable[T]
export fn prepare(held: &Desk, form: Form, ask: &Ask, chance: Int) -> Answerable[Plan]
export fn produce(held: &Desk, plan: &Plan, onPiece: Gate[Str]) -> Answerable[Answer]
```

### Governance

- `desk` builds a desk over the catalog. `admitted` is the number of requests that may be taken on at once. `tokens` is the default most tokens of an answer.
- `admit` counts the request before it runs. If the count before it was at least `admitted`, `admit` refuses `Busy` and runs nothing. The count goes down again when the work returns, whether it succeeded or not.
- `prepare` runs every check that does not need the lock, before any byte is sent. An unknown name is refused `UnknownModel` with the field `model`. A prompt that the codec cannot encode is refused with the field `prompt` or `messages`. An empty prompt, or a prompt that leaves no room in the context, is refused on the same field.
- `prepare` fills `tokens`. It uses the request's `max_tokens`, or else the smaller of the desk's default and the room left. A request above the room is refused with the field `max_tokens`.
- `prepare` fills `seed`. It uses the request's seed, or else the `chance` that the caller passes.
- `prepare` sets the strategy. A temperature of zero is greedy. Any other temperature samples.
- `produce` takes the single turn lock, so one generation runs at a time. It runs the generation, sends each piece through `onPiece`, and returns the answer.
- After each token the generation pauses for one millisecond. Threads of a compiled program take turns, and only a pause hands the turn over. Without it, health waited until every generation had ended. In a measured run with six requests, health took 9 seconds without the pause and 17 milliseconds with it. The pause costs about 7 percent of the time per token for a small model.
- The reading of a long prompt is not paused, so other answers wait for it.
- When `onPiece` returns false, the receiver has left. The generation stops at the next token, and the ending is `Gone`.
- The endings are `Finished` when the model or a stop text ends the answer, `Limited` when the token limit ends it, and `Gone` when the receiver has left. `endingName` gives the words `stop`, `length`, and `cancelled`.
- A failed generation, or a turn that cannot be taken, is refused `Failed`.

### Linkage

- **Requires:** [[src/Kit/Core/Errors/Error]] (`Fallible`, `KitError`), [[src/Kit/Core/Functions/Callback]] (`Gate`, `Mapper`), [[src/Kit/Inference/Config/Generation]] (`GenerationConfig`), [[src/Kit/Inference/Engine/Generator]] (`generateWith`), [[src/Kit/Nn/State/Store]] (`Store`), [[src/Kit/Serving/Answers/Flow]] (`Flow`, `start`, `add`, `finish`), [[src/Kit/Serving/Models/Catalog]] (`Catalog`, `Choice`, `find`, `weightsOf`), [[src/Kit/Serving/Protocol/Refusal]] (`Answerable`, `refuse`, `refuseAll`, `fromError`), and [[src/Kit/Serving/Protocol/Request]] (`Ask`, `Form`, `promptField`).
- **Consumed by:** [[src/Kit/Serving/Http/Server]] (`desk`, `admit`, `prepare`, `produce`, `activeCount`, `endingName`), and the test [[test/Kit/ServingTest]].

## Algorithm

1. `admit` adds one to `active` and reads the count before it. If that count is at least `admitted`, it refuses. Otherwise it runs the work. It then takes one away again.
2. `prepare` finds the choice, encodes the prompt, checks its length, and checks `max_tokens` against the room left. It builds the `Plan` with the filled defaults.
3. `produce` takes `turn`. It calls the private `weightsFor` for the choice.
4. `weightsFor` returns the base weights for a base choice. For an adapter, it reuses the kept weights when the kept name matches. Otherwise it lets the kept weights go first, then merges through `Catalog.weightsOf`, and keeps the result.
5. The generation runs `Generator.generateWith`, carrying the progress from token to token. For each token the step pauses one millisecond, then either marks the end, or adds the token to the flow and sends any new text through `onPiece`. A fault or a departed receiver stops the run.
6. After the run, `finish` releases the held text, which also goes through `onPiece`. The ending is chosen from the flags.

## Negative Logic (Prohibited Paths)

- Do NOT send a byte before `prepare` has passed. A refused request leaves no partial answer.
- Do NOT take the turn lock in `prepare` or `admit`. A refused request does not wait behind a running generation.
- Do NOT run two generations at once. The turn lock allows one at a time.
- Do NOT merge an adapter into the base weights. See [[src/Kit/Serving/Models/Catalog]].
- Do NOT keep generating after `onPiece` returns false.

## Edge Cases

- A request refused `Busy` takes no lock and does no generation work.
- A request whose receiver leaves at its first piece ends with `Gone`, after the token that made the piece.
- A request for the adapter that is already kept reuses its weights.
- A request for a different adapter lets the kept weights go before the new merge.
- The token that ends an answer is counted in `answerTokens`, because the generator counts every token it makes.

## Depth

DEPTH DEEP. Admission, the checks, the lock, and the adapter cache are all decided here. Deletion test: without this desk, each route would take the lock, merge its own adapter, and count its own requests. Two requests could then run at once, or a refused request could still send part of its answer.

## Grill Log

- **Q:** Why pause one millisecond after each token?
  **A:** Threads of a compiled program take turns, and a thread that keeps running does not hand the turn over. Without the pause, a health check waited until every generation had ended. With it, the check answered in 17 milliseconds, against 9 seconds without, in a run with six requests. _Rationale:_ the pause keeps the server answering while it generates. The cost is about 7 percent of the time per token for a small model. **RESOLVED**
- **Q:** Why refuse `Busy` at once rather than queue the request?
  **A:** A queue would hold connections open for an unknown time, and the workers would fill. A refusal at once lets the client retry. _Rationale:_ the admitted count is the limit on waiting requests. _Rejected:_ an unbounded queue. **RESOLVED**
- **Q:** Why one lock rather than one generation per worker?
  **A:** The weights are shared, and each generation uses its own working state. One lock keeps the memory use of the generations bounded. _Rationale:_ a server on one machine has a fixed amount of memory. **RESOLVED**
- **Q:** Why keep only the last merged adapter?
  **A:** Requests for one adapter tend to arrive together. Keeping one merged store bounds the memory the desk holds for adapters. _Rationale:_ a second kept store would raise the peak memory. **RESOLVED**
- **Q:** Why stop at the next token when the receiver goes away?
  **A:** A generation for a closed connection only holds the lock. Stopping at the next token frees it at once. _Rationale:_ the test checks that a receiver that leaves ends the generation. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
