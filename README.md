# Ouroboros

<p align="center">
  <img src="core/visual/kernel.svg" alt="The kernel" width="480">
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

`core/Core.lean` — the step registered in type theory. 84 theorems, Lean 4
core only (`core/lean-toolchain`). For every theorem `#print axioms`
reports "does not depend on any axioms".

- `IsA0`, `IsArgminZ`, `IsStep` — one shape, `IsUniqueSolution`, by
  `Iff.rfl`.
- `three_from_closure` — a closure that holds the closing, the step and the
  step the other way round closes in three; `Sect` carries it, and
  `sect_two_steps_is_back` gives σ² = σ⁻¹. `bool_no_three_period` — the
  three-fold closure needs three states.
- `lawvere_fixed_point`, `cantor_diagonal`, `self_encoding_bounded` — a
  self-encoding onto all of itself and a map with no fixed point exclude
  each other.
- `many_to_one_no_left_inverse`, `motion_registers` — what moves registers,
  and the record is many-to-one.
- `modus_ponens_is_unique_solution`, `law_of_non_contradiction`,
  `two_plus_two_is_argminZ` — logic and arithmetic in the one shape.
- `dischargers_reach_same_A0` — Banach, Lyapunov, Knaster–Tarski, Kleene and
  Lawvere reach one fixed point.
- `whole_is_nothing_part_registers`, `succ_never_returns` — the closure sums
  to zero while each part moves and has a direction; a return without
  remainder registers nothing; a number reached by the step never returns.
- `four_holds_a_return`, `five_holds_more`, `sect_one_orbit`,
  `any_two_give_the_third`, `in_part_is_no_invariant` — four and five hold
  more than the step's readings; the three-fold closure is one orbit, and
  any two of its three give the third; what holds in part is no invariant.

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
readings. 83 nodes, 127 edges.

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
