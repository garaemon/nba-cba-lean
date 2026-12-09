# Findings: cross-module checks

This file records problems that appear only when separately formalized areas
are combined. Each area's own findings stay in its own file.

The Lean modules are:

- `NbaCba/CrossChecks/LevelsAndAprons.lean`: feeds the levels that
  `ArticleVII/CapLevels.lean` computes into `Aprons`, `Exceptions`, and
  `TradeRules`.
- `NbaCba/CrossChecks/SalaryCapReferences.lean`: checks amounts stated as a
  share of "the Salary Cap" in `ArticleII/MaximumSalary.lean` and
  `ArticleVII/Exceptions.lean` against the Expansion Team rules and the
  contract structure rules.

Line numbers refer to `docs/nba_cba.md`.

## X-1. A First Apron below the Tax Level gives non-taxpayers taxpayer treatment

- Kind: inconsistency (labels against operative rules). Confidence: low.
  The effect is real under one reading of cap-levels finding 1, but the
  operative text stays consistent.
- Lean:
  `NbaCba.CrossChecks.LevelsAndAprons.invertedLevels2024_taxBetweenAprons`,
  `NbaCba.CrossChecks.LevelsAndAprons.nonTaxpayer_getsTaxpayerTreatment`,
  `NbaCba.CrossChecks.LevelsAndAprons.apronLevels_ignoreTaxLevel`.

Art. VII §6(f)(1) (line 8935) ties the Taxpayer Mid-Level Exception to the
First Apron, not to the Tax Level:

> provided that the Team's Apron Team Salary immediately following the Team's
> use of such Exception exceeds the First Apron Level

Row B of the Transaction Restrictions Table (line 7229) caps the Non-Taxpayer
Mid-Level Exception at the First Apron Level. §6(j)(3) (line 9105) removes the
$250,000 allowance above the First Apron Level. None of §2(e), §6(d)-(g), or
§6(j) uses the Tax Level. The Tax Level matters only for the tax of §2(d)(2)
(line 6961).

Cap-levels finding 1 shows that, under the amounts-in-force reading of
§2(a)(4)(iii), a 17% jump in the 2023-24 formula Salary Cap yields these
2024-25 levels:

- First Apron Level: $178,540,705.
- Tax Level: $181,823,070.
- Second Apron Level: $189,096,931.

Consider a Team at $180 million with no Incentive Compensation and no
§2(d)(1)(i) or §2(e)(1) adjustments, so that its Tax Team Salary and Apron
Team Salary agree. The Team pays no tax. Yet the rules give it the treatment
their names reserve for taxpayers:

- It cannot use the "Non-Taxpayer" Mid-Level Exception (row B).
- It can use the "Taxpayer" Mid-Level Exception (§6(f)(1), row K).
- Its Traded Player Exceptions lose the $250,000 allowance.

The inversion does not make any rule vacuous or contradictory. The row B test
and the §6(f)(1) proviso still split every salary
(`Exceptions.midLevelApronTests_partition` holds for any levels). The apron
view of the levels ignores the Tax Level by construction.

Why it matters: the names "Taxpayer" and "Non-Taxpayer" suggest a split at the
Tax Level. The operative split is at the First Apron. The two agree only while
Tax Level < First Apron Level, which cap-levels finding 1 shows can fail. Even
with ordered levels, Tax Team Salary and Apron Team Salary are different
measures taken at different times. So the labels are approximate in any case.

## X-2. Inverted aprons make the Taxpayer Mid-Level Exception unusable

- Kind: gap. Confidence: high for the logic, low for practical impact.
- Lean:
  `NbaCba.CrossChecks.LevelsAndAprons.taxpayerMle_unusable_whenApronsInverted`,
  `NbaCba.CrossChecks.LevelsAndAprons.secondApronTeam_stillUsesFirstApronRows`.

The Taxpayer Mid-Level Exception needs an Apron Team Salary above the First
Apron Level (§6(f)(1), line 8935). Row K of the table (line 7289) needs it at
or under the Second Apron Level. Together, the two tests leave a window only
when First Apron Level < Second Apron Level. The theorem shows that, for any
apron levels with Second ≤ First, every Taxpayer Mid-Level signing fails, in
every year, under both readings of §2(e)(5), and for any history.

Art. VII §2(f)(1)(i) (line 7447) defines a Second Apron Team:

> a Team that, as of the start of the Team's last Regular Season game ... has
> an Apron Team Salary for such Salary Cap Year that exceeds the Second Apron
> Level

With inverted aprons, a Team between the two levels is a Second Apron Team,
which triggers the §2(f)(2) draft pick freeze. The same Team is under the
First Apron, so it can still use the Non-Taxpayer Mid-Level Exception and
every other First Apron row.

