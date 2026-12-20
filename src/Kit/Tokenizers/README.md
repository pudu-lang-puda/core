# `Kit.Tokenizers`

**Layer 6 — Data & Tokenization** · `Requires: core`

> Deterministic subword tokenization (byte-level BPE, WordPiece, Unigram Viterbi), corpus BPE training, and reversible 256-byte Unicode codecs.

## Formulation

Unigram segmentation selects the maximum-likelihood token sequence $\mathbf{x}^* = (x_1, \dots, x_m)$ over vocabulary $\mathcal{V}$ via dynamic programming:

$$
\mathbf{x}^* = \arg\max_{\mathbf{x} \in S(w)} \sum_{i=1}^{m} \log P(x_i)
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Text` | `Preprocess` | Normalizers, pre-tokenizers, reversible 256-entry `bytesToUnicode` / `unicodeToBytes` |
| `Models` | `Subword`, `Trainer` | Atomic special-token guard, BPE/WordPiece/Unigram encoders, deterministic `trainBpe` |
| `Schemas` | `Spec` | Validation schemas for `VocabSpec` |
| `Pipeline` | `Tokenizer` | End-to-end `encode`, `decode`, and padded/truncated `encodeBatch` |
