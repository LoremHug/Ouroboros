"""Parse THE_IMPEDANCE_MANIFOLD_v4.tex into sections, store as Section nodes,
link to Node entries via DESCRIBED_BY.

Run after migrate.py. Idempotent: drops Section/DESCRIBED_BY before refilling.
Heuristic-matches sections to Nodes by name, prints unmatched for review.
"""
from __future__ import annotations
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from scripts.db import connect  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
TEX = ROOT / "THE_IMPEDANCE_MANIFOLD_v4.tex"

SECTION_RE = re.compile(r"\\(chapter|section|subsection)\*?(?:\[[^\]]*\])?\{([^}]*)\}")
LABEL_RE = re.compile(r"\\label\{(sec:[^}]+|chap:[^}]+|ch:[^}]+|part:[^}]+)\}")

# Manual overrides — node_id → list of sec labels.
# Anything not listed falls back to heuristic (substring match).
MANUAL_MAP: dict[str, list[str]] = {
    # Reading Key and the step
    "DEF": ["part:step", "ch:one-step", "sec:a0-uniqueness"],
    "N_Invariants": ["ch:one-step", "ch:non-return", "ch:whole",
                     "ch:closure", "ch:same", "ch:bounded"],
    "N_ForcedId": ["sec:from-outside", "ch:one-step"],
    "N_NoSeparatePieces": ["sec:from-outside", "ch:closing"],
    "N_DistinctionAsCoordinate": ["sec:glossary", "ch:catalogue"],
    "N005": ["sec:a0-uniqueness"],
    "N007": ["ch:one-step"],
    "N315": ["sec:iso-action"],
    "N027": ["sec:fermat"],
    "N182": ["sec:iso-pi"],
    "N365": ["sec:taylor-relaxation"],
    "N150": ["sec:maxent"],
    "N_PhiAttractor": ["sec:fibonacci"],
    "N045": ["sec:fibonacci"],
    # Logic, mathematics, information
    "N_Logic": ["sec:logic-a0", "sec:a0-logic"],
    "N344": ["sec:a0-logic"],
    "N_TruthAsForcedClosure": ["sec:a0-logic"],
    "N_Math": ["sec:n301-math-language"],
    "N301": ["sec:n301-math-language"],
    "N004": ["sec:n301-math-language"],
    "N_Shannon": ["sec:wheeler"],
    "N003": ["sec:wheeler"],
    # A registration does not take itself back
    "N112": ["sec:registration-back"],
    "N310": ["sec:registration-back"],
    "N006": ["sec:arrow-of-time"],
    "N311": ["ch:non-return", "sec:noether"],
    "N_EnergyAsTransitionPotential": ["sec:first-second-law", "sec:noether"],
    "N361": ["sec:jarzynski"],
    "N362": ["sec:kms"],
    "N029": ["sec:tst"],
    "N_TransitionRateAsZthermFlow": ["sec:tst", "sec:dissipative"],
    "N074": ["sec:initial-conditions"],
    # Whole
    "N_ProbabilityAsGodelGap": ["sec:probability"],
    "N014": ["sec:probability"],
    "N061": ["sec:born"],
    "N057": ["sec:qm-physics"],
    "N103": ["sec:qm-physics"],
    "N070": ["sec:whole-registrations"],
    "N058": ["sec:entanglement"],
    "N059": ["sec:entanglement"],
    "N063": ["sec:ks-contextuality"],
    # The closure holds only its own readings
    "N110": ["sec:l31-minimality", "sec:z3-minimality"],
    "N370": ["sec:l31-minimality", "sec:z3-minimality"],
    "N245": ["sec:l31-minimality"],
    "N094": ["sec:l31-minimality"],
    "N123": ["sec:gen-derivation"],
    "N119": ["sec:gen-derivation"],
    "N218": ["sec:gen-derivation"],
    "N354": ["sec:gen-derivation"],
    "N276": ["sec:gen-derivation"],
    "N_ZGaugeDecomposition": ["sec:three-interactions"],
    "N175": ["sec:cp-violation"],
    "N275": ["sec:cp-violation"],
    "N259": ["sec:baryogenesis-dissolution"],
    "N178": ["sec:strong-cp"],
    "N364": ["sec:two-z3"],
    "N351": ["sec:two-z3"],
    "N231": ["sec:proton-stability-open"],
    "N179": ["sec:fermion-statistics"],
    # The same wherever read
    "N051": ["sec:a0-symmetry"],
    "N010": ["sec:a0-symmetry"],
    "N038b": ["sec:weber-fechner"],
    "N043": ["sec:benford"],
    "N_ScaleInvarianceAsNoSeparatePiecesOnScale": ["sec:weber-fechner"],
    "N_LorentzInvarianceForced": ["sec:lorentz"],
    "N087": ["sec:gravity"],
    "N078": ["sec:einstein"],
    "N197": ["sec:graviton", "sec:cosmology"],
    "N088": ["sec:cosmology"],
    # Bounded
    "N011": ["sec:bounded"],
    # The classical words
    "N000": ["ch:catalogue"],
    "N001": ["ch:catalogue"],
    "N_Ontology": ["ch:catalogue"],
    "N_MapTerritoryObserverIdentity": ["ch:catalogue"],
    "N_TopologyProcessIdentity": ["ch:catalogue"],
}


