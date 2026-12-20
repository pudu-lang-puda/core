---
type: module
path: "@root/src/Kit/Models/Config/Parser.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, config, parser, deep]
aliases: [Parser, Kit.Models.Config.Parser]
---

# Parser

> /** @Kit.Models.Config.Parser — strict JSON parsers for upstream Llama, BERT, MobileNetV2, and image preprocessor configuration files */

## Purpose

Parses real upstream `config.json` and `preprocessor_config.json` files directly in native Pudu into strongly typed configuration records (`ModelConfig`, `BertRawConfig`, `MobileNetRawConfig`, `ImagePreprocessConfig`), rejecting unknown `model_type` identifiers, missing required fields, and invalid dimensions.

## Interface

### Signatures

```pudu
export type BertRawConfig = { modelType: Str, vocabSize: Int, hiddenSize: Int, numLayers: Int, numHeads: Int, intermediateSize: Int, maxPositionEmbeddings: Int, typeVocabSize: Int, layerNormEps: Float64, hiddenAct: Str, padTokenId: Int }
export type MobileNetRawConfig = { modelType: Str, imageSize: Int, numChannels: Int, depthMultiplier: Float64, expandRatio: Int, layerNormEps: Float64, tfPadding: Bool, hiddenAct: Str }
export type ImagePreprocessConfig = { shortestEdge: Int, cropHeight: Int, cropWidth: Int, doResize: Bool, doCenterCrop: Bool, doRescale: Bool, doNormalize: Bool, rescaleFactor: Float64, imageMean: Array[Float64], imageStd: Array[Float64] }

export fn parseLlamaConfigJson(jsonText: Str) -> Result[ModelConfig, KitError]
export fn parseBertConfigJson(jsonText: Str) -> Result[BertRawConfig, KitError]
export fn parseMobileNetConfigJson(jsonText: Str) -> Result[MobileNetRawConfig, KitError]
export fn parseImagePreprocessJson(jsonText: Str) -> Result[ImagePreprocessConfig, KitError]
export fn loadLlamaConfigFile(path: Str) -> Result[ModelConfig, KitError]
export fn loadBertConfigFile(path: Str) -> Result[BertRawConfig, KitError]
export fn loadMobileNetConfigFile(path: Str) -> Result[MobileNetRawConfig, KitError]
export fn loadImagePreprocessFile(path: Str) -> Result[ImagePreprocessConfig, KitError]
```

### Governance

- Every parser explicitly checks `model_type` (`"llama"`, `"bert"`, `"mobilenet_v2"`) and returns `InvalidArgument` if an unknown or mismatched architecture is supplied.
- Missing required numeric fields or invalid dimensions (`<= 0`, `hiddenSize % numHeads != 0`, `numHeads % numKvHeads != 0`) are refused; no silent fallback defaults are invented for required parameters.

### Linkage

- **Requires:** `Std.Io`, `Std.Json`, `Std.Option`, `Std.Order`, `Std.Show`, [[Error]], [[Spec]]
- **Consumed by:** Pretrained qualification runners and model loading pipelines

## Algorithm

1. Decode raw UTF-8 JSON into `Std.Json.Value` and extract fields via typed helpers (`reqStr`, `reqInt`, `reqFloat`, `optBool`, `optFloat`, `reqFloatArray`).
2. Validate architecture identifier (`model_type`) and structural invariants before constructing the returned config record.

## Negative Logic (Prohibited Paths)

- Do NOT silently coerce an unrecognized `model_type` into a supported family.
- Do NOT supply fabricated defaults for missing required dimensions (`hidden_size`, `num_hidden_layers`, `vocab_size`).

## Edge Cases

- Integer JSON values in float fields (such as `"rope_theta": 100000`) are accepted cleanly as `Float64`.
- Unknown extra metadata keys in upstream `config.json` are tolerated without error.

## Depth

DEPTH status DEEP. Replaces hand-constructed config structs with direct, validated parsing of real upstream model configuration files.

## Grill Log

- **Q:** How should integer JSON literals like `"rope_theta": 100000` be parsed into `Float64`?
  **A:** Support both JSON integer and float numeric representations inside `reqFloat` / `optFloat` so standard upstream configs parse cleanly without losing strict type checking against strings or booleans. **Status:** RESOLVED

## Referenced by

[[Models]]
