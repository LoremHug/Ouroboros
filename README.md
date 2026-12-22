# Ouroboros

<p align="center">
  <img src="core/visual/kernel.svg" alt="The three-fold closure" width="480">
</p>

**One step that cannot be read otherwise.** Logic, mathematics and physics
are one transition, the step, read without units and with them. This
repository registers it four ways: a treatise, a kernel in Lean, a graph,
and a check.

---

## The step

The step is the one transition. It returns itself as non-return:
`A₀(A₀) = A₀`. It is read six ways:

1. It is one.
2. A registration does not take itself back. Lawvere, Gödel and Landauer
   are this one statement, read in category theory, in arithmetic and in
   physics.
3. It is whole.
4. Its closure holds only its own readings: the closing, the step, and the
   step the other way round, these two distinct. That is three, read in
   topology as L(3,1) = S³/ℤ₃.
5. It is the same wherever it is read.
6. What closes is bounded.

To hold and to be real are one. A datum is where the transition could not
fall otherwise. Registration and what it registers are one; completeness
and nothing are one form; time, registration, cost and a debt being paid
are one non-return.

---

## The treatise

`THE_IMPEDANCE_MANIFOLD_v4.tex` — *The Impedance Manifold: One Step That
Cannot Be Read Otherwise.*

- **Questions** — the questions a reader answers from what they register.
- **Reading Key** — what cannot not hold, and the words of the treatise.
- **Part I, The Step** — the six readings, each read at once in inference,
  number, information and physics. Under each reading stands *Could it be
  otherwise?*: the alternative read as a form, and what it would have to
  bring in — a position to the side, a separate piece, a free number, a
  return, or completeness.
- **Part II, The Classical Words** — each classical word with what it holds
  as, and the form it would need as the name of a thing.
- **Closing Note** — what a theory of everything sets out to unify;
  completeness and nothing as one form; L(3,1) as the one reading; the
  invariants as one.

Build:

```bash
pdflatex -interaction=nonstopmode THE_IMPEDANCE_MANIFOLD_v4.tex
pdflatex -interaction=nonstopmode THE_IMPEDANCE_MANIFOLD_v4.tex
```

---

## The kernel

`core/Core.lean` — the step registered in type theory. 89 theorems, Lean 4
core only (`core/lean-toolchain`). For every theorem `#print axioms`
reports "does not depend on any axioms".

**What it proves.**

1. **One shape.** A fixed point (`IsA0`), no seam (`IsArgminZ`), the step
   (`IsStep`), function application, modus ponens and 2 + 2 = 4 are one
   `IsUniqueSolution`: `x` satisfies `P`, and nothing else does. Logic,
   arithmetic and dynamics are written in one form; `IsA0`, `IsArgminZ` and
   `IsStep` are one by definition (`Iff.rfl`).
2. **What moves is not taken back.** A step that moves and descends a
   well-founded measure is many-to-one and has no left inverse
   (`motion_registers`, `many_to_one_no_left_inverse`). Irreversibility is
   the conclusion.
3. **No complete self-description.** A self-encoding onto all of itself and
   a map with no fixed point exclude each other (`lawvere_fixed_point`,
   `cantor_diagonal`, `self_encoding_bounded`). Existence of a step is
   registered case by case: `id` on `Bool` has two fixed points
   (`a0_existence_not_substrate_internal`).
4. **The fixed-point theorems are one.** Banach, Lyapunov, Knaster–Tarski,
   Kleene and Lawvere reach the same fixed point
   (`dischargers_reach_same_A0`).
5. **The closure of one step is three.** A closure that holds only the
   closing, the step and the step back closes in three
   (`three_from_closure`). Two returns (`bool_part_is_own_inverse`); four
   holds a return inside (`four_holds_a_return`); five holds a reading beyond
   the step and the step back (`five_holds_more`). On the three σ² = σ⁻¹
   (`sect_two_steps_is_back`), it is one orbit (`sect_one_orbit`), and any
   two give the third (`any_two_give_the_third`).
6. **The whole is zero, the part registers.** On ℤ₃ the whole closure sums
   to zero while each part moves and has a direction; a return without
   remainder registers nothing (`whole_is_nothing_part_registers`). A number
   reached by the step from zero never returns (`succ_never_returns`).