def _slugify(s: str) -> str:
    """Convert a title to a slug suitable for an auto-label."""
    s = s.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s)
    s = s.strip("-")
    return s[:60]


def parse_tex_sections(tex: str, include_unlabeled: bool = True) -> list[dict]:
    """Walk text, emit sections {label, title, kind, body, auto_label}.

    If include_unlabeled=True, sections without an explicit \\label{} get a
    synthetic label "auto:<kind>-<slug>" and auto_label=True. This makes
    every section's body searchable via the Section table, even if no Node
    is linked to it yet.
    """
    lines = tex.splitlines()
    n = len(lines)
    sections: list[dict] = []

    markers = []
    for i, line in enumerate(lines):
        for m in SECTION_RE.finditer(line):
            kind, title = m.group(1), m.group(2).strip()
            # All labels on the heading line and the next three lines; the
            # first is the section's label, the rest are its aliases.
            found: list[str] = []
            for j in range(i, min(i + 4, n)):
                if j > i and SECTION_RE.search(lines[j]):
                    break
                found += LABEL_RE.findall(lines[j])
            label = found[0] if found else None
            markers.append((i, kind, title, label, found[1:]))

    seen_labels: set[str] = set()
    for idx, (start, kind, title, label, aliases) in enumerate(markers):
        end = markers[idx + 1][0] if idx + 1 < len(markers) else n
        body_lines = lines[start + 1:end]
        body = "\n".join(body_lines).strip()
        body = clean_latex(body)
        clean_title = clean_latex_inline(title)
        auto = False
        if not label:
            if not include_unlabeled:
                continue
            base = f"auto:{kind}-{_slugify(clean_title)}"
            label = base
            suffix = 2
            while label in seen_labels:
                label = f"{base}-{suffix}"
                suffix += 1
            auto = True
        seen_labels.add(label)
        sections.append({
            "label": label,
            "title": clean_title,
            "kind": kind,
            "body": body[:8000],
            "auto_label": auto,
            "aliases": aliases,
        })
    return sections


_RE_LABEL = re.compile(r"\\label\{[^}]+\}")
_RE_TEXTBF = re.compile(r"\\textbf\{([^}]*)\}")
_RE_TEXTIT = re.compile(r"\\textit\{([^}]*)\}")
_RE_EMPH = re.compile(r"\\emph\{([^}]*)\}")
_RE_TEXORPDFSTRING = re.compile(r"\\texorpdfstring\{([^}]*)\}\{[^}]*\}")
_RE_BOX_BEGIN = re.compile(r"\\begin\{[a-zA-Z]+\}(\[[^\]]*\])?")
_RE_BOX_END = re.compile(r"\\end\{[a-zA-Z]+\}")
_RE_TILDE = re.compile(r"~")
_RE_DASH = re.compile(r"---")
_RE_DOUBLE_QUOTE = re.compile(r"``|''")


def clean_latex_inline(s: str) -> str:
    s = _RE_TEXORPDFSTRING.sub(r"\1", s)
    s = _RE_TEXTBF.sub(r"\1", s)
    s = _RE_TEXTIT.sub(r"\1", s)
    s = _RE_EMPH.sub(r"\1", s)
    s = _RE_LABEL.sub("", s)
    s = _RE_TILDE.sub(" ", s)
    s = _RE_DASH.sub("—", s)
    s = _RE_DOUBLE_QUOTE.sub('"', s)
    return s.strip()


