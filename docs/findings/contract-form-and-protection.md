# Findings: contract form, amendments, and compensation protection

This file covers Art. II §1-§5: the required form of the Uniform Player
Contract (UPC), the limits on amendments, the list of allowable amendments,
Compensation protection, and conformity.

The Lean modules are the following:

- `NbaCba/ArticleII/AllowableAmendments.lean` (§1-§3, §5)
- `NbaCba/ArticleII/CompensationProtection.lean` (§3(i), §4, §5(b))

Line numbers refer to `docs/nba_cba.md`. Page numbers are the printed page
numbers of `nba_cba.pdf`; every quote below was checked against the PDF. All
dollar figures in the examples are hypothetical.

## CFP-1. §4(d) injury-or-illness protection does not override UPC ¶16(e)

Kind: inconsistency. Confidence: medium.

> notwithstanding the provisions of Paragraphs 7(b), 7(c), 16(a)(iii), 16(b),
> 16(c), 16(d), and 16(g) of such Contract, the termination of such Contract
> by the Team shall in no way affect the player's right to receive [...] the
> Base Compensation (Art. II §4(d), line 1371, p. 26)

> If this Contract is terminated by the Team after the first game of a
> Regular Season, except in the case provided for in subparagraphs (a)(iii)
> and (b) of this paragraph 16, the Player shall be entitled to receive as
> full payment hereunder a sum of money which [...] will represent the same
> proportionate amount of the annual sum [...] as the number of days of such
> Regular Season then past bears to the total number of days (UPC ¶16(e),
> p. A-21)

Lean: `NbaCba.ArticleII.CompensationProtection.injuryOrIllness_cappedByParagraph16e`

The "notwithstanding" lists differ by category:

| Category | ¶16(e) in the list? |
| --- | --- |
| §4(a) lack of skill | yes |
| §4(b) death | yes |
| §4(c) basketball-related injury | no |
| §4(d) injury or illness | no |
| §4(e) mental disability | yes |

§4(a) lists ¶16(e) even though ¶16(e) already exempts ¶16(a)(iii) lack of
skill terminations. The drafters therefore listed ¶16(e) even where it was
redundant, which makes its absence from §4(d) look like an omission. §4(c)
does not need ¶16(e), because ¶16(e) exempts ¶16(b) cases (an injury from
playing for the Team). §4(d), however, covers an off-court injury or an
illness. The Team terminates for that under ¶16(a)(iv), and ¶16(e) has no
exception for ¶16(a)(iv).

Example: a $10 million player is fully protected for injury or illness for
two Seasons. He develops an illness and is terminated on day 87 of a 174-day
Regular Season. Read literally, ¶16(e) makes $5 million "full payment", and
the protected $15 million still owed falls away. The same facts under
mental disability protection pay the $15 million. A player with full
protection in all categories is usually safe through other categories. The
gap matters for a Contract that protects injury or illness without lack of
skill, or that protects it to a larger amount.

The operative clause of §4(d), "shall in no way affect the player's right to
receive", supports the protective reading. The text still leaves a Team an
argument that it should not have.

## CFP-2. §3(r)(i) bars bonuses, but §3(s) pairs Exhibit 9 with the Exhibit 10 Bonus

Kind: inconsistency. Confidence: medium.

