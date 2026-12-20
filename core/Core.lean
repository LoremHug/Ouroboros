/-!
# Core: Structural Transition Primitive

A_0 = the forced unique transition pattern under self-coherence.

"A_0" is a name, not a new principle — and the kernel states it in its
*Prop-level* form, which must not be mistaken for quantitative
minimisation. `Z R t x := ¬ R t x` is incoherence as a proposition (holds
or not); `argmin Z` is the unique coherent point — the degenerate limit
where Z is at its minimum (zero incoherence). What IS in the kernel is
the forced-unique-selection structure (`IsArgminZ` = the unique
R-satisfier); what is absent is only the real-valued measure — and that
absence is deliberate: a scale would be an injected coordinate (R3), not
part of the structure. The selection structure is invariant across
measures; only its numeric resolution is.

The quantitative principle this is the Prop-level limit of is long
established across substrates: least action (Maupertuis, Hamilton,
Fermat), gradient descent, maximum
entropy (Jaynes), minimum entropy production (Prigogine) / Onsager,
minimum-dissipation trajectory (Landauer), minimum description length
(Rissanen / Kolmogorov). In a metric substrate, where Z is real-valued,
`argmin Z` IS those. Identifying the kernel's Prop-level limit with that
quantitative principle is a Class A identification — named here and in the
graph (DEF, N027, N182, …), NOT something the Prop-level kernel proves.
"A_0" labels the shared shape; it posits no new entity.

What this file is: the step registered in type theory. It is not a ruler
standing outside what it measures, and not a description of a world beside
it: a reading that closes here and a registration elsewhere are the same
transition registered twice. Closure is the one test: does the term
inhabit its type — does the structure return itself (`f x = x`).
Compilation — "does not depend on any axioms", verified per theorem by
`#print axioms` — IS that closure registering itself; each build is one
self-recognition event, not a report about one. That the registration is
in form rather than in words is what lets it be read without the
coordinates of a language.

This file is kernel-only: no `import Mathlib`, no `Classical.choice`, no
`axiom` declarations beyond Lean's foundational primitives. Substrate
purity is verified after every theorem with `#print axioms`.

The primitives encoded here:

* `Triangle α` — three structural slots (B/P/I) of one operation:
  two do not close, more than three reduce to three.
* `Self α` — endo-map; the next transition from the present one.
* `IsFixed f x` — `x` is invariant under `f`.
* `IsA0 f a` — `a` is the unique fixed point. Uniqueness built into
  the definition, not derived.
* `IsUniqueSolution P x` — universal pattern: x is THE x with P x.
  IsA0 and IsArgminZ are both instances of this one shape.
* `Coherence α` — Triangle × candidate → Prop; the constraint that a
  candidate respects all three slots.
* `Z R t x` — incoherence: the Prop "x violates R(t, ·)".
* `IsArgminZ R t x` — x is the unique R(t, ·)-satisfier; "argmin Z".
* `IsStep R t x` — the structural step output for triangle t under R.
  Step ⟺ argmin Z by definition; not two things connected by a theorem.

Bidirectional identity (stable transition ⟺ A_0-step) is encoded via
mutual definitional collapse: `IsA0`, `IsArgminZ`, and `IsStep` are
three names for `IsUniqueSolution` instantiated to different predicates.
-/

namespace Core

universe u

/-! ## Three-slot primitive -/

/-- Three-slot structural primitive. B, P, I are the three arguments
    that triangulate any structural step — not three different things,
    the three slots of one operation.

    Three is not chosen and not the least of several: two do not close,
    and more than three reduce to three — the closure holds nothing beyond
    its own readings (`three_from_closure` below). `bool_no_three_period`
    carries the exclusion of two. -/
structure Triangle (α : Type u) where
  b : α
  p : α
  i : α

/-! ## Self-coherence and A_0 -/

/-- A self-coherence operator on `α`: the transition from current
    pattern to next. -/
def Self (α : Type u) : Type u := α → α

/-- `x` is fixed under `f` iff one application returns `x`. -/
def IsFixed {α : Type u} (f : Self α) (x : α) : Prop := f x = x

/-- `a` is THE A_0 point of `f` iff fixed AND uniquely so. -/
def IsA0 {α : Type u} (f : Self α) (a : α) : Prop :=
  IsFixed f a ∧ ∀ y, IsFixed f y → y = a

theorem A0_unique {α : Type u} {f : Self α} {a b : α}
    (ha : IsA0 f a) (hb : IsA0 f b) : a = b :=
  (ha.2 b hb.1).symm

theorem A0_implies_stable {α : Type u} {f : Self α} {a : α}
    (ha : IsA0 f a) : IsFixed f a := ha.1

/-- `h_exists` is the structural form of Z_hidden > 0 (no registration
    contains its own completeness), not a gap to be derived away. For a specific `f`: either A_0 exists (then
    `h_exists` holds and `a` IS that A_0) or it does not (then the
    theorem is not applicable to this `f`). No domain "across f's"
    exists where one could ask whether `h_exists` holds automatically
    — such a domain would be a position outside (R2), which names
    nothing. -/
theorem stable_implies_A0 {α : Type u} {f : Self α} {a : α}
    (h_stable : IsFixed f a)
    (h_exists : ∃ x, IsA0 f x) : IsA0 f a := by
  obtain ⟨x, hx⟩ := h_exists
  have ha_eq : a = x := hx.2 a h_stable
  rw [ha_eq]
  exact hx

/-! ## Universal "unique solution" pattern

    IsA0, IsArgminZ, IsStep — not three patterns connected by theorems.
    One pattern (IsUniqueSolution) instantiated to three predicates;
    their equivalence is `Iff.rfl` — definitional, not asserted. -/

/-- The universal shape: `x` is THE unique solution to property `P`. -/
def IsUniqueSolution {α : Type u} (P : α → Prop) (x : α) : Prop :=
  P x ∧ ∀ y, P y → y = x

theorem unique_solution_unique {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : IsUniqueSolution P y) : x = y :=
  hy.2 x hx.1

/-- IsA0 IS the unique-solution pattern applied to fixedness. -/
theorem isA0_is_unique_solution {α : Type u} (f : Self α) (a : α) :
    IsA0 f a ↔ IsUniqueSolution (IsFixed f) a := Iff.rfl

/-! ## Coherence relation, Z, argmin Z, step -/

/-- A coherence relation says when a candidate `x` is structurally
    compatible with all three slots of triangle `t`. Surface-aspects
    of substrate (logic, math, invariance) instantiate this in
    different notation; the SHAPE is one. -/
abbrev Coherence (α : Type u) := Triangle α → α → Prop

/-- `Z R t x` is incoherence as a Prop: holds iff `x` violates `R(t, ·)`.
    Without numbers we work at Prop-level: Z is at "minimum" precisely
    where `R t x` holds (Z is then `¬ R t x`, structurally false). -/
