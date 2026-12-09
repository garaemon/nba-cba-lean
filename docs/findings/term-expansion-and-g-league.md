# Findings: term of agreement, expansion, NBA G League, and other

This file covers the following articles:

- Art. XXXIX: Term of Agreement and the termination rights.
- Art. XL: Expansion and Contraction.
- Art. XLI: NBA G League.
- Art. XLII: Other.

The Lean modules are the following:

- `NbaCba/ArticleXXXIX/Termination.lean`
- `NbaCba/ArticleXXXIX/FinancialTriggers.lean`
- `NbaCba/ArticleXXXIX/ForceMajeure.lean`
- `NbaCba/ArticleXLI/WorkAssignments.lean`
- `NbaCba/ArticleXLII/TimePeriods.lean`

Line numbers refer to `docs/nba_cba.md`. Page numbers refer to the PDF.

## 1. A suspended Two-Way Player must stay on the Active List past his game limit

Kind: contradiction. Confidence: medium.

> No player under a Two-Way Contract may be on the Active List for more than
> fifty (50) games during a Regular Season. (Art. II §11(b)(ii), line 2311)

> No Team shall be permitted to have a Two-Way Player on its Active List for
> more than ninety (90) Under-Fifteen Games during a Regular Season.
> (Art. II §11(b)(iii), line 2327)

> provided that if the Two-Way Player was on the Active List when the actions
> that led to the suspension occurred and the player was suspended by the NBA
> then he must be maintained on the Team's Active List during the full term of
> the suspension, except if the suspension is for more than five (5) games, in
> which case the player must be transferred to the Team's Two-Way List
> following the fifth game of the suspension. (Art. XLI §4(e)(v), line 20035,
> PDF p. 579)

Art. XLI §4(e)(v) forces up to five suspension games on the Active List.
Neither provision says that those games do not count toward the Art. II
§11(b) limits, and neither starts with "notwithstanding". A suspended player
who stays on the Active List is "on the Active List" for those games under
the plain words of §11(b)(ii).

Realistic case: a Two-Way Player is active for his 50th game and draws a
two-game NBA suspension for conduct in that game. §4(e)(v) keeps him on the
Active List for games 51 and 52, and §11(b)(ii) forbids both. A player signed
late in the season has a prorated limit that can be one game, so any NBA
suspension conflicts. A Team at the 90 Under-Fifteen Game limit faces the
same conflict.

The Team can escape only by ending the Two-Way Contract (conversion or
waiver). The CBA does not say which rule gives way.

Lean:

- `NbaCba.ArticleXLI.WorkAssignments.fiftiethGameSuspension_breaksGameLimit`
- `NbaCba.ArticleXLI.WorkAssignments.lateSigning_anySuspensionBreaksLimit`
- `NbaCba.ArticleXLI.WorkAssignments.underFifteenLimit_breaksToo`
- `NbaCba.ArticleXLI.WorkAssignments.teamSuspension_alwaysFits` (a Team
  suspension never conflicts, so only NBA suspensions do)

Why it matters: the Active List limit decides whether a Two-Way Player must
be converted to a Standard NBA Contract (and paid a minimum salary) to stay
active. A conduct suspension near the limit leaves the Team with no
compliant choice.

## 2. The final-year audit true-up assumes only two ways for the Agreement to end

Kind: gap. Confidence: medium.

> any such difference in the Salary Cap shall be debited or credited, as the
> case may be, to the Salary Cap for the subsequent Salary Cap Year, except
> that, with respect to the 2029-30 Salary Cap Year (or, in the alternative,
> if either the NBA or Players Association exercises its option to terminate
> this Agreement pursuant to Article XXXIX, the 2028-29 Salary Cap Year) any
> such differences shall be debited or credited [...] to the Salary Cap for
> the then current Salary Cap Year (Art. VII §2(a)(3), line 6544, PDF p. 194)

The parenthetical fits the §2 opt-out (June 30, 2029). Article XXXIX also
lets the Agreement end on other dates:

- §7 and §8, also called "option", end it on "the June 30 of the Salary Cap
  Year immediately following the Trigger Salary Cap Year" (lines 19721,
  19758). Trigger years 2023-24 through 2027-28 give June 30, 2025 through
  June 30, 2029.
- §3, §5, §6, and §9 are called "right", so the parenthetical does not reach
  them at all. A §5 Force Majeure termination takes effect 60 days after
  notice, which can be in the middle of a Salary Cap Year.

