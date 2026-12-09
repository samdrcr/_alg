/-
  Week 14 homework: lambda calculus in Lean (shallow embedding).

  Idea: a lambda term is written directly as a Lean function, and Lean's own
  evaluation does the beta-reduction. So `K a b = a` is true by `rfl`.

  Limit: Lean is typed, so `x x` does not typecheck. That means the untyped
  term Ω = (λx. x x)(λx. x x) and the Y combinator cannot be written here.
-/

namespace Lam

/-! ## 1. Basic combinators -/

def I {α : Type} : α → α := fun x => x

def K {α β : Type} : α → β → α := fun x _ => x

def S {α β γ : Type} : (α → β → γ) → (α → β) → α → γ :=
  fun x y z => x z (y z)

theorem I_red {α : Type} (a : α) : I a = a := rfl

theorem K_red {α β : Type} (a : α) (b : β) : K a b = a := rfl

theorem S_red {α β γ : Type} (x : α → β → γ) (y : α → β) (z : α) :
    S x y z = x z (y z) := rfl

-- S K K behaves like I (the types have to be spelled out so Lean can match them)
theorem SKK_is_I {α : Type} (a : α) :
    S (K : α → (α → α) → α) (K : α → α → α) a = a := rfl

/-! ## 2. Church numerals -/

abbrev Church (α : Type) := (α → α) → α → α

def zero {α : Type} : Church α := fun _ x => x

def succ {α : Type} (n : Church α) : Church α := fun f x => f (n f x)

def add {α : Type} (m n : Church α) : Church α := fun f x => m f (n f x)

def mul {α : Type} (m n : Church α) : Church α := fun f => m (n f)

/-- Build the Church numeral for an ordinary natural number. -/
def ofNat {α : Type} : Nat → Church α
  | 0     => zero
  | n + 1 => succ (ofNat n)

/-- Read a Church numeral back as an ordinary number. -/
def toNat (n : Church Nat) : Nat := n Nat.succ 0

-- Concrete computations, checked by Lean evaluating the terms
example : toNat (succ (ofNat 2)) = 3 := rfl
example : toNat (add (ofNat 2) (ofNat 3)) = 5 := rfl
example : toNat (mul (ofNat 2) (ofNat 3)) = 6 := rfl
example : toNat (mul (ofNat 3) (add (ofNat 1) (ofNat 2))) = 9 := rfl

/-! ## 3. General theorems (for every number, not just examples) -/

theorem toNat_ofNat (n : Nat) : toNat (ofNat n) = n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show Nat.succ (toNat (ofNat k)) = k + 1
    rw [ih]

theorem add_ofNat {α : Type} (m n : Nat) :
    add (ofNat m) (ofNat n) = (ofNat (m + n) : Church α) := by
  induction m with
  | zero =>
    funext f x
    simp [add, ofNat, zero]
  | succ k ih =>
    funext f x
    have e : k + 1 + n = (k + n) + 1 := by omega
    rw [e]
    have h := congrFun (congrFun ih f) x
    show f (add (ofNat k) (ofNat n) f x) = f (ofNat (k + n) f x)
    rw [h]

theorem toNat_add (m n : Nat) :
    toNat (add (ofNat m) (ofNat n)) = m + n := by
  rw [add_ofNat, toNat_ofNat]

/-! ## 4. Church booleans -/

abbrev CBool (α : Type) := α → α → α

def tru {α : Type} : CBool α := fun a _ => a
def fls {α : Type} : CBool α := fun _ b => b

def churchIf {α : Type} (c : CBool α) (a b : α) : α := c a b

def churchNot {α : Type} (c : CBool (CBool α)) : CBool α :=
  c fls tru

theorem if_true {α : Type} (a b : α) : churchIf tru a b = a := rfl
theorem if_false {α : Type} (a b : α) : churchIf fls a b = b := rfl

theorem not_true {α : Type} : (churchNot tru : CBool α) = fls := rfl
theorem not_false {α : Type} : (churchNot fls : CBool α) = tru := rfl

end Lam
