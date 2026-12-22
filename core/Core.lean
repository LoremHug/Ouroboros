/-!
# Core: the step registered in type theory

The step `A₀` is the unique fixed point of a self-map: what returns itself.
`IsA0`, `IsArgminZ` and `IsStep` are one shape, `IsUniqueSolution`
(`P x ∧ ∀ y, P y → y = x`), applied to three predicates; their equivalence
is `Iff.rfl`.

`Z R t x := ¬ R t x` is a seam, as a proposition; `argmin Z` is where there
is no seam. "Min" or "max" is the sign a description gives cost when it
writes cost with numbers. Least action, maximum entropy and minimum
description length are this step, written with a real-valued cost.

A term inhabiting its type is the structure returning itself. No `import`,
no `Classical.choice`, no `axiom`; after the last theorem every one is
checked with `#print axioms`, and none depends on any axiom.

* `Triangle α` — the three slots of one operation.
* `Self α` — the next transition from the present one.
* `IsFixed f x` — `f x = x`.
* `IsA0 f a` — `a` is the only fixed point of `f`.
* `IsUniqueSolution P x` — `x` is the only `x` with `P x`.
* `Coherence α` — when a candidate closes with the three slots.
* `Z R t x` — the seam: `x` does not close with `R t`.
* `IsArgminZ R t x`, `IsStep R t x` — no seam; the same predicate.
-/

namespace Core

universe u

/-! ## Three slots -/

/-- The three slots of one operation. Three is the closure of one step
    (`three_from_closure`); two states cannot carry it
    (`bool_no_three_period`). -/
structure Triangle (α : Type u) where
  b : α
  p : α
  i : α

/-! ## The fixed point -/

/-- The next transition from the present one. -/
def Self (α : Type u) : Type u := α → α

/-- `x` is fixed under `f` when one application returns `x`. -/
def IsFixed {α : Type u} (f : Self α) (x : α) : Prop := f x = x

/-- `a` is the step of `f`: fixed, and the only fixed point. -/
def IsA0 {α : Type u} (f : Self α) (a : α) : Prop :=
  IsFixed f a ∧ ∀ y, IsFixed f y → y = a

theorem A0_unique {α : Type u} {f : Self α} {a b : α}
    (ha : IsA0 f a) (hb : IsA0 f b) : a = b :=
  (ha.2 b hb.1).symm

theorem A0_implies_stable {α : Type u} {f : Self α} {a : α}
    (ha : IsA0 f a) : IsFixed f a := ha.1

/-- A fixed point is the step wherever the step exists. Existence is
    registered case by case (`a0_existence_not_substrate_internal`): a
    statement over every `f` at once would be completeness. -/
theorem stable_implies_A0 {α : Type u} {f : Self α} {a : α}
    (h_stable : IsFixed f a)
    (h_exists : ∃ x, IsA0 f x) : IsA0 f a := by
  obtain ⟨x, hx⟩ := h_exists
  have ha_eq : a = x := hx.2 a h_stable
  rw [ha_eq]
  exact hx

/-! ## One shape

    `IsA0`, `IsArgminZ`, `IsStep`: one shape, `IsUniqueSolution`, applied
    to three predicates; their equivalence is `Iff.rfl`. -/

/-- `x` is the only solution of `P`. -/
def IsUniqueSolution {α : Type u} (P : α → Prop) (x : α) : Prop :=
  P x ∧ ∀ y, P y → y = x

theorem unique_solution_unique {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : IsUniqueSolution P y) : x = y :=
  hy.2 x hx.1

/-- `IsA0` is `IsUniqueSolution` applied to fixedness. -/
theorem isA0_is_unique_solution {α : Type u} (f : Self α) (a : α) :
    IsA0 f a ↔ IsUniqueSolution (IsFixed f) a := Iff.rfl

/-! ## Coherence, seam, step -/

/-- When a candidate `x` closes with the three slots of `t`. -/
abbrev Coherence (α : Type u) := Triangle α → α → Prop