Example: a §7 trigger in 2025-26 ends the Agreement on June 30, 2027. The
last Salary Cap Year in force is 2026-27. Art. VII §2(a)(3) still names
2028-29 as the final year. So a difference found in the 2026-27 Salary Cap
goes "to the Salary Cap for the subsequent Salary Cap Year", which no
Agreement covers.

Lean:

- `NbaCba.ArticleXXXIX.Termination.leagueFinancialResults2025_trueUpNamesWrongYear`
- `NbaCba.ArticleXXXIX.Termination.forceMajeure2027_trueUpNamesWrongYear`
- `NbaCba.ArticleXXXIX.Termination.trueUpFinalYear_fitsExpirationAndSixthSeasonOption`
  (the rule fits the two endings it names)

Why it matters: the true-up corrects a Salary Cap set from an Interim Audit
Report. After an early termination other than the §2 opt-out, the
correction for the last year has nowhere to go. The fix is to define the
final year as the last Salary Cap Year in force, whatever ended the
Agreement.

## 3. Which content expenses count toward the 25% test of §7(a)

Kind: ambiguity. Confidence: medium.

> The sum of (i) Team Content Expenses, (ii) League Content Expenses, and
> (iii) any amortized amount of prior year expenses deductible pursuant to
> Article VII, Section 1(a)(6)(vi) above, deducted from BRI for the Trigger
> Salary Cap Year exceeds twenty-five percent (25%) of the sum of Team
> Content Revenues and League Content Revenues (Art. XXXIX §7(a), line 19708,
> PDF p. 569)

Art. VII §1(a)(6)(vi) (line 5858) deducts content expenses up to the
Rollover Ratio (18.5%) of content revenues in the year. The excess is
amortized over that year and the next two. Its worked example deducts
$25 million of a $75 million excess in the first year.

"Deducted from BRI for the Trigger Salary Cap Year" has two readings:

- Gross reading: items (i) and (ii) are the year's full content expenses.
  The phrase only describes them as deductible.
- Deducted reading: items (i) and (ii) are the part of the year's expenses
  that BRI for that year actually deducts. Item (iii) then adds the earlier
  years' deferred parts.

Item (iii) supports the deducted reading, because the gross reading counts a
prior year's excess twice. The gross reading matches the plain sense of
"Team Content Expenses".

With $5 billion of content revenues and the 18.5% Rollover Ratio:

- Expenses of $1.3 billion (26%) open the §7 option under the gross reading.
- Under the deducted reading, the same year counts only $1.05 billion (21%).
  A one-year spike must exceed about 38% before the test fires.

From 2026-27 the Rollover Ratio rises to the highest actual ratio of prior
years, which changes the gap again. §7(a) also omits the year of the
revenues and the NBAE and ITV adjustments that §1(a)(6)(vi) states.

Lean:

- `NbaCba.ArticleXXXIX.FinancialTriggers.workedExample_reproduced`
- `NbaCba.ArticleXXXIX.FinancialTriggers.spikeYear_readingsDisagree`
- `NbaCba.ArticleXXXIX.FinancialTriggers.deductedReading_needsLargeSpike`

Why it matters: §7 lets either party end the Agreement. The two readings put
the trigger at very different expense levels in the year of a spike.

## 4. The base of the Force Majeure reduction when the period spans two Seasons

Kind: ambiguity. Confidence: low to medium.

> for each missed game during such period (the "Force Majeure Period") that
> was not rescheduled and replayed, the Compensation payable to each player
> [...] shall be reduced by 1/92.6th of the player's Compensation for the
> Season(s) covering the Force Majeure Period. (Art. XXXIX §5(b), line 19659,
> PDF p. 568)

The deemed games (5 + 82 + 5.6 = 92.6) are "during each such Season", so
1/92.6th is a per-Season share. The base is "Compensation for the Season(s)",
in the plural. When the Force Majeure Period covers two Seasons, the text
allows two bases:

- Per-Season reading: each missed game costs 1/92.6th of the Compensation for
  the Season of that game.
- Combined reading: each missed game costs 1/92.6th of the Compensation for
  both Seasons together.

A player paid $10 million in each of two Seasons who misses 10 games loses
$1,079,913 under the first reading and $2,159,827 under the second. An
epidemic that runs from one Season into the next (as in 2019-21) is the
realistic case. The per-Season reading is the likely intent.