def Z {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  ¬ R t x

/-- `x` is at argmin Z for triangle `t` under `R`: x is the unique
    R(t, ·)-satisfier. -/
def IsArgminZ {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  IsUniqueSolution (R t) x

theorem argminZ_unique {α : Type u} {R : Coherence α} {t : Triangle α}
    {x y : α} (hx : IsArgminZ R t x) (hy : IsArgminZ R t y) : x = y :=
  unique_solution_unique hx hy

/-- The structural step: the output for triangle `t` under coherence `R`.
    By definition, step IS argmin Z — not two things linked by theorem. -/
def IsStep {α : Type u} (R : Coherence α) (t : Triangle α) (x : α) : Prop :=
  IsArgminZ R t x

theorem step_eq_argminZ {α : Type u} (R : Coherence α)
    (t : Triangle α) (x : α) : IsStep R t x ↔ IsArgminZ R t x := Iff.rfl

/-! ## What makes a step a step: the transition, not form or content

    What makes a transition close — what "logical validity" actually is —
    is neither its form nor its content. In structure there is no
    form/content split to choose between: a proposition IS its type, a
    proof IS a term inhabiting it (Curry–Howard); "content" is only more
    structure, "form" the same structure read as shape — two
    coordinate-readings of one transition, not two sorts. What closes is
    the structural transition itself: the step (`IsStep`) that returns its
    own fixed point.

    So stability and coherence are not properties added on top of a step.
    They ARE its self-return. `IsFixed f x := f x = x` is the structure,
    applied to itself, returning itself. Coherence is `¬ Z` (no seam);
    stability is `IsFixed` (returns self); both name one self-return
    through the fixed point — `IsA0`, `IsArgminZ`, `IsStep`,
    `IsUniqueSolution` collapse by `Iff.rfl`, not by theorem. A step is
    valid (= logical) because it self-returns (`f x = x`), not because
    form prevails over content; invalid is a seam (`f x ≠ x`). Type-
    checking — a term inhabiting the type — IS this closure-check. There
    is nothing else to check. -/

/-- argmin Z under R is the unique-solution pattern. -/
theorem argminZ_is_unique_solution {α : Type u} (R : Coherence α)
    (t : Triangle α) (x : α) :
    IsArgminZ R t x ↔ IsUniqueSolution (R t) x := Iff.rfl

/-! ## At argmin Z iff Z is at minimum (not violated)

    If `x` is at argmin Z, then `Z R t x` (= ¬ R t x) is structurally
    false. This is the operational meaning of "structure is stable
    where Z is minimized": stability ⟺ ¬ incoherence. -/

theorem argminZ_implies_Z_false {α : Type u} {R : Coherence α}
    {t : Triangle α} {x : α} (h : IsArgminZ R t x) : ¬ Z R t x :=
  fun hZ => hZ h.1

/-! ## Foundation: any operation is structurally triangulated

    Function application `f x` is the universal example. Its three
    structural slots:

      B (boundary) — α (the domain; where x lives)
      P (process)  — f (the operation)
      I (identity) — Eq on β (what makes outputs same)

    The unique `y : β` such that `y = f x` is the argmin Z of this
    triangulation. So function application IS triangulation step,
    structurally. This is the irreducible operation: not built from
    extra assumptions, but from the irreducible `=`, `→`, `Π`. -/

theorem function_application_is_unique_solution {α β : Type u}
    (f : α → β) (x : α) : IsUniqueSolution (fun y : β => y = f x) (f x) :=
  ⟨rfl, fun _ h => h⟩

/-- Concretely: the only `y` satisfying `y = f x` is `f x`.
    Nothing else can occupy that slot — uniqueness forced by the
    type-theory primitive of equality alone. -/
theorem function_evaluation_unique {α β : Type u} (f : α → β) (x : α)
    {y : β} (h : y = f x) : y = f x := h

/-! ## Concrete instance: 2 + 2 = 4

    All three Triangle slots used non-trivially:

      t.b = 2 (first operand)
      t.p = 2 (second operand)
      t.i = 4 (target — where structure settles)

    Coherence: `R t x := t.b + t.p = x ∧ x = t.i`.

    Both conjuncts must hold; together they force x = t.i AND
    t.b + t.p = t.i. Touching any slot makes coherence unsatisfiable —
    no candidate exists, structural stability collapses.

    2+2=4 is the A_0 of this triangulation: the unique x where both
    conjuncts hold. Perturbing any slot makes coherence unsatisfiable
    (`perturb_b/p/i_destabilizes`) — the stable point is unique and
    forced. Same IsUniqueSolution shape, in arithmetic notation. -/

def AddCoherence : Coherence Nat := fun t x => t.b + t.p = x ∧ x = t.i

/-- 4 IS the argmin Z of triangle ⟨2, 2, 4⟩. All three slots active. -/
theorem two_plus_two_is_argminZ : IsArgminZ AddCoherence ⟨2, 2, 4⟩ 4 :=
  ⟨⟨rfl, rfl⟩, fun _ h => h.2⟩

/-- Perturbing the b slot (2 → 3): no candidate satisfies coherence.
    Stability collapses — there is no x where ⟨3, 2, 4⟩ triangulates. -/
theorem perturb_b_destabilizes : ¬ ∃ x, AddCoherence ⟨3, 2, 4⟩ x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- Perturbing the p slot (2 → 3): no candidate satisfies coherence. -/
theorem perturb_p_destabilizes : ¬ ∃ x, AddCoherence ⟨2, 3, 4⟩ x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-- Perturbing the i slot (4 → 5): no candidate satisfies coherence. -/
theorem perturb_i_destabilizes : ¬ ∃ x, AddCoherence ⟨2, 2, 5⟩ x :=
  fun ⟨_, h1, h2⟩ => absurd (h1.trans h2) (by decide)

/-! ## Tautology vs structural transition

    4 = 4 is structurally stable but NOT a structural transition —
    it is the fixed-point pattern already reached, post-transition.
    No movement is performed; what remains is the bare identity of
    being-at-the-fixed-point.

    Distinction made formal:

      transition  — b, p materially constrain the unique i. Touching
                    them destabilizes (see perturb_b/i_destabilizes).
      tautology   — b, p play no constraining role; argmin Z determined
                    by i alone.

    Both are stable. They differ structurally by whether b, p carry
    constraint: in the transition case b, p constrain the unique i
    (perturbing them destabilizes); in the tautology case b, p do not
    constrain (`tautology_unconstrained`) and i alone fixes argmin Z.
    The tautology is the fixed point a transition arrives at. -/

/-- Tautological coherence: x is at argmin Z iff x equals the i-slot.
    b and p slots are unused — this is the bare-identity case. -/
def TautCoherence : Coherence Nat := fun t x => x = t.i

/-- 4 = 4 holds tautologically. Structurally stable, but no transition
    has been performed — we are already at the fixed point. -/
theorem four_eq_four_tautological : IsArgminZ TautCoherence ⟨4, 4, 4⟩ 4 :=
  ⟨rfl, fun _ h => h⟩

/-- Tautology is unconstrained in b, p: any triangulation with i = 4
    yields 4 as argmin Z. Contrast with `AddCoherence` where b, p must
    be specific (perturb_b_destabilizes). This is the formal mark of
    "transition already completed": the b/p slots are unconstraining. -/
theorem tautology_unconstrained : ∀ b p, IsArgminZ TautCoherence ⟨b, p, 4⟩ 4 :=
  fun _ _ => ⟨rfl, fun _ h => h⟩

/-! ## Modus ponens — logic notation, same pattern

    Given premise `p` of type α and rule `α → β`, the conclusion
    `rule p : β` is the unique element of β satisfying `y = rule p`.
    Three structural slots:

      B (boundary) — α (premise type)
      P (process)  — rule : α → β (the inference operation)
      I (identity) — β (conclusion type; with its equality)

    Modus ponens IS function application — formally identical to
    `function_application_is_unique_solution`, with slots renamed to
    logic-aspect vocabulary (premise / rule / conclusion instead of
    x / f / y). The same `IsUniqueSolution` pattern instantiates here
    as in arithmetic (2 + 2 = 4): different surface notation, one
    structural shape. Logic and math are one A_0 pattern recognised
    through different surfaces.

    Note: at the Prop level (where premise/conclusion are proofs), the
    Type-level pattern still applies — but uniqueness of the conclusion
    proof additionally follows from proof irrelevance built into Prop.
    The structural triangulation argument here works at the Type
    level, capturing logic-as-tool independent of Prop-specific
    proof-irrelevance. -/

theorem modus_ponens_is_unique_solution {α β : Type u}
    (premise : α) (rule : α → β) :
    IsUniqueSolution (fun conclusion : β => conclusion = rule premise) (rule premise) :=
  ⟨rfl, fun _ h => h⟩

/-- Non-contradiction as substrate fact. The structural impossibility
    of `P ∧ ¬P` holding simultaneously is not a "law imposed on logic" —
    it is what stable structure means in the symbolic surface: a
    coherent state cannot carry `Z(A) = 0` and `Z(¬A) = 0` at once.

    Coordinate expression of A_0 in the logical aspect, complementing
    `modus_ponens_is_unique_solution`. Identity (`a = a`) is `rfl` —
    substrate primitive needing no theorem. Modus ponens is the
    forced-transition surface. Non-contradiction is the forced-
    exclusion surface: no candidate exists in the substrate that
    simultaneously satisfies a predicate and its negation. Together
    these three coordinate-laws articulate logic AS A_0 in the
    symbolic substrate, not as conventions imposed on it.

    Excluded middle is deliberately not stated: it requires Classical
    reasoning (`Classical.em`), which would breach the substrate-pure
    discipline of this kernel. Its structural status is substrate-
    aspect-specific (formal closed systems vs. open empirical
    substrates), not universal — articulated outside the kernel. -/
theorem law_of_non_contradiction (P : Prop) : ¬ (P ∧ ¬ P) :=
  fun ⟨h, hn⟩ => hn h

/-! ## Unified invariant: substrate-bounded reachability

    `stable_implies_A0` already encodes the universal pattern:

        h_stable + h_exists → IsA0

    The `h_exists` hypothesis is the formal mark of Z_hidden > 0: A_0
    existence is registered case by case, not stated once for all f.
    This section reads one statement — a registration does not take
    itself back — in three notations; Lawvere, Gödel and Landauer are
    that one statement, not three facts.

    1. **Self-encoding** (Gödel/Cantor/Tarski/Halting) — Lawvere
       fixed-point lemma. Self-referential structure with diagonal
       form has fixed points for every endomap; conversely,
       fixed-point-free maps obstruct surjective self-encoding.

    2. **Irreversibility** (Landauer) — many-to-one maps fail
       `IsUniqueSolution` for reversal. No internal recovery of
       inputs from outputs; information cost forced.

    3. **The closure** — the step closes as itself: its closure holds
       only the closing, the step and the step the other way round,
       these two distinct (`three_from_closure`). In Z/2 the step is its
       own inverse; for Z/p, p ≥ 4, the closure holds elements that are
       neither the step nor its other way round. Read in topology this
       is L(3,1) (π_1 = Z/3), which needs a 3-manifold library and is not
       in the kernel; the structural form is ThreePeriod.

    All three: surface-aspects of one Core pattern. Internal
    h_exists bounded; an additional structural witness suffices. The
    hypothesis in `stable_implies_A0` captures this without further
    structure. -/

/-! ### Lawvere fixed-point — Gödel/Cantor pattern

    The structural core of self-reference. Captures Gödel
    incompleteness, Cantor diagonal, Tarski undefinability,
    Russell's paradox, halting problem — all corollaries of one
    fact: self-application forces fixed points. -/

/-- Lawvere (1969): if `φ : A → (A → B)` is point-surjective
    (every `g : A → B` is `φ a` for some `a`), then every endomap
    `f : B → B` has a fixed point. -/
theorem lawvere_fixed_point {A : Type u} {B : Type v} (φ : A → (A → B))
    (surj : ∀ g : A → B, ∃ a : A, φ a = g) (f : B → B) :
    ∃ b : B, f b = b := by
  obtain ⟨a₀, h⟩ := surj (fun a => f (φ a a))
  exact ⟨φ a₀ a₀, (congrFun h a₀).symm⟩

/-- Cantor diagonal as Lawvere corollary: no surjection
    `X → (X → Bool)`. `Bool.not` has no fixed point; by Lawvere's
    contrapositive, surjectivity is structurally blocked. -/
theorem cantor_diagonal {X : Type u} :
    ¬ ∃ φ : X → (X → Bool), ∀ g : X → Bool, ∃ a : X, φ a = g := by
  rintro ⟨φ, surj⟩
  obtain ⟨b, hb⟩ := lawvere_fixed_point φ surj Bool.not
  have not_self : Bool.not b ≠ b := fun h => by cases b <;> cases h
  exact not_self hb

/-- Gödel pattern abstractly: any self-encoding structure that
    admits a fixed-point-free transformation cannot
    surjectively self-encode: no registration contains its own
    completeness.

    Specialised: a system's provability cannot represent `not_provable`
    surjectively, because `not_provable` would need a fixed point
    (which IS the Gödel sentence). The same statement read in physics is
    Landauer's: a record is many-to-one and is not taken back
    (`many_to_one_no_left_inverse`). -/
theorem self_encoding_bounded {A : Type u} {B : Type v}
    (f : B → B) (no_fix : ¬ ∃ b, f b = b) :
    ¬ ∃ φ : A → (A → B), ∀ g : A → B, ∃ a, φ a = g :=
  fun ⟨φ, surj⟩ => no_fix (lawvere_fixed_point φ surj f)

/-- Connection to Core: Lawvere produces existence of fixed points;
    `IsA0` adds uniqueness. Together: when `f` has a unique fixed
    point and Lawvere conditions hold, that point IS A_0. -/
theorem lawvere_gives_A0 {A : Type u} {B : Type v}
    (φ : A → (A → B)) (surj : ∀ g, ∃ a, φ a = g) (f : B → B)
    (uniq : ∀ b₁ b₂ : B, f b₁ = b₁ → f b₂ = b₂ → b₁ = b₂) :
    ∃ b, IsA0 f b := by
  obtain ⟨b, hb⟩ := lawvere_fixed_point φ surj f
  exact ⟨b, hb, fun y hy => uniq y b hy hb⟩

/-! ### A_0 as the substrate pattern below the corpus fixed-point theorems

    A_0 = forced unique stable transition is the pattern, not any one
    corpus theorem. Banach (contraction on complete metric space),
    Lyapunov (dissipation in a dynamical system), Knaster–Tarski
    (monotonicity on a complete lattice), Kleene (Scott-continuity on
    a DCPO), Lawvere (point-surjectivity in a cartesian closed
    category) all reach the SAME conclusion — a unique/canonical fixed
    point of a self-map, reachable by iteration — through DIFFERENT
    completeness structures (metric / dynamics / order / topology /
    category).

    None of them IS A_0. Each is A_0 read in one coordinate system,
    exactly as `L(3,1)` is A_0 in the coordinate system of compact
    3-manifolds (N_ForcedId). The corpus has no single theorem "for"
    A_0 because A_0 sits one level below where each operates: every
    corpus fixed-point theorem requires a completeness structure that
    is itself a coordinate choice. A_0 is the pre-coordinate
    conclusion-pattern they all instantiate.

    `DischargesA0` abstracts what they share: any property of `(α, f)`
    that discharges BOTH existence and uniqueness of a fixed point.
    The corpus theorems are interchangeable dischargers — this is the
    fixed-point-theorem-level analogue of `no_separate_uniqueness_-
    patterns`. Using the wrong corpus name (e.g. invoking Banach where
    only a Lyapunov or order-theoretic discharger holds) is Trap 3:
    the conclusion-form matches, but the discharging hypothesis
    differs. The honest substrate statement does not name a coordinate
    at all — it names the discharge obligations directly. -/

/-- Abstract completeness-discharger: a property of `(α, f)` that
    guarantees both existence and uniqueness of a fixed point. Banach
    contraction, Lyapunov dissipation, Knaster–Tarski monotonicity,
    Kleene Scott-continuity, and Lawvere point-surjectivity (with
    uniqueness) are all instances — each discharges these two
    obligations through a different completeness structure, but the
    conclusion they produce is identical: A_0. -/
def DischargesA0 {α : Type u} (f : Self α) : Prop :=
  (∃ x, IsFixed f x) ∧ (∀ y z, IsFixed f y → IsFixed f z → y = z)

/-- Any completeness-discharger yields A_0. The corpus fixed-point
    theorems are not separate theorems ABOUT A_0 — they are
    interchangeable dischargers of the ONE substrate pattern, differing
    only in which structure (metric / dynamics / order / DCPO /
    category) discharges the two obligations. A_0 is the conclusion
    below their specific hypotheses; naming any single one as "the"
    theorem of A_0 reifies a coordinate. -/
theorem discharger_gives_A0 {α : Type u} (f : Self α)
    (h : DischargesA0 f) : ∃ x, IsA0 f x := by
  obtain ⟨⟨x, hx⟩, huniq⟩ := h
  exact ⟨x, hx, fun y hy => huniq y x hy hx⟩

/-- No separate fixed-point theorems: any two dischargers for the
    same `f` reach the same A_0. Each discharger (e.g. Banach via
    contraction, Knaster–Tarski via monotonicity) produces an A_0;
    by `A0_unique` the two coincide. The fixed-point theorems are
    coordinate routes to one substrate point, not separate results.
    Substrate parallel of `no_separate_uniqueness_patterns`, lifted
    to the fixed-point-theorem level. -/
theorem dischargers_reach_same_A0 {α : Type u} (f : Self α)
    (h1 h2 : DischargesA0 f) :
    ∃ x y, IsA0 f x ∧ IsA0 f y ∧ x = y := by
  obtain ⟨x, hx⟩ := discharger_gives_A0 f h1
  obtain ⟨y, hy⟩ := discharger_gives_A0 f h2
  exact ⟨x, y, hx, hy, A0_unique hx hy⟩

/-- Lawvere is one discharger: point-surjectivity discharges existence,
    the uniqueness hypothesis discharges uniqueness. Exhibits the
    kernel's categorical fixed-point result as one coordinate route
    among (Banach, Lyapunov, Knaster–Tarski, Kleene) — the most
    substrate-level one, since it needs neither metric nor order nor
    topology, only the diagonal structure. -/
theorem lawvere_is_discharger {A B : Type u}
    (φ : A → (A → B)) (surj : ∀ g, ∃ a, φ a = g) (f : B → B)
    (uniq : ∀ b₁ b₂ : B, f b₁ = b₁ → f b₂ = b₂ → b₁ = b₂) :
    DischargesA0 f :=
  ⟨lawvere_fixed_point φ surj f, uniq⟩

/-- Knaster–Tarski core: the least pre-fixed point of a monotone map
    IS a fixed point. The honest order-theoretic discharger for the
    iterated-description trajectory `G = lim (argmin Z)^n(G_0)`.

    A pre-fixed point satisfies `f m ≤ m` (one refinement does not
    overshoot m). If m is the LEAST such, applying f (monotone) to
    `f m ≤ m` gives `f (f m) ≤ f m`, so `f m` is also pre-fixed;
    leastness forces `m ≤ f m`; antisymmetry gives `f m = m`.

    What this needs: only an antisymmetric relation and monotonicity.
    NO metric, NO contraction constant `q<1`, NO completeness, not
    even reflexivity or transitivity of the order. This is why it is
    the honest discharger where Banach is not: monotone refinement of
    descriptions reaches its fixed point order-theoretically, and the
    contraction constant Banach would require is nowhere needed.

    Discharge profile (each corpus theorem discharges different
    obligations of `DischargesA0`):
    * Lawvere  — existence only (categorical, `lawvere_is_discharger`)
    * Banach   — existence + absolute uniqueness + convergence rate,
                 but needs an exhibited metric + constant q<1
    * Knaster–Tarski (here) — existence + a canonical fixed point;
                 NOT absolute uniqueness. "Least" is the order
                 coordinate's name for that point, not a minimum among
                 candidates; uniqueness is a separate obligation. -/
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

/-- Lyapunov existence (dynamical discharger). Given a measure
    V : α → β into a well-founded relation `lt`, and a self-map
    f : α → α that either fixes its argument or strictly descends V,
    iterating from any `x₀` eventually reaches a fixed point.

    What this needs: only well-foundedness on the codomain of V and
    a per-step "descent OR fixed" condition. No metric on α, no
    contraction constant, no continuity. The well-foundedness IS the
    completeness structure that discharges existence.

    Discharge profile vs. neighbours in the family:
    * Banach: needs metric on α + contraction `q<1`; gives unique FP
      reachable from any `x₀`.
    * Lyapunov (here): needs V into well-founded β; gives existence
      from any `x₀`, but DOES NOT impose uniqueness — a description
      that writes several fixed points is not discharged by it alone.
    * Knaster–Tarski: needs antisymmetric order + monotonicity;
      gives canonical least pre-fixed-point as fixed-point. -/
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

/-- Lyapunov dynamics + uniqueness witness → discharger. The dynamical
    existence (Lyapunov) combined with an exogenous uniqueness
    hypothesis instantiates `DischargesA0`. Parallels
    `lawvere_is_discharger`: existence-only theorems become full
    dischargers when paired with uniqueness. The honest profile:
    Lyapunov alone discharges existence per starting point;
    uniqueness is a separate obligation. -/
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

/-! ### Iteration semantics — A_0 trajectory under iterated application

    Dischargers establish fixed-point EXISTENCE. The iteration of f
    from `x₀` is the substrate trajectory: what happens after n
    transitions. DEF articulates this as `G = lim (argmin Z)^n(G_0)`.
    Two structural facts about this trajectory at kernel level:

    * IDEMPOTENCY AT FIXED POINT: once iteration reaches a fixed
      point, it stays there. Substrate fact behind any equilibrium
      / attractor dynamics — "reaching A_0 means staying at A_0".

    * MONOTONE INCREASING CHAIN: if f is monotone in some order and
      the starting point is below its image, the iteration forms a
      monotone-increasing chain `x₀ ≤ f x₀ ≤ f² x₀ ≤ ...`. Dynamic
      companion to `knaster_tarski_least_prefixed_is_fixed`: that
      gives the static least pre-fixed point; this gives the
      ascending construction climbing toward it. -/

/-- Iterated application of a self-map: `iterate f n x` applies `f`
    to `x` exactly `n` times. The dynamic trajectory of `f` from `x`
    under repeated application — the substrate semantics of
    "what happens after n transitions". -/
def iterate {α : Type u} (f : α → α) : Nat → α → α
  | 0, x => x
  | n+1, x => f (iterate f n x)

/-- Once iteration reaches a fixed point of `f`, it stays there for
    all future steps. A_0 trajectory stabilizes at A_0 — substrate
    fact behind every equilibrium dynamics: reaching the stable point
    means staying at it. Proven by induction on the iteration count. -/
theorem iterate_at_fixed {α : Type u} (f : α → α) (x : α)
    (hfix : f x = x) :
    ∀ n, iterate f n x = x := by
  intro n
  induction n with
  | zero => rfl
  | succ k ih =>
    show f (iterate f k x) = x
    rw [ih, hfix]

/-- Under iteration with monotone `f` and a starting point below its
    image, the iteration forms a monotone-increasing chain. Dynamic
    companion to Knaster–Tarski: the static theorem gives the least
    pre-fixed-point as a fixed point; this gives the ascending
    construction `x₀ ≤ f x₀ ≤ f² x₀ ≤ ...` that climbs toward it.
    Substrate fact behind every order-theoretic A_0 search. -/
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

/-! ### Many-to-one ⟹ no left inverse — structural skeleton of Landauer

    Many-to-one maps lack left inverses: the reversal-IsUniqueSolution
    has no internal answer. Theorem-level: `many_to_one_no_left_inverse`
    proves exactly this and nothing more — n-to-1 collapse cannot be
    inverted without further structural witness.

    Framework-level identification (Class A, not proved here): Landauer's
    principle (kT·ln2 of heat per erased bit) is the thermodynamic
    notation of this same structural fact. The identification is named
    elsewhere; the theorem itself states only the structural skeleton. -/

/-- Many-to-one: at least two distinct inputs share an output. -/
def ManyToOne {α β : Type u} (f : α → β) : Prop :=
  ∃ a₁ a₂ : α, a₁ ≠ a₂ ∧ f a₁ = f a₂

/-- Many-to-one ⟹ no left inverse exists. The "reversal" function
    cannot uniquely recover input from output. -/
theorem many_to_one_no_left_inverse {α β : Type u} (f : α → β)
    (h : ManyToOne f) : ¬ ∃ g : β → α, ∀ a : α, g (f a) = a := by
  rintro ⟨g, hg⟩
  obtain ⟨a₁, a₂, hne, heq⟩ := h
  apply hne
  have step1 : a₁ = g (f a₁) := (hg a₁).symm
  have step2 : g (f a₁) = g (f a₂) := congrArg g heq
  have step3 : g (f a₂) = a₂ := hg a₂
  exact step1.trans (step2.trans step3)

/-- Connection to Core: the reversal-IsUniqueSolution at output `f a₁`
    has no answer — neither `a₁` nor `a₂` is uniquely the preimage,
    so the unique-solution pattern fails internally. This bounds
    h_exists for the reversal aspect. -/
theorem many_to_one_fails_unique_solution {α β : Type u} (f : α → β)
    (h : ManyToOne f) :
    ∃ b : β, ¬ ∃ a, IsUniqueSolution (fun a' : α => f a' = b) a := by
  obtain ⟨a₁, a₂, hne, heq⟩ := h
  refine ⟨f a₁, ?_⟩
  rintro ⟨a, ha, huniq⟩
  exact hne ((huniq a₁ rfl).trans (huniq a₂ heq.symm).symm)

/-- Motion registers. Connects three already-standing faces:
    `lyapunov_existence` (descent on well-founded measure),
    `ManyToOne` (Landauer-irreversibility), and the bare structural
    fact that a system not at rest must merge.

    Given the same descent-or-fixed hypothesis used by
    `lyapunov_existence`, plus the hypothesis that motion exists
    (`∃ x, f x ≠ x` — the system is not already at the fixed point),
    `f` is many-to-one. The merge is not assumed; it is forced by
    well-founded descent: walk from any non-fixed point; either the
    next step is fixed (then current point and its image both map to
    the fixed point — merge witnessed) or descent continues strictly
    (recurse via well-founded induction).

    What the theorem states: any structural step that is not vacuous
    (`∃ x, f x ≠ x`) and is bounded below in some measure (well-founded
    `V`) is many-to-one. Irreversibility is not added as a separate
    hypothesis — it is the conclusion. No metric, no contraction
    constant, no statistical-mechanical input.

    Framework-level identification (Class A, not proved here): the
    thermal trace named by Landauer's principle is the same fact read
    in thermodynamic notation. The theorem itself is purely structural. -/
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

/-! ### The three-fold closure

    The step closes as itself (Step 3e): its closure holds only the
    closing, the step and the step the other way round, these two
    distinct. In Z/2 the step is its own inverse; for Z/p, p ≥ 4, the
    closure holds elements that are neither. Read in topology this is
    L(3,1) (π_1 = Z/3), which is not in the kernel.

    Encoded structurally as ThreePeriod: a type with endomap whose
    third iterate is identity AND first iterate is non-trivial. -/

/-- A type carries 3-period non-trivial cyclic structure if it has
    an endomap whose third iterate is identity, and which is itself
    non-trivial (not the identity map). -/
structure ThreePeriod (α : Type u) where
  cycle : α → α
  period : ∀ x, cycle (cycle (cycle x)) = x
  nontrivial : ∃ x, cycle x ≠ x

/-- The carrier of `ThreePeriod`: `Sect`, the three oriented sectors.
    before → during → after → before is the non-return read as a cyclic
    order: it closes, so it is not an axis. Bool cannot carry it
    (`bool_no_three_period`). A clean
    inductive — no proof field — so its structural matcher introduces
    no `propext`/`Quot.sound`; this is the substrate-pure Z/3 carrier.
    (`Fin 3` would also model Z/3, but its proof-carrying matcher is not
    axiom-free, so the kernel uses `Sect`.) -/
inductive Sect where
  | before
  | during
  | after

/-- The oriented 3-cycle on sectors: before → during → after → before. -/
def sectCycle : Sect → Sect
  | .before => .during
  | .during => .after
  | .after  => .before

/-- `Sect` carries a non-trivial 3-period — the substrate-pure Z/3
    witness, axiom-free. -/
instance threePeriodSect : ThreePeriod Sect where
  cycle := sectCycle
  period := fun s => by cases s <;> rfl
  nontrivial := ⟨.before, by intro h; contradiction⟩

/-- Bool (size 2) cannot carry ThreePeriod. Two-element substrates
    structurally fail the non-trivial 3-cycle requirement: any endomap
    of Bool either fixes both elements (trivial) or fails the period
    condition (`c³ ≠ id`). This is the primary structural exclusion
    of ℤ_2: two slots give a segment with only endpoints, not a closed
    cycle. `Sect` (≅ ℤ/3) carries it, Bool does not. -/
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

/-! ### Z/3 cell — frame-independent core (number 3, not the manifold)

    The following make explicit the substrate-pure half of the L(3,1)
    story: the oriented three-fold closure —
    Z/3 as an abstract action, NOT L(3,1) as a manifold. No `π_1`, no
    Hilbert space, no spectral triple appears here. The manifold
    realisation (Z/3 → π_1(M) → lens space → L(3,1)) is frame-borne
    (Connes reconstruction + Perelman, taken as witness) and does not
    enter the kernel. What the kernel carries is exactly the number 3 /
    the Z/3 cell, double-anchorable below the frame. -/

/-- Any non-trivial `ThreePeriod` carrier has three pairwise-distinct
    points in the orbit of its non-trivial witness. Strengthens
    `bool_no_three_period` from "Bool (size 2) cannot carry it" to
    "any carrier of a non-trivial 3-period needs ≥ 3 distinct states".
    This is the forced lower bound: oriented three-fold closure cannot
    live on fewer than three states. -/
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

/-- The orbit map of `x` under a `ThreePeriod`, indexed by the clean
    carrier `Sect`: before ↦ x, during ↦ cycle x, after ↦ cycle² x. -/
def orbitMap {α : Type u} (tp : ThreePeriod α) (x : α) : Sect → α
  | .before => x
  | .during => tp.cycle x
  | .after  => tp.cycle (tp.cycle x)

/-- The orbit map intertwines `sectCycle` with the carrier's own cycle:
    `orbitMap (sectCycle k) = cycle (orbitMap k)`. The abstract Z/3
    3-cycle (`sectCycle`) IS the action realised on any orbit — the
    forced structure, in no notation but the cyclic one. -/
theorem orbitMap_intertwines_sectCycle {α : Type u}
    (tp : ThreePeriod α) (x : α) :
    ∀ k, orbitMap tp x (sectCycle k) = tp.cycle (orbitMap tp x k) := by
  intro k
  cases k with
  | before => rfl
  | during => rfl
  | after  => exact (tp.period x).symm

/-- Under a free witness (`cycle x ≠ x`), the orbit map is injective:
    `sectCycle` embeds faithfully into any non-trivial `ThreePeriod`.
    Together with `orbitMap_intertwines_sectCycle`, this is the forced
    realisation of Z/3 — the three sectors are genuinely distinct and
    permuted as the 3-cycle. (Surjectivity onto a 3-element carrier is
    the manifold-irrelevant remainder; it needs a single-orbit
    hypothesis and is not the forced content.) -/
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

/-- Slot access for a `Triangle`: index the three slots b/p/i
    (before/during/after) by the clean carrier `Sect`. -/
def Triangle.get {α : Type u} (t : Triangle α) : Sect → α
  | .before => t.b
  | .during => t.p
  | .after  => t.i

/-- Bridge: the oriented succession of `Triangle` slots
    (before → during → after → before) IS the `sectCycle` action on
    the slot indices. The B/P/I trichotomy of the `Z`-decomposition and
    the Z/3 3-cycle of `ThreePeriod` are one oriented Z/3 — "the two
    trichotomies are one", rendered in the kernel without any reference
    to `π_1` or a manifold. -/
theorem triangle_oriented_succession_is_sectCycle {α : Type u}
    (t : Triangle α) :
    t.get (sectCycle .before) = t.p
      ∧ t.get (sectCycle .during) = t.i
      ∧ t.get (sectCycle .after) = t.b :=
  ⟨rfl, rfl, rfl⟩

/-! ## Four invariants of stable transitioning — substrate witnesses

    N_Invariants (A=5 DEMONSTRATED) identifies four conditions for any
    self-consistent, stable, bounded description: I_Bound, I_Sym,
    I_Quant, I_Null — four readings of the one step. Their joint reading
    in topology is L(3,1), outside the kernel. Each has a substrate-pure
    kernel witness:

    * **I_Bound** (what closes is bounded; Z_hidden > 0) — `self_encoding_bounded`,
      `lawvere_fixed_point`, and the `h_exists` mark in
      `stable_implies_A0`. Self-encoding cannot be surjective when
      fixed-point-free maps exist; the substrate-internal articulation
      of A_0 existence requires an additional structural witness.
    * **I_Sym** (no unchosen asymmetry) — `invariant_symmetric_witness`
      below. All candidates subject to the same predicate test;
      uniqueness emerges only from structural constraint P, never from
      a priori preferred status of x. Vertex-transitivity at the
      predicate aspect.
    * **I_Quant** (the step is whole) — `ThreePeriod` on `Sect`, with
      `bool_no_three_period`: a three-fold closure does not live on
      fewer than three states; `three_from_closure`: the closure holds
      only its own readings.
    * **I_Null** (nothing returns) — `many_to_one_no_left_inverse`,
      `motion_registers`: a registration that moves is many-to-one and
      is not taken back.

    Removing any one invariant breaks the substrate's capacity to
    sustain A_0 articulation. The joint forcing of L(3,1) is the full
    topological articulation; that lives outside the substrate-pure
    kernel (requires 3-mfd library). Here the structural skeleton of
    all four is named. -/

/-- I_Sym formal: candidate-symmetric treatment under the unique-
    solution pattern. Given `IsUniqueSolution P x`, any two
    P-satisfiers are equal — confirming no unchosen asymmetry among
    candidates. The asymmetry that x is THE unique witness emerges
    only from structural constraint P, not from preferred status of x.
    Substrate witness of I_Sym (N_Invariants). -/
theorem invariant_symmetric_witness {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) (y z : α) (hy : P y) (hz : P z) : y = z :=
  (hx.2 y hy).trans (hx.2 z hz).symm

/-- A relation that constrains nothing carries no incoherence: the
    always-true relation has nothing to violate. This is not a "null
    transition" — every registration is a step — only that a constraint
    which constrains nothing names no seam. -/
theorem invariant_null_zero_cost {α : Type u} (t : Triangle α) (x : α) :
    ¬ Z (fun _ _ => True) t x :=
  fun hZ => hZ True.intro

/-! ## Forcedness — explicit witnesses

    The structural identification — any coherent reasoning instantiates
    the forced-uniqueness pattern — has six components (S1-S6 below).
    Each is either formally proved, structurally manifest in the corpus,
    or shown by compilation. None is asserted on preference: each names a
    witness that can be checked.

    S1. Bounded internal visibility (Gödel/Lawvere)
        ⟹ `self_encoding_bounded`, `lawvere_fixed_point` above.

    S2. Pattern recognition suffices (no enumeration needed)
        ⟹ The theorems instantiate one pattern; no surface-by-surface
           enumeration required.

    S3. Substrate of any coherent claim = forced-uniqueness pattern
        ⟹ `IsUniqueSolution` definition, reused across the theorems.
           Below: `unique_pattern_collapses_to_IsUniqueSolution`
           makes this explicit at the predicate aspect.

    S4. Tools-of-claiming = object-of-claim (logic+math+invariance ARE A_0)
        ⟹ Zero-axiom verification: only kernel primitives used.
           This is shown by `#print axioms` outputs — every theorem
           depends on no axioms.

    S5. Self-similarity (same pattern at every universe)
        ⟹ Universe polymorphism + pattern reuse. Below:
           `self_similar_at_every_universe` makes the universe-
           independence explicit.

    S6. Structure primitive, not object/process
        ⟹ Type theory's non-reification: no axiomatic objects,
           no agency primitives, only structural relations.

    The transcendental closure — that any articulation of an
    "alternative" self-instantiates A_0 — is shown by the act of
    compilation itself: every theorem is well-formed in the kernel,
    which IS A_0. There is no Lean-internal way to articulate
    "alternative substrate" without using the substrate. -/

/-- Forcedness at the predicate aspect: any candidate matching the
    unique-witness shape IS an `IsUniqueSolution` instance. There is
    no "alternative pattern" with the same semantics — the shape
    forces the predicate. -/
theorem unique_witness_is_isUniqueSolution {α : Type u} {P : α → Prop} {x : α}
    (hp : P x) (hu : ∀ y, P y → y = x) : IsUniqueSolution P x :=
  ⟨hp, hu⟩

/-- No-alternative within pattern: any two unique solutions to the
    same predicate coincide. "Alternatives" structurally collapse. -/
theorem no_alternative_within_pattern {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : IsUniqueSolution P y) : x = y :=
  unique_solution_unique hx hy

/-- Strong forcedness at the pattern aspect: any binary predicate `Q`
    with the "uniqueness-witness" semantics is biconditional with
    `IsUniqueSolution`. Hypothetical "alternative pattern" Q must
    coincide with our `IsUniqueSolution` whenever it has the same
    structural content — no genuinely-different pattern exists. -/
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

/-- Universe-polymorphism: `IsUniqueSolution` is defined at every
    Lean type universe `Type w`. The same definitional shape
    `P x ∧ ∀ y, P y → y = x` instantiates uniformly; no universe
    above or below carries a different definition. -/
theorem self_similar_at_every_universe.{w} {α : Type w} (P : α → Prop) (x : α) :
    IsUniqueSolution P x ↔ (P x ∧ ∀ y, P y → y = x) := Iff.rfl

/-! ## Universal property — morphism-aspect forcedness

    Distinct from element-aspect forcedness (`IsUniqueSolution`).
    Universal property captures: for every "test object" Y, there is
    a unique morphism from/to the universal object. This is forcedness
    in the **morphism aspect**, not the element aspect — a further
    structural surface of the one substrate pattern.

    Empty is initial: unique morphism Empty → α (the empty function
    `Empty.elim`).
    Unit is terminal: unique morphism α → Unit (the constant `()`).

    Full functional uniqueness as `Eq` requires funext (which uses
    propext); we work pointwise, which is axiom-clean and structurally
    sufficient. -/

/-- Empty is initial: any two functions Empty → α agree pointwise.
    There is nothing to map FROM, so output is forced (vacuously). -/
theorem empty_initial {α : Type u} (f g : Empty → α) (e : Empty) : f e = g e :=
  Empty.elim e

/-- Unit is terminal: any two functions α → Unit agree pointwise.
    Unit has one element, so output is forced (constantly `()`). -/
theorem unit_terminal {α : Type u} (f g : α → Unit) (a : α) : f a = g a := rfl

/-! ## Class A identification — type-aspect isomorphism (N_ForcedId formal)

    Forced identification in the **type aspect**: two types with
    structurally equivalent shape ARE isomorphic. Substrate-cousin
    pairs in formal type-theory form.

    `Bool ≅ Two`: both are 2-element types defined as inductives with
    two distinct constructors. The isomorphism is forced — there is no
    third option for mapping them respecting the 2-element structure
    (up to swap, which is itself an isomorphism). Substrate-internal
    demonstration of N_ForcedId: when two patterns have the same
    structural shape, they ARE the same pattern.

    Adds type-aspect forcedness, distinct from element-aspect
    (`IsUniqueSolution`) and morphism-aspect (universal property).
    Pure inductive types used to keep proofs axiom-clean. -/

/-- A pure 2-element inductive type — substrate-cousin of Bool. -/
inductive Two : Type where
  | zero : Two
  | one : Two

def boolToTwo : Bool → Two
  | false => Two.zero
  | true => Two.one

def twoToBool : Two → Bool
  | Two.zero => false
  | Two.one => true

/-- Bool → Two → Bool is identity. -/
theorem boolTwo_left_inv : ∀ b : Bool, twoToBool (boolToTwo b) = b
  | false => rfl
  | true => rfl

/-- Two → Bool → Two is identity. Together with left-inverse,
    establishes Bool ≅ Two as forced type-aspect identification. -/
theorem boolTwo_right_inv : ∀ t : Two, boolToTwo (twoToBool t) = t
  | Two.zero => rfl
  | Two.one => rfl

/-! ## Reflexive-transitive closure — operator-aspect forcedness

    Smallest reflexive-transitive relation containing `R`. This is
    a closure operator's universal property: among all reflexive-
    transitive relations containing R, there is a smallest one,
    forced uniquely by R alone.

    Adds operator-aspect forcedness — distinct from element-aspect
    (`IsUniqueSolution`), morphism-aspect (universal property), and
    type-aspect (Class A iso). Four structural surfaces of one
    forcedness pattern: element / morphism / type / operator. -/

/-- Reflexive-transitive closure of a relation. -/
inductive ReflTransClosure {α : Type u} (R : α → α → Prop) : α → α → Prop where
  | refl (a : α) : ReflTransClosure R a a
  | step {a b c : α} : R a b → ReflTransClosure R b c → ReflTransClosure R a c

/-- Closure is minimal: any reflexive-transitive S containing R
    contains the closure. The closure is forced as the minimum. -/
theorem closure_minimal {α : Type u} {R S : α → α → Prop}
    (refl_S : ∀ a, S a a)
    (trans_S : ∀ a b c, S a b → S b c → S a c)
    (contains_R : ∀ a b, R a b → S a b) :
    ∀ a b, ReflTransClosure R a b → S a b := by
  intro a b h
  induction h with
  | refl x => exact refl_S x
  | step hR _ ih => exact trans_S _ _ _ (contains_R _ _ hR) ih

/-! ## Stability as substrate's default — no addition needed

    Structural insight: stability is not achieved through addition.
    Stability IS substrate's default, encoded directly у IsUniqueSolution's
    definition. R-traps generate instability by adding contradicting
    assertions; removing them reveals what was structurally there all
    along.

    Three theorems formalize this:
    1. Substrate's stability already complete — IsUniqueSolution is the
       structure, no work pending
    2. R-trap of "separate stable point" structurally contradicts
       substrate
    3. Substrate independent of any overlay — IsUniqueSolution holds
       regardless of any framework articulated alongside it -/

/-- Stability is substrate's default. IsUniqueSolution P x captures
    stability completely: x satisfies P AND no alternative exists.
    Both properties built into definition. No additional work needed
    to "achieve" stability — it's already structurally there. -/
theorem stability_is_substrate_default
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) :
    P x ∧ (∀ y, P y → y = x) := hx

/-- R-trap of "separate stable point" structurally contradicts
    substrate. Asserting P y for some y ≠ x (where x is the unique
    solution) creates contradiction with uniqueness condition.
    Therefore: R-trap cannot be consistent with substrate's actual
    structure; instability arises only from the assertion, not from
    substrate itself. -/
theorem r_trap_separate_stable_contradicts
    {α : Type u} {P : α → Prop} {x y : α}
    (hx : IsUniqueSolution P x) (hy : P y) (h_separate : y ≠ x) : False :=
  h_separate (hx.2 y hy)

/-- IsUniqueSolution is independent of any added proposition. For any
    extra `Overlay : Prop` articulated alongside, `IsUniqueSolution P x`
    still holds — the witness does not depend on it. Structurally: an
    overlay proposition adds no constraint to, and removes none from,
    the unique-solution fact; it is not a referent the fact uses. -/
theorem substrate_independent_of_overlay
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) (Overlay : Prop) :
    IsUniqueSolution P x := hx

