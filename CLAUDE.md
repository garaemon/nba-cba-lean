# NBA CBA in Lean

This project formalizes the July 2023 NBA Collective Bargaining Agreement
(CBA) in Lean 4 to find contradictions, gaps, and ambiguities.

## Sources

- `nba_cba.pdf` is the authoritative text. The repository does not include
  it; download the July 2023 CBA PDF from <https://nbpa.com/cba> and place
  it at the repository root.
- `docs/nba_cba.md` is the Markdown conversion. The repository does not
  include it either; generate it with `scripts/convert_cba_to_markdown.py`.
  Tables in it can be broken; check numbers against the PDF.

## Layout

- `NbaCba/Core.lean` holds the shared vocabulary (`Dollars`, `Ratio`,
  `SalaryCapYear`, `TeamId`, ...). Change it only in a dedicated commit.
- `NbaCba/ArticleXX/*.lean` formalizes one article. Name modules by topic,
  such as `NbaCba/ArticleII/MinimumSalary.lean`.
- `docs/findings/*.md` records findings, one file per area.

## Formalization rules

- Cite the source above every definition, such as `-- Art. I §1(yy)`.
- Model the text literally first. Do not silently fix the text while
  modeling it; record any fix as a finding.
- Use only Lean core (no Mathlib). Prove arithmetic with `omega`, `decide`,
  and `simp`.
- State each suspected contradiction or gap as a Lean `theorem` or `example`
  that demonstrates it, such as a concrete counterexample.

## Findings format

Each finding in `docs/findings/*.md` has:

- A title and a kind: contradiction, gap, ambiguity, or inconsistency.
- The quoted CBA text with article and section references.
- The Lean theorem name that demonstrates it.
- A short explanation of why it matters.

## Commands

- `lake build` builds everything.
- `lake env lean NbaCba/ArticleII/MinimumSalary.lean` checks one file.
- `uv run --no-project --with pytest pytest -q scripts` tests the converter.