Lean:

- `NbaCba.ArticleXXXIX.ForceMajeure.twoSeasonPeriod_readingsDiffer`
- `NbaCba.ArticleXXXIX.ForceMajeure.singleSeason_readingsAgree`
- `NbaCba.ArticleXXXIX.ForceMajeure.deemedGames_match926`

Why it matters: the reduction is withheld from later Compensation, and even
from a later Team's payments under §5(c). The combined reading doubles it.

## 5. Drafting errors in clause labels and spelling

Kind: inconsistency (drafting error). Confidence: high. Impact: low.

The PDF has the following slips:

- Art. XLI §4(c)(i) (PDF p. 576) labels its own sub-clauses "(i)" and "(ii)":
  "A player on an NBAGL Work Assignment, (i) shall receive [...] and (ii)
  shall not receive". A citation to "§4(c)(ii)" can then mean the Two-Way
  meal rule or the ban on NBAGL per diem.
- Art. XLI §4(e)(v) (PDF p. 579) repeats the pattern: "the player (i) may not
  play [...] and (ii) may be maintained on the Team's Active List".
- Art. XXXIX §5(b) (PDF p. 568) says "Seasons(s)" for "Season(s)".

Lean: none. These are wording errors.

## Observation outside these articles

Art. XXIX §3(b) (line 15649, PDF p. 454) lets a former Two-Way Player play in
the postseason if he "signs a Standard NBA Contract in accordance with
Article II, Section 11(h) or has his Two-Way Contract converted [...]
pursuant to Article II, Section 11(g)". In Art. II §11, signing a Standard
NBA Contract is §11(g) (Exclusive Rights) and conversion is §11(f). §11(h) is
the Exhibit 10 conversion. Both references are off by one letter. The intent
is clear, so the impact is low. This file does not own Art. XXIX, so another
findings file may already record it.

## Checks with no defect

The following checks passed or resolved on closer reading:

- Every cross-reference in Articles XXXIX-XLII exists and says what the
  citing text claims: Art. VII §1(a)(1), §1(a)(1)(ii), §1(a)(6)(vi),
  §1(c)(2), §12(d)-(g), §12(e)(1)-(2); Art. XIV §15 (which points back to
  Art. XXXIX §3); Art. XXX; Art. II §4, §8; Art. III §2; Art. VI §1, §10;
  Art. XXII §4; Art. XXVIII §3; Art. XXXI; Art. XXXIII; Exhibit F. Art.
  VII §10(a) confirms that an Interim Designated Share Audit Report can be
  the Governing Audit Report for the §§7-8 tests.
- The §2 opt-out deadline, October 15, 2028, is a Sunday. Art. XLII §2 moves
  it to Monday, October 16, 2028 (Columbus Day 2028 is October 9). This is
  the stated rule at work, not a defect.
  (`NbaCba.ArticleXLII.TimePeriods.sixthSeasonOptionDeadline_rollsToOctober16`)
- §7(b) is defined for every Trigger Salary Cap Year: "any prior Salary Cap
  Year" reaches the audited BRI of years before 2023-24, so the 2023-24 test
  compares with 2022-23 and earlier peaks. Those years used the prior CBA's
  BRI rules, which differ in content-expense treatment. This is a
  comparability concern, not a gap.
  (`NbaCba.ArticleXXXIX.FinancialTriggers.briDeclineTrigger_comparesWithPeak`)
- §7 and §8 can shorten the term only for Trigger Salary Cap Years 2023-24
  through 2027-28. A 2028-29 trigger points at June 30, 2030, the scheduled
  expiration, and a 2027-28 trigger coincides with the §2 opt-out. The text
  is consistent; the late triggers simply have no effect.
  (`financialResultsOption_reachesOnlyFirstFiveTriggerYears`,
  `financialResults2027_coincidesWithSixthSeasonOption`)
- The §§7-8 notice deadline (60 days after the Governing Audit Report) stays
  well before the termination date. Art. XXXII §9(b)-(d) bounds the Audit
  Report Challenge Period to a few months, so the Governing Audit Report
  cannot slip past the following June 30 in the ordinary course.
- §9's "or, if later, the first June 30 that is at least sixty (60) days
  following" works as intended.
  (`leagueEntityNoticeInMay_skipsToNextYear`,
  `leagueEntityNoticeInApril_endsSameYear`)
