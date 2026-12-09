# NBA CBA in Lean

A Lean 4 formalization of the July 2023 NBA Collective Bargaining Agreement
(CBA), built to find contradictions, gaps, and drafting errors in the text.
The NBPA publishes the CBA at <https://nbpa.com/cba>.

See [`CLAUDE.md`](CLAUDE.md) for the layout and conventions. Each area records its
findings in [`docs/findings/`](docs/findings).

## Scope

The formalization covers these parts of the CBA:

| Area | CBA sections | Lean modules | Findings file |
| --- | --- | --- | --- |
| Free agent classes | Art. I §1, Art. XI §1 | [`ArticleI/FreeAgent`](NbaCba/ArticleI/FreeAgent.lean) | [`free-agency.md`](docs/findings/free-agency.md) |
| Minimum and maximum salary | Art. II §6-7, Exhibit C | [`ArticleII/*`](NbaCba/ArticleII) | [`salary-limits.md`](docs/findings/salary-limits.md) |
| Cap, tax, and apron levels | Art. VII §2, §5 | [`ArticleVII/CapLevels`](NbaCba/ArticleVII/CapLevels.lean), [`Tax`](NbaCba/ArticleVII/Tax.lean), [`ContractStructure`](NbaCba/ArticleVII/ContractStructure.lean) | [`cap-levels.md`](docs/findings/cap-levels.md) |
| Exceptions and trades | Art. VII §2(e), §6, §8 | [`ArticleVII/Aprons`](NbaCba/ArticleVII/Aprons.lean), [`Exceptions`](NbaCba/ArticleVII/Exceptions.lean), [`TradeRules`](NbaCba/ArticleVII/TradeRules.lean) | [`exceptions-and-trades.md`](docs/findings/exceptions-and-trades.md) |
| Salary and Team Salary | Art. VII §3-4 | [`ArticleVII/Salary`](NbaCba/ArticleVII/Salary.lean), [`TeamSalary`](NbaCba/ArticleVII/TeamSalary.lean) | [`salary-determination.md`](docs/findings/salary-determination.md) |
| Rookie Scale | Art. VIII, Exhibit B | [`ArticleVIII/RookieScale`](NbaCba/ArticleVIII/RookieScale.lean) | [`rookie-scale.md`](docs/findings/rookie-scale.md) |
| Restricted free agency | Art. XI §4-5 | [`ArticleXI/*`](NbaCba/ArticleXI) | [`restricted-free-agency.md`](docs/findings/restricted-free-agency.md) |
| Cross-module checks | Art. VII §2, §6 | [`CrossChecks/*`](NbaCba/CrossChecks) | [`cross-checks.md`](docs/findings/cross-checks.md) |

## Method

The project found and checked the findings in three steps:

1. Separate agents formalized each area in Lean and recorded findings.
   Each finding names a Lean theorem that demonstrates it, usually a concrete
   counterexample checked by `decide`.
2. Independent reviewers checked each finding against the CBA text and tried
   to refute it. The reviewers did not see each other's verdicts.
   - The first 38 findings had two reviews: [`verification.md`](docs/findings/verification.md) and
     [`review-fable-a.md`](docs/findings/review-fable-a.md).
   - The later 34 findings had one review: [`review-fable-b.md`](docs/findings/review-fable-b.md).
3. Each review gave one of three verdicts:
   - **Confirmed:** the text has the defect.
   - **Plausible:** the defect rests on a contested reading, or the finding
     overstates its effect.
   - **Refuted:** the finding is wrong, or another clause resolves it.

   The Fable reviews also rated the severity of each defect:
   - **Substantive:** the defect changes money, eligibility, or permission in
     a realistic case.
   - **Editorial:** a typo, a wrong cross-reference, or wording whose meaning
     is obvious.
   - **Theoretical:** the defect needs unrealistic inputs.

For findings with two reviews, this README treats a finding as follows:

- **Confirmed:** both reviews confirmed it.
- **Refuted:** both reviews refuted it.
- **Disputed:** the reviews disagreed. They disagreed on 12 findings, and
  always by one step: confirmed versus plausible, or plausible versus
  refuted.

A Lean theorem shows the consequence of a reading. It does not prove that the
CBA must be read that way. The reviews judge the reading.

## Results

The 72 findings came out as follows:

