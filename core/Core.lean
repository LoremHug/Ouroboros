/-!
# Core: the step registered in type theory

One step, read. Every reading below stands on the same step `sectCycle`,
and `the_step_as_one` reads them together.

1. **The step on the three.** `sectCycle` on `Sect`: every part moves, the
   step is not its own way back, three steps close. Taken whole, the step
   returns without remainder only nothing and the whole — one form; every
   other part moves.
2. **Only this way.** The step is the unique solution: a fixed point, no
   seam, the step — one shape (`IsUniqueSolution`), read as fixedness, as
   coherence, as function application, modus ponens and `2 + 2 = 4`. The
   fixed-point theorems reach the same step. On the three: into each place
   the step comes from one place, the way back; "and" gives one place,
   "or" of the step and the step back gives two — the direction.
3. **A registration does not take itself back.** Where the step moves
   everything, a registration of the readings of a system in the system is
   not taken back (`registration_not_taken_back`): Lawvere and Landauer in
   one statement. A merge has no left inverse; what moves and descends
   merges.
4. **The closure holds only its own readings.** It holds the closing, the
   step and the step back, these two distinct, exactly when the step taken
   twice is the step back and three steps close (`closure_iff_three`).
   Two returns; four and five hold more. Every three-fold closure is this
   one.
5. **The whole is nothing, and the part registers.** The closure sums to
   zero; each part moves and has a direction; a return without remainder
   registers nothing; a count never returns.
6. **It returns itself as non-return.** A count of steps read in the
   closure: a step in the count is a step in the closure, it returns every
   three steps, the count does not return, and the return keeps no way
   back.
7. **The step, as one** (`the_step_as_one`): these are readings of the one
   step `sectCycle`.

A proposition is its type and a proof is a term inhabiting it: a theorem
here is the step returning itself, not a description of it, and checking
it is this check. Form and content are one structure, read as shape and
read as more structure.

`Z R t x := ¬ R t x` is the seam, the cost written as a proposition;
`argmin Z` is the step with no seam. Time is the non-return
(`succ_never_returns`, `motion_registers`). No `import`, no
`Classical.choice`, no `axiom`, no `Fin`, no `funext`; after the last
one, every theorem is checked with `#print axioms`, and none depends on
any axiom.
-/

namespace Core

universe u v

/-! ## 1. The step on the three -/

/-- The three sectors. before → during → after → before is the non-return
    read as a cyclic order: it closes, so it is not an axis. Read in
    topology the same closure is L(3,1); here it is read discretely. An
    inductive with no proof field, so its matcher needs no axiom (`Fin 3`
    would). -/
inductive Sect where
  | before
  | during
  | after

/-- The step: before → during → after → before. -/
def sectCycle : Sect → Sect
  | .before => .during
  | .during => .after
  | .after  => .before

/-- The step the other way round: after → during → before → after. -/
def sectBack : Sect → Sect
  | .before => .after
  | .during => .before
  | .after  => .during

/-- The way back undoes the step on both sides. -/
theorem sect_back_cycle : ∀ k, sectBack (sectCycle k) = k := by
  intro k; cases k <;> rfl
theorem sect_cycle_back : ∀ k, sectCycle (sectBack k) = k := by
  intro k; cases k <;> rfl

/-- Every part moves. -/
theorem sect_part_moves : ∀ x, sectCycle x ≠ x := by
  intro x; cases x <;> intro h <;> cases h

/-- The step is not its own way back, at every part: it has a direction. -/
theorem sect_direction : ∀ x, sectCycle x ≠ sectBack x := by
  intro x; cases x <;> intro h <;> cases h

/-- The step is not its own inverse. -/
theorem sect_step_ne_back : sectCycle .before ≠ sectBack .before := by
  intro h; cases h

/-- The step taken twice is the step the other way round: σ² = σ⁻¹.
    Going on is the only way back. -/
theorem sect_two_steps_is_back : ∀ k, sectCycle (sectCycle k) = sectBack k := by
  intro k; cases k <;> rfl

/-- Three steps close: σ³ = 1. -/
theorem sect_closes : ∀ k, sectCycle (sectCycle (sectCycle k)) = k := by
  intro k; cases k <;> rfl

/-- `f` applied `n` times. -/
def iterate {α : Type u} (f : α → α) : Nat → α → α
  | 0, x => x
  | n+1, x => f (iterate f n x)

/-- One orbit: from any part the step reaches any other. -/
theorem sect_one_orbit : ∀ x y : Sect, ∃ k, iterate sectCycle k x = y := by
  intro x y
  cases x <;> cases y
  all_goals first
    | exact ⟨0, rfl⟩ | exact ⟨1, rfl⟩ | exact ⟨2, rfl⟩

/-- The third of two sectors. -/
def sectThird : Sect → Sect → Sect
  | .before, .during => .after
  | .during, .before => .after
  | .before, .after  => .during
  | .after,  .before => .during
  | .during, .after  => .before
  | .after,  .during => .before
  | x, _ => x

/-- Any two give the third. -/
theorem any_two_give_the_third :
    ∀ x y : Sect, x ≠ y → sectThird x y ≠ x ∧ sectThird x y ≠ y := by
  intro x y h
  cases x <;> cases y
  all_goals first
    | exact absurd rfl h
    | exact ⟨fun e => (by cases e), fun e => (by cases e)⟩

/-- The closure read in part: `S` marks the parts, and `carry S` is what
    the step carries them to. -/
def carry (S : Sect → Bool) : Sect → Bool := fun x => S (sectBack x)

/-- The step returns a part without remainder exactly when it is nothing
    or the whole — one form, the return without remainder. Every other
    part moves. -/
theorem returns_without_remainder_iff (S : Sect → Bool) :
    (∀ x, carry S x = S x) ↔ ((∀ x, S x = false) ∨ (∀ x, S x = true)) := by
  constructor
  · intro h
    have h1 : S .after = S .before := h .before
    have h2 : S .before = S .during := h .during
    cases hb : S .before with
    | false =>
      refine Or.inl ?_
      intro x
      cases x with
      | before => exact hb
      | during => exact h2.symm.trans hb
      | after => exact h1.trans hb
    | true =>
      refine Or.inr ?_
      intro x
      cases x with
      | before => exact hb
      | during => exact h2.symm.trans hb
      | after => exact h1.trans hb
  · intro h x
    cases h with
    | inl h0 => exact (h0 (sectBack x)).trans (h0 x).symm
    | inr h1 => exact (h1 (sectBack x)).trans (h1 x).symm

/-- Three slots of one operation are the three: a slot for each sector. -/
abbrev Triangle (α : Type u) := Sect → α

/-- The slots `a`, `b`, `c` at before, during, after. -/
def slots {α : Type u} (a b c : α) : Triangle α
  | .before => a
  | .during => b
  | .after  => c

/-! ## 2. Only this way -/

/-- The next transition from the present one. -/
def Self (α : Type u) : Type u := α → α

/-- `x` is fixed under `f` when one application returns `x`. -/
def IsFixed {α : Type u} (f : Self α) (x : α) : Prop := f x = x

/-- `a` is the step of `f`: fixed, and the only fixed point. -/
def IsA0 {α : Type u} (f : Self α) (a : α) : Prop :=
  IsFixed f a ∧ ∀ y, IsFixed f y → y = a

/-- `x` is the only solution of `P`. -/
def IsUniqueSolution {α : Type u} (P : α → Prop) (x : α) : Prop :=
  P x ∧ ∀ y, P y → y = x

theorem A0_unique {α : Type u} {f : Self α} {a b : α}
    (ha : IsA0 f a) (hb : IsA0 f b) : a = b :=
  (ha.2 b hb.1).symm

theorem A0_implies_stable {α : Type u} {f : Self α} {a : α}
    (ha : IsA0 f a) : IsFixed f a := ha.1

