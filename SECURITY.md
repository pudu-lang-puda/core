# Security

Report a vulnerability privately through GitHub security advisories for this repository: open the Security tab and choose "Report a vulnerability". Do not open a public issue. Expect a first answer within a week.

## Trust boundaries

Model and data file readers are security boundaries. Every artifact read from outside the process is untrusted until validated.

- Headers are bounded in length before they are parsed.
- Sizes and offsets are computed with overflow checks before any allocation.
- Element counts stay within the limits in `Kit.Core.Constants.Limits`.
- Artifacts never cause code execution. Loading a model reads data and never runs embedded instructions.
- Validation failures are refused with a stable error code; a partially read artifact is never returned.

## In scope

- Out-of-bounds reads or writes, or unbounded allocation, triggered by a crafted artifact or shape.
- Integer overflow in size, stride, or offset arithmetic that reaches storage.
- Code execution or instruction injection through an artifact or manifest.
- Silent acceptance of an artifact that the validators should refuse.

## Out of scope

- Numerical differences between backends that are within the documented value set of a dtype.
- Model quality, bias, or output content.
- Denial of service from a caller that deliberately requests an extremely large but in-limit computation.