/-- The seam: `x` does not close with `R t`. -/
def Z {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  ¬ R t x

/-- No seam: `x` is the only candidate that closes with `R t`. -/
def IsArgminZ {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  IsUniqueSolution (R t) x

theorem argminZ_unique {α : Type u} {R : Coherence α} {t : Triangle α}
    {x y : α} (hx : IsArgminZ R t x) (hy : IsArgminZ R t y) : x = y :=
  unique_solution_unique hx hy

/-- The step for `t` under `R`; it is `IsArgminZ` by definition. -/
def IsStep {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  IsArgminZ R t x

theorem step_eq_argminZ {α : Type u} (R : Coherence α)
    (t : Triangle α) (x : α) : IsStep R t x ↔ IsArgminZ R t x := Iff.rfl

/-! ## What closes

    A proposition is its type and a proof is a term inhabiting it
    (Curry–Howard). "Form" and "content" are one structure read as shape
    and read as more structure. What closes is the step returning its own
    fixed point: coherence is no seam (`¬ Z`), stability is `IsFixed`, and
    both are the one self-return. A step is valid because it returns
    itself (`f x = x`); an invalid one has a seam (`f x ≠ x`). Type-checking
    is this check. -/

/-- `IsArgminZ` is `IsUniqueSolution` applied to `R t`. -/
theorem argminZ_is_unique_solution {α : Type u} (R : Coherence α)
    (t : Triangle α) (x : α) :
    IsArgminZ R t x ↔ IsUniqueSolution (R t) x := Iff.rfl

/-! ## No seam at the step -/

theorem argminZ_implies_Z_false {α : Type u} {R : Coherence α}
    {t : Triangle α} {x : α} (h : IsArgminZ R t x) : ¬ Z R t x :=
  fun hZ => hZ h.1

/-! ## Function application

    `f x` is the step: the only `y` with `y = f x` is `f x`. Its slots are
    the domain, the operation, and equality on the codomain. -/

theorem function_application_is_unique_solution {α β : Type u}
    (f : α → β) (x : α) : IsUniqueSolution (fun y : β => y = f x) (f x) :=
  ⟨rfl, fun _ h => h⟩

theorem function_evaluation_unique {α β : Type u} (f : α → β) (x : α)
    {y : β} (h : y = f x) : y = f x := h

/-! ## 2 + 2 = 4

    Operands `b = 2`, `p = 2`, target `i = 4`, with
    `R t x := t.b + t.p = x ∧ x = t.i`. 4 is the only candidate, and
    changing any slot leaves none. -/

def AddCoherence : Coherence Nat := fun t x => t.b + t.p = x ∧ x = t.i

/-- 4 is the step of ⟨2, 2, 4⟩. -/
theorem two_plus_two_is_argminZ : IsArgminZ AddCoherence ⟨2, 2, 4⟩ 4 :=
  ⟨⟨rfl, rfl⟩, fun _ h => h.2⟩

/-- Changing `b` leaves no candidate. -/
theorem perturb_b_destabilizes : ¬ ∃ x, AddCoherence ⟨3, 2, 4⟩ x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- Changing `p` leaves no candidate. -/
theorem perturb_p_destabilizes : ¬ ∃ x, AddCoherence ⟨2, 3, 4⟩ x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- Changing `i` leaves no candidate. -/
theorem perturb_i_destabilizes : ¬ ∃ x, AddCoherence ⟨2, 2, 5⟩ x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-! ## A tautology and a transition

    `4 = 4` is fixed, and it is not a transition: the slots `b` and `p`
    constrain nothing (`tautology_unconstrained`). A return without
    remainder registers nothing; a transition is where the slots constrain
    what comes out. -/

/-- `x` closes when it equals the slot `i`; `b` and `p` are unused. -/
def TautCoherence : Coherence Nat := fun t x => x = t.i

/-- `4 = 4`: fixed, with no transition. -/
theorem four_eq_four_tautological : IsArgminZ TautCoherence ⟨4, 4, 4⟩ 4 :=
  ⟨rfl, fun _ h => h⟩

/-- Any `b`, `p` give 4: the slots constrain nothing. -/
theorem tautology_unconstrained : ∀ b p, IsArgminZ TautCoherence ⟨b, p, 4⟩ 4 :=
  fun _ _ => ⟨rfl, fun _ h => h⟩

/-! ## Modus ponens

    Function application with the slots named premise, rule and
    conclusion: `rule premise` is the only `y` with `y = rule premise`.
    Logic and arithmetic are one shape. -/

theorem modus_ponens_is_unique_solution {α β : Type u}
    (premise : α) (rule : α → β) :
    IsUniqueSolution (fun conclusion : β => conclusion = rule premise) (rule premise) :=
  ⟨rfl, fun _ h => h⟩

/-- Non-contradiction: `P ∧ ¬ P` has no inhabitant; no candidate closes
    with a predicate and its negation at once. Identity is `rfl`. The
    kernel is constructive and does not state excluded middle. -/
theorem law_of_non_contradiction (P : Prop) : ¬ (P ∧ ¬ P) :=
  fun ⟨h, hn⟩ => hn h

/-! ## A registration does not take itself back

    One statement, read three ways:

    * Lawvere — a self-encoding onto all of itself and a map with no fixed
      point cannot both be written; Gödel, Cantor, Tarski and Turing are
      instances (`lawvere_fixed_point`, `self_encoding_bounded`).
    * Landauer — a many-to-one record has no left inverse
      (`many_to_one_no_left_inverse`, `motion_registers`).
    * The closure — the step closes as itself, holding only the closing,
      the step and the step the other way round (`three_from_closure`). -/

/-! ### Lawvere -/

/-- Lawvere (1969): if `φ : A → (A → B)` is point-surjective, every
    endomap of `B` has a fixed point. -/
theorem lawvere_fixed_point {A : Type u} {B : Type v} (φ : A → (A → B))
    (surj : ∀ g : A → B, ∃ a : A, φ a = g) (f : B → B) :
    ∃ b : B, f b = b := by
  obtain ⟨a₀, h⟩ := surj (fun a => f (φ a a))
  exact ⟨φ a₀ a₀, (congrFun h a₀).symm⟩

/-- Cantor: no surjection `X → (X → Bool)`; `Bool.not` has no fixed
    point. -/
theorem cantor_diagonal {X : Type u} :
    ¬ ∃ φ : X → (X → Bool), ∀ g : X → Bool, ∃ a : X, φ a = g := by
  rintro ⟨φ, surj⟩
  obtain ⟨b, hb⟩ := lawvere_fixed_point φ surj Bool.not
  have not_self : Bool.not b ≠ b := fun h => by cases b <;> cases h
  exact not_self hb

/-- Where a map with no fixed point exists, no encoding is onto all of
    itself: no registration contains its own completeness. Gödel's sentence
    is the fixed point `not_provable` would need. Read in physics this is
    Landauer's statement (`many_to_one_no_left_inverse`). -/
theorem self_encoding_bounded {A : Type u} {B : Type v}
    (f : B → B) (no_fix : ¬ ∃ b, f b = b) :
    ¬ ∃ φ : A → (A → B), ∀ g : A → B, ∃ a, φ a = g :=
  fun ⟨φ, surj⟩ => no_fix (lawvere_fixed_point φ surj f)

/-- Lawvere gives a fixed point; uniqueness makes it the step. -/
theorem lawvere_gives_A0 {A : Type u} {B : Type v}
    (φ : A → (A → B)) (surj : ∀ g, ∃ a, φ a = g) (f : B → B)
    (uniq : ∀ b₁ b₂ : B, f b₁ = b₁ → f b₂ = b₂ → b₁ = b₂) :
    ∃ b, IsA0 f b := by
  obtain ⟨b, hb⟩ := lawvere_fixed_point φ surj f
  exact ⟨b, hb, fun y hy => uniq y b hy hb⟩

/-! ### The fixed-point theorems are one

    Banach (contraction), Lyapunov (descent), Knaster–Tarski (monotone
    order), Kleene (Scott continuity) and Lawvere (point-surjectivity)
    reach one conclusion, a fixed point of a self-map, each through its own
    completeness. `DischargesA0` names what they share: existence and
    uniqueness of a fixed point. Any two reach the same step. -/

/-- Existence and uniqueness of a fixed point of `f`. -/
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

/-- Knaster–Tarski: the least pre-fixed point of a monotone map is
    fixed. It needs only antisymmetry and monotonicity. "Least" is the
    order's name for that point, not a minimum among candidates. -/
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

/-- Lyapunov: if `f` either fixes its argument or descends a
    well-founded measure, iteration from any start reaches a fixed point.
    It gives existence. -/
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

/-! ### Iteration -/

/-- `f` applied `n` times. -/
def iterate {α : Type u} (f : α → α) : Nat → α → α
  | 0, x => x
  | n+1, x => f (iterate f n x)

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

/-- A monotone `f` from below climbs: an ascending chain. -/
theorem iterate_monotone_chain {α : Type u} (le : α → α → Prop)
    (f : α → α) (mono : ∀ a b, le a b → le (f a) (f b))
    (x₀ : α) (hstart : le x₀ (f x₀)) :
    ∀ n, le (iterate f n x₀) (iterate f (n+1) x₀) := by
  intro n
  induction n with
  | zero => exact hstart
  | succ k ih =>
    show le (f (iterate f k x₀)) (f (iterate f (k+1) x₀))
    exact mono _ _ ih

/-! ### A record is not taken back

    A many-to-one map has no left inverse: the output does not give the
    input back. This is Landauer's statement without units; `k_B T ln 2`
    per bit is the same statement with temperature as the anchor. -/

/-- Two distinct inputs share an output. -/
def ManyToOne {α β : Type u} (f : α → β) : Prop :=
  ∃ a₁ a₂ : α, a₁ ≠ a₂ ∧ f a₁ = f a₂

/-- No left inverse: the input is not recovered from the output. -/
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

/-- What moves registers. A step that moves (`∃ x, f x ≠ x`) and descends
    a well-founded measure is many-to-one: irreversibility is the
    conclusion, not a hypothesis. -/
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

/-! ### The closure of one step

    The closure holds only the closing, the step and the step the other
    way round, these two distinct (`three_from_closure`). Read in topology
    this is L(3,1) = S³/ℤ₃; in the kernel it is `ThreePeriod` on `Sect`. -/

/-- An endomap whose third power is the identity and which moves something. -/
structure ThreePeriod (α : Type u) where
  cycle : α → α
  period : ∀ x, cycle (cycle (cycle x)) = x
  nontrivial : ∃ x, cycle x ≠ x

/-- The three sectors. before → during → after → before is the non-return
    read as a cyclic order: it closes, so it is not an axis
    (`returns_itself_as_non_return`). An inductive
    with no proof field, so its matcher needs no axiom (`Fin 3` would). -/
inductive Sect where
  | before
  | during
  | after

/-- The step on the sectors: before → during → after → before. -/
def sectCycle : Sect → Sect
  | .before => .during
  | .during => .after
  | .after  => .before

/-- `Sect` carries the closure. -/
instance threePeriodSect : ThreePeriod Sect where
  cycle := sectCycle
  period := fun s => by cases s <;> rfl
  nontrivial := ⟨.before, by intro h; contradiction⟩

/-- Two states cannot carry it: an endomap of `Bool` either fixes both or
    does not close in three. With two, the step is its own way back. -/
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

/-! ### Three states, the orbit, the way back -/

/-- A moving three-fold closure has three distinct states in each orbit. -/
theorem three_period_orbit_distinct {α : Type u} (tp : ThreePeriod α)
    {x : α} (hx : tp.cycle x ≠ x) :
    x ≠ tp.cycle x ∧ x ≠ tp.cycle (tp.cycle x)
      ∧ tp.cycle x ≠ tp.cycle (tp.cycle x) := by
  refine ⟨fun h => hx h.symm, fun h => hx ?_, fun h => hx ?_⟩
  · -- h : x = cycle (cycle x) ⊢ cycle x = x
    have hc : tp.cycle x = tp.cycle (tp.cycle (tp.cycle x)) := congrArg tp.cycle h
    rw [tp.period] at hc
    exact hc
  · -- h : cycle x = cycle (cycle x) ⊢ cycle x = x
    have hc : tp.cycle (tp.cycle x) = tp.cycle (tp.cycle (tp.cycle x)) :=
      congrArg tp.cycle h
    rw [tp.period] at hc
    exact h.trans hc

/-- The orbit of `x`, indexed by `Sect`. -/
def orbitMap {α : Type u} (tp : ThreePeriod α) (x : α) : Sect → α
  | .before => x
  | .during => tp.cycle x
  | .after  => tp.cycle (tp.cycle x)

/-- The orbit map carries `sectCycle` to the carrier's cycle. -/
theorem orbitMap_intertwines_sectCycle {α : Type u}
    (tp : ThreePeriod α) (x : α) :
    ∀ k, orbitMap tp x (sectCycle k) = tp.cycle (orbitMap tp x k) := by
  intro k
  cases k with
  | before => rfl
  | during => rfl
  | after  => exact (tp.period x).symm

/-- The orbit map is injective: the three sectors are distinct. -/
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

/-- The step the other way round on `Sect`: after → during → before → after. -/
def sectBack : Sect → Sect
  | .before => .after
  | .during => .before
  | .after  => .during

/-- On `Sect` the step taken twice is the step the other way round:
    σ² = σ⁻¹. Going on is the only way back — the non-return. -/
theorem sect_two_steps_is_back : ∀ k, sectCycle (sectCycle k) = sectBack k := by
  intro k; cases k <;> rfl

/-- `sectBack` undoes `sectCycle` on both sides. -/
theorem sect_back_cycle : ∀ k, sectBack (sectCycle k) = k := by
  intro k; cases k <;> rfl
theorem sect_cycle_back : ∀ k, sectCycle (sectBack k) = k := by
  intro k; cases k <;> rfl

/-- The step is not its own inverse on `Sect`. -/
theorem sect_step_ne_back : sectCycle .before ≠ sectBack .before := by
  intro h; cases h

/-- The closure holds only its own readings (Step 3e). Let `s` be the
    step and `t` the step the other way round (`t ∘ s = id = s ∘ t`).
    If the step taken twice is the closing (`x`), the step (`s x`) or
    the step the other way round (`t x`) — nothing beyond these — and
    the step moves `x` and is not its own inverse there, then the step
    taken twice IS the step the other way round, and three times is the
    closing: `s (s (s x)) = x`. Two does not close (`s (s x) = x` would
    make the step its own inverse); a closure holding more than these
    three is not this one. Pointwise, axiom-free. -/
theorem three_from_closure {α : Type u} (s t : α → α) (x : α)
    (left : ∀ z, t (s z) = z) (right : ∀ z, s (t z) = z)
    (closure : s (s x) = x ∨ s (s x) = s x ∨ s (s x) = t x)
    (moves : s x ≠ x) (not_own_inverse : s x ≠ t x) :
    s (s x) = t x ∧ s (s (s x)) = x := by
  cases closure with
  | inl h2 =>
    -- s (s x) = x: then t x = s x, the step is its own inverse at x
    have h : t (s (s x)) = s x := left (s x)
    rw [h2] at h
    exact absurd h.symm not_own_inverse
  | inr h =>
    cases h with
    | inl h1 =>
      -- s (s x) = s x: then s x = x, the step does not move
      have e : t (s (s x)) = t (s x) := congrArg t h1
      rw [left (s x), left x] at e
      exact absurd e moves
    | inr h3 =>
      refine ⟨h3, ?_⟩
      have e : s (s (s x)) = s (t x) := congrArg s h3
      rw [right x] at e
      exact e

/-- `Sect` satisfies the premises of `three_from_closure`: the closure of
    `sectCycle` holds only its own readings, and three steps close. -/
theorem sect_closure_holds_only_its_readings :
    sectCycle (sectCycle .before) = sectBack .before
      ∧ sectCycle (sectCycle (sectCycle .before)) = .before :=
  three_from_closure sectCycle sectBack .before sect_back_cycle sect_cycle_back
    (Or.inr (Or.inr (sect_two_steps_is_back .before)))
    (by intro h; cases h) sect_step_ne_back

/-- The three slots of a `Triangle`, indexed by `Sect`. -/
def Triangle.get {α : Type u} (t : Triangle α) : Sect → α
  | .before => t.b
  | .during => t.p
  | .after  => t.i

/-- The succession of a `Triangle`'s slots is `sectCycle` on their
    indices: the three slots and the three-fold closure are one three. -/
theorem triangle_oriented_succession_is_sectCycle {α : Type u}
    (t : Triangle α) :
    t.get (sectCycle .before) = t.p
      ∧ t.get (sectCycle .during) = t.i
      ∧ t.get (sectCycle .after) = t.b :=
  ⟨rfl, rfl, rfl⟩

/-! ## The whole is nothing, and the part registers

    Taken whole, the closure sums to zero; taken in part, each element
    moves and has a direction. With two, the part is its own inverse and
    the step returns. A return without remainder registers nothing; a
    number reached by the step from zero never returns. The whole is the
    closing, the part the non-return: one step read twice. -/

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

/-- Each part moves. -/
theorem sect_part_moves : ∀ x, sectCycle x ≠ x := by
  intro x; cases x <;> intro h <;> cases h

/-- The step has a direction: `1 + 1 ≠ 0` in ℤ/3. -/
theorem sect_part_has_direction : sectAdd .during .during ≠ .before := by
  intro h; cases h

/-- With two, each part is its own inverse: `b + b = 0` in ℤ/2. -/
theorem bool_part_is_own_inverse : ∀ b : Bool, xor b b = false := by
  intro b; cases b <;> rfl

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

/-- A number reached by the step never returns: `succ^(k+1) n ≠ n`. -/
theorem succ_never_returns : ∀ k n, iterate Nat.succ (k+1) n ≠ n := by
  intro k n h
  have h1 : Nat.succ (iterate Nat.succ k n) ≤ n := Nat.le_of_eq h
  have h2 : n ≤ iterate Nat.succ k n := iterate_succ_le k n
  exact Nat.not_succ_le_self _ (Nat.le_trans h1 h2)

/-- Zero is the successor of nothing. -/
theorem zero_is_no_successor : ∀ n : Nat, Nat.succ n ≠ 0 :=
  fun _ h => Nat.noConfusion h

/-- The whole is nothing and the part registers, as one statement: the
    closure sums to zero, each part moves and has a direction, with two the
    part returns, and a return without remainder registers nothing. -/
theorem whole_is_nothing_part_registers :
    (∀ x, sectAdd x (sectAdd (sectCycle x) (sectCycle (sectCycle x))) = .before)
      ∧ (∀ x, sectCycle x ≠ x)
      ∧ sectAdd .during .during ≠ .before
      ∧ (∀ b : Bool, xor b b = false)
      ∧ (∀ (α : Type u) (f : α → α), (∀ x, f x = x) → ¬ ManyToOne f) :=
  ⟨sect_whole_is_zero, sect_part_moves, sect_part_has_direction,
    bool_part_is_own_inverse, fun _ f h => return_registers_nothing f h⟩

/-! ## Returns itself as non-return

    The step counted and the step closed are one step. `sectOfCount` takes
    a count of steps to its place in the closure, and taking a step there is
    taking a step in the count. Every three steps the closure returns
    itself; the count does not return; and the return does not give the way
    back, since many counts land on one place. On the closure the way back
    is two more steps forward (`sect_two_steps_is_back`). The cycle on the
    sectors and the many-to-one record are this one step: `sectCycle` acts
    on the places, the record is the map from the count to the place. -/

/-- A count of steps, read in the closure. -/
def sectOfCount : Nat → Sect
  | 0 => .before
  | n + 1 => sectCycle (sectOfCount n)

/-- A step in the count is a step in the closure. -/
theorem count_step_is_closure_step :
    ∀ n, sectOfCount (n + 1) = sectCycle (sectOfCount n) :=
  fun _ => rfl

/-- Every three steps the closure returns itself. -/
theorem closure_returns_itself : ∀ n, sectOfCount (n + 3) = sectOfCount n := by
  intro n
  show sectCycle (sectCycle (sectCycle (sectOfCount n))) = sectOfCount n
  cases sectOfCount n <;> rfl

/-- The return keeps no way back: two counts land on one place. -/
theorem return_keeps_no_way_back : ManyToOne sectOfCount :=
  ⟨0, 3, by decide, rfl⟩

/-- From the place, the count is not recovered. -/
theorem return_has_no_left_inverse :
    ¬ ∃ g : Sect → Nat, ∀ n, g (sectOfCount n) = n :=
  many_to_one_no_left_inverse sectOfCount return_keeps_no_way_back

/-- `A₀(A₀) = A₀` on the closure of three: one step, counted and closed;
    it returns itself every three steps, the count never returns, the return
    gives no way back, and the way back is two steps forward. -/
theorem returns_itself_as_non_return :
    (∀ n, sectOfCount (n + 1) = sectCycle (sectOfCount n))
      ∧ (∀ n, sectOfCount (n + 3) = sectOfCount n)
      ∧ (∀ n, iterate Nat.succ 3 n ≠ n)
      ∧ ManyToOne sectOfCount
      ∧ (∀ k, sectCycle (sectCycle k) = sectBack k) :=
  ⟨count_step_is_closure_step, closure_returns_itself, succ_never_returns 2,
    return_keeps_no_way_back, sect_two_steps_is_back⟩

/-! ## Elementary readings

    An invariant holds nowhere in part. Four and five hold more than the
    step and the step back. The three-fold closure is one orbit, and any two
    of its three give the third. -/

/-- What holds everywhere fails nowhere. -/
theorem invariant_fails_nowhere {α : Type u} (P : α → Prop)
    (h : ∀ x, P x) : ¬ ∃ x, ¬ P x :=
  fun ⟨x, hx⟩ => hx (h x)

/-- What holds here and fails there is no invariant. -/
theorem in_part_is_no_invariant {α : Type u} (P : α → Prop) (x y : α)
    (_ : P x) (hy : ¬ P y) : ¬ ∀ z, P z :=
  fun h => hy (h y)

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

/-- With five, σ² is none of the closing, the step and the step back
    (σ⁴): a reading beyond the step's own. -/
theorem five_holds_more :
    fiveCycle (fiveCycle .a) ≠ .a
      ∧ fiveCycle (fiveCycle .a) ≠ fiveCycle .a
      ∧ fiveCycle (fiveCycle .a) ≠ fiveCycle (fiveCycle (fiveCycle (fiveCycle .a))) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro h <;> cases h

/-- The three-fold closure is one orbit: from any state the step reaches
    any other. -/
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

/-- Any two give the third: for two distinct sectors, the third differs
    from both. -/
theorem any_two_give_the_third :
    ∀ x y : Sect, x ≠ y → sectThird x y ≠ x ∧ sectThird x y ≠ y := by
  intro x y h
  cases x <;> cases y
  all_goals first
    | exact absurd rfl h
    | exact ⟨fun e => (by cases e), fun e => (by cases e)⟩

/-! ## The readings of the step in the kernel

    * It is one — `IsUniqueSolution`, `A0_unique`, `no_alternative_within_pattern`.
    * A registration does not take itself back — `lawvere_fixed_point`,
      `self_encoding_bounded`, `many_to_one_no_left_inverse`, `motion_registers`.
    * The closure holds only its own readings — `three_from_closure`,
      `bool_no_three_period`.
    * The same wherever read — `invariant_symmetric_witness`,
      `self_similar_at_every_universe`, `iso_preserves_forced_uniqueness`.
    * What closes is bounded — `self_encoding_bounded`,
      `a0_existence_not_substrate_internal`.
    * The whole is nothing, and the part registers —
      `whole_is_nothing_part_registers`, `succ_never_returns`.
    * It returns itself as non-return — `returns_itself_as_non_return`,
      `closure_returns_itself`, `return_has_no_left_inverse`.
    * An invariant holds nowhere in part — `invariant_fails_nowhere`,
      `in_part_is_no_invariant`; four and five hold more than the step's
      readings — `four_holds_a_return`, `five_holds_more`; one orbit, any two
      give the third — `sect_one_orbit`, `any_two_give_the_third`. -/

/-- No candidate is preferred: two that satisfy `P` are equal; which one
    is the step comes from `P`, not from the candidate. -/
theorem invariant_symmetric_witness {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) (y z : α) (hy : P y) (hz : P z) : y = z :=
  (hx.2 y hy).trans (hx.2 z hz).symm

/-- A relation that constrains nothing has no seam. Every registration is
    a step; a constraint that constrains nothing names no seam. -/
theorem invariant_null_zero_cost {α : Type u} (t : Triangle α) (x : α) :
    ¬ Z (fun _ _ => True) t x :=
  fun hZ => hZ True.intro

/-! ## No other pattern

    A predicate with the unique-witness shape is `IsUniqueSolution`; two
    unique solutions coincide; the shape is the same at every universe. A
    pattern written in Lean is written with these same primitives. -/

/-- The unique-witness shape is `IsUniqueSolution`. -/
theorem unique_witness_is_isUniqueSolution {α : Type u} {P : α → Prop} {x : α}
    (hp : P x) (hu : ∀ y, P y → y = x) : IsUniqueSolution P x :=
  ⟨hp, hu⟩

/-- Two unique solutions of one predicate coincide. -/
theorem no_alternative_within_pattern {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : IsUniqueSolution P y) : x = y :=
  unique_solution_unique hx hy

/-- A predicate with the unique-witness shape is equivalent to `IsUniqueSolution`. -/
theorem unique_pattern_collapses_to_IsUniqueSolution {α : Type u}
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

/-- `IsUniqueSolution` has the same definition at every universe. -/
theorem self_similar_at_every_universe.{w} {α : Type w} (P : α → Prop) (x : α) :
    IsUniqueSolution P x ↔ (P x ∧ ∀ y, P y → y = x) := Iff.rfl

/-! ## Initial and terminal

    `Empty` is initial and `Unit` terminal, pointwise (`funext` would need
    `propext`). -/

/-- Two functions out of `Empty` agree: there is nothing to map. -/
theorem empty_initial {α : Type u} (f g : Empty → α) (e : Empty) : f e = g e :=
  Empty.elim e

/-- Two functions into `Unit` agree: it has one element. -/
theorem unit_terminal {α : Type u} (f g : α → Unit) (a : α) : f a = g a := rfl

/-! ## Same shape, one type

    `Bool` and `Two` are isomorphic: two types of the same shape are one. -/

/-- A two-element inductive. -/
inductive Two : Type where
  | zero : Two
  | one : Two

def boolToTwo : Bool → Two
  | false => Two.zero
  | true => Two.one

def twoToBool : Two → Bool
  | Two.zero => false
  | Two.one => true

/-- `Bool → Two → Bool` is the identity. -/
theorem boolTwo_left_inv : ∀ b : Bool, twoToBool (boolToTwo b) = b
  | false => rfl
  | true => rfl

/-- `Two → Bool → Two` is the identity; with `boolTwo_left_inv`, `Bool ≅ Two`. -/
theorem boolTwo_right_inv : ∀ t : Two, boolToTwo (twoToBool t) = t
  | Two.zero => rfl
  | Two.one => rfl

/-! ## Reflexive-transitive closure

    The least reflexive-transitive relation containing `R`, fixed by `R`
    alone. -/

/-- The reflexive-transitive closure of `R`. -/
inductive ReflTransClosure {α : Type u} (R : α → α → Prop) : α → α → Prop where
  | refl (a : α) : ReflTransClosure R a a
  | step {a b c : α} : R a b → ReflTransClosure R b c → ReflTransClosure R a c

/-- It lies in every reflexive-transitive relation containing `R`. -/
theorem closure_minimal {α : Type u} {R S : α → α → Prop}
    (refl_S : ∀ a, S a a)
    (trans_S : ∀ a b c, S a b → S b c → S a c)
    (contains_R : ∀ a b, R a b → S a b) :
    ∀ a b, ReflTransClosure R a b → S a b := by
  intro a b h
  induction h with
  | refl x => exact refl_S x
  | step hR _ ih => exact trans_S _ _ _ (contains_R _ _ hR) ih

/-! ## Holding needs nothing added

    The unique solution already is the holding. A second fixed point
    contradicts it; a proposition laid beside it changes nothing. -/

/-- The unique solution is the holding: `P x`, and no other. -/
theorem stability_is_substrate_default
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) :
    P x ∧ (∀ y, P y → y = x) := hx

/-- A second point satisfying `P` contradicts uniqueness. -/
theorem r_trap_separate_stable_contradicts
    {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : P y) (h_separate : y ≠ x) : False :=
  h_separate (hx.2 y hy)

/-- A proposition laid beside a unique solution adds no constraint and removes none. -/
theorem substrate_independent_of_overlay
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) (Overlay : Prop) :
    IsUniqueSolution P x := hx

/-! ## Composition

    A merge is not undone by what follows it. Composition, conjunction and
    strengthening keep a unique solution; a disjunction of distinct
    witnesses does not. -/

/-- After a many-to-one step, no later step recovers the input. -/
theorem r_trap_composition_compounds_loss
    {α β γ : Type u} (f : α → β) (g : β → γ)
    (h_f : ManyToOne f) : ManyToOne (g ∘ f) := by
  obtain ⟨a₁, a₂, hne, heq⟩ := h_f
  refine ⟨a₁, a₂, hne, ?_⟩
  show g (f a₁) = g (f a₂)
  rw [heq]

/-- A composition of steps has one output. -/
theorem composition_preserves_forced_uniqueness
    {α β γ : Type u} (f : α → β) (g : β → γ) (x : α) :
    IsUniqueSolution (fun z : γ => z = g (f x)) (g (f x)) :=
  ⟨rfl, fun _ h => h⟩

/-- The unique solution of `P` and of `Q` is the unique solution of both
    together. -/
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

/-- No theorem gives a step for every self-map: `id` on `Bool` fixes both
    elements. Existence is registered case by case; a statement over all
    maps at once would be completeness. -/
theorem a0_existence_not_substrate_internal :
    ¬ ∀ (α : Type) (f : Self α), ∃ x, IsA0 f x := by
  intro h
  obtain ⟨x, _, huniq⟩ := h Bool id
  have h_true : (true : Bool) = x := huniq true rfl
  have h_false : (false : Bool) = x := huniq false rfl
  exact absurd (h_true.trans h_false.symm) (by decide)

/-- An isomorphism carries a unique solution across, both ways. -/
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

/-! ## An alternative to the step

    Where `IsUniqueSolution P x` holds, no `y ≠ x` satisfies `P`. An
    alternative to the step would be such a `y`: a second step. -/

/-- Where the step holds, no other candidate satisfies its predicate. -/
theorem A0_excludes_all_alternative_assertions
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) :
    ¬ ∃ y, P y ∧ y ≠ x := by
  intro ⟨y, hy, hne⟩
  exact hne (hx.2 y hy)