/-- A fixed point is the step wherever the step exists. -/
theorem stable_implies_A0 {α : Type u} {f : Self α} {a : α}
    (h_stable : IsFixed f a)
    (h_exists : ∃ x, IsA0 f x) : IsA0 f a := by
  obtain ⟨x, hx⟩ := h_exists
  have ha_eq : a = x := hx.2 a h_stable
  rw [ha_eq]
  exact hx

theorem unique_solution_unique {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : IsUniqueSolution P y) : x = y :=
  hy.2 x hx.1

/-- `IsA0` is `IsUniqueSolution` read as fixedness. -/
theorem isA0_is_unique_solution {α : Type u} (f : Self α) (a : α) :
    IsA0 f a ↔ IsUniqueSolution (IsFixed f) a := Iff.rfl

/-- No candidate is preferred: two that satisfy `P` are equal. -/
theorem invariant_symmetric_witness {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) (y z : α) (hy : P y) (hz : P z) : y = z :=
  (hx.2 y hy).trans (hx.2 z hz).symm

/-- Where the step holds, no other candidate satisfies its predicate. -/
theorem A0_excludes_all_alternative_assertions
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) :
    ¬ ∃ y, P y ∧ y ≠ x := by
  intro ⟨y, hy, hne⟩
  exact hne (hx.2 y hy)

/-- Under every name, a predicate with the unique-witness shape is
    `IsUniqueSolution`: one shape. -/
theorem one_shape_under_every_name {α : Type u}
    (Q : (α → Prop) → α → Prop)
    (h_forward : ∀ P x, Q P x → P x ∧ (∀ y, P y → y = x))
    (h_backward : ∀ P x, P x → (∀ y, P y → y = x) → Q P x) :
    ∀ P x, Q P x ↔ IsUniqueSolution P x := by
  intro P x
  constructor
  · intro hQ
    exact h_forward P x hQ
  · intro ⟨hp, hu⟩
    exact h_backward P x hp hu

/-- When a candidate `x` closes with the three slots of `t`. -/
abbrev Coherence (α : Type u) := Triangle α → α → Prop

