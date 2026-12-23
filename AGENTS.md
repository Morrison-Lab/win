<!-- ai-config:begin (managed by Morrison-Lab/ai-config scripts/wire-repo-config.py) -->
## Cross-project agent rules (ai-config)

This repository follows the maintainer's cross-project agent rules in
[Morrison-Lab/ai-config](https://github.com/Morrison-Lab/ai-config).
If your harness has not already loaded them (Claude Code loads them through
the ai-config plugin), read
[AGENTS.md](https://github.com/Morrison-Lab/ai-config/blob/main/AGENTS.md)
before starting work, and follow it alongside this file.
This file's own instructions add to those rules, and win only where they are
more specific.

Also follow [*Principles of Scientific Computing*](https://morrison-lab.github.io/psc/)
(source: <https://github.com/Morrison-Lab/psc>) for code and, for prose,
[*Principles of Scientific Writing*](https://morrison-lab.github.io/psw/)
(source: <https://github.com/Morrison-Lab/psw>).
<!-- ai-config:end -->

## `win`'s own conventions

Read [.github/copilot-instructions.md](.github/copilot-instructions.md)
before working here: it holds what is specific to `win`
(setup, output formats, checks to run before committing, and how the notes are written).

## Settled decisions

Do not reopen these without Ezra.
Each links to where it was decided.

- **Paraphrase, not transcription** (2026-12-18, [#142](https://github.com/Morrison-Lab/win/issues/142)).
  The book is "All rights reserved",
  and this site is public,
  so the notes never carry the book's text, figures or tables
  beyond a short attributed quotation.
  The goal is coverage instead:
  every definition, result and worked example in the book gets a counterpart in our own words and notation,
  cited to the page ([#152](https://github.com/Morrison-Lab/win/issues/152), replacing [#29](https://github.com/Morrison-Lab/win/issues/29)).
- **Name** (2026-12-18, Ezra, [#39](https://github.com/Morrison-Lab/win/issues/39)).
  Keep the title "What If? - Lecture Notes" and the `win` repository;
  a repository rename would break the Pages address,
  which GitHub does not redirect.
- **Relation to `cie`** (2026-12-18, [#142](https://github.com/Morrison-Lab/win/issues/142)).
  `win` stays a companion to this one book,
  and [Morrison-Lab/cie](https://github.com/Morrison-Lab/cie) links to `win` for the book's arguments.
- **Shared causal definitions** (2026-12-22, Ezra, [cie#113](https://github.com/Morrison-Lab/cie/issues/113)).
  `win`, `cie`, and [Morrison-Lab/rme](https://github.com/Morrison-Lab/rme) each keep their own copy
  of a definition they share, and each copy links to its counterparts in a `.notes` div.
  Where two copies differ in meaning, the note says how.
  This replaces the earlier rule that a shared definition lives in one site and is linked from the other.
