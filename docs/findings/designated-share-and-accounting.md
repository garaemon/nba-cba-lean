# Findings: Designated Share, accounting, and audits (Art. VII §9-§12)

This file records findings for Art. VII §9 through §12. The findings come
from these modules:

- `NbaCba/ArticleVII/DesignatedShare.lean` models Forecasted BRI, the
  Designated Share and its collar, the adjusted totals, Overage and
  Shortfall, the §12(b)(1) benefit reduction, and the §12(a)(24) trigger.
- `NbaCba/ArticleVII/Escrow.lean` models the Actual Reduction Percentage,
  the Aggregate Reduction Amount, the Carryover Amount, Team Overage
  Balances, the allocation of the Distribution Amount, escrow settlement,
  and the Team reconciliation payments.
- `NbaCba/ArticleVII/Accounting.lean` models the Audit Report timing, the
  Governing Audit Report, the §10(g) correction installments, and the §11
  audit deadlines.

Line numbers refer to `docs/nba_cba.md`. PDF pages are the physical pages of
`nba_cba.pdf`. Findings 1-3 are checked against the PDF.

## 1. The Withholding Percentage trigger cites §2(a)(5) for a limit that §2(a)(6) imposes

Kind: inconsistency (drafting error). Confidence: high.

> "Withholding Percentage" means, with respect to a Salary Cap Year, ten
> percent (10%), provided that in the event that the Salary Cap for such
> Salary Cap Year is limited to one hundred ten percent (110%) of the Salary
> Cap for the immediately preceding Salary Cap Year pursuant to Section
> 2(a)(5) above, then the NBA and Players Association shall discuss in good
> faith reducing the Withholding Percentage [...]
> (Art. VII §12(a)(24), line 10461, PDF p. 303)

> (6) Notwithstanding anything to the contrary in Sections 2(a)(1)-(5)
> above, in no event shall any of the Salary Cap [...] (b) increase to an
> amount that exceeds one hundred ten percent (110%) of its amount for the
> immediately preceding Salary Cap Year.
> (Art. VII §2(a)(6), line 6724)

Lean: `NbaCba.ArticleVII.DesignatedShare.tenPercentLimitComesFromSectionTwoASix`.

§2(a)(5) only raises the levels by a Shortfall share or lowers them by an
Overage share. It never limits anything to 110%. The 110% ceiling is
§2(a)(6)(b). Read literally, the condition of §12(a)(24) can never hold, and
the duty to discuss a lower Withholding Percentage never arises. The Lean
example holds a 20% cap jump at 110% with no §2(a)(5) adjustment at all.

Why it matters: a cap held at 110% signals fast BRI growth and a likely
Shortfall, which is when 10% escrow over-withholds. The intended citation is
almost certainly §2(a)(6). The cap-levels findings do not cover this
citation.

## 2. §12(d) divides the Overage by a fixed thirty Teams

Kind: inconsistency. Confidence: high that the text fixes 30; medium on
impact, since it needs expansion.

> (1) If there is an Overage Amount that is less than or equal to ten
> percent (10%) of Adjusted Total Salaries: the Overage Amount divided by
> thirty (30).
> (2) [...] (i) ten percent (10%) of Adjusted Total Salaries divided by
> thirty (30), and (ii) [...]
> (Art. VII §12(d), line 10556, PDF p. 306)

> (ii) the Shortfall Amount (if any) in respect of such Salary Cap Year
> divided by the number of Teams that played in the NBA during such Salary
> Cap Year. (Art. VII §12(f)(2))

Lean:

- `NbaCba.ArticleVII.Escrow.thirtyTeamsShareTheOverageExactly`
- `NbaCba.ArticleVII.Escrow.thirtyTwoTeamsOverstateTheOverage`

Art. XL §1 lets the NBA add Teams during the term, and nothing in Art. XL
adjusts §12. §12(d) gives "each Team" one-thirtieth of the Overage (or of
the first 10% of Adjusted Total Salaries). The rest of the Agreement counts
Teams instead of fixing them:

- §12(f)(2)(ii) divides the Shortfall by "the number of Teams that played".
- §2(a)(5) and §2(a)(1) divide by the number of Teams other than Expansion
  Teams in their first two years.

With 32 Teams and a $300 million Overage, the Team Overage Balances add up
to $320 million. The Carryover Amount, computed from the Uncapped Reduction
Amount, does not see the extra $20 million. So the two ledgers split:

