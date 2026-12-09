# Findings: cap levels, luxury tax, and contract structure

This file covers the following areas:

- Art. VII §2(a): the Salary Cap, Minimum Team Salary, Tax Level, First Apron
  Level, and Second Apron Level.
- Art. VII §2(d): the luxury tax.
- Art. VII §5(a) and §5(c): contract structure rules.

The Lean modules are the following:

- `NbaCba/ArticleVII/CapLevels.lean`
- `NbaCba/ArticleVII/Tax.lean`
- `NbaCba/ArticleVII/ContractStructure.lean`

Some findings cite levels that the NBA published for 2022-23 and 2023-24.
These figures are not part of the CBA text. They come from public league
announcements, and the findings mark them.

## 1. Which stage of the 2023-24 levels anchors later aprons

Kind: ambiguity. Confidence: medium.

> For each subsequent Salary Cap Year, the First Apron Level shall equal the
> First Apron Level for the 2023-24 Salary Cap Year multiplied by a fraction,
> the numerator of which is the Salary Cap for the applicable Salary Cap Year
> and the denominator of which is the Salary Cap for the 2023-24 Salary Cap
> Year. (Art. VII §2(a)(4)(iii)(A))

> For clarity, for purposes of the foregoing calculations, the Salary Cap
> shall be the Salary Cap as calculated in accordance with Sections
> 2(a)(1)-(3) above without regard to Sections 2(a)(5) and (6) below.
> (Art. VII §2(a)(4))

The "For clarity" sentence fixes the stage of the Salary Cap only. It does not
say whether "the Tax Level for the 2023-24 Salary Cap Year" and "the First
Apron Level for the 2023-24 Salary Cap Year" are the §2(a)(4) formula amounts
or the amounts in force after §2(a)(5)-(6). The defined terms suggest the
amounts in force.

Under that reading, the anchors are limited by §2(a)(6), but the denominator
(the formula Salary Cap) is not. If the 2023-24 formula Salary Cap grows 17%
and the Tax Level hits the 110% limit, then the 2024-25 First Apron Level
($178.54 million) falls below the 2024-25 Tax Level ($181.82 million). The
formula-amount reading keeps all five levels in order for the same inputs.

The published 2023-24 Second Apron Level ($182.794 million) equals the
published Tax Level in force ($165.294 million) plus $17.5 million. This
suggests that the league uses the amounts-in-force reading.

Lean:

- `NbaCba.ArticleVII.CapLevels.amountsInForceReadingBreaksOrder`
- `NbaCba.ArticleVII.CapLevels.formulaAmountsReadingKeepsOrder`

Why it matters: the ordering Tax Level < First Apron Level holds the whole
apron system together. Under one plausible reading, a large one-year jump in
Projected BRI breaks that ordering.

## 2. No prior-year amount for the 2023-24 apron levels

Kind: gap. Confidence: high.

> in no event shall any of the Salary Cap, Minimum Team Salary, Tax Level,
> First Apron Level, or Second Apron Level for a Salary Cap Year (a) decrease
> to an amount that is less than its amount for the immediately preceding
> Salary Cap Year, or (b) increase to an amount that exceeds one hundred ten
> percent (110%) of its amount for the immediately preceding Salary Cap Year.
> (Art. VII §2(a)(6))

§2(a)(6) applies from 2023-24 on. The 2017 CBA, which governed 2022-23, had a
single "Apron Level" and no First or Second Apron Level. For 2023-24, the text
does not say what "its amount for the immediately preceding Salary Cap Year"
means for the two aprons.

Suppose that the 2017 Apron Level ($156.983 million, published) serves as the
prior amount for the Second Apron Level. Then the 2023-24 Second Apron Level
is capped at $172.681 million. That cap leaves less than $1 million between
the two aprons. The $6.716 million and $17.5 million add-ons imply a gap of
roughly $10.5 million. The published Second Apron Level ($182.794 million)
shows that the league did not apply the limit this way.

Lean: `NbaCba.ArticleVII.CapLevels.legacyApronAsSecondApronPriorCollapsesGap`.

## 3. No rounding rule for any level, the tax, or the adjustments

Kind: gap. Confidence: high.

Art. VII §2 never states how to round the following amounts:

- The Salary Cap and the levels derived from it.
- The Tax Bracket Amount.
- The tax itself.
- The per-team §2(a)(5) adjustment.

The worked examples round silently, and they do not round the same way:

- The §2(a)(4) example states a 2023-24 First Apron Level of $169.807 million.
  Exact arithmetic gives about $169,806,930.90. The example rounds to the nearest
  $1,000.
- The same example states a 2024-25 Tax Level of $170.951 million. The exact
  value is $170,950,500, so the example rounds a half up to the next $1,000.
- The second §2(a)(5)(ii) example states $666,667. Rounding down gives
  $666,666, so this example rounds to the nearest dollar instead.
- The tax on $5,000,001 above the 2023-24 Tax Level includes a fraction of a
  cent.