- §9(b) raises all five league levels by the same 105%, so their order
  (Art. VII §2(a)) is preserved.
- §8(b)-(c) compare the Shortfall Amount, which is measured against Adjusted
  Total Salaries and Benefits (Art. VII §12(a)(21)), with a share of
  Adjusted Total Salaries alone. The different base looks deliberate, so it
  is not recorded as a finding.
- Art. XLI §4(b)(iii) keeps Art. IV benefits for players on an NBAGL Work
  Assignment but is silent about NBAGL Two-Way Service. Art. IV covers
  Two-Way Players directly (lines 2964, 3207, 3345, 4242), so nothing is
  missing.
- Art. XL §1 copies the Charlotte expansion terms of the 1999 CBA, which
  describe one Expansion Team. A two-team expansion therefore needs changes,
  and §1 already makes "any change" subject to Players Association approval
  that "shall not be unreasonably withheld". Finding X-3 in
  `cross-checks.md` covers which Salary Cap an Expansion Team uses; this file
  adds nothing to it.

## Coverage

Article XXXIX:

- §1 Effective and expiration dates: formalized
  (`Termination.agreementStartDate`, `Termination.scheduledExpirationDate`).
- §2 Sixth-Season opt-out: formalized (`Ending.sixthSeasonOption`; deadline
  in `TimePeriods.sixthSeasonOptionDeadline_rollsToOctober16`).
- §3 Anti-collusion termination: partially formalized (termination date in
  `Ending.antiCollusion`). The Art. XIV §15 conditions and the reinstatement
  after a reversed court finding are not modeled.
- §4 National TV revenues: formalized (`FinancialTriggers.nationalTvTriggerHolds`,
  `Ending.nationalTvRevenues`). The definition of Other Media Income is taken
  as an input.
- §5 Force Majeure: partially formalized (`ForceMajeure.computeReduction`,
  `Ending.forceMajeure`). The §5(a) event list and the §5(c) withholding
  order are not modeled.
- §6 Court invalidation: partially formalized (`Ending.courtInvalidation`).
  The 60-day notice floor is not checked.
- §7 League Financial Results: formalized
  (`FinancialTriggers.contentExpenseTriggerHolds`,
  `FinancialTriggers.briDeclineTriggerHolds`, `Ending.leagueFinancialResults`).
  The good-faith negotiation step is not modeled.
- §8 Designated Share: formalized (`FinancialTriggers.designatedShareTriggerHolds`,
  `Ending.designatedShare`). Overage and Shortfall amounts are inputs.
- §9 League entity transaction: partially formalized (termination date in
  `Ending.leagueEntityTransaction`). The BRI treatment of §9(a) is left to a
  successor agreement, so it is not modeled.
- §10 No waiver: not formalized. It states that an unused right survives,
  which needs no computation.

Article XL:

- §1 Expansion: not formalized. It incorporates the 1999 Charlotte terms,
  which this CBA does not reproduce. The Expansion Team cap rules live in
  Art. VII §2(g) and `CrossChecks/SalaryCapReferences.lean`.
- §2 Contraction: not formalized. It requires notice and an agreement still
  to be negotiated, with no rule to compute.

Article XLI:

- §1 NBAGL Work Assignments: formalized for eligibility
  (`WorkAssignments.mayAssignToNbagl`). The rule against disciplinary
  assignments is not modeled.
- §2 Reporting: partially formalized (`WorkAssignments.reportingWindowHours`).
  Fines for failure to report are not modeled.
- §3 Travel and relocation: not formalized (expense reimbursement with no
  amounts).
- §4 Terms of assignment and Two-Way service: partially formalized. §4(e)(v)
  is modeled (`WorkAssignments.countRequiredActiveListGames`) with the
  Art. II §11(b) limits (`computeTwoWayActiveListLimit`,
  `underFifteenGameLimit`). §4(a)-(d), (e)(i)-(iv), (e)(vi), and (f)-(i)
  are conduct, benefit, and publicity rules with nothing to compute.
- §5 Miscellaneous: not formalized (conduct and ownership rules).
- §6 Career programs: not formalized (programs with no player-facing
  computation).

Article XLII:

- §1 Headings: not formalized (an interpretation rule).
- §2 Time periods: formalized (`TimePeriods.rollDeadlineForward`,
  `TimePeriods.DayNumber.addDays`). Federal Holidays are an input.
- §3 Exhibits: not formalized (an incorporation rule).
