"""Build manifold_graph.txt from THE_IMPEDANCE_MANIFOLD_v4.tex.

The graph is the treatise registered as a graph: one node per section of
the treatise (and per word of the catalogue), the readings of the step as
hubs, the step itself as DEF. A node's CLAIM is its section's text, its
OTHERWISE is the section's "Could it be otherwise?" line, and its
edges are the reading it belongs to and the sections it reads with
(its \\ref links). Run, then the usual pipeline:

    python3 -m scripts.build_graph_from_tex
    python3 -m scripts.migrate && python3 -m scripts.enrich_from_tex \\
      && python3 -m scripts.generate_minmap && python3 -m scripts.generate_map
"""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEX = ROOT / "THE_IMPEDANCE_MANIFOLD_v4.tex"
OUT = ROOT / "manifold_graph.txt"

# ── ids ──────────────────────────────────────────────────────────────────────
# Section label → node id. Existing ids are kept where one node is one section.
SECTION_ID: dict[str, str] = {
    "sec:from-outside": "N_ForcedId",
    "part:step": "N_Invariants",
    # the step is one
    "ch:one-step": "N_StepIsOne",
    "sec:a0-uniqueness": "N005",
    "sec:a0-logic": "N_Logic",
    "sec:maxent": "N150",
    "sec:iso-action": "N315",
    "sec:iso-dirac": "N365",
    # a registration does not take itself back
    "ch:non-return": "N_NonReturn",
    "sec:registration-back": "N310",
    "auto:in-inference-direction": "N344",
    "sec:arrow-of-time": "N006",
    "sec:first-second-law": "N_EnergyAsTransitionPotential",
    "sec:jarzynski": "N361",
    "sec:kms": "N362",
    "sec:dissipative": "N029",
    "sec:initial-conditions": "N074",
    # whole
    "ch:whole": "N_Whole",
    "sec:wheeler": "N_Shannon",
    "sec:probability": "N_ProbabilityAsGodelGap",
    "sec:quanta": "N_Quanta",
    "sec:whole-registrations": "N070",
    "sec:born": "N061",
    "sec:entanglement": "N058",
    "sec:heisenberg": "N_Uncertainty",
    "sec:ks-contextuality": "N063",
    "ch:unification": "N_QuantumClassical",
    # the closure holds only its own readings
    "ch:closure": "N_Closure",
    "sec:l31-minimality": "N370",
    "sec:z3-minimality": "N110",
    "sec:gen-derivation": "N123",
    "sec:three-interactions": "N_ZGaugeDecomposition",
    "sec:alpha": "N_Alpha",
    "sec:cp-violation": "N175",
    "sec:strong-cp": "N178",
    "sec:two-z3": "N364",
    "sec:fermion-statistics": "N179",
    # the same wherever read
    "ch:same": "N_Same",
    "sec:a0-symmetry": "N051",
    "sec:weber-fechner": "N038b",
    "sec:n301-math-language": "N_Math",
    "sec:lorentz": "N_LorentzInvarianceForced",
    "sec:noether": "N311",
    "sec:gravity": "N087",
    "sec:einstein": "N078",
    "sec:graviton": "N197",
    "sec:cosmology": "N088",
    # bounded
    "ch:bounded": "N011",
    "sec:bounded": "N112",
    "sec:black-holes": "N_Horizons",
    # the classical words
    "ch:catalogue": "N_Ontology",
    # closing note
    "ch:closing": "N_Closing",
    "auto:what-a-theory-of-everything-tries-to-unify": "N_UnifyWhat",
    "auto:what-is-being-unified": "N_UnifiedNeverApart",
    "auto:completeness-is-a-category-error": "N_CompletenessCategoryError",
    "auto:zero-the-whole-is-nothing-and-something-registers": "N_ZeroWhole",
    "auto:can-reality-read-itself-otherwise-than-as-l-3-1": "N_OnlyL31",
    "auto:why-the-invariants-turn-out-to-be-one": "N_NoSeparatePieces",
}

# Catalogue words with an existing id.
WORD_ID = {
    "Observer": "N001",
    "A model of reality": "N_MapTerritoryObserverIdentity",
}

# Layer of a node: which reading of the step it is.
CHAPTER_LAYER = {
    "ch:reading-key": "key",
    "ch:one-step": "one",
    "ch:non-return": "non_return",
    "ch:whole": "whole",
    "ch:closure": "closure",
    "ch:same": "same",
    "ch:bounded": "bounded",
    "ch:catalogue": "words",
    "ch:closing": "closing",
}