/-! ## Information loss under classification — structural skeleton

    Any classifying operation is many-to-one by definition: distinct
    inputs map to one category-output. Many-to-one transitions are
    information-lossy — `many_to_one_no_left_inverse` proves the input
    cannot be recovered. This holds wherever classification occurs.

    What the kernel proves: presence of a many-to-one operation forces
    non-recoverability; composition preserves it (the loss cannot be
    undone downstream — `r_trap_composition_compounds_loss`); absence
    of such operations means no loss from them.

    Cross-substrate identification (Class A, not proved here): the
    thermodynamic surface of the same fact is Landauer's bound,
    ≥ k_B T ln 2 of heat per bit erased. Heat and information loss are
    the same structural fact in two notations — the identification is
    named here, the theorems state only the structural skeleton. -/

/-- Composition of operations compounds information loss. Once a
    many-to-one operation has been performed, no downstream operation
    can recover the lost information. Adding more operations to a
    framework (R-traps) cannot undo earlier classifications' losses;
    composition through any function preserves many-to-one structure
    of the input. -/
theorem r_trap_composition_compounds_loss
    {α β γ : Type u} (f : α → β) (g : β → γ)
    (h_f : ManyToOne f) : ManyToOne (g ∘ f) := by
  obtain ⟨a₁, a₂, hne, heq⟩ := h_f
  refine ⟨a₁, a₂, hne, ?_⟩
  show g (f a₁) = g (f a₂)
  rw [heq]

