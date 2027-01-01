/-
  三角形に置いた3本足のテンソルの値段の上限と下限

  論文（OpenAI, 2026-11-24, 査読前）では、3点 S に添字を1つずつ置いたテンソル T の値段は
    H(T) = W(S) · log₂ F_S(T)
  で、F_S は「各点で線形写像をかけると増えない（単調）」「単位テンソル ⟨q⟩ で値が q」を満たす。
  ここでは、この2つの性質だけを仮定した任意の F について、
    ・どの n×n×n テンソルも ⟨n²⟩ の制限（ランク ≤ n²）なので F(T) ≤ n²
    ・ランク r の分解があれば F(T) ≤ r、⟨q⟩ を取り出せれば F(T) ≥ q
    ・0 でなければ F(T) ≥ 1
  を示す。論文の F_S が存在することは仮定であり、ここでは証明しない。
-/
import Mathlib

open scoped BigOperators

namespace TensorPriceBounds

variable {k : Type*} [Field k]

/-- 3本足のテンソル（各足の次元 a, b, c） -/
abbrev Tensor3 (k : Type*) (a b c : ℕ) := Fin a → Fin b → Fin c → k

/-- 制限：S は T の各足に線形写像 A, B, C をかけたもの -/
def Restricts {a b c a' b' c' : ℕ} (S : Tensor3 k a' b' c') (T : Tensor3 k a b c) : Prop :=
  ∃ (A : Fin a' → Fin a → k) (B : Fin b' → Fin b → k) (C : Fin c' → Fin c → k),
    ∀ i j l, S i j l = ∑ r, ∑ s, ∑ t, A i r * B j s * C l t * T r s t

/-- 単位テンソル ⟨q⟩：q 値のラベルを3点で共有するテンソル（論文の Δ_S(q)） -/
def unitT (q : ℕ) : Tensor3 k q q q := fun r s t => if s = r then (if t = r then 1 else 0) else 0

/-- 論文の F_S の2つの性質だけを持つ関数 -/
structure SpectralLike (k : Type*) [Field k] where
  F : ∀ {a b c : ℕ}, Tensor3 k a b c → ℝ
  mono : ∀ {a b c a' b' c' : ℕ} (S : Tensor3 k a' b' c') (T : Tensor3 k a b c),
    Restricts S T → F S ≤ F T
  unit : ∀ q : ℕ, F (unitT (k := k) q) = q

lemma sum_unit {a b c q : ℕ} (A : Fin a → Fin q → k) (B : Fin b → Fin q → k)
    (C : Fin c → Fin q → k) (i : Fin a) (j : Fin b) (l : Fin c) :
    ∑ r, ∑ s, ∑ t, A i r * B j s * C l t * unitT q r s t = ∑ r, A i r * B j r * C l r := by
  apply Finset.sum_congr rfl
  intro r _
  simp [unitT, mul_ite, mul_zero, mul_one, Finset.sum_ite_eq', Finset.mem_univ]

/-- ランクの上限：どの n×n×n テンソルも ⟨n²⟩ の制限 -/
theorem restricts_unit_sq {n : ℕ} (T : Tensor3 k n n n) : Restricts T (unitT (k := k) (n * n)) := by
  let e := (finProdFinEquiv : Fin n × Fin n ≃ Fin (n * n))
  let A : Fin n → Fin (n * n) → k := fun i r => if (e.symm r).1 = i then 1 else 0
  let B : Fin n → Fin (n * n) → k := fun j r => if (e.symm r).2 = j then 1 else 0
  let C : Fin n → Fin (n * n) → k := fun l r => T (e.symm r).1 (e.symm r).2 l
  refine ⟨A, B, C, ?_⟩
  intro i j l
  rw [sum_unit A B C i j l]
  simp only [A, B, C]
  rw [← e.sum_comp]
  simp only [Equiv.symm_apply_apply]
  rw [Fintype.sum_prod_type]
  simp [ite_mul]

/-- 02 §3 の低ランク分解 T = Σ_r a_r ⊗ b_r ⊗ c_r（創発の型が R 個）は、T が ⟨R⟩ の制限であることを意味する -/
theorem restricts_of_decomp {a b c R : ℕ} (T : Tensor3 k a b c) (u : Fin R → Fin a → k)
    (v : Fin R → Fin b → k) (w : Fin R → Fin c → k)
    (hT : ∀ i j l, T i j l = ∑ r, u r i * v r j * w r l) : Restricts T (unitT (k := k) R) := by
  refine ⟨fun i r => u r i, fun j r => v r j, fun l r => w r l, ?_⟩
  intro i j l
  rw [sum_unit (fun i r => u r i) (fun j r => v r j) (fun l r => w r l) i j l, hT]

/-- 分解があれば上限：T が ⟨r⟩ の制限（ランク ≤ r）なら F(T) ≤ r -/
theorem le_of_rank (P : SpectralLike k) {a b c r : ℕ} (T : Tensor3 k a b c)
    (h : Restricts T (unitT (k := k) r)) : P.F T ≤ r := by
  have := P.mono T _ h
  rwa [P.unit] at this

/-- 取り出せれば下限：⟨q⟩ が T の制限（部分ランク ≥ q）なら F(T) ≥ q -/
theorem ge_of_subrank (P : SpectralLike k) {a b c q : ℕ} (T : Tensor3 k a b c)
    (h : Restricts (unitT (k := k) q) T) : (q : ℝ) ≤ P.F T := by
  have := P.mono _ T h
  rwa [P.unit] at this

/-- どの n×n×n テンソルも F(T) ≤ n² -/
theorem le_sq (P : SpectralLike k) {n : ℕ} (T : Tensor3 k n n n) : P.F T ≤ ((n * n : ℕ) : ℝ) :=
  le_of_rank P T (restricts_unit_sq T)

/-- 0 でないテンソルからは ⟨1⟩ が取り出せる -/
theorem restricts_unit_one {a b c : ℕ} (T : Tensor3 k a b c) {i₀ : Fin a} {j₀ : Fin b}
    {l₀ : Fin c} (h : T i₀ j₀ l₀ ≠ 0) : Restricts (unitT (k := k) 1) T := by
  refine ⟨fun _ r => if r = i₀ then (T i₀ j₀ l₀)⁻¹ else 0,
          fun _ s => if s = j₀ then 1 else 0,
          fun _ t => if t = l₀ then 1 else 0, ?_⟩
  intro i j l
  simp [unitT, ite_mul, Finset.sum_ite_eq', h, Fin.fin_one_eq_zero]

/-- 0 でなければ F(T) ≥ 1（値段は 0 以上） -/
theorem one_le_of_ne_zero (P : SpectralLike k) {a b c : ℕ} (T : Tensor3 k a b c)
    {i₀ : Fin a} {j₀ : Fin b} {l₀ : Fin c} (h : T i₀ j₀ l₀ ≠ 0) : 1 ≤ P.F T := by
  have := ge_of_subrank P T (restricts_unit_one T h)
  simpa using this

/-- 値段 H = W · log₂ F -/
noncomputable def price (W : ℝ) (P : SpectralLike k) {a b c : ℕ} (T : Tensor3 k a b c) : ℝ :=
  W * Real.logb 2 (P.F T)

/-- 値段の範囲：W ≥ 0 のとき、0 でない n×n×n テンソルの値段は 0 以上 2W·log₂ n 以下。
    三角形では W = 周の半分（TriangleMeanWidth.meanWidth_triangle）なので、上限は 周 × log₂ n。 -/
theorem price_bounds (W : ℝ) (hW : 0 ≤ W) (P : SpectralLike k) {n : ℕ} (T : Tensor3 k n n n)
    {i₀ j₀ l₀ : Fin n} (h : T i₀ j₀ l₀ ≠ 0) :
    0 ≤ price W P T ∧ price W P T ≤ 2 * W * Real.logb 2 n := by
  have h1 := one_le_of_ne_zero P T h
  have h2 := le_sq P T
  have hn : (1 : ℝ) ≤ n := by
    have : ((1 : ℕ) : ℝ) ≤ ((n * n : ℕ) : ℝ) := h1.trans h2
    have hnn : 1 ≤ n * n := by exact_mod_cast this
    have : 1 ≤ n := by
      rcases Nat.eq_zero_or_pos n with h0 | h0
      · simp [h0] at hnn
      · exact h0
    exact_mod_cast this
  constructor
  · unfold price
    exact mul_nonneg hW (Real.logb_nonneg (by norm_num) h1)
  · unfold price
    have hlog : Real.logb 2 (P.F T) ≤ Real.logb 2 ((n * n : ℕ) : ℝ) :=
      Real.logb_le_logb_of_le (by norm_num) (by linarith) h2
    have hsq : Real.logb 2 ((n * n : ℕ) : ℝ) = 2 * Real.logb 2 n := by
      have hpos : (0 : ℝ) < n := by linarith
      rw [Nat.cast_mul, Real.logb_mul hpos.ne' hpos.ne']
      ring
    rw [hsq] at hlog
    nlinarith

/-- 共有ラベル ⟨q⟩ の値段はちょうど W · log₂ q -/
theorem price_unit (W : ℝ) (P : SpectralLike k) (q : ℕ) :
    price W P (unitT (k := k) q) = W * Real.logb 2 q := by
  unfold price; rw [P.unit]

/-- 四面体の4者の項：2点の値が距離、3点の値が周の半分、1点と空集合が 0 なら、
    4者の包除の項は4点の値そのもの。 -/
theorem synergy4_eq_top (f4 fabc fabd facd fbcd dab dac dad dbc dbd dcd : ℝ)
    (habc : fabc = (dab + dbc + dac) / 2) (habd : fabd = (dab + dbd + dad) / 2)
    (hacd : facd = (dac + dcd + dad) / 2) (hbcd : fbcd = (dbc + dcd + dbd) / 2) :
    f4 - (fabc + fabd + facd + fbcd) + (dab + dac + dad + dbc + dbd + dcd)
      - (0 + 0 + 0 + 0) + 0 = f4 := by
  subst habc habd hacd hbcd
  ring

end TensorPriceBounds

#print axioms TensorPriceBounds.restricts_unit_sq
#print axioms TensorPriceBounds.price_bounds
#print axioms TensorPriceBounds.restricts_unit_one
#print axioms TensorPriceBounds.synergy4_eq_top
#print axioms TensorPriceBounds.le_of_rank
#print axioms TensorPriceBounds.ge_of_subrank
#print axioms TensorPriceBounds.price_unit
#print axioms TensorPriceBounds.restricts_of_decomp