# Edge from a node to the reading it belongs to.
CHAPTER_EDGE = {
    "ch:one-step": "the_step_is_one",
    "ch:non-return": "a_registration_does_not_take_itself_back",
    "ch:whole": "the_step_is_whole",
    "ch:closure": "the_closure_holds_only_its_own_readings",
    "ch:same": "the_step_is_the_same_wherever_read",
    "ch:bounded": "what_closes_is_bounded",
    "ch:catalogue": "holds_as_a_reading",
    "ch:closing": "closing_reading",
}

# The six readings as hubs: the reading and why it cannot be otherwise, in the
# words of Part I ("Six readings, one step").
_EACH = " Each section of this chapter reads it at once in inference, number, information or physics."
HUB = {
    "ch:one-step": ("The step is one." + _EACH,
                    "It cannot be otherwise: a step that is not one is two."),
    "ch:non-return": ("A registration does not take itself back; Lawvere, Gödel and Landauer are "
                      "this one statement." + _EACH,
                      "It cannot be otherwise: a step that returns registers nothing."),
    "ch:whole": ("The step is whole." + _EACH,
                 "It cannot be otherwise: a step that divides is several steps."),
    "ch:closure": ("The closure holds nothing beyond its own readings — the closing, the step, and "
                   "the step the other way round: three, read in topology as L(3,1)." + _EACH,
                   "It cannot be otherwise: a closure holding more than its readings does not "
                   "close as one step."),
    "ch:same": ("The step is the same wherever it is read." + _EACH,
                "It cannot be otherwise: a step that differs somewhere is two steps."),
    "ch:bounded": ("What closes is bounded, and no registration contains itself." + _EACH,
                   "It cannot be otherwise: a registration that contains itself has no reading."),
    "ch:closing": ("The step read once more: what a theory of everything tries to unify, "
                   "completeness, L(3,1), and why the invariants turn out to be one.", ""),
}

HEAD_RE = re.compile(r"^\\(part|chapter|section)\*?\{(.*)\}\s*$")
LABEL_RE = re.compile(r"\\label\{([^}]+)\}")
REF_RE = re.compile(r"\\ref\{([^}]+)\}")
KERNEL_RE = re.compile(r"core/Core\.lean|three\\_from\\_closure|sect\\_step\\_ne\\_back")


# ── LaTeX → text ─────────────────────────────────────────────────────────────
def _braced(s: str, i: int) -> tuple[str, int]:
    """s[i] == '{'; return (inside, index after the matching '}')."""
    depth = 0
    for j in range(i, len(s)):
        if s[j] == "{":
            depth += 1
        elif s[j] == "}":
            depth -= 1
            if depth == 0:
                return s[i + 1:j], j + 1
    return s[i + 1:], len(s)


def _unwrap(s: str, cmd: str, fmt=lambda x: x) -> str:
    out, i, key = [], 0, "\\" + cmd + "{"
    while True:
        k = s.find(key, i)
        if k < 0:
            out.append(s[i:])
            return "".join(out)
        out.append(s[i:k])
        inner, j = _braced(s, k + len(key) - 1)
        out.append(fmt(inner))
        i = j


def _drop(s: str, cmd: str) -> str:
    return _unwrap(s, cmd, lambda x: "")


