---
type: domain
tags: [domain]
aliases: [Data Type, Element Type]
---

# DType

- **Definition:** The closed set of element types a tensor may hold: booleans, signed and unsigned integers of 8 to 64 bits, floating point of 16, 32, and 64 bits, brain floating point, and complex values of 64 and 128 bits.
- **Canonical name:** DType (the type `DType`). Use the dtype name, such as `Float32`, when referring to one member.
- **Not:** Type, kind. The Pudu type of a value is not a dtype.
- **Promotion:** Two dtypes combine to the wider of their ranks through `promote`. The order is fixed in the module, not derived.
- **Interchange:** Each dtype has an interchange name used when artifacts are read and written. Unknown names are refused, not coerced.
- **Implemented in:** [[src/Kit/Core/Types/DType]]. Rounding onto the value set is in [[domain/Precision]].

## Referenced by

- [[domain/_MOC]]
- [[domain/Tensor]]
- [[domain/Precision]]
- [[domain/Shape]]