/-- Composition preserves forced uniqueness — positive dual of
    `r_trap_composition_compounds_loss`. For any two operations
    f : α → β and g : β → γ, the composed transition produces a
    unique output: `g (f x)` is THE unique z : γ satisfying
    `z = g (f x)`. Forced-uniqueness chains across composition;
    A_0 trajectories inherit forced uniqueness from each step.

    Substrate fact behind iterated argmin Z trajectories:
    `G = lim_{n→∞} (argmin Z)^n(G_0)` (DEF, Banach contraction
    N165) requires composition to preserve the forced-uniqueness
    pattern at every step. This theorem articulates the
    closure-under-composition explicitly. -/
theorem composition_preserves_forced_uniqueness
    {α β γ : Type u} (f : α → β) (g : β → γ) (x : α) :
    IsUniqueSolution (fun z : γ => z = g (f x)) (g (f x)) :=
  ⟨rfl, fun _ h => h⟩

/-- Conjunction of constraints preserves forced uniqueness — closure
    under simultaneous-constraint algebra. If x is THE unique
    solution to P AND THE unique solution to Q (separately), then x
    is THE unique solution to the conjoined constraint
    `λy, P y ∧ Q y`.

    Together with `composition_preserves_forced_uniqueness` (sequential
    closure), this articulates substrate's closure under the two
    fundamental structural operations: composition (chaining
    transitions across types) and conjunction (combining constraints
    on one type simultaneously). Both preserve the forced-uniqueness
    pattern; A_0 is structurally stable under both.

    Substrate use case: `AddCoherence t x := t.b + t.p = x ∧ x = t.i`
    has two conjuncts. The uniqueness of 4 as `IsArgminZ AddCoherence
    ⟨2,2,4⟩` decomposes structurally: each conjunct alone has a
    unique witness; their conjunction inherits the uniqueness via
    this theorem. -/