Cap-levels finding 5 shows when the inversion happens: the 2023-24 formula
First Apron exceeds the formula Second Apron when the 2023-24 formula Salary
Cap is about 4.21 times the 2022-23 Salary Cap. Under the formula-amount
reading, the inverted anchors carry into every later year. The §2(a)(6) limit
delays the inversion of the amounts in force, but it cannot prevent it. A
numerical search over the modeled 2024-25 levels found no inversion in force
for 2024-25 itself. The scenario is therefore remote.

Why it matters: the apron modules, and the CBA, silently assume First Apron
Level < Second Apron Level. §2(a)(4) guarantees that assumption only for
bounded Salary Cap growth, and nothing in §2(e), §2(f), or §6(f) says what
happens otherwise.

## X-3. Which Salary Cap an Expansion Team's cap-share amounts use

- Kind: ambiguity. Confidence: medium.
- Lean:
  `NbaCba.CrossChecks.SalaryCapReferences.expansionTeam_capShareReadingsDiffer`.

Art. VII §2(g) (line 7509):

> Each Expansion Team shall have the same Salary Cap, Minimum Team Salary,
> Tax Level, First Apron Level, and Second Apron Level as all other Teams,
> except as follows: (1) During the first Salary Cap Year in which it begins
> play, an Expansion Team shall have a Salary Cap equal to sixty-six and
> two-thirds percent (66-2/3%) of the Salary Cap calculated pursuant to
> Section 2(a) above

Many amounts are a share of "the Salary Cap":

- The Maximum Annual Salary uses "the Salary Cap in effect at the time the
  Contract is executed" (Art. II §7(a), line 1718).
- The Bi-annual, Non-Taxpayer Mid-Level, and Room Mid-Level amounts use "the
  Salary Cap for such Salary Cap Year" (Art. VII §6(d)(1), §6(e)(1),
  §6(g)(1)).
- The Taxpayer Mid-Level amount and the Tax Bracket Amount scale with "the
  Salary Cap for that Salary Cap Year" (§6(f)(1), §2(d)(1)(ii)).

§2(g) says the Expansion Team "shall have a Salary Cap" of 66-2/3% or 80%. It
does not say whether that reduced Salary Cap also drives these amounts. With
a $140 million Salary Cap under §2(a), the readings differ:

- Own-cap reading: a first-year Expansion Team may offer a 10+ year veteran
  at most $32,666,666. That is less than the $35 million (25%) that any other
  Team may offer a player with fewer than seven Years of Service.
- League-cap reading: the limit is $49 million, as for every other Team.

The Mid-Level and Bi-annual amounts differ in the same way. The text also
keeps the Tax Level and Apron Levels unchanged for the Expansion Team, which
shows that §2(g) lists exceptions one by one. Under that drafting, the
silence about the cap-share amounts could mean either reading.

Why it matters: the reading decides the maximum Salary and the exception
amounts that an Expansion Team can offer in its first two Salary Cap Years.

## Interactions checked with no defect

These checks passed:

- No apron, Mid-Level, or salary-matching predicate reads the Tax Level. The
  apron view of `LeagueLevels` is unchanged when only the Tax Level changes.
  So the Tax Level < First Apron inversion of cap-levels finding 1 cannot make
  the §2(e), §6, or §6(j) rules contradictory.
  (`LevelsAndAprons.apronLevels_ignoreTaxLevel`)
- Question checked: does the Taxpayer Mid-Level Exception need Team Salary
  above the Tax Level or the First Apron? It needs Apron Team Salary above the
  First Apron Level (§6(f)(1)).
- Salary matching is well-defined for computed levels, including the inverted
  2024-25 levels. In this CBA, no matching limit depends on whether a Team is
  between the Tax Level and the First Apron. The only level that §6(j) reads
  is the First Apron (§6(j)(3)), and matching stays downward closed in the
  incoming Salary. (`LevelsAndAprons.matching_downwardClosed_onInvertedLevels`)
- With the same inputs, the formula-amount reading keeps a non-empty Taxpayer
  Mid-Level window in 2024-25.
  (`LevelsAndAprons.formulaReadingLevels_keepTaxpayerMleWindow`)
- A First Apron below the Salary Cap never appears in the modeled 2023-24 and
  2024-25 levels under either reading, so no team can be both under the cap
  and over the First Apron. This rests on a numerical search, not a proof.
- Maximum Annual Salary with 8% raises and a flat Salary Cap: the 105% clause
  of Art. II §7(a)(iii)(y) compounds with the §5(a)(2) raises. With a flat
  $140 million Salary Cap, the fifth Season of the fourth consecutive maximum
  Contract pays more than the Salary Cap. No modeled rule limits a single
  Salary against the Salary Cap, the Tax Level, or the aprons, so this outcome
  violates nothing. (`SalaryCapReferences.chainedMaximum_exceedsSalaryCap`)
  The trade bonus limit, which such Salaries do break, is finding MAX-5 in
  `salary-limits.md`.