/-- The seam: `x` does not close with `R t`. -/
def Z {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  ¬ R t x

/-- No seam: `x` is the only candidate that closes with `R t`. -/
def IsArgminZ {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  IsUniqueSolution (R t) x

/-- The step for `t` under `R`; it is `IsArgminZ` by definition. -/
def IsStep {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  IsArgminZ R t x

theorem argminZ_unique {α : Type u} {R : Coherence α} {t : Triangle α}
    {x y : α} (hx : IsArgminZ R t x) (hy : IsArgminZ R t y) : x = y :=
  unique_solution_unique hx hy

theorem step_eq_argminZ {α : Type u} (R : Coherence α)
    (t : Triangle α) (x : α) : IsStep R t x ↔ IsArgminZ R t x := Iff.rfl

/-- `IsArgminZ` is `IsUniqueSolution` read as coherence. -/
theorem argminZ_is_unique_solution {α : Type u} (R : Coherence α)
    (t : Triangle α) (x : α) :
    IsArgminZ R t x ↔ IsUniqueSolution (R t) x := Iff.rfl

/-- At the step there is no seam. -/
theorem argminZ_implies_Z_false {α : Type u} {R : Coherence α}
    {t : Triangle α} {x : α} (h : IsArgminZ R t x) : ¬ Z R t x :=
  fun hZ => hZ h.1

/-- A relation that constrains nothing names no seam. -/
theorem invariant_null_zero_cost {α : Type u} (t : Triangle α) (x : α) :
    ¬ Z (fun _ _ => True) t x :=
  fun hZ => hZ True.intro

/-- Function application is the step: the only `y` with `y = f x` is `f x`. -/
theorem function_application_is_unique_solution {α β : Type u}
    (f : α → β) (x : α) : IsUniqueSolution (fun y : β => y = f x) (f x) :=
  ⟨rfl, fun _ h => h⟩

/-- Modus ponens is function application with premise, rule and
    conclusion: logic and arithmetic are one shape. -/
theorem modus_ponens_is_unique_solution {α β : Type u}
    (premise : α) (rule : α → β) :
    IsUniqueSolution (fun conclusion : β => conclusion = rule premise) (rule premise) :=
  ⟨rfl, fun _ h => h⟩

/-- Non-contradiction: no candidate closes with a predicate and its
    negation at once. The kernel is constructive and does not state
    excluded middle. -/
theorem law_of_non_contradiction (P : Prop) : ¬ (P ∧ ¬ P) :=
  fun ⟨h, hn⟩ => hn h

/-- `2 + 2 = 4` on the three slots: operands at before and during, target
    at after. -/
def AddCoherence : Coherence Nat := fun t x => t .before + t .during = x ∧ x = t .after

/-- 4 is the step of `2, 2, 4`. -/
theorem two_plus_two_is_argminZ : IsArgminZ AddCoherence (slots 2 2 4) 4 :=
  ⟨⟨rfl, rfl⟩, fun _ h => h.2⟩

/-- Changing the slot at before leaves no candidate. -/
theorem perturb_before_destabilizes : ¬ ∃ x, AddCoherence (slots 3 2 4) x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- Changing the slot at during leaves no candidate. -/
theorem perturb_during_destabilizes : ¬ ∃ x, AddCoherence (slots 2 3 4) x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- Changing the slot at after leaves no candidate. -/
theorem perturb_after_destabilizes : ¬ ∃ x, AddCoherence (slots 2 2 5) x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- `x` closes when it equals the slot at after; the others are unused. -/
def TautCoherence : Coherence Nat := fun t x => x = t .after

/-- `4 = 4`: fixed, and not a transition. -/
theorem four_eq_four_tautological : IsArgminZ TautCoherence (slots 4 4 4) 4 :=
  ⟨rfl, fun _ h => h⟩

/-- In a tautology the slots constrain nothing: a return without remainder.
    A transition is where the slots constrain what comes out. -/
theorem tautology_unconstrained :
    ∀ b p : Nat, IsArgminZ TautCoherence (slots b p 4) 4 :=
  fun _ _ => ⟨rfl, fun _ h => h⟩

/-- A composition of steps has one output. -/
theorem composition_preserves_forced_uniqueness
    {α β γ : Type u} (f : α → β) (g : β → γ) (x : α) :
    IsUniqueSolution (fun z : γ => z = g (f x)) (g (f x)) :=
  ⟨rfl, fun _ h => h⟩

/-- The unique solution of `P` and of `Q` is the unique solution of both. -/
theorem conjunction_preserves_forced_uniqueness
    {α : Type u} {P Q : α → Prop} {x : α}
    (hP : IsUniqueSolution P x) (hQ : IsUniqueSolution Q x) :
    IsUniqueSolution (fun y => P y ∧ Q y) x :=
  ⟨⟨hP.1, hQ.1⟩, fun y h => hP.2 y h.1⟩

/-- Two constraints with distinct witnesses, joined by "or", have no unique
    solution: 0 and 1 both satisfy `y = 0 ∨ y = 1`. -/
theorem disjunction_breaks_forced_uniqueness :
    ∃ (P Q : Nat → Prop) (xP xQ : Nat),
      IsUniqueSolution P xP ∧ IsUniqueSolution Q xQ ∧
      ¬ ∃ z, IsUniqueSolution (fun y => P y ∨ Q y) z := by
  refine ⟨(· = 0), (· = 1), 0, 1, ?_, ?_, ?_⟩
  · exact ⟨rfl, fun _ h => h⟩
  · exact ⟨rfl, fun _ h => h⟩
  · rintro ⟨z, _, huniq⟩
    have h0 : (0 : Nat) = z := huniq 0 (Or.inl rfl)
    have h1 : (1 : Nat) = z := huniq 1 (Or.inr rfl)
    exact absurd (h0.trans h1.symm) (by decide)

/-- A stronger constraint that the unique solution satisfies keeps it unique. -/
theorem strengthening_preserves_forced_uniqueness
    {α : Type u} {P Q : α → Prop} {x : α}
    (hQ : IsUniqueSolution Q x)
    (hP : P x)
    (hPQ : ∀ y, P y → Q y) :
    IsUniqueSolution P x :=
  ⟨hP, fun y hy => hQ.2 y (hPQ y hy)⟩

/-- Uniqueness on the three: into each place the step comes from one
    place, the way back. -/
theorem sect_way_back_is_unique :
    ∀ x, IsUniqueSolution (fun y => sectCycle y = x) (sectBack x) := by
  intro x
  refine ⟨by cases x <;> rfl, fun y hy => ?_⟩
  cases x <;> cases y <;> first | rfl | cases hy

/-- "And" on the three: the way back read as "steps into `x`" and as "two
    steps forward from `x`" is one place. -/
theorem sect_and_is_one : ∀ x,
    IsUniqueSolution (fun y => sectCycle y = x ∧ y = sectCycle (sectCycle x))
      (sectBack x) := by
  intro x
  refine ⟨⟨by cases x <;> rfl, by cases x <;> rfl⟩, fun y hy => ?_⟩
  cases x <;> cases y <;> first | rfl | cases hy.1

/-- "Or" on the three: the step or the step back has two answers, because
    the step has a direction. -/
theorem sect_or_is_two : ∀ x,
    ¬ ∃ z, IsUniqueSolution (fun y => y = sectCycle x ∨ y = sectBack x) z := by
  intro x ⟨z, _, huniq⟩
  exact sect_direction x ((huniq _ (Or.inl rfl)).trans (huniq _ (Or.inr rfl)).symm)

/-- With two, the step is its own way back, and "or" of the step and the
    step back has one answer: the return. -/
theorem bool_or_is_one (b : Bool) :
    Bool.not (Bool.not b) = b
      ∧ IsUniqueSolution (fun y => y = Bool.not b ∨ y = Bool.not b) (Bool.not b) := by
  refine ⟨by cases b <;> rfl, Or.inl rfl, ?_⟩
  intro y h
  cases h with
  | inl h1 => exact h1
  | inr h2 => exact h2

/-- Lawvere (1969): if `φ : A → (A → B)` is point-surjective, every
    endomap of `B` has a fixed point — at the diagonal, where `φ a` reads
    `a` itself. -/
theorem lawvere_fixed_point {A : Type u} {B : Type v} (φ : A → (A → B))
    (surj : ∀ g : A → B, ∃ a : A, φ a = g) (f : B → B) :
    ∃ b : B, f b = b := by
  obtain ⟨a₀, h⟩ := surj (fun a => f (φ a a))
  exact ⟨φ a₀ a₀, (congrFun h a₀).symm⟩

/-- Lawvere gives a fixed point; uniqueness makes it the step. -/
theorem lawvere_gives_A0 {A : Type u} {B : Type v}
    (φ : A → (A → B)) (surj : ∀ g, ∃ a, φ a = g) (f : B → B)
    (uniq : ∀ b₁ b₂ : B, f b₁ = b₁ → f b₂ = b₂ → b₁ = b₂) :
    ∃ b, IsA0 f b := by
  obtain ⟨b, hb⟩ := lawvere_fixed_point φ surj f
  exact ⟨b, hb, fun y hy => uniq y b hy hb⟩

/-- Existence and uniqueness of a fixed point of `f`: what Banach,
    Lyapunov, Knaster–Tarski, Kleene and Lawvere share. -/
def DischargesA0 {α : Type u} (f : Self α) : Prop :=
  (∃ x, IsFixed f x) ∧ (∀ y z, IsFixed f y → IsFixed f z → y = z)

/-- What discharges both gives the step. -/
theorem discharger_gives_A0 {α : Type u} (f : Self α)
    (h : DischargesA0 f) : ∃ x, IsA0 f x := by
  obtain ⟨⟨x, hx⟩, huniq⟩ := h
  exact ⟨x, hx, fun y hy => huniq y x hy hx⟩

/-- Two dischargers reach the same step. -/
theorem dischargers_reach_same_A0 {α : Type u} (f : Self α)
    (h1 h2 : DischargesA0 f) :
    ∃ x y, IsA0 f x ∧ IsA0 f y ∧ x = y := by
  obtain ⟨x, hx⟩ := discharger_gives_A0 f h1
  obtain ⟨y, hy⟩ := discharger_gives_A0 f h2
  exact ⟨x, y, hx, hy, A0_unique hx hy⟩

/-- Lawvere, with uniqueness, discharges both. -/
theorem lawvere_is_discharger {A B : Type u}
    (φ : A → (A → B)) (surj : ∀ g, ∃ a, φ a = g) (f : B → B)
    (uniq : ∀ b₁ b₂ : B, f b₁ = b₁ → f b₂ = b₂ → b₁ = b₂) :
    DischargesA0 f :=
  ⟨lawvere_fixed_point φ surj f, uniq⟩

/-- Knaster–Tarski: the least pre-fixed point of a monotone map is fixed.
    "Least" is the order's name for that point, not a minimum among
    candidates. -/
theorem knaster_tarski_least_prefixed_is_fixed
    {α : Type u} (le : α → α → Prop)
    (antisymm : ∀ a b, le a b → le b a → a = b)
    (f : α → α) (mono : ∀ a b, le a b → le (f a) (f b))
    (m : α) (hpre : le (f m) m)
    (hleast : ∀ x, le (f x) x → le m x) :
    f m = m := by
  have h1 : le (f (f m)) (f m) := mono _ _ hpre
  have h2 : le m (f m) := hleast (f m) h1
  exact antisymm _ _ hpre h2

/-- Lyapunov: if `f` either fixes its argument or descends a well-founded
    measure, iteration from any start reaches a fixed point. -/
theorem lyapunov_existence
    {α : Type u} {β : Type v}
    (V : α → β) (lt : β → β → Prop)
    (wf : WellFounded lt)
    (f : α → α)
    (descent_or_fixed : ∀ x, f x = x ∨ lt (V (f x)) (V x))
    (x₀ : α) :
    ∃ x, f x = x := by
  suffices key : ∀ b, ∀ x, V x = b → ∃ y, f y = y from key (V x₀) x₀ rfl
  intro b
  apply wf.induction b
  intro b' ih x hVx
  rcases descent_or_fixed x with h | hlt
  · exact ⟨x, h⟩
  · exact ih (V (f x)) (hVx ▸ hlt) (f x) rfl

/-- Lyapunov descent, with uniqueness, discharges both. -/
theorem lyapunov_is_discharger
    {α : Type u} {β : Type v}
    (V : α → β) (lt : β → β → Prop)
    (wf : WellFounded lt)
    (f : α → α)
    (descent_or_fixed : ∀ x, f x = x ∨ lt (V (f x)) (V x))
    (x₀ : α)
    (uniq : ∀ y z, f y = y → f z = z → y = z) :
    DischargesA0 f :=
  ⟨lyapunov_existence V lt wf f descent_or_fixed x₀, uniq⟩

/-- At a fixed point, iteration stays. -/
theorem iterate_at_fixed {α : Type u} (f : α → α) (x : α)
    (hfix : f x = x) :
    ∀ n, iterate f n x = x := by
  intro n
  induction n with
  | zero => rfl
  | succ k ih =>
    show f (iterate f k x) = x
    rw [ih, hfix]

/-! ## 3. A registration does not take itself back -/

/-- Lawvere and Landauer, one statement. Where a step moves everything, a
    registration `r` of the readings of `A` in `A` itself has no left
    inverse: it is not taken back. Taking it back would make every reading
    reachable, and at the diagonal, where a registration reads itself, the
    step would have a fixed point — a return. -/
theorem registration_not_taken_back {A : Type u} {B : Type v}
    (f : B → B) (moves : ∀ b, f b ≠ b) (r : (A → B) → A) :
    ¬ ∃ g : A → (A → B), ∀ h, g (r h) = h := by
  rintro ⟨g, hg⟩
  obtain ⟨b, hb⟩ := lawvere_fixed_point g (fun h => ⟨r h, hg h⟩) f
  exact moves b hb

/-- On the three, where the step moves every part and does not return,
    no registration of readings in the system is taken back. -/
theorem three_registration_not_taken_back {A : Type u} (r : (A → Sect) → A) :
    ¬ ∃ g : A → (A → Sect), ∀ h, g (r h) = h :=
  registration_not_taken_back sectCycle sect_part_moves r

/-- Where a map with no fixed point exists, no encoding is onto all of
    itself: no registration contains its own completeness. Gödel's
    sentence is the fixed point `not_provable` would need. -/
theorem self_encoding_bounded {A : Type u} {B : Type v}
    (f : B → B) (no_fix : ¬ ∃ b, f b = b) :
    ¬ ∃ φ : A → (A → B), ∀ g : A → B, ∃ a, φ a = g :=
  fun ⟨φ, surj⟩ => no_fix (lawvere_fixed_point φ surj f)

/-- Cantor: no surjection `X → (X → Bool)`. The transition is the
    diagonal; `Bool.not`, which returns in two, supplies only that one
    application differs. -/
theorem cantor_diagonal {X : Type u} :
    ¬ ∃ φ : X → (X → Bool), ∀ g : X → Bool, ∃ a : X, φ a = g := by
  rintro ⟨φ, surj⟩
  obtain ⟨b, hb⟩ := lawvere_fixed_point φ surj Bool.not
  have not_self : Bool.not b ≠ b := fun h => by cases b <;> cases h
  exact not_self hb

/-- No theorem gives a step for every self-map: `id` on `Bool` fixes both
    elements. Existence is registered case by case; a statement over all
    maps at once would be completeness. -/
theorem existence_registered_case_by_case :
    ¬ ∀ (α : Type) (f : Self α), ∃ x, IsA0 f x := by
  intro h
  obtain ⟨x, _, huniq⟩ := h Bool id
  have h_true : (true : Bool) = x := huniq true rfl
  have h_false : (false : Bool) = x := huniq false rfl
  exact absurd (h_true.trans h_false.symm) (by decide)

/-- Two distinct inputs share an output. -/
def ManyToOne {α β : Type u} (f : α → β) : Prop :=
  ∃ a₁ a₂ : α, a₁ ≠ a₂ ∧ f a₁ = f a₂

/-- A merge has no left inverse: the input is not recovered from the
    output. Landauer's statement without units; `k_B T ln 2` per bit is
    the same statement with temperature as the anchor. -/
theorem many_to_one_no_left_inverse {α β : Type u} (f : α → β)
    (h : ManyToOne f) : ¬ ∃ g : β → α, ∀ a : α, g (f a) = a := by
  rintro ⟨g, hg⟩
  obtain ⟨a₁, a₂, hne, heq⟩ := h
  apply hne
  have step1 : a₁ = g (f a₁) := (hg a₁).symm
  have step2 : g (f a₁) = g (f a₂) := congrArg g heq
  have step3 : g (f a₂) = a₂ := hg a₂
  exact step1.trans (step2.trans step3)

/-- At a merged output the way back has no unique answer. -/
theorem many_to_one_fails_unique_solution {α β : Type u} (f : α → β)
    (h : ManyToOne f) :
    ∃ b : β, ¬ ∃ a, IsUniqueSolution (fun a' : α => f a' = b) a := by
  obtain ⟨a₁, a₂, hne, heq⟩ := h
  refine ⟨f a₁, ?_⟩
  rintro ⟨a, ha, huniq⟩
  exact hne ((huniq a₁ rfl).trans (huniq a₂ heq.symm).symm)

/-- After a merge, no later step recovers the input. -/
theorem merge_is_not_undone
    {α β γ : Type u} (f : α → β) (g : β → γ)
    (h_f : ManyToOne f) : ManyToOne (g ∘ f) := by
  obtain ⟨a₁, a₂, hne, heq⟩ := h_f
  refine ⟨a₁, a₂, hne, ?_⟩
  show g (f a₁) = g (f a₂)
  rw [heq]

/-- What moves registers. A step that moves and descends a well-founded
    measure is many-to-one: irreversibility is the conclusion. -/
theorem motion_registers
    {α : Type u} {β : Type v}
    (V : α → β) (lt : β → β → Prop)
    (wf : WellFounded lt)
    (f : α → α)
    (descent_or_fixed : ∀ x, f x = x ∨ lt (V (f x)) (V x))
    (motion : ∃ x, f x ≠ x) :
    ManyToOne f := by
  have irrefl : ∀ b, ¬ lt b b := by
    intro b
    apply wf.induction b
    intro b' ih hlt
    exact ih b' hlt hlt
  obtain ⟨x₀, hx₀⟩ := motion
  suffices key : ∀ b, ∀ x, V x = b → f x ≠ x → ManyToOne f from
    key (V x₀) x₀ rfl hx₀
  intro b
  apply wf.induction b
  intro b' ih x hVx hne
  rcases descent_or_fixed (f x) with hfix | hlt
  · exact ⟨x, f x, fun heq => hne heq.symm, hfix.symm⟩
  · have hne2 : f (f x) ≠ f x := by
      intro heq
      rw [heq] at hlt
      exact irrefl (V (f x)) hlt
    have hVlt : lt (V (f x)) b' := by
      rcases descent_or_fixed x with h | h
      · exact absurd h hne
      · rw [← hVx]; exact h
    exact ih (V (f x)) hVlt (f x) rfl hne2

/-! ## 4. The closure holds only its own readings -/

/-- An endomap whose third power is the identity and which moves something. -/
structure ThreePeriod (α : Type u) where
  cycle : α → α
  period : ∀ x, cycle (cycle (cycle x)) = x
  nontrivial : ∃ x, cycle x ≠ x

/-- `Sect` carries the closure. -/
instance threePeriodSect : ThreePeriod Sect where
  cycle := sectCycle
  period := sect_closes
  nontrivial := ⟨.before, sect_part_moves .before⟩

/-- The closure holds only the closing (`x`), the step (`s x`) and the step
    the other way round (`t x`), these two distinct. Then the step taken
    twice is the step back, and three steps close. -/
theorem three_from_closure {α : Type u} (s t : α → α) (x : α)
    (left : ∀ z, t (s z) = z) (right : ∀ z, s (t z) = z)
    (closure : s (s x) = x ∨ s (s x) = s x ∨ s (s x) = t x)
    (moves : s x ≠ x) (not_own_inverse : s x ≠ t x) :
    s (s x) = t x ∧ s (s (s x)) = x := by
  cases closure with
  | inl h2 =>
    have h : t (s (s x)) = s x := left (s x)
    rw [h2] at h
    exact absurd h.symm not_own_inverse
  | inr h =>
    cases h with
    | inl h1 =>
      have e : t (s (s x)) = t (s x) := congrArg t h1
      rw [left (s x), left x] at e
      exact absurd e moves
    | inr h3 =>
      refine ⟨h3, ?_⟩
      have e : s (s (s x)) = s (t x) := congrArg s h3
      rw [right x] at e
      exact e

/-- One statement, both ways: the closure holds only its own readings and
    the step has a direction exactly when the step taken twice is the step
    back, three steps close, and the step moves. -/
theorem closure_iff_three {α : Type u} (s t : α → α) (x : α)
    (left : ∀ z, t (s z) = z) (right : ∀ z, s (t z) = z) :
    ((s (s x) = x ∨ s (s x) = s x ∨ s (s x) = t x) ∧ s x ≠ x ∧ s x ≠ t x)
      ↔ (s (s x) = t x ∧ s (s (s x)) = x ∧ s x ≠ x) := by
  constructor
  · intro ⟨hc, hm, hn⟩
    obtain ⟨h2, h3⟩ := three_from_closure s t x left right hc hm hn
    exact ⟨h2, h3, hm⟩
  · intro ⟨h2, _, hm⟩
    refine ⟨Or.inr (Or.inr h2), hm, ?_⟩
    intro hst
    have e1 : s (s x) = s x := h2.trans hst.symm
    have e2 : t (s (s x)) = t (s x) := congrArg t e1
    rw [left (s x), left x] at e2
    exact hm e2

/-- On `Sect`: the step taken twice is the step back, and three steps close. -/
theorem sect_closure_holds_only_its_readings :
    sectCycle (sectCycle .before) = sectBack .before
      ∧ sectCycle (sectCycle (sectCycle .before)) = .before :=
  three_from_closure sectCycle sectBack .before sect_back_cycle sect_cycle_back
    (Or.inr (Or.inr (sect_two_steps_is_back .before)))
    (sect_part_moves .before) sect_step_ne_back

/-- Two states cannot carry the closure: an endomap of `Bool` either fixes
    both or does not close in three. -/
theorem bool_no_three_period (tp : ThreePeriod Bool) : False := by
  obtain ⟨x, hx⟩ := tp.nontrivial
  have hp := tp.period x
  cases x with
  | true =>
    cases hct : tp.cycle true with
    | true => exact hx hct
    | false =>
      cases hcf : tp.cycle false with
      | true =>
        have h3 : tp.cycle (tp.cycle (tp.cycle true)) = false := by
          rw [hct, hcf, hct]
        exact absurd (h3.symm.trans hp) (by decide)
      | false =>
        have h3 : tp.cycle (tp.cycle (tp.cycle true)) = false := by
          rw [hct, hcf, hcf]
        exact absurd (h3.symm.trans hp) (by decide)
  | false =>
    cases hct : tp.cycle false with
    | false => exact hx hct
    | true =>
      cases hcf : tp.cycle true with
      | false =>
        have h3 : tp.cycle (tp.cycle (tp.cycle false)) = true := by
          rw [hct, hcf, hct]
        exact absurd (h3.symm.trans hp) (by decide)
      | true =>
        have h3 : tp.cycle (tp.cycle (tp.cycle false)) = true := by
          rw [hct, hcf, hcf]
        exact absurd (h3.symm.trans hp) (by decide)

/-- With two, each part is its own inverse: `b + b = 0`, the step returns. -/
theorem bool_part_is_own_inverse : ∀ b : Bool, xor b b = false := by
  intro b; cases b <;> rfl

/-- Four states in a cycle. -/
inductive Four where
  | a | b | c | d

/-- The step on four states. -/
def fourCycle : Four → Four
  | .a => .b
  | .b => .c
  | .c => .d
  | .d => .a

/-- With four, σ² is none of the closing, the step and the step back, and
    σ² taken twice is the closing: a return held inside the closure. -/
theorem four_holds_a_return :
    fourCycle (fourCycle .a) ≠ .a
      ∧ fourCycle (fourCycle (fourCycle (fourCycle .a))) = .a
      ∧ fourCycle (fourCycle .a) ≠ fourCycle .a
      ∧ fourCycle (fourCycle .a) ≠ fourCycle (fourCycle (fourCycle .a)) := by
  refine ⟨?_, rfl, ?_, ?_⟩ <;> intro h <;> cases h

/-- Five states in a cycle. -/
inductive Five where
  | a | b | c | d | e

/-- The step on five states. -/
def fiveCycle : Five → Five
  | .a => .b
  | .b => .c
  | .c => .d
  | .d => .e
  | .e => .a

/-- With five, σ² is none of the closing, the step and the step back (σ⁴):
    a reading beyond the step's own. -/
theorem five_holds_more :
    fiveCycle (fiveCycle .a) ≠ .a
      ∧ fiveCycle (fiveCycle .a) ≠ fiveCycle .a
      ∧ fiveCycle (fiveCycle .a) ≠ fiveCycle (fiveCycle (fiveCycle (fiveCycle .a))) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro h <;> cases h

/-- Only three, at every order. Let the step first close at `p` steps.
    The step taken twice is the step back and the step moves exactly when
    `p = 3`: at one the step does not move, at two it is its own way back,
    and beyond three it would close before its order. -/
theorem closure_order_three {α : Type u} (s t : α → α) (x : α)
    (left : ∀ z, t (s z) = z) (right : ∀ z, s (t z) = z)
    (p : Nat) (hp : iterate s p x = x) (hpos : 0 < p)
    (hmin : ∀ k, 0 < k → k < p → iterate s k x ≠ x) :
    (s (s x) = t x ∧ s x ≠ x ∧ s x ≠ t x) ↔ p = 3 := by
  constructor
  · intro ⟨h2, hm, _⟩
    have h3 : s (s (s x)) = x := by rw [h2]; exact right x
    rcases p with _ | _ | _ | _ | n
    · exact absurd hpos (Nat.lt_irrefl 0)
    · exact absurd hp hm
    · have hss : s (s x) = x := hp
      have htx : t x = x := h2.symm.trans hss
      exact absurd ((congrArg s htx).symm.trans (right x)) hm
    · rfl
    · exact absurd h3 (hmin 3 (by decide)
        (Nat.lt_of_lt_of_le (by decide : 3 < 4) (Nat.le_add_left 4 n)))
  · intro h
    subst h
    have hp3 : s (s (s x)) = x := hp
    have h2 : s (s x) = t x := (left _).symm.trans (congrArg t hp3)
    have hm : s x ≠ x := hmin 1 (by decide) (by decide)
    refine ⟨h2, hm, ?_⟩
    intro hst
    have e1 : s (s x) = s x := h2.trans hst.symm
    have e2 : t (s (s x)) = t (s x) := congrArg t e1
    rw [left (s x), left x] at e2
    exact hm e2

/-- Read continuously: `n` readings, any two of which give a reading. The
    pairs give nothing beyond the readings exactly at three. -/
theorem pairs_give_only_readings_iff_three (n : Nat) (hn : 0 < n) :
    n * (n - 1) = 2 * n ↔ n = 3 := by
  cases n with
  | zero => exact absurd hn (Nat.lt_irrefl 0)
  | succ m =>
    refine ⟨fun h => ?_, fun h => ?_⟩
    · have h' : (m + 1) * m = (m + 1) * 2 := h.trans (Nat.mul_comm 2 (m + 1))
      have hm : m = 2 := Nat.eq_of_mul_eq_mul_left (Nat.succ_pos m) h'
      exact congrArg Nat.succ hm
    · have hm : m = 2 := Nat.succ.inj h
      subst hm
      rfl

/-- The five imports are two. Take any `y` the closure holds. The step is
    no step (it does not move, or it is its own way back: a return), or the
    closure holds something beyond the step's readings (a second step: a
    position outside, a separate piece, a free number --- beyond within the
    step's own orbit, or a second generator), or the step is the three and
    `y` is one of its readings. -/
theorem no_step_second_step_or_three {α : Type u} [DecidableEq α]
    (s t : α → α) (x : α)
    (left : ∀ z, t (s z) = z) (right : ∀ z, s (t z) = z) (y : α) :
    (s x = x ∨ s x = t x)
      ∨ (∃ z, z ≠ x ∧ z ≠ s x ∧ z ≠ t x)
      ∨ (s (s x) = t x ∧ s (s (s x)) = x ∧ (y = x ∨ y = s x ∨ y = t x)) := by
  by_cases h1 : s x = x
  · exact Or.inl (Or.inl h1)
  by_cases h2 : s x = t x
  · exact Or.inl (Or.inr h2)
  have three : (s (s x) = x ∨ s (s x) = s x ∨ s (s x) = t x) →
      s (s x) = t x ∧ s (s (s x)) = x :=
    fun hc => three_from_closure s t x left right hc h1 h2
  have reading : (y = x ∨ y = s x ∨ y = t x) ∨ (y ≠ x ∧ y ≠ s x ∧ y ≠ t x) := by
    by_cases a : y = x
    · exact Or.inl (Or.inl a)
    by_cases b : y = s x
    · exact Or.inl (Or.inr (Or.inl b))
    by_cases c : y = t x
    · exact Or.inl (Or.inr (Or.inr c))
    exact Or.inr ⟨a, b, c⟩
  by_cases c1 : s (s x) = x
  · cases reading with
    | inl r => exact Or.inr (Or.inr ⟨(three (Or.inl c1)).1, (three (Or.inl c1)).2, r⟩)
    | inr r => exact Or.inr (Or.inl ⟨y, r⟩)
  by_cases c2 : s (s x) = s x
  · cases reading with
    | inl r => exact Or.inr (Or.inr
        ⟨(three (Or.inr (Or.inl c2))).1, (three (Or.inr (Or.inl c2))).2, r⟩)
    | inr r => exact Or.inr (Or.inl ⟨y, r⟩)
  by_cases c3 : s (s x) = t x
  · cases reading with
    | inl r => exact Or.inr (Or.inr
        ⟨(three (Or.inr (Or.inr c3))).1, (three (Or.inr (Or.inr c3))).2, r⟩)
    | inr r => exact Or.inr (Or.inl ⟨y, r⟩)
  exact Or.inr (Or.inl ⟨s (s x), c1, c2, c3⟩)

/-- A moving three-fold closure has three distinct states in each orbit. -/
theorem three_period_orbit_distinct {α : Type u} (tp : ThreePeriod α)
    {x : α} (hx : tp.cycle x ≠ x) :
    x ≠ tp.cycle x ∧ x ≠ tp.cycle (tp.cycle x)
      ∧ tp.cycle x ≠ tp.cycle (tp.cycle x) := by
  refine ⟨fun h => hx h.symm, fun h => hx ?_, fun h => hx ?_⟩
  · have hc : tp.cycle x = tp.cycle (tp.cycle (tp.cycle x)) := congrArg tp.cycle h
    rw [tp.period] at hc
    exact hc
  · have hc : tp.cycle (tp.cycle x) = tp.cycle (tp.cycle (tp.cycle x)) :=
      congrArg tp.cycle h
    rw [tp.period] at hc
    exact h.trans hc

/-- The orbit of `x`, indexed by `Sect`. -/
def orbitMap {α : Type u} (tp : ThreePeriod α) (x : α) : Sect → α
  | .before => x
  | .during => tp.cycle x
  | .after  => tp.cycle (tp.cycle x)

/-- Every three-fold closure is this one: the orbit map carries
    `sectCycle` to the closure's own step. -/
theorem orbitMap_intertwines_sectCycle {α : Type u}
    (tp : ThreePeriod α) (x : α) :
    ∀ k, orbitMap tp x (sectCycle k) = tp.cycle (orbitMap tp x k) := by
  intro k
  cases k with
  | before => rfl
  | during => rfl
  | after  => exact (tp.period x).symm

/-- The orbit map is injective: the three sectors stay three. -/
theorem orbitMap_injective {α : Type u} (tp : ThreePeriod α) {x : α}
    (hx : tp.cycle x ≠ x) :
    ∀ j k : Sect, orbitMap tp x j = orbitMap tp x k → j = k := by
  obtain ⟨d01, d02, d12⟩ := three_period_orbit_distinct tp hx
  intro j k
  cases j <;> cases k <;> intro h
  all_goals first
    | rfl
    | exact absurd h d01 | exact absurd h.symm d01
    | exact absurd h d02 | exact absurd h.symm d02
    | exact absurd h d12 | exact absurd h.symm d12

/-- An isomorphism carries a unique solution across, both ways: the step is
    the same wherever it is read. -/
theorem iso_preserves_forced_uniqueness
    {α β : Type u} (f : α → β) (g : β → α)
    (h_left : ∀ a, g (f a) = a)
    (h_right : ∀ b, f (g b) = b)
    (P : α → Prop) (x : α) :
    IsUniqueSolution P x ↔ IsUniqueSolution (fun y : β => P (g y)) (f x) := by
  constructor
  · intro hP
    refine ⟨?_, ?_⟩
    · show P (g (f x))
      rw [h_left]
      exact hP.1
    · intro y hy
      have hgy : g y = x := hP.2 (g y) hy
      calc y = f (g y) := (h_right y).symm
        _ = f x := congrArg f hgy
  · intro hP
    refine ⟨?_, ?_⟩
    · have h : P (g (f x)) := hP.1
      rwa [h_left] at h
    · intro y hy
      have hPfy : P (g (f y)) := by rw [h_left]; exact hy
      have hfy : f y = f x := hP.2 (f y) hPfy
      calc y = g (f y) := (h_left y).symm
        _ = g (f x) := congrArg g hfy
        _ = x := h_left x

/-- What holds everywhere fails nowhere. -/
theorem invariant_fails_nowhere {α : Type u} (P : α → Prop)
    (h : ∀ x, P x) : ¬ ∃ x, ¬ P x :=
  fun ⟨x, hx⟩ => hx (h x)

/-- What holds here and fails there is no invariant. -/
theorem in_part_is_no_invariant {α : Type u} (P : α → Prop) (x y : α)
    (_ : P x) (hy : ¬ P y) : ¬ ∀ z, P z :=
  fun h => hy (h y)

/-- On the three, what the step keeps holds at every part or at none: an
    invariant of the step does not hold in part, and no part is privileged. -/
theorem step_invariant_everywhere (P : Sect → Prop)
    (keep : ∀ x, P x → P (sectCycle x)) : ∀ a, P a → ∀ x, P x := by
  intro a ha x
  have h1 := keep a ha
  have h2 := keep _ h1
  cases a <;> cases x <;> assumption

/-! ## 5. The whole is nothing, and the part registers -/

/-- `Sect` written additively as ℤ/3: before = 0, during = 1, after = 2. -/
def sectAdd : Sect → Sect → Sect
  | .before, y => y
  | .during, .before => .during
  | .during, .during => .after
  | .during, .after  => .before
  | .after,  .before => .after
  | .after,  .during => .before
  | .after,  .after  => .during

/-- The whole closure sums to zero: `x + σx + σ²x = 0`, the form of
    `1 + ω + ω² = 0`. -/
theorem sect_whole_is_zero :
    ∀ x, sectAdd x (sectAdd (sectCycle x) (sectCycle (sectCycle x))) = .before := by
  intro x; cases x <;> rfl

/-- The step has a direction: `1 + 1 ≠ 0` in ℤ/3. -/
theorem sect_part_has_direction : sectAdd .during .during ≠ .before := by
  intro h; cases h

/-- The whole of a closure of order `p`, counted: `0 + 1 + ⋯ + (p - 1)`.
    It is nothing in the closure when it is a multiple of `p`. -/
def wholeSum : Nat → Nat
  | 0 => 0
  | n + 1 => wholeSum n + n

/-- Counting on by two steps. -/
theorem whole_sum_step_identity (a m : Nat) :
    a + (m + m + 1) + (m + m + 1 + 1) = a + m + m + (m + m + 1 + 1 + 1) := by
  repeat (first | rw [Nat.add_succ] | rw [Nat.succ_add])
  rw [Nat.add_assoc a m m, Nat.add_assoc a (m + m) (m + m)]

/-- At odd order the whole is nothing: a multiple of the order. -/
theorem whole_sum_odd : ∀ m, wholeSum (m + m + 1) = (m + m + 1) * m := by
  intro m
  induction m with
  | zero => rfl
  | succ m ih =>
    have e : m + 1 + (m + 1) + 1 = m + m + 1 + 1 + 1 := by
      rw [Nat.add_succ (m + 1) m, Nat.succ_add m m]
    rw [e]
    show wholeSum (m + m + 1) + (m + m + 1) + (m + m + 1 + 1) = (m + m + 1 + 1 + 1) * (m + 1)
    rw [ih, Nat.mul_succ (m + m + 1 + 1 + 1) m, Nat.succ_mul (m + m + 1 + 1) m,
      Nat.succ_mul (m + m + 1) m]
    exact whole_sum_step_identity ((m + m + 1) * m) m

/-- At even order `p = 2(m+1)` the whole is `m + 1` past a multiple of `p`:
    the part that is its own way back. -/
theorem whole_sum_even (m : Nat) :
    wholeSum (m + 1 + (m + 1)) = (m + 1 + (m + 1)) * m + (m + 1) := by
  have e : m + 1 + (m + 1) = m + m + 1 + 1 := by rw [Nat.add_succ (m + 1) m, Nat.succ_add m m]
  rw [e]
  show wholeSum (m + m + 1) + (m + m + 1) = (m + m + 1 + 1) * m + (m + 1)
  rw [whole_sum_odd, Nat.succ_mul (m + m + 1) m, Nat.add_assoc ((m + m + 1) * m) m (m + 1)]
  have f : m + m + 1 = m + (m + 1) := Nat.add_assoc m m 1
  rw [f]

/-- At odd order no part is its own way back: `k + k` is never odd. -/
theorem no_return_in_odd : ∀ k m : Nat, k + k ≠ m + m + 1 := by
  intro k
  induction k with
  | zero => intro m h; exact Nat.noConfusion h
  | succ k ih =>
    intro m h
    cases m with
    | zero =>
      rw [Nat.add_succ, Nat.succ_add] at h
      exact Nat.noConfusion (Nat.succ.inj h)
    | succ m =>
      rw [Nat.add_succ, Nat.succ_add, Nat.add_succ (m + 1) m, Nat.succ_add m m] at h
      exact ih m (Nat.succ.inj (Nat.succ.inj h))

/-- Strictly between two multiples of `p` there is no multiple of `p`. -/
theorem not_multiple_between (p a q r : Nat) (hr : 0 < r) (hrp : r < p) :
    p * q ≠ p * a + r := by
  intro h
  cases Nat.lt_or_ge q (a + 1) with
  | inl hq =>
    have h1 : p * q ≤ p * a := Nat.mul_le_mul_left p (Nat.le_of_lt_succ hq)
    have h2 : p * a < p * a + r := Nat.lt_add_of_pos_right hr
    rw [← h] at h2
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 h1)
  | inr hq =>
    have h1 : p * (a + 1) ≤ p * q := Nat.mul_le_mul_left p hq
    rw [Nat.mul_succ] at h1
    have h2 : p * a + r < p * a + p := Nat.add_lt_add_left hrp (p * a)
    rw [← h] at h2
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 h1)

/-- Every order is odd or even. -/
theorem odd_or_even : ∀ p : Nat, ∃ m, p = m + m + 1 ∨ p = m + m := by
  intro p
  induction p with
  | zero => exact ⟨0, Or.inr rfl⟩
  | succ p ih =>
    obtain ⟨m, h⟩ := ih
    cases h with
    | inl h => exact ⟨m + 1, Or.inr (by rw [h, Nat.add_succ (m + 1) m, Nat.succ_add m m])⟩
    | inr h => exact ⟨m, Or.inl (by rw [h])⟩

/-- Completeness and return are one. The whole of a closure of order `p`
    is something --- not nothing, not a multiple of `p` --- exactly when
    the closure holds a return: a part `k` that is its own way back
    (`k + k = p`). -/
theorem whole_is_something_iff_return (p : Nat) (hp : 0 < p) :
    (¬ ∃ q, wholeSum p = p * q) ↔ ∃ k, k + k = p := by
  obtain ⟨m, h⟩ := odd_or_even p
  cases h with
  | inl h =>
    subst h
    refine ⟨fun hn => absurd ⟨m, whole_sum_odd m⟩ hn, fun ⟨k, hk⟩ => absurd hk (no_return_in_odd k m)⟩
  | inr h =>
    subst h
    cases m with
    | zero => exact absurd hp (Nat.lt_irrefl 0)
    | succ m =>
      refine ⟨fun _ => ⟨m + 1, rfl⟩, fun _ ⟨q, hq⟩ => ?_⟩
      rw [whole_sum_even] at hq
      exact not_multiple_between _ m q (m + 1) (Nat.succ_pos m)
        (Nat.lt_add_of_pos_right (Nat.succ_pos m)) hq.symm

/-- A return without remainder registers nothing: a map that returns every
    point merges none. -/
theorem return_registers_nothing {α : Type u} (f : α → α)
    (h : ∀ x, f x = x) : ¬ ManyToOne f := by
  intro ⟨a₁, a₂, hne, heq⟩
  rw [h a₁, h a₂] at heq
  exact hne heq

/-- The step from `n` never goes below `n`. -/
theorem iterate_succ_le : ∀ k n, n ≤ iterate Nat.succ k n := by
  intro k n
  induction k with
  | zero => exact Nat.le_refl n
  | succ k ih => exact Nat.le_succ_of_le ih

/-- A count reached by the step never returns: `succ^(k+1) n ≠ n`. -/
theorem succ_never_returns : ∀ k n, iterate Nat.succ (k+1) n ≠ n := by
  intro k n h
  have h1 : Nat.succ (iterate Nat.succ k n) ≤ n := Nat.le_of_eq h
  have h2 : n ≤ iterate Nat.succ k n := iterate_succ_le k n
  exact Nat.not_succ_le_self _ (Nat.le_trans h1 h2)

/-- Zero is the successor of no number: no step is taken to reach it. -/
theorem zero_is_no_successor : ∀ n : Nat, Nat.succ n ≠ 0 :=
  fun _ h => Nat.noConfusion h

/-- Out of nothing every map is the same: it maps nothing. -/
theorem empty_initial {α : Type u} (f g : Empty → α) (e : Empty) : f e = g e :=
  Empty.elim e

/-- Into one every map is the same: it registers nothing. -/
theorem unit_terminal {α : Type u} (f g : α → Unit) (a : α) : f a = g a := rfl

/-- The whole is nothing and the part registers: the closure sums to zero,
    each part moves and has a direction, with two the part returns, and a
    return without remainder registers nothing. -/
theorem whole_is_nothing_part_registers :
    (∀ x, sectAdd x (sectAdd (sectCycle x) (sectCycle (sectCycle x))) = .before)
      ∧ (∀ x, sectCycle x ≠ x)
      ∧ sectAdd .during .during ≠ .before
      ∧ (∀ b : Bool, xor b b = false)
      ∧ (∀ (α : Type u) (f : α → α), (∀ x, f x = x) → ¬ ManyToOne f) :=
  ⟨sect_whole_is_zero, sect_part_moves, sect_part_has_direction,
    bool_part_is_own_inverse, fun _ f h => return_registers_nothing f h⟩

/-! ## 6. It returns itself as non-return -/

/-- A count of steps, read in the closure. -/
def sectOfCount : Nat → Sect
  | 0 => .before
  | n + 1 => sectCycle (sectOfCount n)

/-- A step in the count is a step in the closure. -/
theorem count_step_is_closure_step :
    ∀ n, sectOfCount (n + 1) = sectCycle (sectOfCount n) :=
  fun _ => rfl

/-- Every three steps the closure returns itself. -/
theorem closure_returns_itself : ∀ n, sectOfCount (n + 3) = sectOfCount n :=
  fun n => sect_closes (sectOfCount n)

/-- The return keeps no way back: two counts land on one place. -/
theorem return_keeps_no_way_back : ManyToOne sectOfCount :=
  ⟨0, 3, by decide, rfl⟩

/-- From the place, the count is not recovered. -/
theorem return_has_no_left_inverse :
    ¬ ∃ g : Sect → Nat, ∀ n, g (sectOfCount n) = n :=
  many_to_one_no_left_inverse sectOfCount return_keeps_no_way_back

/-- `A₀(A₀) = A₀` on the closure of three: one step, counted and closed;
    it returns itself every three steps, the count never returns, the
    return gives no way back, and the way back is two steps forward. -/
theorem returns_itself_as_non_return :
    (∀ n, sectOfCount (n + 1) = sectCycle (sectOfCount n))
      ∧ (∀ n, sectOfCount (n + 3) = sectOfCount n)
      ∧ (∀ n, iterate Nat.succ 3 n ≠ n)
      ∧ ManyToOne sectOfCount
      ∧ (∀ k, sectCycle (sectCycle k) = sectBack k) :=
  ⟨count_step_is_closure_step, closure_returns_itself, succ_never_returns 2,
    return_keeps_no_way_back, sect_two_steps_is_back⟩

/-! ## 7. The step, as one -/

/-- The readings of the one step `sectCycle`. Taken whole it returns
    without remainder only nothing and the whole, one form; every part
    moves and has a direction; the whole sums to zero; no registration of
    readings in the system is taken back; counted, it returns itself every
    three steps while the count never returns, and the return keeps no way
    back; the way back is two steps forward, and three close; into each
    place the step comes from one place, "and" gives one place, "or" of the
    step and the step back gives two; what the step keeps holds at every
    part. -/
theorem the_step_as_one :
    (∀ S : Sect → Bool,
        (∀ x, carry S x = S x) ↔ ((∀ x, S x = false) ∨ (∀ x, S x = true)))
      ∧ (∀ x, sectCycle x ≠ x)
      ∧ (∀ x, sectCycle x ≠ sectBack x)
      ∧ (∀ x, sectAdd x (sectAdd (sectCycle x) (sectCycle (sectCycle x))) = .before)
      ∧ (∀ (A : Type u) (r : (A → Sect) → A), ¬ ∃ g : A → (A → Sect), ∀ h, g (r h) = h)
      ∧ (∀ n, sectOfCount (n + 1) = sectCycle (sectOfCount n))
      ∧ (∀ n, sectOfCount (n + 3) = sectOfCount n)
      ∧ (∀ n, iterate Nat.succ 3 n ≠ n)
      ∧ ManyToOne sectOfCount
      ∧ (∀ k, sectCycle (sectCycle k) = sectBack k)
      ∧ (∀ k, sectCycle (sectCycle (sectCycle k)) = k)
      ∧ (∀ x, IsUniqueSolution (fun y => sectCycle y = x) (sectBack x))
      ∧ (∀ x, IsUniqueSolution (fun y => sectCycle y = x ∧ y = sectCycle (sectCycle x))
          (sectBack x))
      ∧ (∀ x, ¬ ∃ z, IsUniqueSolution (fun y => y = sectCycle x ∨ y = sectBack x) z)
      ∧ (∀ P : Sect → Prop, (∀ x, P x → P (sectCycle x)) → ∀ a, P a → ∀ x, P x) :=
  ⟨returns_without_remainder_iff, sect_part_moves, sect_direction,
    sect_whole_is_zero, fun _ r => three_registration_not_taken_back r,
    count_step_is_closure_step, closure_returns_itself, succ_never_returns 2,
    return_keeps_no_way_back, sect_two_steps_is_back, sect_closes,
    sect_way_back_is_unique, sect_and_is_one, sect_or_is_two,
    step_invariant_everywhere⟩

end Core

-- Each theorem depends on no axioms.

#print axioms Core.sect_back_cycle
#print axioms Core.sect_cycle_back
#print axioms Core.sect_part_moves
#print axioms Core.sect_direction
#print axioms Core.sect_step_ne_back
#print axioms Core.sect_two_steps_is_back
#print axioms Core.sect_closes
#print axioms Core.sect_one_orbit
#print axioms Core.any_two_give_the_third
#print axioms Core.returns_without_remainder_iff
#print axioms Core.A0_unique
#print axioms Core.A0_implies_stable
#print axioms Core.stable_implies_A0
#print axioms Core.unique_solution_unique
#print axioms Core.isA0_is_unique_solution
#print axioms Core.invariant_symmetric_witness
#print axioms Core.A0_excludes_all_alternative_assertions
#print axioms Core.one_shape_under_every_name
#print axioms Core.argminZ_unique
#print axioms Core.step_eq_argminZ
#print axioms Core.argminZ_is_unique_solution
#print axioms Core.argminZ_implies_Z_false
#print axioms Core.invariant_null_zero_cost
#print axioms Core.function_application_is_unique_solution
#print axioms Core.modus_ponens_is_unique_solution
#print axioms Core.law_of_non_contradiction
#print axioms Core.two_plus_two_is_argminZ
#print axioms Core.perturb_before_destabilizes
#print axioms Core.perturb_during_destabilizes
#print axioms Core.perturb_after_destabilizes
#print axioms Core.four_eq_four_tautological
#print axioms Core.tautology_unconstrained
#print axioms Core.composition_preserves_forced_uniqueness
#print axioms Core.conjunction_preserves_forced_uniqueness
#print axioms Core.disjunction_breaks_forced_uniqueness
#print axioms Core.strengthening_preserves_forced_uniqueness
#print axioms Core.sect_way_back_is_unique
#print axioms Core.sect_and_is_one
#print axioms Core.sect_or_is_two
#print axioms Core.bool_or_is_one
#print axioms Core.lawvere_fixed_point
#print axioms Core.lawvere_gives_A0
#print axioms Core.discharger_gives_A0
#print axioms Core.dischargers_reach_same_A0
#print axioms Core.lawvere_is_discharger
#print axioms Core.knaster_tarski_least_prefixed_is_fixed
#print axioms Core.lyapunov_existence
#print axioms Core.lyapunov_is_discharger
#print axioms Core.iterate_at_fixed
#print axioms Core.registration_not_taken_back
#print axioms Core.three_registration_not_taken_back
#print axioms Core.self_encoding_bounded
#print axioms Core.cantor_diagonal
#print axioms Core.existence_registered_case_by_case
#print axioms Core.many_to_one_no_left_inverse
#print axioms Core.many_to_one_fails_unique_solution
#print axioms Core.merge_is_not_undone
#print axioms Core.motion_registers
#print axioms Core.three_from_closure
#print axioms Core.closure_iff_three
#print axioms Core.sect_closure_holds_only_its_readings
#print axioms Core.bool_no_three_period
#print axioms Core.bool_part_is_own_inverse
#print axioms Core.four_holds_a_return
#print axioms Core.five_holds_more
#print axioms Core.closure_order_three
#print axioms Core.pairs_give_only_readings_iff_three
#print axioms Core.no_step_second_step_or_three
#print axioms Core.three_period_orbit_distinct
#print axioms Core.orbitMap_intertwines_sectCycle
#print axioms Core.orbitMap_injective
#print axioms Core.iso_preserves_forced_uniqueness
#print axioms Core.invariant_fails_nowhere
#print axioms Core.in_part_is_no_invariant
#print axioms Core.step_invariant_everywhere
#print axioms Core.sect_whole_is_zero
#print axioms Core.sect_part_has_direction
#print axioms Core.whole_sum_step_identity
#print axioms Core.whole_sum_odd
#print axioms Core.whole_sum_even
#print axioms Core.no_return_in_odd
#print axioms Core.not_multiple_between
#print axioms Core.odd_or_even
#print axioms Core.whole_is_something_iff_return
#print axioms Core.return_registers_nothing
#print axioms Core.iterate_succ_le
#print axioms Core.succ_never_returns
#print axioms Core.zero_is_no_successor
#print axioms Core.empty_initial
#print axioms Core.unit_terminal
#print axioms Core.whole_is_nothing_part_registers
#print axioms Core.count_step_is_closure_step
#print axioms Core.closure_returns_itself
#print axioms Core.return_keeps_no_way_back
#print axioms Core.return_has_no_left_inverse
#print axioms Core.returns_itself_as_non_return
#print axioms Core.the_step_as_one