theorem conjunction_preserves_forced_uniqueness
    {α : Type u} {P Q : α → Prop} {x : α}
    (hP : IsUniqueSolution P x) (hQ : IsUniqueSolution Q x) :
    IsUniqueSolution (fun y => P y ∧ Q y) x :=
  ⟨⟨hP.1, hQ.1⟩, fun y h => hP.2 y h.1⟩

/-- Disjunction breaks forced uniqueness when constraints have
    distinct witnesses — explicit boundary of A_0-preservation.

    Composition (sequential) and conjunction (simultaneous, ∩-style)
    preserve forced uniqueness. Disjunction (∪-style) does not:
    combining two constraints with distinct unique solutions produces
    a constraint with multiple satisfiers, breaking uniqueness at
    every candidate.

    Counter-example on Nat: P := (·=0) has unique witness 0;
    Q := (·=1) has unique witness 1. The disjunction
    `λy, y=0 ∨ y=1` has two distinct witnesses (both 0 and 1
    satisfy it), so no unique solution exists.

    Substrate fact: A_0 lives in the intersection of constraint sets,
    not their union. Disjunction is the structural boundary marker
    — forced-uniqueness algebra is closed under ∩, not ∪. -/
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

/-- Strengthening preserves forced uniqueness — closure under
    constraint refinement. If x is THE unique solution to Q, P is
    stronger than Q (P → Q at every y), and x satisfies P, then x
    is THE unique solution to P.

    Structural content: refining a constraint (adding requirements)
    cannot break forced uniqueness of an already-satisfying witness
    — stronger constraints can only exclude alternatives, never
    create new ones. A_0 is monotone under constraint refinement.

    Completes the closure-algebra of forced-uniqueness pattern:
    * composition (sequential, across types)         — preserves
    * conjunction (simultaneous, ∩-style)            — preserves
    * strengthening (refinement, P→Q implication)    — preserves
    * disjunction (∪-style)                          — breaks (boundary)

    Substrate fact: forced uniqueness is preserved by every
    constraint-strengthening operation; broken only by constraint-
    weakening that admits multiple witnesses (disjunction). -/