- The excess Team balances are paid ahead of the next year's balances under
  §12(e)(1)-(2), so later Overages are under-repaid.
- Any balance left at expiration becomes a player debt under §12(h).

During an Expansion Team's first two years its salaries are outside Total
Salaries (Art. I §1(vvv)), yet the literal text still gives it a Team
Overage Balance and a share of any Shortfall.

## 3. Stale "preceding year" wording and escrow names left by the June 30 Audit Report deadline

Kind: inconsistency (drafting error). Confidence: high that the texts
disagree; medium-low on practical impact.

> The final Audit Report shall be submitted by the Accountants to the
> parties by 6:00 p.m. eastern time on the last day of the Salary Cap Year
> under audit. The audit shall begin as needed to ensure there is no
> reduction in the audit duration compared to the 2011 CBA.
> (Art. VII §10(a)(3), line 10024, PDF p. 291)

> [...] an "Audit Report" [...] setting forth BRI, and Total Salaries and
> Benefits for the immediately preceding Salary Cap Year [...]
> (Art. VII §10(a)(1), line 10009, PDF p. 291)

> Revenue and expense amounts that have been estimated should be
> reconfirmed [...] prior to the issuance of the Audit Report on or before
> the last day of the Moratorium Period.
> The Audit Report (and any Interim Audit Report or Interim Escrow Audit
> Report) must be prepared [...]
> (Exhibit J-2, line 22648, PDF p. 671)

Lean:

- `NbaCba.ArticleVII.Accounting.precedingYearAtDeadlineIsNotYearUnderAudit`
- `NbaCba.ArticleVII.Accounting.exhibitJ2DateFallsInNextYear`

The sentence about "no reduction in the audit duration compared to the 2011
CBA" shows that the deadline moved earlier, to June 30. Several texts still
fit a later deadline in the next Salary Cap Year:

- On June 30 the current Salary Cap Year is the year under audit. "The
  immediately preceding Salary Cap Year" in §10(a)(1), and "the preceding
  Salary Cap Year" in §10(a)(4), then name the year before it. Both phrases
  are correct only for an issuance on or after July 1.
- Exhibit J-2 dates the issuance to the last day of the Moratorium Period
  (July 6). Finding EXH-8 in `exhibits.md` records that conflict; this
  finding adds only that the same later date explains the "preceding" wording
  of §10(a)(1) and (4).
- Exhibit J-2 names an "Interim Escrow Audit Report", and Art. XIII §1(a)
  (line 12528, PDF p. 363) names the "Escrow and Tax Arrangement". Neither
  term is defined. §10(a) and §12 use "Interim Designated Share Audit
  Report" and "Designated Share Arrangement".

Why it matters: §10(a)(1) defines what the Audit Report, and through it the
Designated Share Information, describes. Read literally on June 30, it
describes the wrong year. The intended reading is clear from §10(a)(3) and
§10(f), so the main risk is confusion, not a different result.

## 4. Adjustment Salaries need not add up to Adjusted Total Salaries

Kind: ambiguity. Confidence: medium that the literal text produces the
mismatch; the amounts are small.

> (4) "Adjusted Total Salaries" means [...] Total Salaries for such Salary
> Cap Year plus any amounts reimbursed out of the League-wide benefits fund
> described in Article IV, Section 6(h) [...]
> (7) "Adjustment Salary" means [...] the amount of Salary in respect of an
> Adjustment Contract that is included in Adjusted Total Salaries [...]
> (Art. VII §12(a)(4), (7))

> (f) [...] the Salary of every player who signs a one-year, 10-Day, or
> Rest-of-Season Contract for the Minimum Player Salary applicable to such
> player shall be the lesser of (1) such Minimum Player Salary, or (2) the
> portion of such Minimum Player Salary that is not reimbursed out of the
> League-wide benefits fund described in Article IV, Section 6(h).
> (Art. VII §3(f), line 7974, PDF p. 234)

Lean:

- `NbaCba.ArticleVII.Escrow.aggregateReductionFallsShortOfUncappedAmount`
- `NbaCba.ArticleVII.Escrow.aggregateReductionMatchesWhenSalariesSumToBase`
- `NbaCba.ArticleVII.Escrow.largeOverageLosesFundShare`
- `NbaCba.ArticleVII.Escrow.playerAllocationLeavesRemainder`

