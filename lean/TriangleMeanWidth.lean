/-
  三角形の平均幅は周の半分（平面）
  平均幅を「全方向の幅の平均」として定義し、
  2点では距離、3点では周の半分、3者の包除の項はマイナス周の半分になることを示す。
  平面の点は複素数 ℂ で表す（ℂ の距離はユークリッド距離）。
-/
import Mathlib

open Real MeasureTheory intervalIntegral
open scoped Classical

namespace TriangleMeanWidth

noncomputable section

/-- 方向 θ（単位ベクトル (cos θ, sin θ)）への点 s の射影 -/
def proj (θ : ℝ) (s : ℂ) : ℝ := s.re * cos θ + s.im * sin θ

/-- 方向 θ での幅：射影の最大 − 最小 -/
def width (S : Finset ℂ) (hS : S.Nonempty) (θ : ℝ) : ℝ :=
  S.sup' hS (proj θ) - S.inf' hS (proj θ)

/-- 正規化した平均幅：全方向 θ ∈ [0, 2π] の幅の平均に π/2 を掛けたもの
（線分の平均幅がその長さになるようにする正規化）。 -/
def meanWidth (S : Finset ℂ) (hS : S.Nonempty) : ℝ :=
  (π / 2) * ((2 * π)⁻¹ * ∫ θ in (0:ℝ)..2 * π, width S hS θ)

lemma meanWidth_eq (S : Finset ℂ) (hS : S.Nonempty) :
    meanWidth S hS = (1 / 4) * ∫ θ in (0:ℝ)..2 * π, width S hS θ := by
  unfold meanWidth
  have : π ≠ 0 := pi_ne_zero
  field_simp
  ring

lemma proj_sub (θ : ℝ) (a b : ℂ) : proj θ a - proj θ b = proj θ (a - b) := by
  simp only [proj, Complex.sub_re, Complex.sub_im]; ring

lemma continuous_proj (v : ℂ) : Continuous (fun θ => proj θ v) := by
  unfold proj; fun_prop

lemma continuous_abs_proj (v : ℂ) : Continuous (fun θ => |proj θ v|) :=
  continuous_abs.comp (continuous_proj v)

/-- ∫_{-π/2}^{3π/2} |cos| = 4 -/
lemma integral_abs_cos_shifted :
    ∫ x in (-(π/2))..(-(π/2) + 2 * π), |cos x| = 4 := by
  have hc : Continuous (fun x => |cos x|) := continuous_abs.comp continuous_cos
  have h1 : -(π/2) ≤ π/2 := by linarith [pi_pos]
  have h2 : π/2 ≤ -(π/2) + 2 * π := by linarith [pi_pos]
  rw [← integral_add_adjacent_intervals (b := π/2)
    (hc.intervalIntegrable _ _) (hc.intervalIntegrable _ _)]
  have e1 : ∫ x in (-(π/2))..(π/2), |cos x| = ∫ x in (-(π/2))..(π/2), cos x := by
    apply integral_congr
    intro x hx
    rw [Set.uIcc_of_le h1] at hx
    exact abs_of_nonneg (cos_nonneg_of_mem_Icc hx)
  have e2 : ∫ x in (π/2)..(-(π/2) + 2 * π), |cos x|
      = ∫ x in (π/2)..(-(π/2) + 2 * π), -cos x := by
    apply integral_congr
    intro x hx
    rw [Set.uIcc_of_le h2] at hx
    apply abs_of_nonpos
    apply cos_nonpos_of_pi_div_two_le_of_le hx.1
    linarith [hx.2]
  rw [e1, e2, intervalIntegral.integral_neg, integral_cos, integral_cos]
  have : sin (-(π/2) + 2 * π) = -1 := by
    rw [sin_add_two_pi, sin_neg, sin_pi_div_two]
  rw [this, sin_neg, sin_pi_div_two]
  ring

/-- どの方向 φ からずらしても、一周分の |cos| の積分は 4 -/
lemma integral_abs_cos_sub (φ : ℝ) :
    ∫ θ in (0:ℝ)..2 * π, |cos (θ - φ)| = 4 := by
  rw [intervalIntegral.integral_comp_sub_right (fun x => |cos x|) φ]
  have hper : Function.Periodic (fun x => |cos x|) (2 * π) := by
    intro x; simp [cos_add_two_pi]
  have := hper.intervalIntegral_add_eq (0 - φ) (-(π/2))
  rw [show (2 * π - φ) = (0 - φ) + 2 * π by ring, this]
  exact integral_abs_cos_shifted

/-- 鍵の補題：一周分の |射影| の積分は 4 × 長さ -/
lemma integral_abs_proj (v : ℂ) :
    ∫ θ in (0:ℝ)..2 * π, |proj θ v| = 4 * ‖v‖ := by
  by_cases hv : v = 0
  · subst hv; simp [proj]
  · have hn : ‖v‖ ≠ 0 := norm_ne_zero_iff.mpr hv
    have key : ∀ θ, proj θ v = ‖v‖ * cos (θ - Complex.arg v) := by
      intro θ
      rw [cos_sub, Complex.cos_arg hv, Complex.sin_arg]
      unfold proj
      field_simp
    have : (fun θ => |proj θ v|) = fun θ => ‖v‖ * |cos (θ - Complex.arg v)| := by
      funext θ; rw [key, abs_mul, abs_norm]
    rw [this, intervalIntegral.integral_const_mul, integral_abs_cos_sub]
    ring

/-- 2つの実数の最大 − 最小 -/
lemma max_sub_min_two (x y : ℝ) : max x y - min x y = |x - y| := by
  rw [max_sub_min_eq_abs, abs_sub_comm]