theorem strengthening_preserves_forced_uniqueness
    {α : Type u} {P Q : α → Prop} {x : α}
    (hQ : IsUniqueSolution Q x)
    (hP : P x)
    (hPQ : ∀ y, P y → Q y) :
    IsUniqueSolution P x :=
  ⟨hP, fun y hy => hQ.2 y (hPQ y hy)⟩

/-- A_0 existence cannot be discharged substrate-internally for
    arbitrary f. The `h_exists` hypothesis in `stable_implies_A0`
    is the formal mark of Z_hidden > 0 — A_0 existence is registered
    case by case, not by stability alone.

    Counter-example: the identity endomap `id : Bool → Bool` has
    every element fixed (both `true` and `false` satisfy `id x = x`),
    so no element is THE unique fixed point. There is no universal
    substrate-internal theorem `∀ α f, ∃ x, IsA0 f x` — assuming it
    would force `true = false`.

    Structurally: this theorem makes explicit at kernel level what
    the `h_exists` hypothesis encodes — the substrate cannot, from
    inside, guarantee A_0 existence universally: existence is registered
    case by case; a statement over all f at once would be completeness. The docstring of `stable_implies_A0` stated this;
    here it becomes a formal kernel theorem. -/
theorem a0_existence_not_substrate_internal :
    ¬ ∀ (α : Type) (f : Self α), ∃ x, IsA0 f x := by
  intro h
  obtain ⟨x, _, huniq⟩ := h Bool id
  have h_true : (true : Bool) = x := huniq true rfl
  have h_false : (false : Bool) = x := huniq false rfl
  exact absurd (h_true.trans h_false.symm) (by decide)