§12 measures the escrow rate on Adjusted Total Salaries but applies it to
Adjustment Salaries. The reimbursed part of a veteran minimum salary is in
Adjusted Total Salaries. Under §3(f), however, it is not "Salary", so it is
not Adjustment Salary either. The Team does not bear it, so it is arguably
not in any Adjusted Team Salary (§12(a)(2)). Three formulas then use shares
that add up to less than one:

- §12(a)(1), (9): the Actual Reduction Percentage times the Adjustment
  Salaries falls short of the Uncapped Reduction Amount, even when the 10%
  cap does not bind. With $4.8 billion of Total Salaries, $30 million of
  reimbursements, and a $300 million Uncapped Reduction Amount, escrow keeps
  $298,136,645. The $1,863,355 rolls into the Carryover Amount with
  interest.
- §12(d)(2)(ii): the Team shares of an Overage above 10% leave out the
  fund's share. $726,720 of a $600 million Overage reaches no Team.
- §12(e)(3): players receive the unallocated Distribution Amount in
  proportion to Adjustment Salary "as a percentage of Adjusted Total
  Salaries". Of $100 million, $621,119 goes to no player, and nothing says
  where it goes.

The other reading counts the full minimum salary as Adjustment Salary,
because §12(a)(4) adds the reimbursed amounts back precisely so that they
bear escrow. That reading balances every formula, but it must override the
"Salary" definition of §3(f). Other parts of Total Salaries have no
Adjustment Contract at all, such as retired-player consideration under
Art. XIII (Art. I §1(vvv)(i)(c)), so the gap can arise on either reading.

## 5. The Second and Third Audits cannot fit the single §11(g) deadlines

Kind: inconsistency. Confidence: medium.

> In addition, in the event that First Audit Disputed Adjustments in excess
> of $8 million are resolved in favor of the Players Association, the
> Players Association shall then have the right, that Season, to have the
> Players Association's Accountants audit up to an additional ten (10) NBA
> teams for the same Salary Cap Year [...] (the "Second Audit"). If, as a
> result of the Second Audit, additional Disputed Adjustments in excess of
> $8 million are resolved in favor of the Players Association, [...] audit
> all remaining NBA Teams for that Salary Cap Year.
> (Art. VII §11(a), PDF p. 296)

> (g) Timing. Audits conducted by the Players Association must be noticed
> within ninety (90) days after issuance of the final Audit Report [...]
> Any proposed adjustments by the Players Association and NBA relating to
> Team audits [...] will be resolved by April 30 of the following calendar
> year. Each party will provide its proposed adjustments by March 25.
> (Art. VII §11(g), PDF p. 298)

Lean:

- `NbaCba.ArticleVII.Accounting.secondAuditOpenedAfterMarch25IsDead`
- `NbaCba.ArticleVII.Accounting.lateFinalReportOpensNoticeAfterProposalDeadline`

§11(a) opens the Second Audit only after First Audit disputes are
"resolved", and §11(g) lets that resolution come as late as April 30. All
proposals, including Second Audit proposals, are due March 25. So:

- A First Audit resolution after March 25 (for example April 15) opens a
  Second Audit right that cannot produce a timely proposal.
- A Third Audit needs a Second Audit proposal, an NBA dispute, and an Art.
  XXXII resolution, all before March 25 of the same cycle.

"The following calendar year" has no stated anchor. After an Interim Audit
Report, the final Audit Report can issue months late (Art. VII §10(a)(4);
Art. XXXII §9(c)(i) claims can stay pending). If the anchor is the year under
audit, a final report on January 15 leaves 90 days to notice an audit,
until mid-April, after proposals were due on March 25.

Why it matters: the cascade is the Players Association's main lever to widen
an audit after finding more than $8 million of understated BRI. Under the
literal deadlines it works only when the First Audit resolves early.

## 6. The §12(f) reconciliation is due before a player's escrow debt is settled

Kind: gap. Confidence: medium-low; it matters mainly when the parties lower
the Withholding Percentage under §12(a)(24).

