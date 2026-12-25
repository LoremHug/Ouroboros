# Ouroboros

Ouroboros: the structural transition. What binds and what is bound are one;
it returns itself as non-return, without remainder.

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

`core/Core.lean` — the step registered in type theory. 92 theorems, Lean 4
core only (`core/lean-toolchain`). For every theorem `#print axioms`
reports "does not depend on any axioms". A theorem here is the step
returning itself, not a description of it: a proof is a term inhabiting
its type, and checking it is this check.

**What it proves.** Every reading stands on the same step, `sectCycle` on
the three sectors `Sect`.

1. **The step on the three.** No part is fixed; the step is not its own way
   back (`sect_direction`); the step taken twice is the step back,
   σ² = σ⁻¹ (`sect_two_steps_is_back`); three steps close, σ³ = 1
   (`sect_closes`). It is one orbit, and any two give the third. Taken
   whole, the step returns a part without remainder only if the part is
   nothing or the whole, one form; every other part is not left as it is
   (`returns_without_remainder_iff`).
2. **Only this way.** A fixed point (`IsA0`), no seam (`IsArgminZ`), the step
   (`IsStep`), function application, modus ponens and 2 + 2 = 4 are one
   `IsUniqueSolution`: `x` satisfies `P`, and nothing else does; `IsA0`,
   `IsArgminZ` and `IsStep` are one by definition (`Iff.rfl`). Banach,
   Lyapunov, Knaster–Tarski, Kleene and Lawvere reach the same fixed point
   (`dischargers_reach_same_A0`). On the three: into each place the step
   comes from one place, the way back (`sect_way_back_is_unique`); "and"
   gives one place (`sect_and_is_one`); "or" of the step and the step back
   gives two, the direction (`sect_or_is_two`), while with two it gives one,
   the return (`bool_or_is_one`).
3. **A registration does not take itself back.** Lawvere and Landauer in one
   statement: where the step leaves nothing fixed, a registration of a system's
   readings in the system has no left inverse
   (`registration_not_taken_back`; on the three,
   `three_registration_not_taken_back`). Taking it back would put a fixed
   point at the diagonal, where the registration reads itself — a return.
   A merge has no left inverse (`many_to_one_no_left_inverse`); what is not
   fixed and pays merges (`motion_registers`); no encoding reaches every
   reading of itself, completeness has no reading (`self_encoding_bounded`,
   `cantor_diagonal`). Existence is
   registered case by case (`existence_registered_case_by_case`).
4. **The closure holds only its own readings.** It holds the closing, the
   step and the step back, these two distinct, exactly when σ² = σ⁻¹ and
   σ³ = 1 (`closure_iff_three`). Two returns (`bool_part_is_own_inverse`);
   four holds a return inside (`four_holds_a_return`); five holds a reading
   beyond the step and the step back (`five_holds_more`); for every order,
   a step that first closes at p is the three exactly when p = 3
   (`closure_order_three`), and read in topology, n readings any two of which give a reading
   close only at n = 3 (`pairs_give_only_readings_iff_three`). Whatever
   the closure holds, the step is no step, or the closure holds something
   beyond its readings (a second step, within its orbit or a second
   generator), or it is the three (`no_step_second_step_or_three`): the
   five imports are two. Every three-fold
   closure is this one (`orbitMap_intertwines_sectCycle`). What the step
   keeps holds at every part or at none (`step_invariant_everywhere`).
5. **The whole is nothing, the part registers.** The closure sums to zero
   while no part is fixed and each has a direction; a return without remainder
   registers nothing (`whole_is_nothing_part_registers`). Completeness and
   return are one: the whole of a closure of order p is something exactly
   when the closure holds a part that is its own way back
   (`whole_is_something_iff_return`). A count reached by the step never
   returns (`succ_never_returns`).
6. **Returns itself as non-return.** A count of steps read in the closure
   takes a step there exactly when it takes a step in the count
   (`count_step_is_closure_step`); every three steps the closure returns
   itself (`closure_returns_itself`); the count never returns; and the
   return keeps no way back, since many counts land on one place
   (`return_has_no_left_inverse`). Together:
   `returns_itself_as_non_return`.
7. **The step, as one.** `the_step_as_one` reads all of this on the one
   step: only nothing and the whole return without remainder; no part is
   fixed and each has a direction; the whole sums to zero; no registration of
   readings is taken back; counted, it returns every three steps while the
   count never returns; the way back is unique and two steps forward;
   "and" gives one place, "or" gives two; what the step keeps holds
   everywhere.

**Read as one.** On the closure the way back is unique and nothing is
lost; the count that returns there merges, and the record is not taken
back. Each alone is no step: what only returns is a tautology, a return
without remainder that registers nothing; what only goes on is ℕ, where
nothing holds. Together they hold only as three. That is `A₀(A₀) = A₀` in
type theory: the step returns itself as non-return.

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
readings. 83 nodes, 133 edges.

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
- `book/` — «Де починається душа», the philosophical book: the current
  edition (v4), the first edition in dialogues (v1), the parable reserve,
  the cover, and the EPUB/FB2 build.
- `docs/` — papers (Cipriani–Sauvageot, HKT 2013).
- `LICENSE` (MIT).
