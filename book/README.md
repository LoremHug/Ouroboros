# Де починається душа

A short philosophical book in Ukrainian: the same structural transition as
the treatise, read in images and questions, each chapter followed by a
parable.

## Анотація

> Пан Закладка взяв із полиці тонку книжку про все на світі: фізику, час, нейромережі й Бога. Погортав — кожна глава закінчується запитанням. «А, риторичний прийом», — усміхнувся він. Зручна прикраса: кивнув, оцінив іронію і читай далі.

> За годину він усе ще стояв посеред крамниці з насупленими бровами й гукнув книгаря:

> — Вона бракована! Жодної відповіді, самі риторичні запитання!

> Книгар глянув на його побілілі від напруги пальці:

> — Так вони й не риторичні. І книжка ця — не про щось там у світі. Вона про те, як ти її просто зараз читаєш.

## Files

- `DE_POCHYNAETSYA_DUSHA_v4.tex` — the current edition.
- `DE_POCHYNAETSYA_DUSHA_v1.tex` — the first edition, in dialogues.
- `DE_POCHYNAETSYA_DUSHA_parables_reserve.tex` — parables and a chapter
  kept out of the book, with notes on why.
- `Book_cover.jpg` — the cover.
- `annotation.tex` — the annotation: the back of the title page in the PDF, a page after the
  title and the description in the EPUB, the annotation in the FB2.
- `build_ebooks.py`, `epub.css` — the EPUB and FB2 build.

## Building

PDF, from this folder (run twice for the contents and the cover):

    pdflatex DE_POCHYNAETSYA_DUSHA_v4.tex
    pdflatex DE_POCHYNAETSYA_DUSHA_v4.tex

EPUB and FB2, from the repository root (needs pandoc; Pillow shrinks the
cover):

    python3 book/build_ebooks.py

The files are written to `book/build/`, which is not tracked.
