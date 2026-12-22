# Test

Qualification suites for the package. Each suite checks fact records with named rule codes.

| Page | Role |
| ---- | ---- |
| [[test/Kit/CoreTest|CoreTest]] | Foundation: rounding, shapes, dtypes, seeded streams, memory accounting, error rendering. |
| [[test/Kit/TensorTest|TensorTest]] | Tensor views, arithmetic, reductions, matrix products, joins, and default-runtime dispatch. |
| [[test/Kit/AutogradTest|AutogradTest]] | Reverse-mode gradients, accumulation, pause, higher-order backward, and gradient checking. |
| [[test/Kit/NnTest|NnTest]] | Parameter stores, seeded schemes, layers, normalization, composition, attention, recurrence, and losses. |
| [[test/Kit/OptimTest|OptimTest]] | Schedules, gradient clipping, parameter groups, and optimizer update rules. |
| [[test/Kit/AutogradPointwiseTest|AutogradPointwiseTest]] | Derivatives of smooth, selection, and activation operations, with success, failure, regression, and diagnostic cases. |
| [[test/Kit/StorageCodecTest|StorageCodecTest]] | Exact element codecs against independent reference bytes, archive file layout, and checkpoint resume. |
| [[test/Kit/SpecialReferenceTest|SpecialReferenceTest]] | Error function and special functions compared with an independent reference: values, limits, and NaN handling, at relative tolerance 1e-12. |
| [[test/Kit/PointwiseReferenceTest|PointwiseReferenceTest]] | Elementwise functions, comparisons, and method helpers compared with independent values at relative tolerance 1e-12, on their zeros, ones, and limits, with unmatched shapes and out-of-rank axes refused. |
| [[test/Kit/ShapeReferenceTest|ShapeReferenceTest]] | Joins, gathers, layouts, copies, and constructed index and range values compared with independent shapes and values, with out-of-range indices, unbroadcastable shapes, and zero-step ranges refused. |
| [[test/Kit/LayerReferenceTest|LayerReferenceTest]] | Activations, convolutions, resampling, sampling grids, and padding compared with independent values at relative tolerance 1e-12, with a zero stride, an oversized kernel, and an unknown mode refused. |
| [[test/Kit/NormLossReferenceTest|NormLossReferenceTest]] | Normalizations, losses, and recurrent cells compared with independent values at relative tolerance 1e-12, with unmatched loss shapes, out-of-range labels, and classes outside the weights refused. |
| [[test/Kit/QuantSurfaceReferenceTest|QuantSurfaceReferenceTest]] | Quantized codes, observers, parameter search, and pools compared with independent values at relative tolerance 1e-12, with NaN, out-of-range zero points, and oversized pool windows refused. |
| [[test/Kit/SurfaceReferenceTest|SurfaceReferenceTest]] | Layouts, copies, Sobol points, and spectra compared with independent values at relative tolerance 1e-12, with out-of-range strides, duplicate axes, and absent files refused. |
| [[test/Kit/RandomDrawTest|RandomDrawTest]] | Seeded samplers reproduce the mean and variance of their laws within stated standard errors, refuse out-of-domain parameters, repeat for the same stream, and advance on each draw. |
| [[test/Kit/LinearReferenceTest|LinearReferenceTest]] | Products, einsum, factorizations, eigenvalues, transforms, sparse products, and quantizers compared with independent values at relative tolerance 1e-12 of each record's largest value, with complex eigenvalues and unmatched einsum letters refused. |
| [[test/Kit/RequestRoutingTest|RequestRoutingTest]] | Canary routing over 2000 keys at 0, 10, 50, and 100 percent, key stability, monotone promotion, published FNV-1a digests, and refused shares. |
| [[test/Kit/BoundaryRefusalTest|BoundaryRefusalTest]] | Shape, extent, and finite-value refusals at the MoE bias, MobileNet batch norm, shortest-edge preprocessing, and parity boundaries, each with an accepted and a refused case. |
| [[test/Kit/FailureStateTest|FailureStateTest]] | Failed workflows stay failed and completed workflows stay completed when stepped again, NaN probabilities are refused, and valid probabilities are accepted. |
| [[test/Kit/GraphPlanTest|GraphPlanTest]] | Fusion keeps every value that another group reads, a node that reads a value twice still fuses, and the peak buffer bytes follow the live values, including an empty graph. |
| [[test/Kit/PipelineScheduleTest|PipelineScheduleTest]] | Every 1F1B pipeline step appears once, after the steps it needs, with at most `numStages - s` waiting activations per stage, and zero stages or micro-batches are refused with `InvalidArgument`. |
| [[test/Kit/FamilyRulesTest|FamilyRulesTest]] | A vision family is refused by `familySpec`, `initWeights`, and `forward`, a missing bias is refused, a context past `maxSeqLen` is refused in one call and through caches, the device path refuses Gemma and agrees with the host path for Llama and Mistral, and a Mistral context past its window is refused. |
| [[test/Kit/PositionTest|PositionTest]] | A repeated token gets different Gpt logits at different positions, cached decoding matches the full pass within `1e-12`, a store without `pos_embed.weight` is refused, and T5 is refused. |
| [[test/Kit/KernelReferenceTest|KernelReferenceTest]] | Every native unary and binary kernel agrees with its reference definition on every pair from NaN, both infinities, both zeros, a subnormal, and ordinary values. |
| [[test/Kit/OrderingTest|OrderingTest]] | Order statistics place NaN after every number and keep ties in order, reductions, sparse conversions, integer ranges, and slice gradients never hide NaN, and slice bounds resolve to the input's shape. |
| [[test/Kit/FactorTest|FactorTest]] | QR and SVD factors are orthonormal and rebuild their input for deficient, tiny, and huge matrices, known spectra hold, and NaN input or a power iteration without a limit is refused. |
| [[test/Kit/GradientControlTest|GradientControlTest]] | Hooks on leaves and intermediate variables run in walk order and refuse a shape change, a checkpoint keeps one node and matches the plain gradient, second derivatives and several inputs hold, an unlisted capture is refused, and the custom rule's gradient, second derivative, and shape refusal hold. |
| [[test/Kit/TrainingSemanticsTest|TrainingSemanticsTest]] | Dropped attention weights are exactly zero, batch norm stores the unbiased running variance, KL divergence at zero targets is exact, integer classes are checked, huge, infinite, and NaN gradients clip or are refused, Muon keeps its dtype and validates, averaged descent decays, and a state with another group count is refused. |
| [[test/Kit/ModuleHooksTest|ModuleHooksTest]] | Forward and backward hooks change values and gradients in order, removal and shape refusal hold, registration hooks run before insertion, schedules scale every group, a zero rate steps nothing, and state restores group rates. |
| [[test/Kit/HigherOrderTest|HigherOrderTest]] | Jacobian, Hessian, and products match closed forms at `1e-12`, linear functions have a zero Hessian, float32 input holds at its precision, and refused steps and shapes are refused. |
| [[test/Kit/DeviceMemoryTest|DeviceMemoryTest]] | Session memory after failed products and refused uploads, reads and releases inside a batch, shape refusals in both precisions, short uploads and negative offsets, and the `DeviceUnavailable` refusal without a device. |
| [[test/Kit/DevicePrecisionTest|DevicePrecisionTest]] | Every mode agrees with the host backend at Int32, Float64, and Float32, saturated, infinite, and undefined inputs keep their defined results, and strict refusals hold. |
| [[test/Kit/ModuleSurfaceTest|ModuleSurfaceTest]] | Pruning counts and the smallest entries, pruned state, containers, packed sequences, parametrizations, normalized weights, deferred layers, transformer stacks, and recurrence: each claimed behaviour is seen, and malformed calls are refused. |
| [[test/Kit/UndefinedArgumentTest|UndefinedArgumentTest]] | Range checks on layers, losses, pruning, tensor operations, optimizers, schedules, and distributions refuse a NaN setting, and the same checks answer a value inside the range. |
| [[test/Kit/AttentionMaskTest|AttentionMaskTest]] | A causal step equals full attention over its prefix, padding equals absence in value and gradient, a step that sees no key reads zero, a decoder hides later targets, and a mask that does not fit the keys is refused. |
| [[test/Kit/RecordedLossTest|RecordedLossTest]] | Each recorded loss equals its plain twin in value, and its slopes agree with central differences, with out-of-domain arguments refused. |
| [[test/Kit/LayerFeatureTest|LayerFeatureTest]] | Grouped convolution equals its convolutions over channel groups, rounded-up pooling keeps the overhanging window, pixel-center resizing and grid sampling match independent values, stacked and bidirectional recurrence equal their parts, and out-of-domain layer arguments are refused. |
| [[test/Kit/ReplicaTest|ReplicaTest]] | Replicas over uneven parts of a batch equal one model over the whole batch in loss, gradients, and running statistics, the worker count changes nothing, replicas draw their own dropout, and zero replicas, zero workers, and too many replicas are refused. |
| [[test/Kit/MetricReferenceTest|MetricReferenceTest]] | Classification, ranking, residual, and text metrics match independent values at tolerance `1e-12`, and inputs without a defined metric are refused. |

Source map: [[src/_MOC|Src]]
