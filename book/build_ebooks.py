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
ANNOTATION = ROOT / "annotation.tex"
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


def plain(latex: str) -> str:
    """LaTeX paragraphs of the annotation as plain text."""
    t = latex.replace("~---", " —").replace("---", "—").replace("<<", "«").replace(">>", "»")
    return t.replace("~", " ").strip()


def prepare(tex: str, annotation: str = "") -> str:
    body = tex[tex.index("\\begin{document}") + len("\\begin{document}"):tex.index("\\end{document}")]
    # Cover and title page are replaced by the e-book cover and metadata.
    body = body[body.index("\\chapter*{Передмова}"):]
    if annotation:
        # The annotation stands on its own page before the preface, as on the back of the title page.
        body = "\\begin{annotation}\n" + annotation + "\n\\end{annotation}\n\n" + body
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


def finish_fb2(path: Path, annotation: str) -> None:
    """Annotation in the description; subtitle under the title on the first page; lists kept together."""
    from xml.sax.saxutils import escape
    fb2 = path.read_text(encoding="utf-8")
    paras = "".join(f"<p>{escape(p.strip())}</p>" for p in annotation.split("\n\n") if p.strip())
    fb2 = fb2.replace(f"<book-title>{TITLE}</book-title>",
                      f"<book-title>{TITLE}</book-title><annotation>{paras}</annotation>", 1)
    first = f"<body><title><p>{TITLE}</p></title>"
    if first in fb2:
        fb2 = fb2.replace(first, f"<body><title><p>{TITLE}</p><p>{SUBTITLE}</p></title>", 1)
    # pandoc writes a list as bullet paragraphs with an empty line after each item;
    # keep the items together; the empty line after the last item stays.
    fb2 = re.sub(r"(<p>•\s(?:(?!</p>).)*</p>)<empty-line />(?=<p>•\s)", r"\1", fb2)
    path.write_text(fb2, encoding="utf-8")


def finish_epub(path: Path) -> None:
    """pandoc heads the page before the first chapter with the book title and lists it in the
    contents; the annotation page needs neither."""
    import zipfile
    tmp = path.with_suffix(".tmp")
    with zipfile.ZipFile(path) as src, zipfile.ZipFile(tmp, "w") as dst:
        for item in src.infolist():
            data = src.read(item.filename)
            if item.filename.endswith("text/ch001.xhtml"):
                data = re.sub(rb"<h1[^>]*>.*?</h1>\s*", b"", data, count=1, flags=re.S)
            elif item.filename.endswith("nav.xhtml"):
                data = re.sub(rb'<li id="toc-li-1"><a href="text/ch001.xhtml">.*?</a></li>', b"", data, count=1, flags=re.S)
            elif item.filename.endswith("content.opf"):
                # annotation right after the title page, then the contents
                nav = re.search(rb'\s*<itemref idref="nav"\s*/>', data)
                if nav:
                    data = data.replace(nav.group(0), b"", 1)
                    data = re.sub(rb'(<itemref idref="ch001_xhtml"\s*/>)', lambda m: m.group(1) + nav.group(0), data, count=1)
            elif item.filename.endswith("toc.ncx"):
                data = re.sub(rb'<navPoint id="navPoint-1">.*?</navPoint>\s*', b"", data, count=1, flags=re.S)
            mode = zipfile.ZIP_STORED if item.filename == "mimetype" else zipfile.ZIP_DEFLATED
            dst.writestr(item, data, compress_type=mode)
    tmp.replace(path)


def main() -> None:
    OUT.mkdir(exist_ok=True)
    source = SRC.read_text(encoding="utf-8")
    annotation = ANNOTATION.read_text(encoding="utf-8").strip()
    # The EPUB carries the annotation as a page after the title; the FB2 keeps it in its description.
    tex_epub = OUT / f"{NAME}_epub.tex"
    tex_epub.write_text(prepare(source, annotation), encoding="utf-8")
    tex_fb2 = OUT / f"{NAME}_fb2.tex"
    tex_fb2.write_text(prepare(source), encoding="utf-8")
    cover = cover_for_ebook()
    # pandoc's own EPUB stylesheet is replaced by --css, so ours is appended to it.
    default_css = subprocess.run(["pandoc", "--print-default-data-file", "epub.css"],
                                 capture_output=True, text=True, check=True).stdout
    css = OUT / "epub.css"
    css.write_text(default_css + "\n" + CSS.read_text(encoding="utf-8"), encoding="utf-8")
    meta = ["-M", f"title={TITLE}", "-M", f"subtitle={SUBTITLE}", "-M", f"author={AUTHOR}", "-M", "lang=uk",
            "-M", "toc-title=Зміст", "--toc-depth=1"]
    subprocess.run(["pandoc", str(tex_epub), "-f", "latex", "-t", "epub3", "--toc", "--split-level=1",
                    f"--epub-cover-image={cover}", f"--css={css}", "-M", f"description={plain(annotation)}", *meta, "-o", str(OUT / f"{NAME}.epub")], check=True)
    subprocess.run(["pandoc", str(tex_fb2), "-f", "latex", "-t", "fb2", "--toc",
                    "-M", f"cover-image={cover}", "-M", "genre=sci_philosophy", *meta, "-o", str(OUT / f"{NAME}.fb2")], check=True)
    finish_epub(OUT / f"{NAME}.epub")
    finish_fb2(OUT / f"{NAME}.fb2", plain(annotation))
    print(OUT / f"{NAME}.epub")
    print(OUT / f"{NAME}.fb2")


if __name__ == "__main__":
    main()
