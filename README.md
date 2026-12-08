# tmd — a terminal markdown viewer that cleans up as it renders

Markdown is supposed to be readable as plain text, and usually it is. The
exception is markdown written by LLMs and by people in a hurry: table columns
that don't line up, lists numbered `1. 1. 1.`, paragraphs hard-wrapped at odd
widths. `tmd` displays markdown in the terminal in the most cleaned-up form the
terminal allows, and it scrolls wide tables **sideways** instead of wrapping
them into something unreadable again.

It is a single Python file with no required dependencies, so it is easy to drop
onto any machine you ssh into.

![A wide markdown table: unreadable with cat, then aligned and scrolled sideways in tmd, then fitted to the screen with w](docs/demo.gif)

> **Personal tool, shared as-is.** I wrote this for my own use and am sharing it
> in case it is useful to someone else. There is no promise of support,
> maintenance, or responses to issues. MIT licensed; fork freely.

## What it looks like

LLM-style markdown:

```markdown
## Deployment checklist

| Service | Owner | Status | p99 latency |
|---|---|---|---|
| auth-gateway | identity | healthy | 88ms |
| billing-ledger | payments | degraded | 1200ms |
| search | discovery | healthy | 30ms |

1. Freeze the **release branch**
1. Run `make test` on CI
1. Tag the release
```

What `tmd` shows (colors and bold omitted here):

```text
Deployment checklist
────────────────────

┌────────────────┬───────────┬──────────┬─────────────┐
│ Service        │ Owner     │ Status   │ p99 latency │
├────────────────┼───────────┼──────────┼─────────────┤
│ auth-gateway   │ identity  │ healthy  │        88ms │
│ billing-ledger │ payments  │ degraded │      1200ms │
│ search         │ discovery │ healthy  │        30ms │
└────────────────┴───────────┴──────────┴─────────────┘

1. Freeze the release branch
2. Run make test on CI
3. Tag the release
```

A table wider than the terminal (80 columns here), scrolled right with `l`.
The first column stays frozen; `‹` and `›` mark content hidden off-screen, and
the status bar shows the horizontal position:

```text
A very wide table
─────────────────

┌────‹────────┬─────────────┬─────────────┬───────────────┬────────────────────›
│ ID ‹tatus   │ Latency p50 │ Latency p99 │ Owner         │ Description        ›
├────‹────────┼─────────────┼─────────────┼───────────────┼────────────────────›
│  1 ‹ealthy  │        12ms │        88ms │ identity-team │ Handles OAuth token›
│  2 ‹egraded │        40ms │      1200ms │ payments      │ Double-entry ledger›
│  3 ‹ealthy  │         5ms │        30ms │ discovery     │ Consumes the change›
└────‹────────┴─────────────┴─────────────┴───────────────┴────────────────────›

Misnumbered lists
 sample.md  39-53/142 37%  ◀▶ h/l col 40/148                     ? help  q quit
```

Or press `w` to fit the table to the screen instead, wrapping text inside the
cells. Each column first gets room for its longest word, and the remaining space
goes to the columns with the most text (`docs/backups.md` at 80 columns):

```text
┌───────────┬──────────┬───────┬────────────┬───────────┬──────────────────────┐
│ Tool      │ Language │ Dedup │ Encryption │ Remote    │ Notes                │
│           │          │       │            │ targets   │                      │
├───────────┼──────────┼───────┼────────────┼───────────┼──────────────────────┤
│ restic    │ Go       │ yes   │ always on  │ S3, B2,   │ Single static        │
│           │          │       │            │ SFTP,     │ binary; snapshots    │
│           │          │       │            │ REST,     │ are easy to browse   │
│           │          │       │            │ rclone    │ and mount with FUSE  │
├───────────┼──────────┼───────┼────────────┼───────────┼──────────────────────┤
│ borg      │ Python/C │ yes   │ optional   │ SSH only  │ Very fast and space  │
│           │          │       │            │ (borg     │ efficient; remote    │
│           │          │       │            │ serve)    │ repositories need    │
│           │          │       │            │           │ borg on the server   │
├───────────┼──────────┼───────┼────────────┼───────────┼──────────────────────┤
│ rsnapshot │ Perl     │ hard  │ none       │ SSH via   │ Simple and           │
│           │          │ links │            │ rsync     │ transparent; every   │
│           │          │       │            │           │ snapshot is a plain  │
│           │          │       │            │           │ directory you can cp │
│           │          │       │            │           │ from                 │
├───────────┼──────────┼───────┼────────────┼───────────┼──────────────────────┤
│ duplicity │ Python   │ no    │ GPG        │ S3, SFTP, │ Full plus            │
│           │          │       │            │ WebDAV,   │ incremental chains;  │
│           │          │       │            │ many more │ restoring an old     │
│           │          │       │            │           │ file can be slow     │
└───────────┴──────────┴───────┴────────────┴───────────┴──────────────────────┘
```