def make_text(titles: dict[str, str]):
    def ref_title(lab: str) -> str:
        return "“" + titles.get(lab, lab) + "”"

    def text(s: str) -> str:
        s = re.sub(r"(?<!\\)%.*", "", s)
        s = re.sub(r"\\begin\{tabular\}\{[^\n]*?\}\s*\n", "\n", s)
        s = re.sub(r"\\begin\{(itemize|enumerate|description|center|tcolorbox|notebox|axiombox|minipage)\}(\[[^\]]*\])?(\{[^}\n]*\})?", "\n", s)
        s = re.sub(r"\\addcontentsline\{[^}]*\}\{[^}]*\}\{[^}]*\}", "", s)
        s = re.sub(r"\\markboth\{[^}]*\}\{[^}]*\}", "", s)
        s = re.sub(r"\\u\{a\}", "ă", s)
        s = re.sub(r"Theorem~\\ref\{thm:L31-inevitable\}", "the theorem “The Step Closes as L(3,1)”", s)
        s = re.sub(r"\\subsection\*?\{([^}]*)\}", r"\n\n\1.\n\n", s)
        for c in ("noindent", "medskip", "smallskip", "bigskip", "clearpage", "centering",
                  "small", "footnotesize", "scriptsize", "normalsize", "toprule",
                  "midrule", "bottomrule", "par", "hfill", "newline", "phantomsection"):
            s = re.sub(r"\\" + c + r"(?![a-zA-Z])", "", s)
        s = re.sub(r"\\end\{[a-zA-Z*]+\}", "\n", s)
        s = re.sub(r"\\begin\{(theorem|lemma|proof|definition)\}(\[[^\]\n]*\])?", "\n", s)
        for c in ("headbadge", "label", "vspace", "phantomsection", "renewcommand"):
            s = _drop(s, c)
        s = re.sub(r"\\renewcommand\\arraystretch\{[^}]*\}", "", s)
        s = re.sub(r"\\badgeInvariant\{\}(\\enspace)?", "", s)
        s = s.replace("\\otherwise{}", "Could it be otherwise?")
        s = re.sub(r"(Chapter|Part|Step|Section)~\\ref\{([^}]+)\}", lambda m: ref_title(m.group(2)), s)
        s = re.sub(r"\\S\\ref\{([^}]+)\}", lambda m: ref_title(m.group(1)), s)
        s = re.sub(r"\\ref\{([^}]+)\}", lambda m: ref_title(m.group(1)), s)
        s = re.sub(r"\\hyperref\[[^\]]*\]", "", s)
        for c in ("textbf", "emph", "textit", "texttt", "text", "textsc", "mbox"):
            s = _unwrap(s, c)
        s = re.sub(r"\\item\[([^\]]*)\]", r"\n\1 ", s)
        s = re.sub(r"\\item\s*", "\n- ", s)
        for c in ("noindent", "medskip", "smallskip", "bigskip", "clearpage", "centering",
                  "small", "footnotesize", "scriptsize", "normalsize", "toprule",
                  "midrule", "bottomrule", "par", "hfill", "newline"):
            s = re.sub(r"\\" + c + r"\b", "", s)
        s = s.replace("\\\\", "\n").replace("&", " | ")
        s = re.sub(r"\\\"\{?([aouAOU])\}?", lambda m: {"a": "ä", "o": "ö", "u": "ü", "A": "Ä", "O": "Ö", "U": "Ü"}[m.group(1)], s)
        s = re.sub(r"\\'\{?([eE])\}?", lambda m: "é" if m.group(1) == "e" else "É", s)
        s = s.replace("---", "—").replace("--", "–").replace("``", "“").replace("''", "”")
        s = s.replace("~", " ").replace("\\,", " ").replace("\\ ", " ").replace("\\_", "_")
        s = s.replace("{}", "")
        paras = [re.sub(r"\s+", " ", p).strip() for p in re.split(r"\n\s*\n", s)]
        return "\n\n".join(p for p in paras if p)
    return text


def first_para(s: str) -> str:
    return s.split("\n\n")[0] if s else ""


# ── parse the treatise ───────────────────────────────────────────────────────
def slug(s: str) -> str:
    s = re.sub(r"\\[a-zA-Z]+", "", s).lower()
    return re.sub(r"[^a-z0-9]+", "-", s).strip("-")[:60]


def parse():
    lines = TEX.read_text(encoding="utf-8").splitlines()
    start = next(i for i, l in enumerate(lines) if l.startswith("\\chapter*{Reading Key}"))
    end = next(i for i, l in enumerate(lines) if l.startswith("\\end{document}"))
    secs: list[dict] = []
    pending: list[str] = []
    chapter = None
    for i in range(start, end):
        l = lines[i].strip()
        m = HEAD_RE.match(l)
        if m:
            kind, title = m.group(1), m.group(2)
            sec = {"kind": kind, "title": title, "labels": list(pending),
                   "body": [], "chapter": None}
            pending = []
            secs.append(sec)
            continue
        if l.startswith("\\phantomsection\\label") and i + 1 < end and HEAD_RE.match(lines[i + 1].strip()):
            pending += LABEL_RE.findall(l)
            continue
        if secs:
            if len(secs[-1]["body"]) < 3 and not secs[-1]["body"] or l.startswith("\\label"):
                secs[-1]["labels"] += LABEL_RE.findall(l)
            secs[-1]["body"].append(lines[i])
    for s in secs:
        s["labels"] = [x for x in s["labels"] if not x.startswith(("gl:", "thm:"))]
        if not s["labels"]:
            s["labels"] = ["auto:" + slug(s["title"])]
        s["label"] = s["labels"][0]
        if s["kind"] in ("chapter", "part"):
            chapter = s["label"] if s["kind"] == "chapter" else chapter
        s["chapter"] = chapter if s["kind"] == "section" else s["label"]
        s["raw"] = "\n".join(s["body"])
    return secs


