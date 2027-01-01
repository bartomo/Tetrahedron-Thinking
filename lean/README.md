# Lean による形式証明 / Formal proofs in Lean

三角錐の思考（Tetrahedron Thinking）の数学的な部分を Lean 4 と Mathlib で証明したものです。
すべての定理は `sorry` なしで通り、使う公理は Lean の標準の3つ（`propext`, `Classical.choice`, `Quot.sound`）だけです。

## 考え方

- **三者シナジー（創発）**：三者 B, C, D の組み合わせごとの価値 f(S) から、包除原理で
  Σ = f(BCD) − f(BC) − f(BD) − f(CD) + f(B) + f(C) + f(D) − f(∅) を定義します。
  価値が「単独の効果＋二者の効果」の和で書けるとき Σ = 0 です。創発とは Σ ≠ 0 のことです。
- **体積とテンソル**：三角錐の体積（スカラー三重積）は、3次テンソル（Levi-Civita の ε）で3本のベクトルをはさんだ値です。
- **体積 = シナジー**：底面 B, C, D を決めると、頂点 A の高さをシナジー Σ から決めることで、三角錐の体積をちょうど Σ にできます。
  これは「体積が創発を測る」という発見ではなく、「創発の大きさを体積として表す」という定義（構成）です。

## ファイル

| ファイル | 内容 | 必要なもの |
|---|---|---|
| `Tetrahedron.lean` | 整数で書いた最初の版（10定理） | Lean のみ |
| `TetrahedronReal.lean` | 実数・3次元の版（13定理） | Mathlib |
| `TetraHighDim.lean` | 任意次元の版（14定理） | Mathlib |
| `TriangleMeanWidth.lean` | 平面の平均幅：三角形は周の半分（4定理） | Mathlib |
| `TensorPriceBounds.lean` | 三角形に置いたテンソルの値段の上限と下限（10定理） | Mathlib |

## 主な定理

- `synergy_pairwise` / `synergy_eq_triple`：二者までの効果ならシナジーは 0、三者の項 t を足すとシナジーはちょうど t。
- `pairwise_of_synergy_zero`：逆に、シナジーが 0 なら f(BCD) = f(BC) + f(BD) + f(CD) − f(B) − f(C) − f(D) + f(∅)、つまり全体の価値は単独と二者の効果だけで決まる。
- `tri_zero_left` / `tri_zero_mid` / `tri_zero_right`：3重線形写像 T は、どれか1つの引数が 0 なら値が 0（`T 0 v w = 0` など。整数版は3次元の成分で書いた `tri T`）。
- `tri_mobius`：任意の3重線形写像について、8通りの包除原理をとると値そのものが残る（3重線形の価値は丸ごとシナジー）。
- `mobius_eq_block3`：各要素に 1 を付け足した4次元ベクトル [x; 1]（要素を外すときは [0; 1]）で3重線形の値 `tri4 T` をとり、8通りの包除をとると、T の添字 0..2 の三者ブロック `block3 T u v w` だけが残る。
- `triple_eq_det_eq_eps`：スカラー三重積 = 行列式 = ε テンソルではさんだ値。
- `signedVol_eq_synergy`（3次元）：高さ h = 6Σ/|n|² で、符号つき体積 = Σ。
- `gram_det_nonneg`, `vol_three`：任意次元の体積を √det(Gram) / 6 で定義。3次元ではこれまでの体積と一致。
- `gram_det_zero_of_dep`：3本のベクトルが一次従属（0 でない係数 c で c₁u + c₂v + c₃w = 0）なら Gram 行列式は 0、つまり体積は 0。与えられたベクトルの体積（多様性）についての定理で、シナジー Σ が 0 になることは意味しない。
- `vol_eq_third_area_height`：どの次元でも 体積 = ⅓ × 底面積 × 高さ。
- `tetraVol_indep_shift`：底面に直交する向き m で高さ h だけ持ち上げた頂点 `apex b c d m s t h` の体積は、底面内のずれ s, t に依らない。
- `exists_orth`：3次元以上なら、底面に直交する 0 でない向きが必ずある。
- `exists_apex_vol_eq_synergy`：3次元以上で底面がつぶれていなければ、どんなシナジー Σ ≥ 0 にも、体積がちょうど Σ になる頂点がある。
  AI の埋め込みベクトルのような高次元空間でも、三角錐の体積で創発を表せることを意味します。
  ただし、表せるのは Σ から作った頂点の体積です。埋め込みベクトルをそのまま使った体積は多様性の大きさであり Σ ではありません。Σ は組み合わせごとの価値 f(S) から測る必要があります。