/-- 3つの実数の最大 − 最小は、2つずつの差の絶対値の和の半分 -/
lemma max_sub_min_three (x y z : ℝ) :
    max x (max y z) - min x (min y z) = (|x - y| + |y - z| + |z - x|) / 2 := by
  rw [abs_eq_max_neg, abs_eq_max_neg, abs_eq_max_neg]
  simp only [max_def, min_def]
  split_ifs <;> linarith

lemma width_single (a : ℂ) (h : ({a} : Finset ℂ).Nonempty) (θ : ℝ) :
    width {a} h θ = 0 := by
  simp [width]

lemma width_pair (a b : ℂ) (h : ({a, b} : Finset ℂ).Nonempty) (θ : ℝ) :
    width {a, b} h θ = |proj θ (a - b)| := by
  unfold width
  rw [Finset.sup'_insert (Finset.singleton_nonempty b),
    Finset.inf'_insert (Finset.singleton_nonempty b),
    Finset.sup'_singleton, Finset.inf'_singleton]
  rw [← proj_sub]
  exact max_sub_min_two _ _

lemma width_triple (a b c : ℂ) (h : ({a, b, c} : Finset ℂ).Nonempty) (θ : ℝ) :
    width {a, b, c} h θ =
      (|proj θ (a - b)| + |proj θ (b - c)| + |proj θ (c - a)|) / 2 := by
  unfold width
  rw [Finset.sup'_insert (Finset.insert_nonempty b {c}),
    Finset.inf'_insert (Finset.insert_nonempty b {c}),
    Finset.sup'_insert (Finset.singleton_nonempty c),
    Finset.inf'_insert (Finset.singleton_nonempty c),
    Finset.sup'_singleton, Finset.inf'_singleton]
  rw [← proj_sub, ← proj_sub, ← proj_sub]
  exact max_sub_min_three _ _ _

/-- 1点の平均幅は 0 -/
theorem meanWidth_single (a : ℂ) (h : ({a} : Finset ℂ).Nonempty) :
    meanWidth {a} h = 0 := by
  rw [meanWidth_eq]
  simp [width_single]

/-- 2点の平均幅は距離 -/
theorem meanWidth_pair (a b : ℂ) (h : ({a, b} : Finset ℂ).Nonempty) :
    meanWidth {a, b} h = ‖a - b‖ := by
  rw [meanWidth_eq]
  have : (fun θ => width {a, b} h θ) = fun θ => |proj θ (a - b)| := by
    funext θ; exact width_pair a b h θ
  rw [this, integral_abs_proj]
  ring

/-- 主定理：3点（三角形）の平均幅は周の半分 -/
theorem meanWidth_triangle (a b c : ℂ) (h : ({a, b, c} : Finset ℂ).Nonempty) :
    meanWidth {a, b, c} h = (‖a - b‖ + ‖b - c‖ + ‖c - a‖) / 2 := by
  rw [meanWidth_eq]
  have : (fun θ => width {a, b, c} h θ) =
      fun θ => (|proj θ (a - b)| + |proj θ (b - c)| + |proj θ (c - a)|) / 2 := by
    funext θ; exact width_triple a b c h θ
  have i1 := (continuous_abs_proj (a - b)).intervalIntegrable (μ := volume) 0 (2 * π)
  have i2 := (continuous_abs_proj (b - c)).intervalIntegrable (μ := volume) 0 (2 * π)
  have i3 := (continuous_abs_proj (c - a)).intervalIntegrable (μ := volume) 0 (2 * π)
  rw [this, intervalIntegral.integral_div, intervalIntegral.integral_add (i1.add i2) i3,
    intervalIntegral.integral_add i1 i2, integral_abs_proj, integral_abs_proj,
    integral_abs_proj]
  ring

/-- 集合関数としての共有の値段（空集合は 0） -/
def price (S : Finset ℂ) : ℝ := if h : S.Nonempty then meanWidth S h else 0

lemma price_single (a : ℂ) : price {a} = 0 := by
  simp [price, meanWidth_single]

lemma price_pair (a b : ℂ) : price {a, b} = ‖a - b‖ := by
  simp only [price, Finset.insert_nonempty, dite_true]
  exact meanWidth_pair a b _

lemma price_triangle (a b c : ℂ) :
    price {a, b, c} = (‖a - b‖ + ‖b - c‖ + ‖c - a‖) / 2 := by
  simp only [price, Finset.insert_nonempty, dite_true]
  exact meanWidth_triangle a b c _

/-- 3者の包除の項（01 のシナジー Σ と同じ形） -/
def synergy3 (f : Finset ℂ → ℝ) (a b c : ℂ) : ℝ :=
  f {a, b, c} - f {a, b} - f {a, c} - f {b, c} + f {a} + f {b} + f {c} - f ∅

/-- 共有の値段の3者の項は、マイナス周の半分 -/
theorem synergy3_price (a b c : ℂ) :
    synergy3 price a b c = -((‖a - b‖ + ‖b - c‖ + ‖c - a‖) / 2) := by
  unfold synergy3
  rw [price_triangle, price_pair, price_pair, price_pair, price_single, price_single,
    price_single]
  have : price ∅ = 0 := by simp [price]
  rw [this, norm_sub_rev a c]
  ring

end

end TriangleMeanWidth

#print axioms TriangleMeanWidth.meanWidth_triangle
#print axioms TriangleMeanWidth.meanWidth_pair
#print axioms TriangleMeanWidth.synergy3_price