Rounding also interacts with §2(a)(6)(b). The published 2023-24 Salary Cap
($136.021 million) and Tax Level ($165.294 million) exceed 110% of the
published 2022-23 amounts ($136,020,500 and $165,293,700). The excess comes
from rounding up to the next $1,000. Read literally, the excess breaches the
"in no event ... exceeds 110%" limit.

Lean:

- `NbaCba.ArticleVII.CapLevels.firstApronExampleIsRounded`
- `NbaCba.ArticleVII.CapLevels.taxLevelExampleRoundsUp`
- `NbaCba.ArticleVII.CapLevels.overageSecondExampleNeedsRoundingRule`
- `NbaCba.ArticleVII.CapLevels.reportedLevels2023ExceedTenPercentLimit`
- `NbaCba.ArticleVII.Tax.taxCanBeFractional`
- `NbaCba.ArticleVII.Tax.taxBracketAmountCanBeFractional`

## 4. The 10% limit silently discards audit corrections and adjustments

Kind: gap. Confidence: medium.

> any such difference in the Salary Cap shall be debited or credited, as the
> case may be, to the Salary Cap for the subsequent Salary Cap Year ... in all
> such cases with interest (Art. VII §2(a)(3))

> Notwithstanding anything to the contrary in Sections 2(a)(1)-(5) above, in
> no event shall ... (Art. VII §2(a)(6))

§2(a)(6) overrides §2(a)(3) and §2(a)(5). Two cases follow:

- When the 110% limit already binds, a credit under §2(a)(3) or a Shortfall
  increase under §2(a)(5)(i) has no effect.
- When the no-decrease floor binds, an Overage reduction under §2(a)(5)(ii)
  has no effect.

The text does not carry the lost amount into a later year. As a result, an
interest-bearing correction that §2(a)(3) requires can vanish. The text does
not say whether that outcome is intended.

Lean:

- `NbaCba.ArticleVII.CapLevels.limitDiscardsIncrease`
- `NbaCba.ArticleVII.CapLevels.limitDiscardsReduction`

## 5. The formulas guarantee First Apron < Second Apron only for bounded cap growth

Kind: gap. Confidence: high (low practical impact).

The following inequality holds only when the 2023-24 formula Salary Cap is
less than about 4.21 times the 2022-23 Salary Cap:

```text
$6.716M × avg(Cap 2022-23, Cap 2023-24) / Cap 2022-23  <  $17.5M
```

The §2(a)(4)(iii)(A) average uses the formula Salary Cap, which §2(a)(6) does
not limit. Above that growth, the 2023-24 formula First Apron Level exceeds
the formula Second Apron Level. Under the formula-amount reading of finding 1,
the inversion then persists in every later year.

The §2(a)(6) limit preserves strict order when both the prior amounts and the
computed amounts are ordered (proved). It cannot repair computed amounts that
are already out of order (counterexample).

For later years, the following properties are proved for any Salary Cap:

- Minimum Team Salary < Salary Cap < Tax Level holds when the cap is at least
  $1,000.
- First Apron Level ≤ Second Apron Level holds whenever the 2023-24 anchors are
  ordered.

Lean:

- `NbaCba.ArticleVII.CapLevels.firstApron2023ExceedsSecondUnderLargeGrowth`
- `NbaCba.ArticleVII.CapLevels.limitToPriorYearKeepsComputedInversion`
- `NbaCba.ArticleVII.CapLevels.limitToPriorYearPreservesOrder`
- `NbaCba.ArticleVII.CapLevels.formulaLevelsOrderedForLaterYear`

## 6. Which Salary Cap the Tax Bracket Amount uses

Kind: ambiguity. Confidence: medium.

> "Tax Bracket Amount" means, for a Salary Cap Year, an amount equal to $5
> million multiplied by a fraction, the numerator of which is the Salary Cap
> for such Salary Cap Year and the denominator of which is the Salary Cap for
> the 2023-24 Salary Cap Year. (Art. VII §2(d)(1)(ii))

The "For clarity" sentence in §2(a)(4) covers only "the foregoing
calculations" of §2(a)(4). §2(d)(1)(ii) therefore leaves open which Salary Cap
it uses: the amount in force, or the §2(a)(1)-(3) amount. When §2(a)(6)
limited the 2023-24 Salary Cap, the two readings give different brackets for
every later year.

Lean: `NbaCba.ArticleVII.Tax.taxBracketAmountDependsOnCapStage`.

## 7. Two-of-four taxpayers fit neither tax rate table

Kind: ambiguity. Confidence: high.

> (A) using the applicable rates in Section 2(d)(2)(i) ("Standard Tax Rates")
> for any Team whose Tax Team Salary did not exceed the Tax Level in three (3)
> or more of the four (4) Salary Cap Years immediately preceding such Salary
> Cap Year; and (B) using the applicable rates shown in Section 2(d)(2)(ii)
> ("Repeater Tax Rates") for any Team whose Tax Team Salary exceeded the Tax
> Level in three (3) or more of the four (4) Salary Cap Years (Art. VII
> §2(d)(2))