> (3) If for any reason [...] the Contract Reduction Amount for an
> Adjustment Contract exceeds the amount by which the Compensation provided
> for by such Contract was decreased [...], then the Players Association
> shall make good faith efforts to facilitate the applicable Team's recovery
> of such excess from the applicable player via a direct payment. In the
> event any amount remains outstanding as of the first semi-monthly payment
> date for the immediately following Salary Cap Year, such outstanding amount
> shall be subtracted from the Contract Reduction Amount [...] (and the
> parties shall adjust (or, if necessary, deem amended) the Governing Audit
> Report to reflect such decrease).
> (Art. VII §12(c)(3), line 10516, PDF p. 305)

> The NBA shall facilitate the following payments to be made within sixty
> (60) days following the completion of the Governing Audit Report [...]
> (2) The sum of: (i) the total amount by which such Team reduced (or is
> scheduled to reduce) Compensation payments to players [...]
> (Art. VII §12(f), PDF p. 309)

Lean:

- `NbaCba.ArticleVII.Escrow.reconciliationBalancesWhenEscrowSettled`
- `NbaCba.ArticleVII.Escrow.reconciliationIsUnfundedWhilePlayerOwes`
- `NbaCba.ArticleVII.Escrow.reconciliationPrecedesRecoveryCutoff`

The Distribution Amount counts each Contract Reduction Amount in full. A
Team pays in only what it actually withheld, and a player's direct payment
is not a reduction of "Compensation payments". While a player still owes
the difference, the §12(f) payments therefore pay out more than Teams pay
in. Those payments fall due 60 days after a June 30 Governing Audit Report,
around August 29. The §12(c)(3) cut-off is the next first payment date,
November 1 (Art. II §13(e)). §12(c)(3) amends the Governing Audit Report
after the cut-off, but nothing re-runs the §12(f) payments already made.

Under-withholding is rare with 10% withholding, because the Actual
Reduction Percentage never exceeds 10%. It becomes systematic if the parties
lower the Withholding Percentage under §12(a)(24) and an Overage still
exceeds the lower rate.

## 7. §10(g) does not say over how many years an audit-error correction is spread

Kind: ambiguity. Confidence: medium-low.

> [...] the amount of such understatement or overstatement of BRI shall be
> added to or subtracted from BRI, as the case may be, with interest [...]
> accruing from the date of the Audit Report for the Salary Cap Year in
> which such understatement or overstatement occurred in equal annual
> amounts over the then-current and subsequent Salary Cap Years.
> (Art. VII §10(g), PDF p. 295)

Lean:

- `NbaCba.ArticleVII.Accounting.installmentReadingsDiffer`
- `NbaCba.ArticleVII.Accounting.finalYearCorrectionIsNotSpread`

"Equal annual amounts" needs a count, and "subsequent Salary Cap Years"
gives none. Two readings fit:

- Every remaining year of the Agreement. A $60 million correction found in
  2024-25 adds $10 million to each of six years. Found in 2029-30, it is not
  spread at all, and years after expiration are left open.
- The current and the next year, which matches the two-year look-back of
  §10(g). The same correction adds $30 million to 2024-25.

BRI drives the Designated Share in the same year. So the reading changes the
Overage or Shortfall of each year, and with it escrow returns and the
Carryover interest.

## Checked and consistent

- The three branches of the Designated Share (§12(a)(15)(i), (ii), and the
  base case) are one formula, 60.5% of BRI less 10.5% of Forecasted BRI. They
  agree at BRI = Forecasted BRI and cover every case
  (`branchesShareOneFormula`). The collar always holds the result in
  [49%, 51%] of BRI (`designatedShareWithinCollar`). The floor binds when
  BRI falls about 9% short of forecast
  (`floorBindsWhenBriFallsNinePercentShort`).
- Examples (X), (Y), and (Z) of §12(a)(15) match (`exampleXMatches`,
  `exampleYMatches`, `exampleZMatches`). Example (Y) states 49.4474%; the
  exact value is 49.44736...%, so the example rounds correctly
  (`exampleYPercentMatches`). The collar is 49% and 51% in both the markdown
  and the PDF (p. 302).
- Forecasted BRI is well defined from 2023-24 on and compounds at 104.5%
  (`forecastedBri2024CompoundsOnce`). The 90.48% base for 2023-24 (PDF p.
  302) cannot be checked against anything else in the Agreement.
- Moving the §6(h) reimbursements from Benefits to Salaries leaves Adjusted
  Total Salaries and Benefits equal to Total Salaries and Benefits
  (`adjustmentPreservesTotalSalariesAndBenefits`). So the Overage and
  Shortfall use the same total as Art. I §1(www).
