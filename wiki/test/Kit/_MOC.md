# Test

Qualification suites for the package. Each suite checks fact records with named rule codes.

| Page | Role |
| ---- | ---- |
| [[test/Kit/CoreTest|CoreTest]] | Foundation: rounding, shapes, dtypes, seeded streams, memory accounting, error rendering. |
| [[test/Kit/TensorTest|TensorTest]] | Tensor views, arithmetic, reductions, matrix products, joins, and default-runtime dispatch. |
| [[test/Kit/AutogradTest|AutogradTest]] | Reverse-mode gradients, accumulation, pause, higher-order backward, and gradient checking. |
| [[test/Kit/NnTest|NnTest]] | Parameter stores, seeded schemes, layers, normalization, composition, attention, recurrence, and losses. |
| [[test/Kit/OptimTest|OptimTest]] | Schedules, gradient clipping, parameter groups, and optimizer update rules. |

Source map: [[src/_MOC|Src]]