def titles_and_aliases(secs: list[dict]) -> tuple[dict[str, str], dict[str, str]]:
    titles: dict[str, str] = {"thm:L31-inevitable": "The Step Closes as L(3,1)"}
    alias: dict[str, str] = {}
    for s in secs:
        clean = s["title"].replace("\\bar\\theta", "θ̄")
        clean = re.sub(r"\$|\\", "", clean).replace('"o', "ö")
        for lab in s["labels"]:
            titles[lab] = clean
            alias[lab] = s["label"]
    return titles, alias


def sections_for_db() -> list[dict]:
    """Sections of the treatise for the Section table (scripts/enrich_from_tex)."""
    secs = parse()
    titles, _ = titles_and_aliases(secs)
    text = make_text(titles)
    return [{"label": s["label"], "title": titles[s["label"]], "kind": s["kind"],
             "body": text(s["raw"])[:8000], "auto_label": s["label"].startswith("auto:"),
             "aliases": s["labels"][1:]} for s in secs]


def main() -> None:
    secs = parse()
    titles, alias = titles_and_aliases(secs)
    text = make_text(titles)

    nodes: list[dict] = []
    edges: list[tuple[str, str, str]] = []

    def nid_of(label: str) -> str | None:
        return SECTION_ID.get(alias.get(label, label))

    # the step and the kernel
    nodes.append({
        "id": "DEF", "title": "The Step ($A_0$)", "layer": "step",
        "claim": "The one transition: it does not return, and it cannot be otherwise. It returns "
                 "itself as non-return, $A_0(A_0) = A_0$: closure, payment, irreversibility and "
                 "information are this one transition. Every reading is a registration, and every "
                 "registration is the step.",
        "why": "", "content": "", "section": "part:step"})
    nodes.append({
        "id": "N_Kernel", "title": "The Kernel — the Step Registered in Type Theory", "layer": "step",
        "claim": "core/Core.lean is the step registered in type theory: IsStep = IsArgminZ = "
                 "IsUniqueSolution by Iff.rfl; the closure holds only its own readings "
                 "(three_from_closure: s(s x) = t x and s(s(s x)) = x); the step is not its own way "
                 "back (sect_step_ne_back); the whole is nothing and the part registers "
                 "(whole_is_nothing_part_registers); a registration is not taken back, Lawvere and Landauer "
                 "in one statement (registration_not_taken_back); the cycle and the record are one step, "
                 "returning itself as non-return (returns_itself_as_non_return); the_step_as_one reads "
                 "these on the one step. Every theorem depends on no axioms.",
        "why": "", "content": "", "section": ""})
    edges.append(("N_Kernel", "DEF", "the_step_registered_in_type_theory"))

    for s in secs:
        lab = s["label"]
        if lab in ("sec:glossary", "sec:classical-key", "ch:reading-key", "part:catalogue"):
            continue
        if s["kind"] == "section" and s["chapter"] == "ch:catalogue":
            continue  # words are parsed below
        nid = nid_of(lab)
        if nid is None:
            print("unmapped section:", lab, s["title"])
            continue
        raw = s["raw"]
        if lab == "part:step":
            raw = raw[raw.find("\\noindent\\textbf{Six readings, one step"):]
        parts = re.split(r"\\noindent\s*\\otherwise\{\}|(?<=\s)\\otherwise\{\}", raw, maxsplit=1)
        claim = text(parts[0])
        why = ("It cannot be otherwise" + text(parts[1]).split("It cannot be otherwise", 1)[-1]) if len(parts) > 1 else ""
        example = ""
        if "Example." in why:
            why, example = why.split("Example.", 1)
            example = "Example." + example
        layer = CHAPTER_LAYER.get(s["chapter"], "step") if lab != "sec:from-outside" else "key"
        if lab == "part:step":
            layer = "step"
        title = "Six Readings, One Step" if lab == "part:step" else titles[lab]
        claim_one = re.sub(r"\s*\n\s*", " ", claim)
        short = claim_one
        if len(short) > 990:
            cut = short[:990]
            short = cut[:max(cut.rfind(". "), cut.rfind(": ")) + 1] or cut
        if lab in HUB:
            short, why = HUB[lab]
            claim_one = short
        nodes.append({"id": nid, "title": title, "layer": layer,
                      "claim": short if short else title,
                      "why": re.sub(r"\s+", " ", why).strip(),
                      "content": (claim if short != claim_one else "") + ("\n\n" + example.strip() if example else ""),
                      "section": lab})
        # structural edges
        if s["kind"] == "section" and s["chapter"] in CHAPTER_EDGE:
            edges.append((nid, SECTION_ID[s["chapter"]], CHAPTER_EDGE[s["chapter"]]))
        if s["kind"] == "chapter" and lab in CHAPTER_EDGE:
            if lab in ("ch:catalogue", "ch:closing"):
                edges.append((nid, "DEF", "the_classical_words_hold_as_readings_of_the_step" if lab == "ch:catalogue" else "the_step_read_once_more"))
            else:
                edges.append((nid, "N_Invariants", "one_of_six_readings"))
                edges.append((nid, "DEF", "reading_of_the_step"))
        if lab == "part:step":
            edges.append((nid, "DEF", "six_readings_one_step"))
        if lab == "sec:from-outside":
            edges.append((nid, "DEF", "what_cannot_not_hold"))
        for r in REF_RE.findall(raw):
            t = nid_of(r)
            if t and t != nid:
                edges.append((nid, t, "read_with"))
        if KERNEL_RE.search(raw):
            edges.append((nid, "N_Kernel", "registered_in_the_kernel"))

    # catalogue words
    cat = next(s for s in secs if s["label"] == "ch:catalogue")
    word_secs = [s for s in secs if s["chapter"] == "ch:catalogue" and s["kind"] == "section"]
    word_ids: dict[str, str] = {}
    items: list[tuple[str, str, str]] = []
    for ws in word_secs:
        for m in re.finditer(r"\\item\[([^\]]+)\.\](.*?)(?=\\item\[|\\end\{description\})", ws["raw"], re.S):
            word, body = m.group(1).strip(), m.group(2)
            wid = WORD_ID.get(word) or "N_Word_" + re.sub(r"[^A-Za-z]", "", word.title())[:40]
            word_ids[word.split(";")[0].strip()] = wid
            items.append((word, wid, body))
    for word, wid, body in items:
        holds = re.search(r"\\emph\{Holds as:\}(.*?)\\emph\{As a thing:\}", body, re.S)
        thing = body.split("\\emph{As a thing:}", 1)[-1]
        nodes.append({"id": wid, "title": word, "layer": "words",
                      "claim": "Holds as: " + re.sub(r"\s+", " ", text(holds.group(1) if holds else body)),
                      "why": "As a thing: " + re.sub(r"\s+", " ", text(thing)),
                      "content": "", "section": "ch:catalogue"})
        edges.append((wid, "N_Ontology", "holds_as_a_reading"))
        for r in REF_RE.findall(body):
            t = nid_of(r)
            if t:
                edges.append((wid, t, "read_with"))
        for w in re.findall(r"\(\\emph\{([A-Za-z\s]+)\}\)", body):
            t = word_ids.get(re.sub(r"\s+", " ", w))
            if t and t != wid:
                edges.append((wid, t, "as_a_thing_rests_on"))

    # write
    seen = set()
    out = [
        "% ================================================================================",
        "% OUROBOROS GRAPH — generated from THE_IMPEDANCE_MANIFOLD_v4.tex",
        "% by scripts/build_graph_from_tex.py. Edit the treatise, then regenerate.",
        "% One node per section of the treatise and per word of the catalogue; the six",
        "% readings of the step are hubs; DEF is the step. Layers are the readings.",
        "% ================================================================================",
        "",
    ]
    ids = {n["id"] for n in nodes}
    for n in nodes:
        out.append(f"[{n['id']}] ({n['title']})")
        out.append(f"Layer: {n['layer']}")
        if n["section"]:
            out.append(f"Section: {n['section']}")
        out.append("CLAIM: " + n["claim"])
        if n["why"]:
            out.append("")
            out.append("OTHERWISE: " + n["why"])
        if n["content"].strip():
            out.append("")
            out.append(n["content"].strip())
        out.append("")
        for (a, b, l) in edges:
            if a == n["id"] and b in ids and (a, b, l) not in seen:
                seen.add((a, b, l))
                out.append(f"{a} --> {b} : {l}")
        out.append("")
    OUT.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"wrote {OUT.name}: {len(nodes)} nodes, {len(seen)} edges")


if __name__ == "__main__":
    main()