- Overage and Shortfall are the two truncated differences of one pair. At
  most one is positive, and Designated Share + Overage = costs + Shortfall
  (`splitMatchesDefinitions`, `overageOrShortfallIsZero`,
  `splitReconciles`). §12(i)(2) "the Overage Amount or the Shortfall Amount
  (as applicable)" agrees.
- §12(b)(1): when the cut is not capped by the Additional Benefit Amount,
  the Uncapped Reduction Amount less the Shortfall falls exactly to 10% of
  Adjusted Total Salaries, even if the cut turns an Overage into a Shortfall
  (`benefitReductionBringsNetReductionToCap`). Art. IV §4(d)(1) defines the
  Additional Benefit Amount as 1% of BRI for the Season and cites §12(b)(1)
  back. PCIP-2 in `benefits-and-expenses.md` already records the
  full-or-reduced question.
- §12(d)(1)-(3) are total and agree at Overage = 0. With 30 Teams whose
  Adjusted Team Salaries add up to Adjusted Total Salaries, the Team Overage
  Balances add up to the Overage (`thirtyTeamsShareTheOverageExactly`,
  `largeOverageSharesAddUp`).
- The Carryover Amount equals the remaining Aggregate Team Overage Balance
  after each Distribution Year, so the two ledgers stay in step, and clause
  (ii) of §12(a)(12) never makes the Carryover Amount negative
  (`carryoverEqualsRemainingTeamBalance`).
- The §12(e) worked example matches: $210 million to 2023-24 balances, $290
  million to 2024-25 balances, $110 million left, nothing to players
  (`allocationExampleMatches`).
- Escrow settlement never refunds more than was withheld, and refund or
  recovery always lands on the final Contract Reduction Amount
  (`settlementReachesFinalReduction`). The Actual Reduction Percentage is
  capped at a fixed 10%, not at the Withholding Percentage. If the parties
  lower the Withholding Percentage, a player can owe more than was withheld;
  §12(c)(3) covers that case. The 10% figure is the same in §12(a)(1),
  §12(a)(24), §12(b)(1), and §12(d).
- With settled escrow and a fully allocated Distribution Amount, the §12(f)
  payments sum to zero (`reconciliationBalancesWhenEscrowSettled`).
- §12(a)(18) gives exactly one Governing Audit Report on every audit path
  (`selectGoverningAuditReport`).
- Cross-references checked with `grep -n` and found to exist and say what
  is claimed: Art. IV §6(h) (League-wide fund), Art. IV §4(d)(1) (1% of
  BRI), Art. VII §1(a), §1(a)(6), §1(a)(13), §1(a)(14) (Newly-Deductible
  International Expenses), §2(c), §2(d) (Tax Team Salary), §2(e) (Apron Team
  Salary, Second Apron Level), §3(b)(1) (amounts treated as signing
  bonuses), Art. VI §1, Art. XLI §4(e), Art. XXXII §9(b)-(c), Art. XXXIX
  §§7-8, Exhibits D and J-1. Art. VII §2(a)(5) cites §12(a)(12), (20), and
  (21) correctly. The only wrong citation is finding 1.
- Art. II §13(f) bars paying a Season's Compensation before the first
  payment date at least seven days after the Audit Report. That fits the
  June 30 deadline.
- §11(d)'s example (2023-24 and 2022-23 errors added to 2024-25 BRI) fits
  §11(g): the 2023-24 report issues on June 30, 2024, and disputes resolve by
  April 30, 2025, inside 2024-25.

## Considered and dropped

- §12(f)(2)(i) counts the amount a Team "reduced (or is scheduled to
  reduce)". If that were the gross amount before §12(c)(2) refunds, the
  league would keep the refunded excess. The phrase "is scheduled to" points
  to the net, final schedule, which balances. Not recorded.
- §11(a) and Art. XXXII §9(e) both define "Disputed Adjustments". Art.
  XXXII §9 applies only to Interim Audit Reports, so §11 disputes follow the
  general Art. XXXII procedure, and the two uses do not collide.
- Between the end of the Audit Report Challenge Period and the Interim
  Designated Share Audit Report (up to 5 business days, §10(a)(4)), the
  Governing Audit Report names a document that does not yet exist. No
  calculation is due in that window, so the gap is harmless.