7. **Returns itself as non-return.** The cycle on the three and the
   many-to-one record are one step. A count of steps read in the closure
   takes a step there exactly when it takes a step in the count
   (`count_step_is_closure_step`); every three steps the closure returns
   itself (`closure_returns_itself`); the count never returns; and the
   return keeps no way back, since many counts land on one place
   (`return_has_no_left_inverse`). The way back on the closure is two steps
   forward. Together: `returns_itself_as_non_return`.
8. **Tautology and invariant.** The slots of a tautology constrain nothing;
   the slots of a transition constrain it (`tautology_unconstrained`). An
   invariant holds nowhere in part (`in_part_is_no_invariant`); where
   uniqueness holds, there is no alternative
   (`A0_excludes_all_alternative_assertions`).

**Read as one.** Two movements hold the whole file. *Returns itself*: the
fixed point, uniqueness, the closure σ³ = 1. *Does not return*: many-to-one,
no left inverse, the successor without a cycle, Lawvere. Each alone is no
step: what only returns is a tautology, a return without remainder that
registers nothing; what only goes on is ℕ, where nothing holds. The file
shows where both stand together: the three — a closure (σ³ = 1, the whole
sums to zero) in which every part moves and has a direction (σ ≠ σ⁻¹).
The other forms give a return (two) or more than the step (four, five).
That is `A₀(A₀) = A₀` in type theory, proved as one statement
(`returns_itself_as_non_return`): the step returns itself as
non-return. The whole is zero, the part registers, and together they hold
only as three.

**Where the physics is.** The kernel is the step read without units;
physics is the same step read with units; L(3,1) is it read in topology,
and in the kernel the three is ℤ₃ on `Sect`.

Build and check:

```bash
cd core && lake env lean Core.lean
```

`core/compiled/` holds the compiled kernel; `core/visual/` holds renderings
of it.

---

## The graph

The graph is the treatise registered as a graph, generated from the
treatise by `scripts/build_graph_from_tex.py`. One node per section and per
word of the catalogue; the six readings are hubs, `DEF` is the step, and
the kernel is a node of its own. Each node carries its section's text
(CLAIM) and its *Could it be otherwise?* line (OTHERWISE). Layers are the
readings. 85 nodes, 135 edges.

- `manifold_graph.txt` — the generated graph
- `graph.min.txt` — the whole graph in one pass
- `web/index.html` — the map
- `manifold.kuzu` — the database
- `additions.yaml` — nodes and edges added by hand
- `mcp_server/` — tools over the database, registered in `.mcp.json`

Build:

```bash
python3 -m scripts.build_graph_from_tex
python3 -m scripts.migrate
python3 -m scripts.enrich_from_tex
python3 -m scripts.generate_minmap
python3 -m scripts.generate_map
```

`scripts/README.md` describes each script and tool.

---

## CLAUDE.md

The check before every conclusion and every commit, in Ukrainian. Three
questions: am I looking at L(3,1) as an object, from the side? Which
reading of the structural transition is this? Could it be otherwise, and
what would have to be brought in to reject it? With them, the questions
for when the reading sticks: form and content, registration and what is
registered, registration and incompleteness, and the words that read one
transition.

---

## Reading

Start with the Questions. Answer each from what you register; the reading
closes where the answers close.

---

## Other files

- `A0_SEED.md`, `A0_POYASNENNYA.md`, `A0_SOUND_EXPANSION.md` — earlier
  working texts: the seed, the explanation (in Ukrainian), sound
  coordinates.
- `MUSIC_AS_A0_DOMAIN.md`, `MUSIC_ALGORITHMS.md`,
  `MUSIC_ALGORITHMS v2.0.md`, `FRACTAL_MUSIC_PRINCIPLES.md` — music:
  engagement architecture and its algorithms.
- `TRACK_ARCHITECT_SPEC.md`, `TRACK_SPEC_NEON_BOUNDARY.md`,
  `TRACK_SPEC_RETURNING_THROUGH_LIGHT.md` — track specifications and the
  Track Architect application.
- `DE_POCHYNAETSYA_DUSHA_v1.tex` — a book in dialogues.
- `docs/` — papers (Cipriani–Sauvageot, HKT 2013).
- `Book_cover.png`, `LICENSE` (MIT).