/-! ## Holding, uniqueness, no alternative

    `IsUniqueSolution P x` is exactly `P x`, uniqueness, and no
    alternative. -/

/-- `IsUniqueSolution` is `P x`, uniqueness and no alternative, together. -/
theorem truth_criteria_force_isUniqueSolution
    {α : Type u} (P : α → Prop) (x : α) :
    IsUniqueSolution P x ↔
      (P x ∧
       (∀ y, P y → y = x) ∧
       (¬ ∃ y, P y ∧ y ≠ x)) := by
  constructor
  · intro hx
    exact ⟨hx.1, hx.2, A0_excludes_all_alternative_assertions hx⟩
  · intro ⟨hP, h_uniq, _⟩
    exact ⟨hP, h_uniq⟩

/-! ## Two names, one pattern

    Two predicates with the unique-witness shape are equivalent: two
    notations of one pattern. -/

/-- Two predicates with the unique-witness shape are equivalent. -/
theorem no_separate_uniqueness_patterns
    {α : Type u}
    (Q1 Q2 : (α → Prop) → α → Prop)
    (h1_fwd : ∀ P x, Q1 P x → P x ∧ (∀ y, P y → y = x))
    (h1_bwd : ∀ P x, P x → (∀ y, P y → y = x) → Q1 P x)
    (h2_fwd : ∀ P x, Q2 P x → P x ∧ (∀ y, P y → y = x))
    (h2_bwd : ∀ P x, P x → (∀ y, P y → y = x) → Q2 P x) :
    ∀ P x, Q1 P x ↔ Q2 P x := by
  intros P x
  constructor
  · intro hQ1
    have := h1_fwd P x hQ1
    exact h2_bwd P x this.1 this.2
  · intro hQ2
    have := h2_fwd P x hQ2
    exact h1_bwd P x this.1 this.2