Clause (A) can be read as "in at least three of the four years, the Tax Team
Salary did not exceed the Tax Level". Under that reading, the following teams
fit neither clause:

- A Team that paid tax in exactly two of the four preceding years.
- A Team with fewer than three preceding Salary Cap Years, such as an
  Expansion Team.

The intended reading is presumably "(A) applies whenever (B) does not". The
text also does not say how to count preceding years governed by the 2017 CBA,
whose Tax Level and Tax Team Salary had different definitions.

Lean:

- `NbaCba.ArticleVII.Tax.twoOfFourTaxpayerFitsNeitherTable`
- `NbaCba.ArticleVII.Tax.shortHistoryFitsNeitherTable`

## 8. Extensions measure Regular Salary raises against the wrong base year

Kind: inconsistency. Confidence: high.

> (A) Salary ... by no more than eight percent (8%) of the Salary for the first
> Salary Cap Year covered by the extended term of the Contract; and (B) Regular
> Salary may increase or decrease ... by no more than eight percent (8%) of
> the Regular Salary for the first Salary Cap Year covered by the Contract.
> (Art. VII §5(a)(3)(i); §5(a)(4)(i) has the same wording at 5%)

Clause (A) measures raises against the first year of the extended term.
Clause (B) measures them against the first year of the Contract, which for an
Extension is the first year of the original Contract.

Consider a rookie-scale player whose first-year Regular Salary was $2 million
and who extends at $30 million with 8% raises and no bonuses. Clause (A)
allows the raises. The literal clause (B) caps each raise at $160,000, even
though Salary and Regular Salary are equal.

Lean: `NbaCba.ArticleVII.ContractStructure.extensionClausesDisagree`.

## 9. §5(c)(4)(ii) refers to a nonexistent §5(e)(4)(ii)

Kind: inconsistency. Confidence: high.

> With respect to any Rookie Scale Contract entered into pursuant to this
> Section 5(e)(4)(ii) (Art. VII §5(c)(4)(ii))

Art. VII §5 has only subsections (a)-(c). The phrase "this Section" shows that
the intended target is §5(c)(4)(ii).

Lean:
`NbaCba.ArticleVII.ContractStructure.selfReferenceTargetsMissingSubsection`.

## 10. The Salary Cap formula has two grammatical parses

Kind: ambiguity. Confidence: low.

> forty-four and seventy-four one hundredths percent (44.74%) of Projected BRI
> for such Salary Cap Year, less Projected Benefits for such Salary Cap Year,
> divided by the number of Teams (Art. VII §2(a)(1))

The commas support the intended reading, (44.74% × BRI − Benefits) / Teams.
The sentence can also parse as 44.74% × BRI − (Benefits / Teams), which yields
a league-wide figure instead of a per-team figure. The context makes the
intended reading clear, so this finding is minor.

Lean: `NbaCba.ArticleVII.CapLevels.salaryCapParsesDiffer`.

## Checked and consistent

The following checks found no defect:

- The two branches of §2(a)(5)(ii) Step 2 are exact complements, so every
  input reaches exactly one branch.
  (`CapLevels.stepTwoBranchesAreComplementary`)
- The §2(a)(5)(ii) first worked example matches.
  (`CapLevels.overageFirstExampleMatches`)
- The three §2(d)(2) tax examples ($28.75 million, $24 million, and $51.625
  million) match the rate tables. The open-ended "400% and over" rows match
  their own examples. (`Tax.taxExampleTeamA`, `Tax.taxExampleTeamB`,
  `Tax.taxExampleTeamC`, `Tax.openEndedRowMatchesExample`)
- Shared bracket boundaries, such as "$0 – 100%" and "100% – 200%", do not
  change the tax. (`Tax.bracketBoundaryIsHarmless`)
- Art. I §1(q) points to §5(a)(2), which covers Qualifying Veteran Free Agent
  contracts with the Prior Team at 8%. The reference is correct.
  (`ContractStructure.designatedVeteranContractUsesEightPercent`)
- Art. I §1(r) points to §5(a)(3), which excludes §8(e)(2) trade Extensions.
  The exclusion causes no conflict: a Designated Veteran Player Extension
  covers six Seasons from signing, and a §8(e)(2) Extension covers at most four.
  (`ContractStructure.designatedVeteranExtensionIsNeverTradeExtension`)
- The §5(a)(2) carve-outs (§6(d)(4), §6(e)(4), §6(f)(3), §6(g)(4), and
  §8(e)(1)) all exist, and each one points back to §5(a)(1).

## Editorial notes

These notes are typos with no legal effect:

- The 2025-26 Second Apron example in §2(a)(4) says "$147.735 (the 2025-26
  Salary Cap)" and omits "million".
- Example 2 in §2(e)(5) says "because Team A had not previously signed" in an
  example about Team B.
- Art. I §1(q) speaks of "Salary and Unlikely Bonuses". §5(a)(2) regulates
  "Salary, excluding Incentive Compensation", "Regular Salary", and "each
  bonus". The terms differ, but the effect appears to be the same.
