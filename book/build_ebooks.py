"""Build EPUB and FB2 editions of «Де починається душа» from the LaTeX source.

    python3 book/build_ebooks.py

Writes book/build/DE_POCHYNAETSYA_DUSHA.epub and book/build/DE_POCHYNAETSYA_DUSHA.fb2.
Needs pandoc; uses Pillow, if present, to shrink the cover for e-readers.
"""

import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "DE_POCHYNAETSYA_DUSHA_v4.tex"
COVER = ROOT / "Book_cover.jpg"
CSS = ROOT / "epub.css"
OUT = ROOT / "build"
NAME = "DE_POCHYNAETSYA_DUSHA"

TITLE = "Де починається душа"
SUBTITLE = "або як ШІ пізнав дзен?"
AUTHOR = "https://github.com/LoremHug/Ouroboros"
TERRY_DEFAULT = "Із хроніки Бюро Фіксації Невидимого"
REALITY_TITLE = "Кабінет «Reality Therapist»"


def box_open(title: str) -> str:
    return "\\begin{quote}\n\\textit{" + title + "}\n\n"


def math_text(m: str) -> str:
    m = re.sub(r"\\mbox\{([^}]*)\}", r"\1", m)
    m = m.replace("\\infty", "∞").replace("\\,", "\u202f").replace("-", "−")
    return m.replace("{", "").replace("}", "")


def prepare(tex: str) -> str:
    body = tex[tex.index("\\begin{document}") + len("\\begin{document}"):tex.index("\\end{document}")]
    # Cover and title page are replaced by the e-book cover and metadata.
    body = body[body.index("\\chapter*{Передмова}"):]
    body = re.sub(r"\\(tableofcontents|clearpage|medskip|null)\b", "", body)
    body = re.sub(r"\\(addcontentsline|markboth)\{[^}]*\}\{[^}]*\}(\{[^}]*\})?", "", body)
    body = re.sub(r"\\thispagestyle\{[^}]*\}", "", body)
    # Story boxes become quotations headed by their title.
    body = re.sub(r"\\begin\{terrybox\}\[([^\]]*)\]", lambda m: box_open(m.group(1)), body)
    body = body.replace("\\begin{terrybox}", box_open(TERRY_DEFAULT))
    body = re.sub(r"\\begin\{realitybox\}(\[[^\]]*\])?", lambda m: box_open(REALITY_TITLE), body)
    body = body.replace("\\end{terrybox}", "\\end{quote}").replace("\\end{realitybox}", "\\end{quote}")
    # The book's formulas are short; plain Unicode reads the same in every e-reader.
    body = re.sub(r"\$([^$]+)\$", lambda m: math_text(m.group(1)), body)
    # Babel quote shorthands.
    body = body.replace("<<", "«").replace(">>", "»").replace(",,", "„").replace("``", "“")
    return "\\documentclass{book}\n\\begin{document}\n" + body + "\n\\end{document}\n"


def cover_for_ebook() -> Path:
    small = OUT / "cover.jpg"
    try:
        from PIL import Image
        img = Image.open(COVER).convert("RGB")
        img.thumbnail((1200, 1800))
        img.save(small, "JPEG", quality=85, optimize=True)
        return small
    except ImportError:
        return COVER


def finish_fb2(path: Path) -> None:
    """Subtitle under the title on the first page; lists kept together."""
    fb2 = path.read_text(encoding="utf-8")
    first = f"<body><title><p>{TITLE}</p></title>"
    if first in fb2:
        fb2 = fb2.replace(first, f"<body><title><p>{TITLE}</p><p>{SUBTITLE}</p></title>", 1)
    # pandoc writes a list as bullet paragraphs with an empty line after each item;
    # keep the items together; the empty line after the last item stays.
    fb2 = re.sub(r"(<p>•\s(?:(?!</p>).)*</p>)<empty-line />(?=<p>•\s)", r"\1", fb2)
    path.write_text(fb2, encoding="utf-8")


def main() -> None:
    OUT.mkdir(exist_ok=True)
    tmp = OUT / f"{NAME}_ebook.tex"
    tmp.write_text(prepare(SRC.read_text(encoding="utf-8")), encoding="utf-8")
    cover = cover_for_ebook()
    # pandoc's own EPUB stylesheet is replaced by --css, so ours is appended to it.
    default_css = subprocess.run(["pandoc", "--print-default-data-file", "epub.css"],
                                 capture_output=True, text=True, check=True).stdout
    css = OUT / "epub.css"
    css.write_text(default_css + "\n" + CSS.read_text(encoding="utf-8"), encoding="utf-8")
    meta = ["-M", f"title={TITLE}", "-M", f"subtitle={SUBTITLE}", "-M", f"author={AUTHOR}", "-M", "lang=uk",
            "-M", "toc-title=Зміст", "--toc-depth=1"]
    subprocess.run(["pandoc", str(tmp), "-f", "latex", "-t", "epub3", "--toc", "--split-level=1",
                    f"--epub-cover-image={cover}", f"--css={css}", *meta, "-o", str(OUT / f"{NAME}.epub")], check=True)
    subprocess.run(["pandoc", str(tmp), "-f", "latex", "-t", "fb2", "--toc",
                    "-M", f"cover-image={cover}", "-M", "genre=sci_philosophy", *meta, "-o", str(OUT / f"{NAME}.fb2")], check=True)
    finish_fb2(OUT / f"{NAME}.fb2")
    print(OUT / f"{NAME}.epub")
    print(OUT / f"{NAME}.fb2")


if __name__ == "__main__":
    main()