def clean_latex(s: str) -> str:
    s = clean_latex_inline(s)
    s = _RE_BOX_BEGIN.sub("", s)
    s = _RE_BOX_END.sub("", s)
    # Collapse runs of blank lines
    s = re.sub(r"\n{3,}", "\n\n", s)
    return s.strip()


def heuristic_match(node_id: str, sections: list[dict]) -> list[str]:
    """Fallback: substring match between node id and section label/title."""
    name = node_id.replace("N_", "").lower()
    if not name or name in {"def"}:
        return []
    matches: list[str] = []
    # Strip common short suffixes that confuse matches
    candidates = {name, name.replace("engagement", ""), name.replace("predictionerror", "")}
    for sec in sections:
        if not sec["label"]:
            continue
        label_clean = sec["label"].replace("sec:", "").replace("-", "").lower()
        title_clean = sec["title"].lower().replace(" ", "").replace("-", "")
        for cand in candidates:
            if len(cand) >= 4 and (cand in label_clean or cand in title_clean):
                matches.append(sec["label"])
                break
    return matches


def bootstrap_section_schema(conn) -> None:
    """Idempotent: drop Section table + DESCRIBED_BY rel and recreate."""
    # Kuzu syntax: drop with cascade, but simpler — try to drop, ignore if missing
    for stmt in [
        "DROP TABLE DESCRIBED_BY",
        "DROP TABLE Section",
    ]:
        try:
            conn.execute(stmt)
        except Exception:
            pass
    conn.execute("""
        CREATE NODE TABLE Section(
            label STRING PRIMARY KEY,
            title STRING,
            kind STRING,
            body STRING,
            auto_label BOOLEAN
        )
    """)
    conn.execute("""
        CREATE REL TABLE DESCRIBED_BY(
            FROM Node TO Section
        )
    """)


def main() -> None:
    if not TEX.exists():
        print(f"error: {TEX} not found")
        sys.exit(1)

    text = TEX.read_text(encoding="utf-8", errors="replace")
    sections = parse_tex_sections(text, include_unlabeled=True)
    auto_count = sum(1 for s in sections if s.get("auto_label"))
    print(f"parsed {len(sections)} sections from .tex ({auto_count} with auto-labels)")

    # Dedup by label: keep the longest body
    by_label: dict[str, dict] = {}
    for s in sections:
        prev = by_label.get(s["label"])
        if prev is None or len(s["body"]) > len(prev["body"]):
            by_label[s["label"]] = s
    sections = list(by_label.values())
    print(f"unique by label: {len(sections)}")

    db, conn = connect()
    bootstrap_section_schema(conn)

    # Insert all sections
    for s in sections:
        conn.execute(
            """
            CREATE (s:Section {
                label: $lbl, title: $ttl, kind: $k, body: $body,
                auto_label: $auto
            })
            """,
            {"lbl": s["label"], "ttl": s["title"], "k": s["kind"],
             "body": s["body"], "auto": bool(s.get("auto_label"))},
        )
    print(f"inserted {len(sections)} Section rows")

    # Build mapping
    sec_labels = {s["label"] for s in sections}
    alias_of = {a: s["label"] for s in sections for a in s.get("aliases", [])}
    res = conn.execute("MATCH (n:Node) RETURN n.id")
    node_ids: list[str] = []
    while res.has_next():
        node_ids.append(res.get_next()[0])

    linked = 0
    unmatched: list[str] = []
    for nid in node_ids:
        labels = MANUAL_MAP.get(nid, [])
        if not labels:
            labels = heuristic_match(nid, sections)
        # Resolve aliases, filter to existing labels, drop repeats
        labels = list(dict.fromkeys(alias_of.get(l, l) for l in labels))
        labels = [l for l in labels if l in sec_labels]
        if not labels:
            unmatched.append(nid)
            continue
        for lbl in labels:
            conn.execute(
                """
                MATCH (n:Node {id: $nid}), (s:Section {label: $lbl})
                CREATE (n)-[:DESCRIBED_BY]->(s)
                """,
                {"nid": nid, "lbl": lbl},
            )
            linked += 1

    print(f"linked {linked} Node→Section relationships")
    print(f"unmatched nodes ({len(unmatched)}): {', '.join(unmatched[:30])}{'…' if len(unmatched) > 30 else ''}")


if __name__ == "__main__":
    main()
