---
type: test
path: "@root/test/Kit/RequestRoutingTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, inference, serving, routing, hash]
---

# RequestRoutingTest

> `@Test.Kit.RequestRoutingTest`: canary routing spreads distinct keys by their digest, keeps each key on one version, and checks the digest against published FNV-1a values.

## Principle

The suite routes 2000 distinct keys through `Production.routeRequest` at each of four canary settings: 0, 10, 50, and 100 percent. Every expected value is either a published constant or a setting the test sets itself. The digest checks use the published FNV-1a 64-bit values, not values taken from the code under test.

## Scenario

| Check | What runs |
| ----- | --------- |
| Share | For each setting, the number of keys that reach the canary version is compared with the setting. The share must be within 3 points of it. |
| Stable | The same key, routed twice at 50 percent, reaches the same version both times. |
| Monotone | A key that reaches the canary at a setting still reaches it at every higher setting, so raising the percentage never moves a key back to the primary. |
| Digest | `Hash.fnv64("")` is `0xcbf29ce484222325`, `Hash.fnv64("a")` is `0xaf63dc4c8601ec8c`, and `Hash.fnv64("foobar")` is `0x85944171f73967e8`. |
| Refused | A setting of 101 or -1 is refused by `routeRequest`. |

## Rules

The rules are built by `Rules.schema` over the `RoutingFacts` record. The suite passes when all five rules accept the collected facts.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `share` | `shareErrors` | Every setting's canary share is within 3 points, so the list is empty. |
| `stable` | `stable` | The repeated route of one key agrees. |
| `monotone` | `monotone` | No key moves from the canary back to the primary as the setting rises. |
| `digest` | `digestExact` | All three digests equal the published values. |
| `refused` | `refused` | Settings outside 0 to 100 return an error. |

If the scenario itself fails, the facts hold a failure line and the suite reports it through the same rules.

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Inference/Serving/Production]]
- [[src/Kit/Core/Numeric/Hash]]