> such amendment shall be permitted only if: (i) the Contract is for one (1)
> Season in length, provides for the Minimum Player Salary (with no bonuses
> of any kind) or Two-Way Salary and does not provide for Compensation
> protection of any kind pursuant to Section 3(i) above (a "Non-Guaranteed,
> Training Camp Contract") (Art. II §3(r)(i), lines 1153-1158, p. 20)

> No Team may [...] (b) enter into a Player Contract with an Exhibit 10
> unless such Contract is for one (1) Season in length, provides for the
> Minimum Player Salary (with no bonuses of any kind other than the
> Exhibit 10 Bonus), and does not provide for Compensation protection of any
> kind pursuant to Section 3(i) above (other than in connection with
> Section 3(s)(ii) above). A Team may enter into a Contract with both an
> Exhibit 9 and an Exhibit 10 in accordance with the preceding terms
> (Art. II §3(s), lines 1241-1249, p. 24)

Lean: `NbaCba.ArticleII.AllowableAmendments.exhibit9WithExhibit10Bonus_failsSection3r`
(and `exhibit9WithoutBonus_satisfiesSection3r` for the contrast)

The CBA treats the Exhibit 10 Bonus as a bonus. The Exhibit 10 rule needs the
words "other than the Exhibit 10 Bonus" to let it through. §6(f) adds the
same carve-out to the Exhibit 1A sentence "with no bonuses of any kind"
(lines 1680-1686). §3(r)(i) has no carve-out. A one-Season minimum Contract
with an Exhibit 10 Bonus therefore satisfies every Exhibit 10 rule but is not
a Non-Guaranteed, Training Camp Contract. Its Exhibit 9 is then an amendment
"not specifically permitted", which §2(c) declares null and void.

The Exhibit 9 form shows the intended rule. It keeps "Compensation in
accordance with [...] Exhibit 10 if such exhibit is contained in this
Contract" (p. A-44). So did the last paragraph of §3(s), which allows both
exhibits "in accordance with the preceding terms". Exhibit 9 plus an
Exhibit 10 Bonus is the usual training camp deal, so the literal text puts a
common contract at risk.

The same tension applies to the Conversion Protection Amount. The Exhibit 10
rule treats that amount as §3(i)-type protection ("other than in connection
with Section 3(s)(ii)"), and §3(r)(i) excludes protection "of any kind
pursuant to Section 3(i)". The Lean model checks only the bonus. §3(r)(i)
also says "Two-Way Salary", where the defined term is "Two-Way Player
Salary" (§11(a)(ii)).

## CFP-3. §3(d)(i) cites §11(a)(ii) instead of the Two-Way Advance in §11(a)(v)

Kind: inconsistency (drafting error). Confidence: high for the
mis-citation; impact low.

> the only such amendment that shall be permitted with respect to any Season
> in which the player's Compensation is not greater than the Minimum Player
> Salary shall be as described in Section 6(g) or Section 11(a)(ii) below
> (Art. II §3(d)(i), lines 1028-1031, p. 17)

> The Salary provided for in a Two-Way Contract (the "Two-Way Player
> Salary") for a Season shall equal fifty percent (50%) of the Minimum
> Annual Salary [...] (Art. II §11(a)(ii), line 2249, p. 51)

> A Two-Way Contract that, at the time the Two-Way Contract is signed, is
> partially protected [...] may be amended to provide for the Two-Way Player
> to be paid a portion of his Base Compensation for such Season (the
> "Advance") (Art. II §11(a)(v), line 2273, p. 52)

Lean: `NbaCba.ArticleII.AllowableAmendments.section3di_citesClauseWithoutAmendment`

§6(g), the other clause cited, is the minimum-salary Advance. The parallel
target for Two-Way Contracts is the §11(a)(v) Advance. §11(a)(ii) only sets
the Two-Way Player Salary and describes no amendment. §2(a) does not list §11
as a source of amendments either. Read literally, §3(d)(i) and §2(a) give the
Two-Way Advance no authority. §2(b)(i) ("except as provided [...] in
[...] Section 11") and §11(a)(v)'s own "may be amended" let a reader recover
the intended rule, so the practical risk is low.

Observation outside this area: §11(a)(v) allows the Advance when the
Two-Way Contract is "partially protected". §3(d)(z) and §6(g) say "fully or
partially protected". Read literally, a fully protected Two-Way Contract
cannot carry an Advance.

## CFP-4. Mental disability and alcohol: §4(e)(i) and the Exhibit 2 form differ

Kind: inconsistency. Confidence: medium-low.

> provided, however, that: (i) such mental disability does not result from
> the player's participation in activities prohibited by Paragraph 12 [...],
> attempted suicide, intentional self-inflicted injury, the use of any
> Prohibited Substance or controlled substance, abuse of or addiction to
> prescription drugs, [...] (Art. II §4(e)(i), lines 1411-1420, p. 27)

> The Player's Base Compensation protection for each Season hereunder shall
> not be applicable if the Player's lack of skill, death, injury or illness,
> and/or mental disability (as applicable) results from the Player's: [...]
> (3) abuse of alcohol (Exhibit 2, Standard Conditions or Limitations,
> p. A-34)

> In addition to the standard conditions or limitations set forth above in
> this Section 4 (as set forth in the form of Exhibit 2 to the Uniform Player
> Contract) (Art. II §4(l), line 1587)

Lean: `NbaCba.ArticleII.CompensationProtection.mentalDisabilityAlcoholExclusion_differs`
(and `section4Exclusions_withinExhibit2`, which shows the form never narrows
§4)

§4(a)-(d) each exclude "abuse of alcohol". §4(e)(i) alone omits it, and the
omission looks deliberate, because a mental disability can come with alcohol
dependence. The Exhibit 2 form lists alcohol abuse for every category,
mental disability included. §4(l) presents the form as a restatement of §4,
not as an extra limit. §4(e) is "subject to any conditions or limitations set
forth in [...] Exhibit 2", which favors the form. §5(a) says the CBA
supersedes any inconsistent Player Contract term, which favors §4(e)(i). A
mentally disabled player whose condition involves alcohol abuse keeps or
loses his protection depending on which text governs. "(as applicable)"
could be read to fix this, but it more naturally refers to the categories
that the Contract protects.

## CFP-5. Do §4(j) and §4(k) reach the original term of an extended pre-2023 Contract?

Kind: ambiguity. Confidence: low-medium.

> With respect to Player Contracts entered into or extended on or after the
> effective date of this Agreement: (i) The maximum amount of aggregate Base
> Compensation that can be protected for death is thirty million dollars
> ($30,000,000) (Art. II §4(j), lines 1472-1476, p. 29)

> no Player Contract entered into or extended on or after the effective date
> of this Agreement (but in the case of Extensions only with respect to the
> extended term) may contain any additional condition (Art. II §4(l),
> lines 1614-1616, p. 34)

> no Player Contract entered into prior to the effective date of this
> Agreement shall be affected by any provisions of this Agreement expressly
> indicating that they apply only to Player Contracts entered into on or
> after the effective date (Art. II §5(b), lines 1631-1635)

Lean: `NbaCba.ArticleII.CompensationProtection.deathCapReadingsDiffer`

§4(j), §4(k), and §4(l) open with the same words. Only §4(l) limits an
Extension to "the extended term". Two readings follow:

- Expressio unius: §4(j) and §4(k) reach the whole extended Contract. The
  original term's remaining death protection then counts toward the
  $30 million. The automatic stretch also applies to protected pay from the
  original term.
- §5(b): the original term was "entered into prior to the effective date",
  so it keeps its old terms, and only the extended term is affected.

Example: a 2021 Contract has $20 million of death protection left, and the
player signs an Extension in 2024. Under the first reading the Extension may
protect $10 million for death. Under the second it may protect $30 million.
If the player is later waived, the readings also disagree on whether the
original-term protected pay is stretched over 2n+1 Seasons or paid on the
Contract's own schedule. The stakes shrink as pre-2023 Contracts expire.

## Checks that passed

- §2(b): Two-Way and Exhibit 10 Contracts cannot use Art. VII §7 or Art. XII
  (`section2b_closesExtensionsAndOptions`), which matches the "for the
  avoidance of doubt" sentence. An Exhibit 10 Contract may use both §3(r) and
  §3(s) (`exhibit10Contract_mayCarryExhibit9`).
- §3(b) example: a free-throw threshold above 80% is allowed, and an
  improvement over last Season is not (`freeThrowExample_matches`). §3(b)(ii)
  is consistent with UPC ¶3(c) (no single-game, single-series, or interim
  standings bonuses; playoff series allowed) and with §12(d).
- §3(d)(z): the Maximum Advance Amount never exceeds 50% of Base
  Compensation (`maximumAdvance_atMostHalfBase`). The §13(f) bar on early
  payment does not collide with the pre-October 1 advance. The final Audit
  Report is due by the end of the audited Salary Cap Year (Art. VII
  §10(a)(3)), so the first allowed payment date falls in July.
- §3(d) and §13(e): §3(d) expressly makes every payment schedule comply with
  §13(e), so a 36-payment schedule must still pay 10% of Salary in Current
  Base Compensation on the ¶3 schedule or in 12 payments. ¶3(a)'s default is
  24 payments.
- §3(o)(ii): the last sixteen words of the first sentence of UPC ¶13(b) are
  exactly "which shall not be withheld except in the reasonable interests of
  the Team or the NBA." The deletion leaves a clean consent requirement
  (`section3o_deletesReasonablenessClause`).
- §3(s): the 2023-24 Maximum Exhibit 10 Bonus Amount is $75,000. The
  Acquired Exhibit 10 rule never creates an out-of-range bonus, because the
  deemed bonus equals a Conversion Protection Amount already in range
  (`acquiredExhibit10_staysValid`). The scaled maximum is not a whole number
  for 2024-25 ($77,518.2), and no rounding rule is given
  (`maximumExhibit10Bonus_values`). Rounding gaps are already recorded
  elsewhere, so this is not a separate finding.
- §3(i)(iii): at most one injury category can be protected. The
  `InjuryProtection` type makes the forbidden pair unwritable.
- §4(h) and §4(l): Art. XII §2(a) requires Exhibit 2 language (A) or (B) on
  player-option-year protection. That language is not one of §4(l)'s four
  kinds, but §4(h) incorporates Art. XII §2(a) into §4, so it is a standard
  condition "set forth above in this Section 4". Art. XII §2(a)(v), which
  keeps the option year's protection percentage unchanged, is consistent
  with §4(i).
- §4(i): both examples match the model (`section4i_examplesMatch`).
- §4(j): with death protection within the $30 million cap, the §4(j)(ii)(A)(y)
  room is at least $55 million (`reimbursableCoverageRoom`).
- §4(k): both worked examples match: $14 million over 7 Seasons and
  $18 million over 9 Seasons, each $2 million a year
  (`section4k_examplesMatch`). Exhibit 2's "Automatic Stretch Provision"
  restates §4(k) with the same $500,000 threshold and the same
  September 1-June 30 "current season".
- Cross-references that exist and say what the citing text claims:
  - §2(a) to §3, §6, §7(d) (Rookie Scale Extension terms), §9, §10, §12,
    Art. VII §7 ("Extensions, Renegotiations, and Other Amendments"), and
    Art. XII ("Option Clauses").
  - §3(b) to UPC ¶3(c), §12(c) (off-season programs), and §12(d) (roster
    and games-dressed bonuses).
  - §3(d) to UPC ¶3(a), §6(g), §13(e), and Art. XXV. The citation of
    §11(a)(ii) is wrong (CFP-3).
  - §3(g) and §3(k) to Art. XXIV. §3(h) to Art. VII §8(b), which cites
    §3(h) back. §3(l) to UPC ¶12 and Art. XXIII.
  - §3(m) to §13(h). §3(n) to UPC ¶7(b) and Exhibit 7. §3(p) to UPC ¶16 and
    Art. XXVII. §3(q) to Art. VII §8(e) and Exhibit 8. §3(s) to §11(h).
  - §4(a)-(e) to UPC ¶7(b)-(c), ¶7(d)-(i), ¶12, and ¶16(a)-(g). §4(h) to
    Art. XII §2(a).

## Considered and dropped

- §4(a)(ii), §4(c)(ii), and §4(d)(ii) test material breach at different
  times: when services fail, at termination, and at the injury. The pattern
  fits each category's trigger and looks deliberate.
- §4(b)(i) excludes "suicide", and the other categories exclude "attempted
  suicide". This difference is natural, and Exhibit 2 lists both.
- §4(i) "percentage of unearned protected Base Compensation": dividing the
  unearned protected amount by the full Season's Base Compensation would make
  every fully protected multi-year Contract violate §4(i) once Season 1 pay
  begins. That reading is absurd, so the provision is read at signing.
- §3(e) and Exhibit 1A say "with no bonuses of any kind". §6(f) expressly
  allows trade bonuses and the Exhibit 10 Bonus despite that phrase.
- §6(g) allows Advances of at most 7.5% of Base Compensation at the minimum.
  §3(d)(z) allows up to 50% one dollar above it. This is a design choice,
  not a defect.

## Coverage

| Section | Status | Notes |
| --- | --- | --- |
| §1 Required Form | not formalized | a one-sentence pointer to Exhibit A; nothing to decide |
| §2(a) Limitation on Amendments | formalized | `AmendmentSource`, `isListedInSection2a` |
| §2(b) Two-Way and Exhibit 10 limits | formalized | `isOpenUnderSection2b` |
| §2(c) null and void | partially formalized | used as the consequence in CFP-2; Commissioner disapproval not modeled |
| §3(a) Exhibit 1 Compensation and loans | not formalized | free-form amounts; loans are modeled in `ArticleVII/Salary.lean` |
| §3(b) lump sum bonuses | partially formalized | benchmark kinds in `isPerformanceBenchmarkPermitted`; signing bonus limits are §12 (another area) |
| §3(c) promotional appearances | not formalized | no decidable limit |
| §3(d) payment schedule and advances | formalized | schedules, Maximum Advance Amount, pre-October 1 limit, §6(g) limit; CFP-3 |
| §3(e) Exhibit 1A | partially formalized | `CampSalary.minimumPlayerSalary`; the amount is in `MinimumSalary.lean` |
| §3(f) Exhibit 1B Two-Way | not formalized | §11 is another area |
| §3(g)-(h) trade restrictions and consent waiver | not formalized | Art. XXIV and Art. VII §8(b) hold the rules; cross-references checked |
| §3(i) protection categories | formalized | `ProtectedCategories`, `InjuryProtection` |
| §3(j) Exhibit 3 prior injury | not formalized | February 1 cutoff only; no conflict found |
| §3(k)-(n) trade bonus, other activities, physical, ¶7(b) | not formalized | cross-references checked |
| §3(o) ¶13(b) deletion | formalized | sixteen-word check against the PDF text |
| §3(p)-(q) termination and sign-and-trade | not formalized | cross-references checked |
| §3(r) Exhibit 9 | partially formalized | §3(r)(i) in `satisfiesSection3rCondition`; the 14-player and six-contract counts are not modeled |
| §3(s) Exhibit 10 | partially formalized | bonus range, equal-protection rule, maximum, Acquired Exhibit 10; Designating Team and returning-rights notice not modeled (they depend on NBAGL rules) |
| §4(a)-(e) protection categories | formalized | overridden UPC provisions and excluded causes; CFP-1, CFP-4 |
| §4(f)-(g) no employment right; conditions after termination | not formalized | no numbers; no conflict found |
| §4(h) option-year protection | not formalized | checked against Art. XII §2(a) |
| §4(i) non-increasing protection | formalized | at-signing reading, both examples |
| §4(j) death cap and life insurance | formalized | cap, reimbursable coverage, $10 million block; CFP-5 |
| §4(k) automatic stretch | formalized | threshold, 2n+1 Seasons, both examples |
| §4(l) additional conditions | formalized | `AdditionalCondition` closed list |
| §5(a) Conformity | not formalized | a supremacy clause; used in reasoning for CFP-4 |
| §5(b) pre-2023 Contracts | partially formalized | `ExtensionScope` readings in CFP-5 |
