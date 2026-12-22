---
type: test
path: "@root/test/Kit/TokenizerFileTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tokenizers, pipeline, reader, chat, lexicon]
---

# TokenizerFileTest

Qualification suite for published tokenizer files. A file must give the tokens that its model was trained on, components the package cannot reproduce must be refused by name, and conversations must not let typed markers pose as control tokens. The file holds one suite, `TokenizerFile`, with one test case, "tokenizer files are reproduced". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name, and a boolean that is true when the claim holds. Expected token IDs and texts are written out in the test. A claim that fails outright is reported with its failure message. Each file or conversation that cannot be reproduced must return an error whose kind and message name the cause.

## Claims

| Group | Claims |
| ----- | ------ |
| Merges and lexicon | Merges apply by rank, and lists or lines both name them; of equal merges the leftmost goes first; the best summed score wins, not the longest piece; byte tokens join into characters |
| Normalization | Composition comes before the bytes; accents and case go, and signs and ideographs stand alone; compatibility signs are left alone; classes hold beyond the basic range; a surrogate is not text |
| Splitting | The classic rule keeps numbers whole; triples cut long numbers; singles cut every digit and ignore case; marks are put in order and joined; syllables compose and come apart |
| Added tokens | A control token takes the white space it asks for; special tokens stay out of plain text; line ends and repeated spaces survive |
| Unknowns | A word with an unknown end is unknown; an unknown character falls back to its bytes; a poor token still beats unknown characters; without all bytes it is unknown |
| Decoding | Bytes come back as text; a broken character becomes one replacement; pieces join without the space before a sign; tokens are spelled in bytes, and control tokens are not; marks and byte tokens are spelled out |
| Chat | Bracketed turns; headed turns; instructions join the first turn where there is no system turn; instruction brackets; a typed marker does not end a turn |

## Refusals

`accepted` runs fourteen calls that must be refused. A call that is accepted is listed as a failure, and a refusal with another kind or message is listed too.

| Call | Refusal |
| ---- | ------- |
| Text that is not JSON | Refused. |
| A missing file | Refused. |
| An unknown model | Refused by name. |
| An unknown normalizer | Refused by name. |
| An unknown splitter | Refused by name. |
| An unknown expression | Refused by name. |
| Two tokens with one ID | Refused. |
| A negative ID | Refused. |
| A merge of three | Refused. |
| An unknown token that is missing | Refused. |
| An ID beyond the vocabulary | Refused. |
| Two user turns in a row | Refused. |
| A conversation without a user | Refused. |
| A reply to a reply | Refused. |

## Rules

The rules are built by `Rules.schema` over the `FileFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `broken` | `broken` | Every claim about tokenizer files holds. |
| `accepted` | `accepted` | Every file and conversation that cannot be reproduced is refused by name. |

## Diagnostic

A claim that does not hold is written as `not so:` followed by its name. A claim that fails outright is written with its name and failure message. A call that is accepted is written as `accepted:` with its name, and a refusal with the wrong message is written with the message it gave.

## Scope

- The reader is in [[src/Kit/Tokenizers/Pipeline/Reader]], and the pipeline it builds is in [[src/Kit/Tokenizers/Pipeline/Published]].
- Component tables and their refusals are in [[src/Kit/Tokenizers/Pipeline/Steps]].
- Conversations are in [[src/Kit/Tokenizers/Pipeline/Chat]].
- Splitting, composition, and bytes are in [[src/Kit/Tokenizers/Text/Segments]], [[src/Kit/Tokenizers/Text/Composition]], and [[src/Kit/Tokenizers/Text/Bytewise]].
- The lexicon is in [[src/Kit/Tokenizers/Models/Subword]].

## Grill Log

- **Q:** Why are expected token IDs written out rather than computed?
  **A:** A value computed by the code under test would share its faults. _Rationale:_ the claim is agreement with the file's published behaviour. _Rejected:_ deriving the expected IDs from the same tables. **RESOLVED**
- **Q:** Why check that a typed marker stays text?
  **A:** That is the property that keeps a user's words from ending or opening a turn. _Rationale:_ it is a safety property of the conversation format, so it has its own claim. _Rejected:_ relying on the message format to avoid it. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Reader]]
- [[src/Kit/Tokenizers/Pipeline/Published]]
- [[src/Kit/Tokenizers/Pipeline/Steps]]
- [[src/Kit/Tokenizers/Pipeline/Chat]]
- [[src/Kit/Tokenizers/Text/Segments]]
- [[src/Kit/Tokenizers/Text/Composition]]
- [[src/Kit/Tokenizers/Text/Bytewise]]
- [[src/Kit/Tokenizers/Text/Unicode]]
- [[src/Kit/Tokenizers/Models/Subword]]
