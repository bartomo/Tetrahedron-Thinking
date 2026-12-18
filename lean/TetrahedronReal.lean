import Mathlib

/-!
# 三角錐の思考：シナジーと体積（実数版、Lean 4 + Mathlib）

整数版 `Tetrahedron.lean` の10件を実数 ℝ に移し、
「頂点の高さをシナジーで決めると、体積がちょうどシナジーになる」を加えた。
-/

open Matrix

namespace TetrahedronReal

/-! ## 1. シナジー（包除原理による3次の相互作用） -/

/-- 要素 B, C, D の組み合わせ 8 通りの価値 -/
structure Values where
  f0 : ℝ
  fb : ℝ
  fc : ℝ
  fd : ℝ
  fbc : ℝ
  fbd : ℝ
  fcd : ℝ
  fbcd : ℝ

/-- シナジー：全体から単独と2者の効果をすべて差し引いた残り -/
def synergy (v : Values) : ℝ :=
  v.fbcd - v.fbc - v.fbd - v.fcd + v.fb + v.fc + v.fd - v.f0

/-- 価値が「単独＋2者間」の和で書けるなら、シナジーは 0 -/
theorem synergy_pairwise (k sb sc sd pbc pbd pcd : ℝ) :
    synergy ⟨k, k+sb, k+sc, k+sd,
      k+sb+sc+pbc, k+sb+sd+pbd, k+sc+sd+pcd,
      k+sb+sc+sd+pbc+pbd+pcd⟩ = 0 := by
  simp only [synergy]; ring

/-- 3者の項 t を足すと、シナジーはちょうど t -/
theorem synergy_eq_triple (k sb sc sd pbc pbd pcd t : ℝ) :
    synergy ⟨k, k+sb, k+sc, k+sd,
      k+sb+sc+pbc, k+sb+sd+pbd, k+sc+sd+pcd,
      k+sb+sc+sd+pbc+pbd+pcd+t⟩ = t := by
  simp only [synergy]; ring

/-- シナジーが 0 なら、全体の価値は単独と2者の効果だけで決まる -/
theorem pairwise_of_synergy_zero (v : Values) (h : synergy v = 0) :
    v.fbcd = v.fbc + v.fbd + v.fcd - v.fb - v.fc - v.fd + v.f0 := by
  simp only [synergy] at h; linarith

/-! ## 2. 一般の3重線形写像（任意の次元・任意の係数環） -/

section Multilinear
variable {R M : Type*} [CommRing R] [AddCommGroup M] [Module R M]

/-- どんな3重線形の価値でも、1つの要素がゼロなら 0 -/
theorem tri_zero_left (T : M →ₗ[R] M →ₗ[R] M →ₗ[R] R) (v w : M) : T 0 v w = 0 := by simp
theorem tri_zero_mid (T : M →ₗ[R] M →ₗ[R] M →ₗ[R] R) (u w : M) : T u 0 w = 0 := by simp
theorem tri_zero_right (T : M →ₗ[R] M →ₗ[R] M →ₗ[R] R) (u v : M) : T u v 0 = 0 := by simp

/-- 3重線形の価値について、要素を外した 8 通りで包除原理をとると、
価値そのものが残る（＝3重線形の価値は丸ごとシナジー） -/
theorem tri_mobius (T : M →ₗ[R] M →ₗ[R] M →ₗ[R] R) (u v w : M) :
    let f := fun (p q r : Bool) =>
      T (if p then u else 0) (if q then v else 0) (if r then w else 0)
    f true true true - f true true false - f true false true - f false true true
      + f true false false + f false true false + f false false true
      - f false false false = T u v w := by
  simp
end Multilinear

/-! ## 3. 3次元の体積とテンソル -/

/-- レヴィ＝チヴィタ記号 -/
def eps : Fin 3 → Fin 3 → Fin 3 → ℝ
  | 0, 1, 2 => 1 | 1, 2, 0 => 1 | 2, 0, 1 => 1
  | 0, 2, 1 => -1 | 2, 1, 0 => -1 | 1, 0, 2 => -1
  | _, _, _ => 0

/-- 3次テンソル T で3つのベクトルをはさんだ値 -/
def tri (T : Fin 3 → Fin 3 → Fin 3 → ℝ) (u v w : Fin 3 → ℝ) : ℝ :=
  ∑ i, ∑ j, ∑ k, T i j k * u i * v j * w k

/-- 体積の 6 倍（スカラー三重積）= 行列式 = テンソル ε ではさんだ値 -/
theorem triple_eq_det_eq_eps (u v w : Fin 3 → ℝ) :
    u ⬝ᵥ (v ⨯₃ w) = det ![u, v, w] ∧ det ![u, v, w] = tri eps u v w := by
  refine ⟨triple_product_eq_det u v w, ?_⟩
  rw [← triple_product_eq_det]
  simp [tri, eps, Fin.sum_univ_three, cross_apply, dotProduct]
  ring