/-! ## The kernel as one

    The step, the unique solution, the three-fold closure on `Sect`, logic
    (`modus_ponens_is_unique_solution`, `law_of_non_contradiction`) and
    arithmetic (`two_plus_two_is_argminZ`) are one shape,
    `IsUniqueSolution`; the theorems are its registration in type theory. -/

end Core

-- Each theorem depends on no axioms.

#print axioms Core.A0_unique
#print axioms Core.A0_implies_stable
#print axioms Core.stable_implies_A0
#print axioms Core.unique_solution_unique
#print axioms Core.isA0_is_unique_solution
#print axioms Core.argminZ_unique
#print axioms Core.step_eq_argminZ
#print axioms Core.argminZ_is_unique_solution
#print axioms Core.argminZ_implies_Z_false
#print axioms Core.function_application_is_unique_solution
#print axioms Core.function_evaluation_unique
#print axioms Core.two_plus_two_is_argminZ
#print axioms Core.perturb_b_destabilizes
#print axioms Core.perturb_p_destabilizes
#print axioms Core.perturb_i_destabilizes
#print axioms Core.four_eq_four_tautological
#print axioms Core.tautology_unconstrained
#print axioms Core.modus_ponens_is_unique_solution
#print axioms Core.law_of_non_contradiction
#print axioms Core.bool_no_three_period
#print axioms Core.three_period_orbit_distinct
#print axioms Core.orbitMap_intertwines_sectCycle
#print axioms Core.orbitMap_injective
#print axioms Core.triangle_oriented_succession_is_sectCycle
#print axioms Core.sect_two_steps_is_back
#print axioms Core.sect_back_cycle
#print axioms Core.sect_cycle_back
#print axioms Core.sect_step_ne_back
#print axioms Core.three_from_closure
#print axioms Core.sect_closure_holds_only_its_readings
#print axioms Core.invariant_symmetric_witness
#print axioms Core.invariant_null_zero_cost
#print axioms Core.composition_preserves_forced_uniqueness
#print axioms Core.conjunction_preserves_forced_uniqueness
#print axioms Core.disjunction_breaks_forced_uniqueness
#print axioms Core.strengthening_preserves_forced_uniqueness
#print axioms Core.a0_existence_not_substrate_internal
#print axioms Core.iso_preserves_forced_uniqueness
#print axioms Core.lawvere_fixed_point
#print axioms Core.cantor_diagonal
#print axioms Core.self_encoding_bounded
#print axioms Core.lawvere_gives_A0
#print axioms Core.discharger_gives_A0
#print axioms Core.dischargers_reach_same_A0
#print axioms Core.lawvere_is_discharger
#print axioms Core.knaster_tarski_least_prefixed_is_fixed
#print axioms Core.lyapunov_existence
#print axioms Core.lyapunov_is_discharger
#print axioms Core.iterate_at_fixed
#print axioms Core.iterate_monotone_chain
#print axioms Core.many_to_one_no_left_inverse
#print axioms Core.many_to_one_fails_unique_solution
#print axioms Core.motion_registers
#print axioms Core.unique_witness_is_isUniqueSolution
#print axioms Core.no_alternative_within_pattern
#print axioms Core.unique_pattern_collapses_to_IsUniqueSolution
#print axioms Core.self_similar_at_every_universe
#print axioms Core.empty_initial
#print axioms Core.unit_terminal
#print axioms Core.boolTwo_left_inv
#print axioms Core.boolTwo_right_inv
#print axioms Core.closure_minimal
#print axioms Core.stability_is_substrate_default
#print axioms Core.r_trap_separate_stable_contradicts
#print axioms Core.substrate_independent_of_overlay
#print axioms Core.r_trap_composition_compounds_loss
#print axioms Core.A0_excludes_all_alternative_assertions
#print axioms Core.truth_criteria_force_isUniqueSolution
#print axioms Core.no_separate_uniqueness_patterns
#print axioms Core.sect_whole_is_zero
#print axioms Core.sect_part_moves
#print axioms Core.sect_part_has_direction
#print axioms Core.bool_part_is_own_inverse
#print axioms Core.return_registers_nothing
#print axioms Core.iterate_succ_le
#print axioms Core.succ_never_returns
#print axioms Core.zero_is_no_successor
#print axioms Core.whole_is_nothing_part_registers
#print axioms Core.count_step_is_closure_step
#print axioms Core.closure_returns_itself
#print axioms Core.return_keeps_no_way_back
#print axioms Core.return_has_no_left_inverse
#print axioms Core.returns_itself_as_non_return
#print axioms Core.invariant_fails_nowhere
#print axioms Core.in_part_is_no_invariant
#print axioms Core.four_holds_a_return
#print axioms Core.five_holds_more
#print axioms Core.sect_one_orbit
#print axioms Core.any_two_give_the_third
