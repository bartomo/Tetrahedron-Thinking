# Lean による形式証明 / Formal proofs in Lean

三角錐の思考（Tetrahedron Thinking）の数学的な部分を Lean 4 と Mathlib で証明したものです。
すべての定理は `sorry` なしで通り、使う公理は Lean の標準の3つ（`propext`, `Classical.choice`, `Quot.sound`）だけです。

## 考え方

- **シナジー（創発）**：3者 B, C, D の組み合わせごとの価値 f(S) から、包除原理で
  Σ = f(BCD) − f(BC) − f(BD) − f(CD) + f(B) + f(C) + f(D) − f(∅) を定義します。
  価値が「単独の効果＋2者の効果」の和で書けるとき Σ = 0 です。創発とは Σ ≠ 0 のことです。
- **体積とテンソル**：三角錐の体積（スカラー三重積）は、3次テンソル（Levi-Civita の ε）で3本のベクトルをはさんだ値です。
- **体積 = シナジー**：底面 B, C, D を決めると、頂点 A の高さをシナジー Σ から決めることで、三角錐の体積をちょうど Σ にできます。
  これは「体積が創発を測る」という発見ではなく、「創発の大きさを体積として表す」という定義（構成）です。

## ファイル

| ファイル | 内容 | 必要なもの |
|---|---|---|
| `Tetrahedron.lean` | 整数で書いた最初の版（10定理） | Lean のみ |
| `TetrahedronReal.lean` | 実数・3次元の版（13定理） | Mathlib |
| `TetraHighDim.lean` | 任意次元の版（14定理） | Mathlib |

## 主な定理

- `synergy_pairwise` / `synergy_eq_triple`：2者までの効果ならシナジーは 0、3者の項 t を足すとシナジーはちょうど t。
- `tri_mobius`：任意の3重線形写像について、8通りの包除原理をとると値そのものが残る（3重線形の価値は丸ごとシナジー）。
- `triple_eq_det_eq_eps`：スカラー三重積 = 行列式 = ε テンソルではさんだ値。
- `signedVol_eq_synergy`（3次元）：高さ h = 6Σ/|n|² で、符号つき体積 = Σ。
- `gram_det_nonneg`, `vol_three`：任意次元の体積を √det(Gram) / 6 で定義。3次元ではこれまでの体積と一致。
- `vol_eq_third_area_height`：どの次元でも 体積 = ⅓ × 底面積 × 高さ。
- `exists_orth`：3次元以上なら、底面に直交する 0 でない向きが必ずある。
- `exists_apex_vol_eq_synergy`：3次元以上で底面がつぶれていなければ、どんなシナジー Σ ≥ 0 にも、体積がちょうど Σ になる頂点がある。
  AI の埋め込みベクトルのような高次元空間でも、三角錐の体積で創発を表せることを意味します。

## 確認のしかた

```
cd lean
lake exe cache get
lake build
```

Lean 4.37.0、Mathlib のコミット `5c0dbd68309190e1c0ead3d4785653ff0f689cba` で確認しています。

## まだ証明していないこと

- Gram 行列式 = 3×3 小行列式の2乗和（Cauchy–Binet、外積 u∧v∧w の大きさ）の形。
- 実データ（AI の埋め込みなど）で Σ を測ること。ここでの証明は数学的な枠組みだけです。

## English summary

Lean 4 + Mathlib proofs for the math behind Tetrahedron Thinking. Synergy is defined by inclusion–exclusion over the 8 subsets of three agents; it vanishes exactly when value is a sum of single and pairwise effects. The tetrahedron volume is a third-order (Levi-Civita) tensor contraction. Main result (`exists_apex_vol_eq_synergy`): in any dimension n ≥ 3, for a non-degenerate base and any synergy Σ ≥ 0, there is an apex whose tetrahedron volume (√det Gram / 6) is exactly Σ. This is a construction (volume *represents* synergy), not a claim that volume measures it. No `sorry`; only standard axioms.

Code is under the MIT License (see `../LICENSE-CODE`).