| Findings | Reviews | Confirmed | Plausible or disputed | Refuted |
| --- | --- | --- | --- | --- |
| First 38 | 2 | 9 | 20 | 9 |
| Later 34 | 1 | 14 | 17 | 3 |
| Total 72 | | 23 | 37 | 12 |

### Drafting errors

The text has these errors, and the PDF confirms each of them. Each error has
an obvious intended meaning:

| Location | Error | Finding |
| --- | --- | --- |
| Art. VII §5(c)(4)(ii) | The clause cites "this Section 5(e)(4)(ii)", but §5 has only (a)-(c). | [cap-levels 9](docs/findings/cap-levels.md) |
| Art. VII §4(g)(1) | The rescission sentence cites "this Section 6(g)" (the Room Mid-Level exception) instead of §4(g). | [TS-6](docs/findings/salary-determination.md) |
| Art. XI §5(d)(ii) | The Arenas provision cites Art. VII §5(b)(1) (the Unlikely Bonus cap) instead of §5(a)(1) (annual raises). | [RFA 10](docs/findings/restricted-free-agency.md) |
| Art. VII §6(e)(5) | The clause overrides §6(e)(3) where §6(e)(4) is meant. | [RFA 10](docs/findings/restricted-free-agency.md) |
| Art. VII §5(a)(3)(i)(B), §5(a)(4)(i)(B) | Clause (B) measures Extension raises from the first year of the whole Contract, while clause (A) uses the first year of the extended term. | [cap-levels 8](docs/findings/cap-levels.md) |
| Art. VII §3(b)(3)(i) | The rule allocates a signing bonus "in equal parts" and "in proportion" in the same sentence. | [SAL-2](docs/findings/salary-determination.md) |
| Art. I §1(jjj) | The definition of Rookie Scale Contract includes Art. VIII §2(b) Contracts, which break the §1 term and 120% limit. | [RS-1](docs/findings/rookie-scale.md) |
| Exhibit B | The table has no fourth-Season Rookie Scale Amount, though Art. VIII §1(c)(i) and Art. XI §1(e)(ii) rely on one. | [RS-4](docs/findings/rookie-scale.md) |
| Exhibit B | The heading says "($000'S)", but the table prints whole dollars. | [RS-5](docs/findings/rookie-scale.md) |
| Art. I §1(t), §1(yy) | Every Qualifying Veteran Free Agent also meets the Early Qualifying definition. | [free-agency 1](docs/findings/free-agency.md) |
| Art. VII §6(j)(3) | The cushion reduction can never apply to the Expanded Traded Player Exception. | [exceptions-and-trades 3](docs/findings/exceptions-and-trades.md) |
| Art. VII §2(e)(5), Example 2 | The example names Team A where it means Team B. | [exceptions-and-trades 7](docs/findings/exceptions-and-trades.md) |
| Art. VII §2(a)(4), example | The example drops the word "million". | [cap-levels notes](docs/findings/cap-levels.md) |

### Substantive confirmed defects

These defects change amounts in realistic cases. The amounts are small:

- **No rounding rule for the yearly Minimum Annual Salary Scale.**
  - Art. I §1(jj) has no rounding rule, unlike Art. III §2(a)(ii).
  - The difference is tens of dollars per year, and it compounds.
  - Finding: [MIN-3](docs/findings/salary-limits.md).
- **No day-count rule for prorated minimums.**
  - Art. I §1(kk)(ii) does not say whether the signing day counts.
  - Art. II §9(e) and §11 do say so for their contracts.
  - Finding: [MIN-4](docs/findings/salary-limits.md).
- **No rounding rule for the Salary Cap, Tax Level, and Apron Levels.**
  - Art. VII §2 states none. The worked examples round to different units.
  - Finding: [cap-levels 3](docs/findings/cap-levels.md).
- **A three-part amount is compared with one dollar figure.**
  - Art. XI §1(e) compares Salary, Likely Bonuses, and Unlikely Bonuses with
    one amount, and never says how.
  - The Qualifying Offer amount depends on the reading.
  - Finding: [RFA 1](docs/findings/restricted-free-agency.md). Only one review covered it.

### Disputed or plausible defects worth attention

These findings depend on a contested reading but have realistic effects:

