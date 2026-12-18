/-!
# 三角錐の思考：シナジーと体積（Lean 4 コアのみ、Mathlib なし）

値は整数 `Int` で書く（Mathlib なしで動くようにするため）。
式はすべて多項式の恒等式なので、実数でも同じ形で成り立つ。
-/

namespace Tetrahedron

/-! ## 1. シナジー（包除原理による3次の相互作用） -/

/-- 要素 B, C, D の組み合わせ 8 通りの価値 -/
structure Values where
  f0 : Int
  fb : Int
  fc : Int
  fd : Int
  fbc : Int
  fbd : Int
  fcd : Int
  fbcd : Int

/-- シナジー：全体から単独と2者の効果をすべて差し引いた残り -/
def synergy (v : Values) : Int :=
  v.fbcd - v.fbc - v.fbd - v.fcd + v.fb + v.fc + v.fd - v.f0

/-- 価値が「単独＋2者間」の和で書けるなら、シナジーは 0 -/
theorem synergy_pairwise (k sb sc sd pbc pbd pcd : Int) :
    synergy ⟨k, k+sb, k+sc, k+sd,
      k+sb+sc+pbc, k+sb+sd+pbd, k+sc+sd+pcd,
      k+sb+sc+sd+pbc+pbd+pcd⟩ = 0 := by
  simp only [synergy]; omega

/-- 3者の項 t を足すと、シナジーはちょうど t -/
theorem synergy_eq_triple (k sb sc sd pbc pbd pcd t : Int) :
    synergy ⟨k, k+sb, k+sc, k+sd,
      k+sb+sc+pbc, k+sb+sd+pbd, k+sc+sd+pcd,
      k+sb+sc+sd+pbc+pbd+pcd+t⟩ = t := by
  simp only [synergy]; omega

/-- 逆向き：シナジーが 0 なら、全体の価値は単独と2者の効果だけで決まる -/
theorem pairwise_of_synergy_zero (v : Values) (h : synergy v = 0) :
    v.fbcd = v.fbc + v.fbd + v.fcd - v.fb - v.fc - v.fd + v.f0 := by
  simp only [synergy] at h; omega

/-! ## 2. 3次元ベクトルと体積 -/

structure V3 where
  x : Int
  y : Int
  z : Int

def dot (a b : V3) : Int := a.x*b.x + a.y*b.y + a.z*b.z
def cross (a b : V3) : V3 :=
  ⟨a.y*b.z - a.z*b.y, a.z*b.x - a.x*b.z, a.x*b.y - a.y*b.x⟩
/-- スカラー三重積（体積の 6 倍、符号つき） -/
def triple (a b c : V3) : Int := dot a (cross b c)

def V3.get (a : V3) : Fin 3 → Int
  | 0 => a.x | 1 => a.y | 2 => a.z

/-- 3次テンソル T で3つのベクトルをはさんだ値 Σ T_ijk u_i v_j w_k -/
def tri (T : Fin 3 → Fin 3 → Fin 3 → Int) (u v w : V3) : Int :=
  (List.finRange 3).foldr (fun i acc => acc +
    (List.finRange 3).foldr (fun j acc2 => acc2 +
      (List.finRange 3).foldr (fun k acc3 => acc3 +
        T i j k * u.get i * v.get j * w.get k) 0) 0) 0

/-- レヴィ＝チヴィタ記号 -/
def eps : Fin 3 → Fin 3 → Fin 3 → Int
  | 0, 1, 2 => 1 | 1, 2, 0 => 1 | 2, 0, 1 => 1
  | 0, 2, 1 => -1 | 2, 1, 0 => -1 | 1, 0, 2 => -1
  | _, _, _ => 0

def zero3 : V3 := ⟨0, 0, 0⟩

/-- 今の資料の体積は、テンソル ε ではさんだ値と一致する -/
theorem triple_eq_eps (u v w : V3) : triple u v w = tri eps u v w := by
  simp [triple, dot, cross, tri, eps, List.finRange, V3.get, List.foldr]
  grind

