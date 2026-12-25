# Де починається душа

A short philosophical book in Ukrainian: the same structural transition as
the treatise, read in images and questions, each chapter followed by a
parable.

- `DE_POCHYNAETSYA_DUSHA_v4.tex` — the current edition.
- `DE_POCHYNAETSYA_DUSHA_v1.tex` — the first edition, in dialogues.
- `DE_POCHYNAETSYA_DUSHA_parables_reserve.tex` — parables and a chapter
  kept out of the book, with notes on why.
- `Book_cover.png` — the cover.
- `build_ebooks.py`, `epub.css` — the EPUB and FB2 build.

## Building

PDF, from this folder (run twice for the contents and the cover):

    pdflatex DE_POCHYNAETSYA_DUSHA_v4.tex
    pdflatex DE_POCHYNAETSYA_DUSHA_v4.tex

EPUB and FB2, from the repository root (needs pandoc; Pillow shrinks the
cover):

    python3 book/build_ebooks.py

The files are written to `book/build/`, which is not tracked.
