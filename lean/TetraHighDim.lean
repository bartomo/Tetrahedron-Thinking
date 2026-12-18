import Mathlib

/-! 高い次元の三角錐の体積（Gram 行列式による定義） -/
namespace TetraHighDim
open Matrix

variable {n : ℕ}

/-- 3本のベクトルを行に並べた行列 -/
def rows (u v w : Fin n → ℝ) : Matrix (Fin 3) (Fin n) ℝ := ![u, v, w]

/-- Gram 行列：成分は内積 -/
def gram (u v w : Fin n → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun i j => rows u v w i ⬝ᵥ rows u v w j

theorem gram_eq (u v w : Fin n → ℝ) : gram u v w = rows u v w * (rows u v w)ᵀ := by
  ext i j; rfl

/-- Gram 行列式は負にならない -/
theorem gram_det_nonneg (u v w : Fin n → ℝ) : 0 ≤ (gram u v w).det := by
  rw [gram_eq]
  have := posSemidef_self_mul_conjTranspose (rows u v w)
  rw [conjTranspose_eq_transpose_of_trivial] at this
  exact this.det_nonneg

/-- n 次元の三角錐の体積 -/
noncomputable def vol (u v w : Fin n → ℝ) : ℝ := Real.sqrt (gram u v w).det / 6

/-- 3次元では Gram 行列式 = 行列式の2乗 -/
theorem gram_det_three (u v w : Fin 3 → ℝ) :
    (gram u v w).det = (rows u v w).det ^ 2 := by
  rw [gram_eq, det_mul, det_transpose, sq]

/-- 3次元では新しい体積 = |det| / 6（これまでの定義と一致） -/
theorem vol_three (u v w : Fin 3 → ℝ) : vol u v w = |(rows u v w).det| / 6 := by
  rw [vol, gram_det_three, Real.sqrt_sq_eq_abs]

/-- 3本が一次従属なら体積は0（独立性が無ければ創発の体積も無い） -/
theorem gram_det_zero_of_dep (u v w : Fin n → ℝ) (c : Fin 3 → ℝ) (hc : c ≠ 0)
    (hdep : c ᵥ* rows u v w = 0) : (gram u v w).det = 0 := by
  rw [gram_eq]
  apply (exists_vecMul_eq_zero_iff).1
  exact ⟨c, hc, by rw [← vecMul_vecMul, hdep, zero_vecMul]⟩

/-- 2本の Gram 行列式（底面の平行四辺形の面積の2乗） -/
def gram2 (u v : Fin n → ℝ) : ℝ := (u ⬝ᵥ u) * (v ⬝ᵥ v) - (u ⬝ᵥ v) ^ 2

/-- 底面に平行な成分を足しても、垂直な成分 h だけが効く：
    w = a u + b v + h, h ⟂ u, v なら Gram 行列式 = 底面² × 高さ² -/
theorem gram_det_height (u v h : Fin n → ℝ) (a b : ℝ)
    (hu : h ⬝ᵥ u = 0) (hv : h ⬝ᵥ v = 0) :
    (gram u v (a • u + b • v + h)).det = gram2 u v * (h ⬝ᵥ h) := by
  have hu' : u ⬝ᵥ h = 0 := by rw [dotProduct_comm]; exact hu
  have hv' : v ⬝ᵥ h = 0 := by rw [dotProduct_comm]; exact hv
  simp only [det_fin_three, gram, rows, of_apply, cons_val_zero, cons_val_one,
    cons_val_two, head_cons, tail_cons, add_dotProduct, dotProduct_add,
    smul_dotProduct, dotProduct_smul, smul_eq_mul, hu, hv, hu', hv', gram2]
  rw [dotProduct_comm v u]
  ring

/-- 底面の面積（三角形） -/
noncomputable def area (u v : Fin n → ℝ) : ℝ := Real.sqrt (gram2 u v) / 2

/-- 体積 = ⅓ × 底面積 × 高さ（どんな次元でも） -/
theorem vol_eq_third_area_height (u v h : Fin n → ℝ) (a b : ℝ)
    (hu : h ⬝ᵥ u = 0) (hv : h ⬝ᵥ v = 0) (h2 : 0 ≤ gram2 u v) :
    vol u v (a • u + b • v + h) = area u v * Real.sqrt (h ⬝ᵥ h) / 3 := by
  rw [vol, gram_det_height u v h a b hu hv, Real.sqrt_mul h2, area]
  ring

/-! ## 高次元で 体積 = シナジー
AI の埋め込みのような n 次元空間で、底面 B, C, D は与えられたものとする。
底面に直交する方向 m に頂点を持ち上げ、高さをシナジー σ から決めると、
三角錐の体積はちょうど σ になる。 -/

/-- 頂点：底面内のずれ s, t ＋ 直交方向 m への持ち上げ h -/
def apex (b c d m : Fin n → ℝ) (s t h : ℝ) : Fin n → ℝ :=
  b + s • (c - b) + t • (d - b) + h • m

/-- 頂点を B から見た向き -/
theorem apex_sub (b c d m : Fin n → ℝ) (s t h : ℝ) :
    apex b c d m s t h - b = s • (c - b) + t • (d - b) + h • m := by
  simp only [apex]; abel

/-- 頂点 A, 底面 B C D の三角錐の体積（どの次元でも） -/
noncomputable def tetraVol (a b c d : Fin n → ℝ) : ℝ := vol (c - b) (d - b) (a - b)

/-- 高さ h（≥ 0）だけ持ち上げた体積は 底面 × h × |m| / 6 -/
theorem tetraVol_apex (b c d m : Fin n → ℝ) (s t h : ℝ) (hh : 0 ≤ h)
    (h1 : m ⬝ᵥ (c - b) = 0) (h2 : m ⬝ᵥ (d - b) = 0) (hg : 0 ≤ gram2 (c - b) (d - b)) :
    tetraVol (apex b c d m s t h) b c d
      = Real.sqrt (gram2 (c - b) (d - b)) * (h * Real.sqrt (m ⬝ᵥ m)) / 6 := by
  have e1 : h • m ⬝ᵥ (c - b) = 0 := by rw [smul_dotProduct, h1, smul_zero]
  have e2 : h • m ⬝ᵥ (d - b) = 0 := by rw [smul_dotProduct, h2, smul_zero]
  have hmm : h • m ⬝ᵥ h • m = h ^ 2 * (m ⬝ᵥ m) := by
    simp only [smul_dotProduct, dotProduct_smul, smul_eq_mul]; ring
  rw [tetraVol, apex_sub, vol, gram_det_height _ _ _ _ _ e1 e2, Real.sqrt_mul hg, hmm,
    Real.sqrt_mul (sq_nonneg h), Real.sqrt_sq hh]

/-- 主定理（高次元版）：底面がつぶれておらず m が底面に直交するなら、
    高さを h = 6σ / (√底面Gram × |m|) にとると 体積 = σ -/
theorem tetraVol_eq_synergy (b c d m : Fin n → ℝ) (s t sig : ℝ) (hsig : 0 ≤ sig)
    (h1 : m ⬝ᵥ (c - b) = 0) (h2 : m ⬝ᵥ (d - b) = 0)
    (hg : 0 < gram2 (c - b) (d - b)) (hm : 0 < m ⬝ᵥ m) :
    let h := 6 * sig / (Real.sqrt (gram2 (c - b) (d - b)) * Real.sqrt (m ⬝ᵥ m))
    tetraVol (apex b c d m s t h) b c d = sig := by
  intro h
  have pg : 0 < Real.sqrt (gram2 (c - b) (d - b)) := Real.sqrt_pos.2 hg
  have pm : 0 < Real.sqrt (m ⬝ᵥ m) := Real.sqrt_pos.2 hm
  have hh : 0 ≤ h := by positivity
  rw [tetraVol_apex b c d m s t h hh h1 h2 hg.le]
  simp only [h]
  field_simp

/-- 体積はシナジーで決まり、頂点の底面内のずれ s, t には依らない -/
theorem tetraVol_indep_shift (b c d m : Fin n → ℝ) (s t s' t' h : ℝ) (hh : 0 ≤ h)
    (h1 : m ⬝ᵥ (c - b) = 0) (h2 : m ⬝ᵥ (d - b) = 0) (hg : 0 ≤ gram2 (c - b) (d - b)) :
    tetraVol (apex b c d m s t h) b c d = tetraVol (apex b c d m s' t' h) b c d := by
  rw [tetraVol_apex b c d m s t h hh h1 h2 hg, tetraVol_apex b c d m s' t' h hh h1 h2 hg]

/-! ## 直交する向きは必ずある（3次元以上） -/

/-- n ≥ 3 なら、どんな2本 u, v にも直交する 0 でないベクトルがある -/
theorem exists_orth (hn : 3 ≤ n) (u v : Fin n → ℝ) :
    ∃ m : Fin n → ℝ, m ≠ 0 ∧ m ⬝ᵥ u = 0 ∧ m ⬝ᵥ v = 0 := by
  let L := Matrix.mulVecLin (Matrix.of ![u, v])
  have hk : LinearMap.ker L ≠ ⊥ := by
    apply LinearMap.ker_ne_bot_of_finrank_lt
    simp only [Module.finrank_fin_fun]
    omega
  obtain ⟨m, hm, hm0⟩ := (Submodule.ne_bot_iff _).1 hk
  rw [LinearMap.mem_ker] at hm
  refine ⟨m, hm0, ?_, ?_⟩
  · have := congrFun hm 0
    simpa [L, mulVec, dotProduct_comm] using this
  · have := congrFun hm 1
    simpa [L, mulVec, dotProduct_comm] using this

theorem dot_self_pos {m : Fin n → ℝ} (hm : m ≠ 0) : 0 < m ⬝ᵥ m := by
  have h0 : 0 ≤ m ⬝ᵥ m := Finset.sum_nonneg fun i _ => mul_self_nonneg (m i)
  exact lt_of_le_of_ne h0 (fun h => hm (dotProduct_self_eq_zero.1 h.symm))

/-- 仮定なしの主定理：3次元以上で底面がつぶれていなければ、
    どんなシナジー σ ≥ 0 にも、体積がちょうど σ になる頂点がある -/
theorem exists_apex_vol_eq_synergy (hn : 3 ≤ n) (b c d : Fin n → ℝ) (sig : ℝ)
    (hsig : 0 ≤ sig) (hg : 0 < gram2 (c - b) (d - b)) :
    ∃ a : Fin n → ℝ, tetraVol a b c d = sig := by
  obtain ⟨m, hm0, h1, h2⟩ := exists_orth hn (c - b) (d - b)
  exact ⟨_, tetraVol_eq_synergy b c d m 0 0 sig hsig h1 h2 hg (dot_self_pos hm0)⟩

end TetraHighDim

open TetraHighDim in
#print axioms vol_eq_third_area_height
open TetraHighDim in
#print axioms gram_det_zero_of_dep
open TetraHighDim in
#print axioms gram_det_nonneg

open TetraHighDim in
#print axioms tetraVol_eq_synergy
open TetraHighDim in
#print axioms exists_apex_vol_eq_synergy