/-- どんな3次テンソルでも、1つの要素がゼロなら価値は 0（純粋に3者の項） -/
theorem tri_zero_left (T : Fin 3 → Fin 3 → Fin 3 → Int) (v w : V3) :
    tri T zero3 v w = 0 := by
  simp [tri, zero3, List.finRange, V3.get, List.foldr]
theorem tri_zero_mid (T : Fin 3 → Fin 3 → Fin 3 → Int) (u w : V3) :
    tri T u zero3 w = 0 := by
  simp [tri, zero3, List.finRange, V3.get, List.foldr]
theorem tri_zero_right (T : Fin 3 → Fin 3 → Fin 3 → Int) (u v : V3) :
    tri T u v zero3 = 0 := by
  simp [tri, zero3, List.finRange, V3.get, List.foldr]

/-- 同じ向きの2つを入れると体積は 0（多様性がないと ε の項は消える） -/
theorem triple_self (u w : V3) : triple u u w = 0 := by
  simp [triple, dot, cross]; grind

/-! ## 3. 頂点 A を底面から決める

底面 B, C, D の法線 n = (C-B)×(D-B)。頂点を
A = B + s(C-B) + t(D-B) + h n（底面内のずれ s, t と高さ h）とおくと、
体積の 6 倍 = h × |n|²。底面積 = |n|/2 なので、
h = 6Σ / |n|² とおけば 体積 = Σ（シナジー）になる。 -/

def sub (a b : V3) : V3 := ⟨a.x-b.x, a.y-b.y, a.z-b.z⟩
def add (a b : V3) : V3 := ⟨a.x+b.x, a.y+b.y, a.z+b.z⟩
def smul (r : Int) (a : V3) : V3 := ⟨r*a.x, r*a.y, r*a.z⟩

theorem volume_eq_height_times_normal (b c d : V3) (s t h : Int) :
    let n := cross (sub c b) (sub d b)
    let a := add b (add (smul s (sub c b)) (add (smul t (sub d b)) (smul h n)))
    triple (sub a b) (sub c b) (sub d b) = h * dot n n := by
  simp [triple, dot, cross, sub, add, smul]
  grind


/-! ## 4. 8通りの組み合わせとテンソルの橋渡し -/

/-- 1 を足した4次元ベクトル [x; 1]。present = false なら要素を外す（中身を 0 にする） -/
def aug (a : V3) (present : Bool) : Fin 4 → Int
  | 0 => if present then a.x else 0
  | 1 => if present then a.y else 0
  | 2 => if present then a.z else 0
  | 3 => 1
def tri4 (T : Fin 4 → Fin 4 → Fin 4 → Int) (u v w : Fin 4 → Int) : Int :=
  (List.finRange 4).foldr (fun i acc => acc +
    (List.finRange 4).foldr (fun j acc2 => acc2 +
      (List.finRange 4).foldr (fun k acc3 => acc3 +
        T i j k * u i * v j * w k) 0) 0) 0
/-- 3者ブロック：T の添字 0..2 だけを使う部分 -/
def block3 (T : Fin 4 → Fin 4 → Fin 4 → Int) (u v w : V3) : Int :=
  (List.finRange 3).foldr (fun i acc => acc +
    (List.finRange 3).foldr (fun j acc2 => acc2 +
      (List.finRange 3).foldr (fun k acc3 => acc3 +
        T i.castSucc j.castSucc k.castSucc * aug u true i.castSucc
          * aug v true j.castSucc * aug w true k.castSucc) 0) 0) 0
/-- 要素を外した 8 通りの価値で包除原理をとると、残るのは3者ブロックだけ -/
theorem mobius_eq_block3 (T : Fin 4 → Fin 4 → Fin 4 → Int) (u v w : V3) :
    let f := fun (p q r : Bool) => tri4 T (aug u p) (aug v q) (aug w r)
    f true true true - f true true false - f true false true - f false true true
      + f true false false + f false true false + f false false true
      - f false false false = block3 T u v w := by
  simp [tri4, block3, aug, List.finRange, List.foldr, Fin.castSucc]
  grind
end Tetrahedron