- `meanWidth_pair` / `meanWidth_triangle`（平面）：平均幅を「全方向の幅の平均 × π/2」と定義すると、2点では距離、3点では周の半分。
  OpenAI の論文「Euclidean geometry in the asymptotic spectrum of tensors」（2026-11-24、査読前）で、3点が1つのラベルを共有するテンソルの値段として出てくる量の、初等幾何の部分です。論文の主定理を証明したものではありません。
- `synergy3_price`：この平均幅を集合関数とみて包除をとると、3者の項はマイナス周の半分（3点で共有する値段が、2点ずつ共有する値段の和より周の半分小さい）。
- `restricts_of_decomp` / `le_of_rank` / `le_sq` / `ge_of_subrank` / `price_bounds`：論文の値段が持つ2つの性質（各点で線形写像をかけると増えない、共有ラベル ⟨q⟩ で値が q）だけを仮定すると、
  テンソルを R 個の型に分解できれば値段 ≤ W·log₂R、⟨q⟩ を取り出せれば値段 ≥ W·log₂q、どの n 次元のテンソルも値段 ≤ 2W·log₂n（三角形では W = 周の半分）。そういう値段が存在することは仮定で、証明していない。

## 確認のしかた

```
cd lean
lake exe cache get
lake build
```

Lean 4.37.0、Mathlib のコミット `5c0dbd68309190e1c0ead3d4785653ff0f689cba` で確認しています。

## まだ証明していないこと

- Gram 行列式 = 3×3 小行列式の2乗和（Cauchy–Binet、外積 u∧v∧w の大きさ）の形。
- 平均幅について：論文のガウス形の定義との一致、3次元以上に置いた三角形、4点（四面体）の項。
- 実データ（AI の埋め込みなど）で Σ を測ること。ここでの証明は数学的な枠組みだけです。

## English summary

Lean 4 + Mathlib proofs for the math behind Tetrahedron Thinking. Synergy is defined by inclusion–exclusion over the 8 subsets of three agents; it vanishes exactly when value is a sum of single and pairwise effects. The tetrahedron volume is a third-order (Levi-Civita) tensor contraction. Main result (`exists_apex_vol_eq_synergy`): in any dimension n ≥ 3, for a non-degenerate base and any synergy Σ ≥ 0, there is an apex whose tetrahedron volume (√det Gram / 6) is exactly Σ. This is a construction (volume *represents* synergy), not a claim that volume measures it. In particular, the volume of raw vectors such as AI embeddings is not Σ; Σ must be measured from the subset values f(S). `TriangleMeanWidth.lean` proves, in the plane, that the normalized mean width (average width over all directions) of two points is their distance and of a triangle is half its perimeter, and that its three-way inclusion–exclusion term is minus half the perimeter; this is the elementary geometry behind the shared-label price in OpenAI's unreviewed Nov 24, 2026 preprint, not its main theorem. `TensorPriceBounds.lean` assumes only two properties of such a price (monotone under local linear maps, value q on a shared q-valued label) and proves that a rank-R decomposition bounds the price by W·log₂R, an extractable ⟨q⟩ bounds it below by W·log₂q, and every n-dimensional tensor costs at most 2W·log₂n. No `sorry`; only standard axioms.

Code is under the MIT License (see `../LICENSE-CODE`).
