# `Kit.Interop`

**Layer 13 — Runtime Interoperability** · `Requires: core`

> Binary GGUF header and block-quantized weight inspection, portable computation graph IR validation, and path-traversal-safe artifact bundle verification.

## Security Contract

Every untrusted artifact bundle is validated against path-traversal patterns (`..`, absolute roots), pinned revisions, and checksum digests before weight loading.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Gguf` | `Format` | GGUF v2/v3 24-byte header inspection and 32-weight `Q4_0` block dequantization |
| `Onnx` | `Graph`, `SchemaParser` | Portable computation graph IR acyclic topology, opset verification, operator schema parser, IR/type-comment parser, and model-dump inspection |
| `Schemas` | `Bundle` | `BundleManifest` security validation blocking path traversal |
| `Bundle` | `Loader` | Safe artifact bundle verification and manifest inspection |