/-- 同じ向きが2つあると体積は 0 -/
theorem triple_self (u w : Fin 3 → ℝ) : u ⬝ᵥ (u ⨯₃ w) = 0 := dot_self_cross u w

/-! ## 4. 頂点 A を底面から決める：体積 = シナジー -/

/-- 底面 B, C, D の法線 -/
def normal (b c d : Fin 3 → ℝ) : Fin 3 → ℝ := (c - b) ⨯₃ (d - b)

/-- 符号つき体積（向きを含めた三角錐 ABCD の体積） -/
noncomputable def signedVol (a b c d : Fin 3 → ℝ) : ℝ :=
  (a - b) ⬝ᵥ ((c - b) ⨯₃ (d - b)) / 6

/-- 頂点を「底面内のずれ s, t ＋ 高さ h × 法線」に置くと、体積の 6 倍 = h × |n|² -/
theorem triple_eq_height (b c d : Fin 3 → ℝ) (s t h : ℝ) :
    let n := normal b c d
    let a := b + s • (c - b) + t • (d - b) + h • n
    (a - b) ⬝ᵥ ((c - b) ⨯₃ (d - b)) = h * (n ⬝ᵥ n) := by
  simp only [normal, dotProduct, cross_apply, Fin.sum_univ_three, Pi.add_apply,
    Pi.sub_apply, Pi.smul_apply, smul_eq_mul, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  ring

/-- 主定理：底面がつぶれていなければ（n ≠ 0）、高さを h = 6Σ/|n|² にとると、
三角錐の体積はちょうどシナジー Σ になる（s, t は底面内のどこでもよい） -/
theorem signedVol_eq_synergy (b c d : Fin 3 → ℝ) (s t sig : ℝ)
    (hn : normal b c d ⬝ᵥ normal b c d ≠ 0) :
    let n := normal b c d
    let h := 6 * sig / (n ⬝ᵥ n)
    signedVol (b + s • (c - b) + t • (d - b) + h • n) b c d = sig := by
  intro n h
  have key := triple_eq_height b c d s t h
  simp only at key
  unfold signedVol
  rw [key]
  have : h * (normal b c d ⬝ᵥ normal b c d) = 6 * sig := div_mul_cancel₀ _ hn
  rw [this]
  ring

/-- 体積（絶対値）でも同じ：Σ ≥ 0 なら体積 = Σ -/
theorem vol_eq_synergy (b c d : Fin 3 → ℝ) (s t sig : ℝ) (hsig : 0 ≤ sig)
    (hn : normal b c d ⬝ᵥ normal b c d ≠ 0) :
    let n := normal b c d
    let h := 6 * sig / (n ⬝ᵥ n)
    |signedVol (b + s • (c - b) + t • (d - b) + h • n) b c d| = sig := by
  intro n h
  rw [signedVol_eq_synergy b c d s t sig hn, abs_of_nonneg hsig]

/-! ## 5. 8 通りの組み合わせとテンソルの橋渡し（[x;1] 拡張） -/

/-- 1 を足した 4 次元ベクトル。present = false なら要素を外す -/
def aug (a : Fin 3 → ℝ) (present : Bool) : Fin 4 → ℝ :=
  ![if present then a 0 else 0, if present then a 1 else 0, if present then a 2 else 0, 1]

def tri4 (T : Fin 4 → Fin 4 → Fin 4 → ℝ) (u v w : Fin 4 → ℝ) : ℝ :=
  ∑ i, ∑ j, ∑ k, T i j k * u i * v j * w k

/-- 3者ブロック：T の添字 0..2 だけの部分 -/
def block3 (T : Fin 4 → Fin 4 → Fin 4 → ℝ) (u v w : Fin 3 → ℝ) : ℝ :=
  ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
    T i.castSucc j.castSucc k.castSucc * u i * v j * w k

/-- 要素を外した 8 通りで包除原理をとると、残るのは3者ブロックだけ -/
theorem mobius_eq_block3 (T : Fin 4 → Fin 4 → Fin 4 → ℝ) (u v w : Fin 3 → ℝ) :
    let f := fun (p q r : Bool) => tri4 T (aug u p) (aug v q) (aug w r)
    f true true true - f true true false - f true false true - f false true true
      + f true false false + f false true false + f false false true
      - f false false false = block3 T u v w := by
  simp [tri4, block3, aug, Fin.sum_univ_four, Fin.sum_univ_three]
  ring

end TetrahedronReal