- **Which Salary Cap an Expansion Team uses.**
  - Art. VII §2(g) cuts an Expansion Team's cap to 66-2/3% or 80% of the
    league cap.
  - The text does not say whether maximum salaries and exceptions use the cut
    cap.
  - Finding: [X-3](docs/findings/cross-checks.md).
- **Which year's minimum sets a cap hold.**
  - The Art. VII §4(d)(4) threshold could use last Season's minimum or this
    Season's.
  - A $2.0M player gets a $3.8M hold under one reading and $2.1M under the
    other.
  - Finding: [TS-1](docs/findings/salary-determination.md).
- **Team-performance bonuses after a trade.**
  - Art. VII §3(d)(1) does not say which Team's record classifies the bonus.
  - Finding: [SAL-5](docs/findings/salary-determination.md).
- **Two ways to parse the trade bonus limit.**
  - The Art. II §7(f)(ii) limit for a Designated Veteran Player parses two
    ways.
  - One review confirmed this, and the other rated it plausible.
  - Finding: [MAX-4](docs/findings/salary-limits.md).
- **Signing bonuses and Row I.**
  - A sign-and-trade signing bonus may or may not count as Row I cash.
  - The answer decides whether a Second Apron hard cap applies.
  - Finding: [exceptions-and-trades 6](docs/findings/exceptions-and-trades.md).
- **A declined option bars restricted free agency for good.**
  - The Art. XI §4(b) exclusion for a declined Rookie Scale option has no time
    limit.
  - Finding: [RFA 3](docs/findings/restricted-free-agency.md).
- **The Arenas provision covers only some players.**
  - It covers players with one or two Years of Service.
  - Players with three Years of Service can receive Offer Sheets that an
    over-cap team cannot match.
  - Finding: [RFA 9](docs/findings/restricted-free-agency.md).

### Theoretical confirmed defects

These defects are real but need unusual inputs:

- [MIN-2](docs/findings/salary-limits.md): a blank Exhibit C cell after a lost Year of Service.
- [SAL-1](docs/findings/salary-determination.md): an unallocated signing bonus when only post-ETO years are protected.
- [TS-5](docs/findings/salary-determination.md): a cap hold that returns before it is excluded.
- [RS-3](docs/findings/rookie-scale.md): the fourth forfeited pick to remove from the scale.
- [RS-6](docs/findings/rookie-scale.md): no scale past pick 30 after expansion.
- [RFA 8](docs/findings/restricted-free-agency.md): a one-minute overlap of two matching deadlines.
- [X-2](docs/findings/cross-checks.md): inverted aprons, which need 4.2x cap growth in one year.

### Refuted findings

Twelve findings were refuted. The most instructive ones are these:

- **A Rest-of-Season minimum of $0 after the season ([MIN-5](docs/findings/salary-limits.md)).**
  - Art. VII §5(c)(2) bars new contracts from the last Regular Season game
    through June 30.
- **The 10% growth limit discards audit corrections ([cap-levels 4](docs/findings/cap-levels.md)).**
  - Art. VII §2(a)(6) opens with "Notwithstanding", so the override is stated.
- **The deemed Taxpayer Mid-Level use can never meet the proviso
  ([exceptions-and-trades 4](docs/findings/exceptions-and-trades.md)).**
  - Art. VII §6(f)(5) expressly permits the transaction.
- **Unlimited extensions of the acceptance date ([RFA 5](docs/findings/restricted-free-agency.md)).**
  - The October 1 condition applies only to the first extension.

The review files hold the full list with reasons.

## Build

The repository includes neither the CBA PDF nor its Markdown conversion.
Download the July 2023 CBA PDF from <https://nbpa.com/cba> and save it as
`nba_cba.pdf` at the repository root.

Build the project and test the PDF converter with these commands:

```sh
lake build
uv run --no-project --with pytest pytest -q scripts
```

Generate `docs/nba_cba.md` from the PDF with this command. The line numbers
in the findings and reviews refer to this generated file:

```sh
uv run scripts/convert_cba_to_markdown.py nba_cba.pdf docs/nba_cba.md
```

## License

The Lean modules, scripts, and findings are released under the MIT License.
See [`LICENSE`](LICENSE).

The MIT License does not cover the CBA text. The rights to the 2023 NBA
Collective Bargaining Agreement belong to the NBA and the National Basketball
Players Association. This project is not affiliated with either.