Scrolling keeps every row on one line, which is easier for comparing across a
row; fitting shows the whole table at once. `w` switches between them at any
time, and `-t` starts in fit mode.

`sample.md` in this repository is a deliberately messy document that exercises
most features: `tmd sample.md`.

## Install

Requires Python 3.7+ (developed on 3.12). Nothing else is required.

```sh
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/sirrommit/tmd/main/tmd -o ~/.local/bin/tmd
chmod +x ~/.local/bin/tmd
```

Or clone the repository and symlink `tmd` onto your `PATH`. Because it is one
file, `scp tmd remote:~/.local/bin/` works too.

Optional, used automatically when installed:

- **[Pygments](https://pygments.org/)** — better syntax highlighting for code
  blocks (see below).
- **[wcwidth](https://pypi.org/project/wcwidth/)** — more accurate widths for
  emoji and other unusual characters.

## Usage

```sh
tmd README.md            # view a file
cat notes.md | tmd       # read from stdin
tmd -c notes.md          # print the cleaned-up rendering instead of paging
tmd -c notes.md > out.txt   # piped output has no color unless --color=always
```

Short documents that fit on the screen are printed directly, like `git` does
with `less -F`; use `-p` to always open the pager.

| Option | Effect |
|---|---|
| `-c`, `--cat` | Print the rendering; no pager |
| `-p`, `--pager` | Always use the pager, even for short documents |
| `-w N`, `--width N` | Maximum width for reflowed text (tables and code may be wider) |
| `-t`, `--wrap-tables` | Start with tables fitted to the screen instead of scrolling |
| `--no-freeze` | Don't freeze the first table column while scrolling |
| `-U`, `--no-urls` | Show only link text, not the URL after it |
| `-a`, `--ascii` | ASCII borders and bullets, for terminals without line-drawing characters |
| `--syntax auto\|builtin\|off` | Code highlighting engine (default `auto`) |
| `--color auto\|always\|never` | Color in printed/piped output |

### Keys in the pager

| Keys | Action |
|---|---|
| `j` `k` `↓` `↑` `Enter` | Scroll one line |
| `Space` `f` `PgDn` / `b` `PgUp` | Scroll one page |
| `d` / `u` | Scroll half a page |
| `g` `Home` / `G` `End` | Top / bottom |
| `]` / `[` | Next / previous heading |
| `l` `→` / `h` `←` | Scroll wide content right / left by 8 columns |
| `L` `>` / `H` `<` | Scroll right / left by half a screen |
| `0` `^` / `$` | Left edge / right edge |
| `/` | Search (regular expression; case-sensitive only if the pattern has a capital) |
| `n` / `N` | Next / previous match; `Esc` clears highlighting |
| `w` | Toggle tables between horizontal scrolling and fit-to-screen |
| `F` | Toggle the frozen first column |
| `U` | Toggle showing link URLs |
| `s` | Toggle syntax highlighting |
| `r` | Reload the file (handy while someone is editing it) |
| `?` | Help |
| `q` | Quit |

### Default options: `TMD_OPTS`

Put flags you always want in the `TMD_OPTS` environment variable:

```sh
export TMD_OPTS="-U --width 100"
```

They are applied before the command-line flags, so a flag given on the command
line wins for options that take a value (`--syntax`, `--width`, `--color`).
On/off flags such as `-U` can't be undone from the command line, but each has a
key in the pager.

## Syntax highlighting

Only code blocks that name their language (` ```python `, ` ```sh `, …) are
highlighted. An untagged block is shown in a single color, because guessing
the language wrong looks worse than not highlighting at all.

- **With Pygments installed**, `tmd` uses its lexer for the named language
  (several hundred languages). Pygments is already present on many machines,
  since tools like `rich`, `ipython`, and `sphinx` depend on it; otherwise
  `pip install --user pygments`.
- **Without Pygments** (or for a language Pygments doesn't know), a small
  built-in highlighter is used. It doesn't know any single language in detail;
  it picks the comment style from the language family (`#`, `//` and `/* */`,
  or `--` for SQL-like languages) and highlights strings, numbers, a shared list
  of common keywords and types, and any word followed by `(` as a function call.
  It also colors `diff` blocks. It is occasionally wrong; the cost of being
  wrong is a misplaced color, never changed text.

Both use the terminal's basic 8 colors, so they look the same over ssh in any
terminal. `--syntax=builtin` forces the built-in highlighter (to preview what a
machine without Pygments will show), `--syntax=off` or `s` turns highlighting
off, and the help screen (`?`) shows which engine is active.

## What it cleans up

- **Tables** are re-aligned with box-drawing borders. Rows with missing cells
  are padded and rows with extra cells keep them (rather than silently dropping
  data). `<br>` in a cell becomes a line break inside the cell. Columns whose
  cells are all numbers are right-aligned. Header alignment markers (`:---:`)
  are honored. Pipes inside `` `code` `` in a cell don't split the cell.
- **Wide tables and code blocks** never wrap. They scroll horizontally while the
  surrounding text stays put; tables that fit don't move at all. Alternatively,
  `w` fits tables to the screen by wrapping text inside cells: each column first
  gets room for its longest word, then the remaining space goes to the columns
  with the most text.
- **Ordered lists** are renumbered sequentially from their first number, and the
  numbers are right-aligned so `9.` and `10.` line up. Nested lists get
  distinct bullets. Task lists show `[ ]` / `[x]`.
- **Paragraphs** are reflowed to the terminal width (or `--width`). Hard line
  breaks (two trailing spaces, a trailing `\`, or `<br>`) are kept.
- **Inline markup** is rendered rather than shown: bold, italic, `code`,
  strikethrough, links (text underlined, URL after it), images (`[image: alt]`),
  HTML entities, backslash escapes, and simple inline HTML (`<b>`, `<code>`,
  `<kbd>`, …).
- **Headings** are styled, with an underline for levels 1 and 2. Both `#` and
  underlined (`===` / `---`) headings are supported.
- **Blockquotes** get a bar, including GitHub's `> [!NOTE]` / `[!WARNING]`
  alert style.
- **Hidden:** HTML comments, and reference-link definitions (`[id]: url`)
  since their URLs are shown inline where the link is used. YAML front matter
  is shown as a labeled block.

## How it works

`tmd` has three stages, all in the one file:

1. **Block parser.** A line-based parser close to CommonMark/GitHub-flavored
   markdown, but deliberately lenient about common mistakes. For example, a
   nested list indented 2 spaces under `1.` is treated as nested (CommonMark
   would start a new list), a table may follow a paragraph without a blank line,
   and mixing `-` and `*` bullets doesn't split a list.
2. **Renderer.** Turns blocks into lines of styled text segments for the
   current width, wrapping prose and laying out tables. Each line remembers
   whether it may scroll horizontally, how wide its block is, and how wide its
   frozen first column is. Character widths account for double-width CJK text
   and emoji.
3. **Output.** In a terminal, a `curses` pager draws those lines and handles
   scrolling, search, and resizing (it re-renders for the new width and keeps
   your place). When the output is piped or `-c` is given, the same lines are
   printed with ANSI colors or as plain text.

## Limitations

- No mouse-wheel scrolling: capturing the mouse would stop you from selecting
  text with it, which matters over ssh.
- Links aren't clickable; the URL is shown in parentheses after the link text.
- In fit-to-screen table mode, a word longer than its column is split
  mid-word.
- Emoji widths depend on the terminal and font. `tmd` follows what modern
  terminals do, but an older terminal can be off by a column on emoji-heavy
  tables.
- Not a complete CommonMark implementation. Rare constructs (e.g. link
  reference definitions spanning lines, nested HTML blocks) are approximated.

## Re-recording the demo

`docs/record-demo.sh` regenerates `docs/demo.gif`. It drives a scripted
session through tmux, records it with [asciinema](https://asciinema.org) 3.x,
and converts it with [agg](https://github.com/asciinema/agg); all three must be
on your `PATH`.

## License

[MIT](LICENSE). Shared as-is, without warranty or support.
