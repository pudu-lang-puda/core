---
title: "Security"
description: "How to report a vulnerability in the core package privately, and what the project treats as in scope."
---

# Security

Report a vulnerability privately. Do not open a public issue for it.

## How to report

Open the repository's Security tab at [github.com/pudu-lang-puda/core/security](https://github.com/pudu-lang-puda/core/security), and choose **Report a vulnerability**. The project expects to give a first answer within a week.

## Trust boundaries

Model and data file readers are security boundaries. Every artifact read from outside the process is untrusted until it is validated:

- Headers are bounded in length before they are parsed.
- Sizes and offsets are computed with overflow checks before any allocation.
- Element counts stay within the limits in `Kit.Core.Constants.Limits`.
- Artifacts never cause code execution. Loading a model reads data and never runs embedded instructions.
- A validation failure is refused with a stable error code. A partly read artifact is never returned.

## In scope

- Out-of-bounds reads or writes, or unbounded allocation, caused by a crafted artifact or shape.
- Integer overflow in size, stride, or offset arithmetic that reaches storage.
- Code execution or instruction injection through an artifact or manifest.
- Silent acceptance of an artifact that the validators should refuse.

## Out of scope

- Numerical differences between backends that stay within the documented value set of a dtype.
- Model quality, bias, or output content.
- Denial of service from a caller that deliberately requests a very large computation that is within the limits.