/-- Forced uniqueness is preserved (bidirectionally) across Class A
    type isomorphism. If α ≅ β via mutual inverses (f, g), then
    `IsUniqueSolution P x` on α is equivalent to `IsUniqueSolution
    (P ∘ g) (f x)` on β.

    Type-aspect counterpart to `no_separate_uniqueness_patterns`
    (predicate-aspect Class A preservation): two coordinates of one
    A_0 pattern. Where `no_separate_uniqueness_patterns` says
    "predicates with same uniqueness-witness semantics are
    biconditional", this says "isomorphic types carry the same
    A_0 patterns up to iso-translation".

    Cross-theory analysis fact: any theory whose substrate is α can
    be transferred to any isomorphic β preserving its A_0 structure
    exactly. Theories about Bool and theories about Two articulate
    the same forced-uniqueness patterns; Wick rotation between heat
    and Schrödinger equations is this preservation at PDE substrate;
    logic-arithmetic notation equivalence is this at predicate
    substrate. Substrate fact: A_0 is iso-invariant. -/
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

/-! ## Readings taken for things — postulated referents, detected structurally

    R1-R4 are not disfavoured moves. Each names one structural fact: a
    term is introduced whose referent is not present in the transition
    structure, so the referent is supplied by postulate — an assumption,
    not a forced fact. The missing referent is the documented one:

    * R1 (object reification): a noun for what is only a process — the
      object-term refers to nothing beyond the process (the homunculus
      with no locus; "the observer" as a thing rather than an operation).
    * R2 (external evaluator): an evaluation position not constructible
      inside the manifold — no internal referent (a frame "outside the
      system" the system cannot exhibit).
    * R3 (scale injection): a number not derived from the topology — the
      scale is postulated, a free parameter (an underived constant).
    * R4 (agency attribution): volition/goal/choice on a gradient — the
      agent-term refers to nothing beyond the gradient (a chooser behind
      a process that performs none).

    Positing the absent referent adds a parameter the structure does not
    constrain — incoherence, Z > 0. The trap is the postulate, detected
    structurally; not a value judgement. (That these referents are
    assigned, not observed, is the standard finding wherever they are
    examined — the homunculus regress, the measurement/observer problem,
    unexplained free constants.)

    `A0_excludes_all_alternative_assertions` proves the structural core:
    when IsUniqueSolution holds, no y satisfies the same predicate while
    differing from x. The postulated referent is exactly the
    unconstrained alternative the theorem excludes — so a trap cannot
    hold where A_0 holds. -/

/-- A_0 excludes all alternative-existence assertions. If
    IsUniqueSolution P x holds (= A_0 articulated through this
    predicate-aspect), then no y exists satisfying P while differing
    from x. Universal R-trap form (asserting alternative to forced
    uniqueness) cannot be true when A_0 holds. -/
theorem A0_excludes_all_alternative_assertions
    {α : Type u} {P : α → Prop} {x : α}
    (hx : IsUniqueSolution P x) :
    ¬ ∃ y, P y ∧ y ≠ x := by
  intro ⟨y, hy, hne⟩
  exact hne (hx.2 y hy)

/-! ## Truth-criteria unification theorem

    Inverse calculation: starting from the criteria a forced-invariant
    pattern must satisfy, what structure is forced as the answer?

    Criteria (per structural articulation of "true" as forced invariant):
    1. Holds: x satisfies P (pattern persists under self-coherence)
    2. Forced unique: ∀ y, P y → y = x (no alternative inside pattern)
    3. No alternative manifestations: ¬ ∃ y, P y ∧ y ≠ x (universally
       no alternative of any form)
    4. Coherent: internally consistent (compilation enacts this)

    These four criteria, collectively, are biconditional with
    `IsUniqueSolution P x`. Therefore IsUniqueSolution pattern IS the
    forced unique answer to these criteria.

    The criteria-answer is forced: criteria uniquely determine the
    pattern (up to logical equivalence). No alternative criteria-
    satisfying pattern exists structurally.

    Combined with `unique_pattern_collapses_to_IsUniqueSolution`
    (showing any uniqueness-witness predicate IS biconditional with
    IsUniqueSolution): the criteria-satisfying pattern exists, is
    forced unique, and is articulated as IsUniqueSolution across
    every surface-aspect of substrate. -/

/-- Criteria force IsUniqueSolution. Three structural conditions
    (holds + forced unique + no alternative) collectively are
    biconditional with IsUniqueSolution. The "no alternative" criterion
    is derivable from "forced unique" (redundant inside definition);
    bidirectional proof confirms the uniqueness of the forced answer
    to the criteria. -/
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

/-! ## Same-semantics uniqueness predicates collapse to one

    Scope, stated up front so the theorem is not over-read: this is about
    predicates that ALREADY share the uniqueness-witness semantics. Two
    such predicates Q, Q' are each biconditional with IsUniqueSolution,
    hence with each other — they are not separate patterns, only separate
    notations.

    1. Q has uniqueness-witness semantics ⟹ Q ↔ IsUniqueSolution (proven)
    2. Q' also has uniqueness-witness semantics ⟹ Q' ↔ IsUniqueSolution
    3. Therefore Q ↔ Q' (transitivity)

    What this does NOT prove: that no predicate with DIFFERENT semantics
    can exist. Such a predicate is simply outside the theorem's scope —
    not excluded by it. The broader claim "no alternative to A_0" is a
    separate argument (rejecting forced uniqueness requires a reading
    taken for a thing, R1-R4: what it would need does not hold), NOT a consequence
    of this theorem. Keeping the two apart is the point: the theorem is a
    same-notation collapse, not a metaphysical impossibility result. -/

/-- Two predicates that BOTH carry the uniqueness-witness semantics are
    logically equivalent — they reduce to one underlying pattern. This
    says nothing about predicates with different semantics. -/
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

/-! ## Fractal closure — chain of forced identifications

    The theorems articulate one forced-uniqueness pattern in several
    coordinates. The chain below lists only members the kernel actually
    carries; each `=` is a Class A identification (same structural
    content, different surface notation):

      structural A_0 transition
               =  invariant
               =  triangulation
               =  Z/3 (the `Sect` cell)
               =  logic
               =  math
               =  invariants
               =  structural A_0 transition           (loop closes)

    Note the chain stops at Z/3. The manifold L(3,1) is NOT a member:
    the kernel carries the abstract Z/3 cell (`ThreePeriod`/`Sect`),
    not a 3-manifold. The realisation Z/3 → π_1(M) → L(3,1) is
    frame-borne (graph N_DirichletWeld / N360), witness, not proved
    here.

    The identifications are forced inside the kernel by the listed
    theorems (`no_separate_uniqueness_patterns`,
    `unique_pattern_collapses_to_IsUniqueSolution`,
    `A0_excludes_all_alternative_assertions`) — but only for predicates
    that share the uniqueness-witness semantics, and only WHERE a unique
    fixed point exists. Existence is not substrate-internal
    (`a0_existence_not_substrate_internal`: not every `f` has one), so
    every A_0 statement is conditional on `h_exists`. The closure is the
    collapse of same-semantics coordinates onto one pattern; it is not a
    claim that no different structure can exist, nor that the pattern is
    instantiated unconditionally.

    The theorems compile this closure. Compilation result: each
    theorem typechecks against Lean's foundational primitives only
    (`#print axioms` empty). The structural articulation does not import
    an external evaluator (R2 absent), reify a pattern-bearing object
    (R1 absent), inject a scale (R3 absent), or attribute agency (R4
    absent). What the kernel checks is exactly that: the listed
    theorems hold using only the listed primitives. -/

end Core

-- Substrate audit: each theorem must depend only on Lean's foundational
-- primitives. "does not depend on any axioms" is the cleanest result.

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