- §12(j)(2) ties the refund amount to the Salary Cap Year "to which the
  forfeited amount related" but its timing to the Governing Audit Report
  "for the Salary Cap Year in which the forfeited amount is collected". A
  fine collected in the next Season delays the refund by a year. That is a
  delay, not a conflict.
- §12(c)(1) gives no rule when Adjustment Salary drops mid-Season below the
  amount already withheld. §12(c)(2) refunds the excess after the Governing
  Audit Report, so the player waits but does not lose money.
- Art. VII §9 repeats Art. IX §2 word for word. `NbaCba/ArticleIX/
  ContractLength.lean` and `conduct-term-and-draft.md` already cover it.

## Coverage

Art. VII §9 Miscellaneous: not formalized here. §9(a) is formalized through
Art. IX §2 in `NbaCba/ArticleIX/ContractLength.lean`. §9(b) has no numeric
content.

Art. VII §10 Accounting Procedures:

- §10(a)(1)-(3) (engagement, Draft Audit Report, deadline): partially
  formalized. The deadline and the year it describes are in
  `computeAuditReportDeadline` and `findImmediatelyPrecedingYear`. The
  discharge window and cost sharing are not formalized; they have no
  interaction.
- §10(a)(4) (Interim and Interim Designated Share Audit Reports):
  formalized as `AuditPath` and `selectGoverningAuditReport`. The content
  rules (i)-(iii) are not formalized; they describe what the report
  contains.
- §10(b)-(e) (BRI Reports, review of estimates, expense presumptions,
  notices): not formalized. They are procedures without amounts.
- §10(f) (true-up of estimates): not formalized; it moves a difference to
  the next report with no formula to check.
- §10(g) (audit-error correction): formalized (`countInstallments`,
  `computeCurrentInstallment`). The Treasury Bill interest is not.
- §10(h) (NHL work stoppage): not formalized; a deeming rule with no
  interaction.
- §10(i): covered by Art. XXXII §9 (`InterimAudit.lean`).
- §10(j) (trade bonus after the final Audit Report): not formalized. The
  window from submission to June 30 is non-empty only if the report issues
  early.

Art. VII §11 Players Association Audit Rights:

- §11(a) (Team audits): partially formalized. The Second Audit trigger is in
  `canProposeSecondAuditInTime`. The 90/15 audit allotments and the $8
  million thresholds are not formalized; they do not interact with other
  rules.
- §11(b)-(f): not formalized. They set scope, confidentiality, and access,
  with no amounts except the §11(d) example, which was checked by hand.
- §11(g) (timing): formalized (`proposalDeadline`, `resolutionDeadline`,
  `computeNoticeDeadline`).

Art. VII §12 Designated Share Arrangement:

- §12(a) definitions: formalized for (1), (3)-(5), (9), (10), (12), (14)(ii),
  (15), (17), (18), (19), (20), (21), (23), and the trigger of (24).
  (2) and (7) are modeled as inputs. (6), (8), (11), (13), (16), and (22) are
  used but not modeled separately: (13) needs market data, and (8) and (11)
  are procedural.
- §12(b) Benefit Adjustment: formalized (`computeBenefitReduction`). (b)(2)
  matches Art. IV §8(c), as `benefits-and-expenses.md` records.
- §12(c) Compensation Adjustments: partially formalized. (c)(2)-(3) are in
  `settleEscrow`. The per-payment percentage of (c)(1) is not formalized.
  (c)(4) is covered by Art. XXXII §10 (`Procedure.lean`).
- §12(d) Team Overage Balance: formalized (`computeTeamOverageBalance`).
- §12(e) Allocation: formalized for (1)-(2) (`allocateDistribution`) and
  for the proportional rule of (3) (`allocateToPlayers`). The Players
  Association's discretionary basis for the excess over the Aggregate
  Reduction Amount is not formalized.
- §12(f) Team Reconciliation: formalized at the league-wide level
  (`computeReconciliationGap`). Per-Team attribution to the "last Team" is
  not formalized.
- §12(g) Player Reconciliation: not formalized; its timing mirrors
  §12(c)(2).
- §12(h) Survival: not formalized; it states an obligation under a
  successor agreement.
- §12(i) Audit Report contents: not formalized; its cross-references were
  checked.
- §12(j) Miscellaneous: not formalized. (j)(1) has no numeric content, and
  (j)(2) is a single proportional formula with no interaction.
