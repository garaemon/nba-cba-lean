# Findings: option clauses and integrity articles

This file covers Articles XII through XIX:

- Art. XII: Option clauses, ETOs, and exercise periods.
- Art. XIII: Circumvention.
- Art. XIV: Anti-collusion provisions.
- Art. XV: Certifications.
- Art. XVI-XVII: Reservation of rights and playing conditions.
- Art. XVIII: Travel, locker rooms, and parking.
- Art. XIX: Union security, dues, and check-off.

The Lean modules are the following:

- `NbaCba/ArticleXII/Calendar.lean` (day numbers, weekdays, Art. XLII §2)
- `NbaCba/ArticleXII/OptionClauses.lean`
- `NbaCba/ArticleXII/ExercisePeriod.lean`
- `NbaCba/ArticleXIII/Circumvention.lean`
- `NbaCba/ArticleXIV/AntiCollusion.lean`
- `NbaCba/ArticleXV/Certifications.lean`
- `NbaCba/ArticleXVIII/TravelAndFacilities.lean`
- `NbaCba/ArticleXIX/UnionSecurity.lean`

All dollar figures and dates after 2024 in the examples are hypothetical.

## OPT-1. A language (B) player Option can have no exercise window

Kind: gap. Confidence: medium.

> No Player Contract that contains the language set forth in subsection (B)
> above may provide for the Option in favor of the player to be exercisable
> earlier than the day following the date of the Team's last game of the
> Season prior to the Option Year [...]. (Art. XII §2(a))

> Any Option must be exercised by 5:00 p.m. eastern time on the June 29
> immediately prior to the Season covered by the Option, except that an Option
> in favor of a player who would become a Restricted Free Agent if the Option
> were not exercised must be exercised prior to the June 25 immediately prior
> to the Season covered by such Option. (Art. XII §4)

The window opens the day after the Team's last game and closes on a fixed
date. The CBA sets no latest date for the NBA Finals; Art. I §1(ooo) ends the
Season "immediately after the last game of the NBA Finals". So the window is
empty in these cases:

- The player would become a Restricted Free Agent and his Team's last game is
  on June 24 or later. The window opens at midnight on June 25 and closes
  before June 25.
- Any other player whose Team's last game is on June 29 or later.

Lean:

- `NbaCba.ArticleXII.ExercisePeriod.languageBOptionHasEmptyWindowAfterLateFinals`
- `NbaCba.ArticleXII.ExercisePeriod.languageBOptionHasEmptyWindowAfterJune29Finals`

Why it matters: the player loses his Option and becomes a free agent without
choosing to. Recent Finals ended as late as June 22 (2025), and a delayed
Season (as in 2020) moves the last game well past June 29. Art. XII has no
rule for this case.

## OPT-2. "Would become a Restricted Free Agent" depends on a later Team decision

Kind: ambiguity. Confidence: medium.

> [...] an Option in favor of a player who would become a Restricted Free
> Agent if the Option were not exercised must be exercised prior to the June
> 25 [...]. (Art. XII §4)

> Any Veteran Free Agent [...] who (i) will have three (3) or fewer Years of
> Service [...] or (ii) is completing a Two-Way Contract will be a Restricted
> Free Agent if his Prior Team makes a Qualifying Offer to the player at any
> time from the day following such Season through 5:00 p.m. eastern time on
> the immediately following June 29. (Art. XI §4(b))

A player becomes a Restricted Free Agent only if the Team makes a Qualifying
Offer. The Team may decide through June 29, which is after the June 24 cutoff
for the player. Two readings are possible:

- Eligibility reading: the early deadline applies to every player eligible
  for a Qualifying Offer.
- Literal reading: the early deadline applies only if the Team would in fact
  make the Qualifying Offer.

Take an eligible player who exercises at noon on June 27, and a Team that
does not make a Qualifying Offer. The exercise is late under the first reading
and timely under the second. Under the second reading, a Qualifying Offer
decision made after June 27 decides whether the exercise was timely.

Lean: `NbaCba.ArticleXII.ExercisePeriod.playerOptionTimelinessDependsOnLaterQualifyingOffer`

Why it matters: the reading decides whether the player is under Contract for
the Option Year or is a free agent. Art. XI §1(a)(iii) words a parallel
condition as "will (or could as a result of the non-exercise of an Option
[...]) become", which shows that the drafters could have avoided the
counterfactual.

## OPT-3. The weekend rule moves the June 29 deadline past the start of free agency

Kind: inconsistency. Confidence: medium.

> Unless specifically stated otherwise, the specification of any time period
> in this Agreement shall include any non-business days within such period,
> except that any deadline falling on a Saturday, Sunday, or Federal Holiday
> shall be deemed to fall on the following business day. (Art. XLII §2)

> (For clarity, consistent with the rule set forth in Article XLII, Section 2,
> if October 31 in any year falls on a Saturday, Sunday, or Federal Holiday,
> then the deadline for exercising Options in Rookie Scale Contracts shall be
> deemed to fall on the following business day.) (Art. VIII §1(a))

Art. VIII §1(a) shows that the parties apply Art. XLII §2 to fixed-date
Option deadlines. June 29, 2024 was a Saturday, so the Art. XII §4 deadline
(5:00 p.m. on June 29) moves to 5:00 p.m. on Monday, July 1, 2024. The
following events then come first:

- Free agent negotiations open at 6:00 p.m. on June 30 (Art. XI §1(a)(i)-(ii)).
- The 2024-25 Salary Cap Year starts on July 1.

Art. XI §1(a)(i) lets a player negotiate with any Team if he "will become an
Unrestricted Free Agent on the immediately following July 1". With an Option
still open, that fact is unknown when negotiations open. The Art. XI §4
Qualifying Offer deadline moves the same way, so Restricted Free Agent status
is also open. In a normal year the deadlines fall about 25 hours before
negotiations open.

Lean:

- `NbaCba.ArticleXII.ExercisePeriod.rolledDeadline2024FollowsFreeAgencyOpening`
- `NbaCba.ArticleXII.ExercisePeriod.deadline2023PrecedesFreeAgencyOpening`

Why it matters: a Team that negotiates with an option holder before he
declines risks the Art. XI §1(b) fine of up to $2,000,000. A counter-reading
limits the exception in Art. XLII §2 to deadlines that end a "time period"
counted in days. The Art. VIII clarification cuts against that reading. This
review did not check how the NBA handled the 2024 deadlines in practice.

## INT-1. A violation under the 2017 CBA leaves a Team outside every damages tier

Kind: ambiguity. Confidence: medium.

> (a) Two (2) times the amount of compensatory damages, in the event that all
> of the Teams found to have violated Section 1 above have committed such a
> violation for the first time. [...]
> (b) Three (3) times the amount of compensatory damages, in the event that
> any of the Teams found to have violated Section 1 above have committed such
> a violation for the second time during the term of this Agreement. [...]
> (Art. XIV §9)

§9(a) counts "for the first time" with no time limit. §9(b) and §9(c) count
"during the term of this Agreement". Take a Team with one violation under the
2017 CBA and its first violation in this term:

- Literal reading: not a first-time violator, and not a second-time violator
  during the term. No subsection of §9 sets its damages or its joint and
  several liability.
- Term-only reading: a first-time violator, so two times compensatory damages.
- Every-agreement reading: a second-time violator, so three times.

Lean: `NbaCba.ArticleXIV.AntiCollusion.priorAgreementViolationFallsOutsideEveryTier`

Why it matters: on $1 million of compensatory damages the readings award
nothing, $2 million, or $3 million in total. Art. XIII §3(a)(i)-(ii) counts
"for the first time" and "for at least the second time" with no term limit at
all, so the two Articles count repeat violations differently. Art. VII §1(a)
(the $3 million fine for withholding BRI information) counts "during the term
of this Agreement" and gives a worked example. No other provision resolves the question.

## INT-2. A late-summer termination can never be reinstated

Kind: gap. Confidence: medium.

> [...] (however, such termination shall not take effect until the conclusion
> of a then-ongoing NBA Season, if any). Such right of termination shall not
> arise until the recommendation of the System Arbitrator finding a violation
> is no longer subject to further appeal and must be exercised by the player
> within thirty (30) days therefrom. [...] such player shall immediately
> become a Restricted Free Agent upon such termination; however, any such
> player may choose to reinstate his Player Contract at any time up until
> September 15 of that year [...]. (Art. XIV §8(a))

> However, if the player terminates his Player Contract under Section 8(a)
> above and does not reinstate it pursuant thereto, he may not recover damages
> for the period after such termination takes effect. (Art. XIV §8(b))

The Season starts on the first day of training camp (Art. I §1(ooo)), usually
in late September. A termination exercised between September 16 and the start
of training camp takes effect at once and after September 15 "of that year".
For example, a finding that becomes final on August 25 allows exercise through
September 24. An exercise on September 20 leaves no reinstatement window.

Lean: `NbaCba.ArticleXIV.AntiCollusion.lateSummerTerminationCannotBeReinstated`

Why it matters: §8(b) cuts off damages after the termination unless the player
reinstates. A would-be Restricted Free Agent who exercises in this window
loses the choice that §8(a) gives every other such player, and with it the
damages for the rest of his Contract. "That year" could also mean the
following calendar year, but the text does not say so.

## INT-3. Does "unless the player [...] was unaware" limit the voiding power?

Kind: ambiguity. Confidence: low.

> (iii) when both the player [...] and the Team [...] are found to have
> committed such violation, (A) void any Player Contract [...];
> [...]
> (v) void any transaction or agreement found to have violated Section 2
> above and direct the disgorgement by the player of anything of value
> received in connection with such transaction or agreement (except
> Compensation received for services already performed pursuant to a Player
> Contract), unless the player establishes by a preponderance of the evidence
> that he was unaware of the violation. (Art. XIII §3(b))

The final "unless" clause can attach to the disgorgement alone or to all of
§3(b)(v). Suppose only the Team violated §2 and the violation lies in the
Player Contract itself:

- Narrow reading: the Commissioner may void the Player Contract under (v)
  even though the player was unaware. §3(b)(iii)(A) allows that only when both
  sides violated.
- Broad reading: the player's proof of unawareness protects the Contract too.

Lean: `NbaCba.ArticleXIII.Circumvention.unawarePlayerContractVoidabilityDependsOnScope`

Why it matters: voiding a Player Contract ends the player's employment. §2(f)
protects an unaware player from a finding of violation in one case only (the
Team's delay in submitting a Contract), so it does not settle the question.

## INT-4. Which trades need pre-assignment certifications when an Option is next

Kind: ambiguity. Confidence: low.

> Prior to the assignment of any Player Contract of a player who is in the
> last Salary Cap Year of the Contract (or the last Salary Cap Year before the
> player or the Team has the right to terminate the Contract), the player, the
> player's agent, and the Team to which such Contract is to be assigned shall
> each submit to the NBA a certification [...]. (Art. XV §1(b))

Two parts of the parenthetical are unclear:

- An Option extends a Contract beyond its stated term (Art. I §1(ss)), so the
  year before an unexercised Option Year is the last year of the stated term.
  Art. IX §1, however, counts Option Years in a Contract's length. An Option is
  also not a right "to terminate", so the parenthetical does not settle it.
- UPC ¶16(a)(iii) lets a Team terminate any Contract "at any time" for lack of
  skill. Read literally, the Team always "has the right to terminate", so the
  parenthetical has no clear year to point to.

Lean: `NbaCba.ArticleXV.Certifications.preAssignmentCertificationDependsOnOptionReading`

Why it matters: under §1(d) the NBA may disapprove a trade when a required
certification is missing. Trades of players a year before their Option are
common.

## INT-5. Counting the eight first class seats before or after the coach takes one

Kind: ambiguity. Confidence: low.

> [...] provided, however, that a Team's head coach may fly first class in
> place of a player when eight (8) or more first class seats are provided to
> players. (Art. XVIII §2(a))

With eight first class seats bought for players, the head coach may take one
if the count is made before the substitution. If the count is made after,
players then hold seven seats, and the coach may not.

Lean: `NbaCba.ArticleXVIII.TravelAndFacilities.coachSeatDependsOnCountReading`

Why it matters: the reading decides whether a willful violation triggers the
$5,000 fine of §2(b) and the fare-difference payment. Teams mostly fly
charter, so the case is rare.

## Interactions checked with no defect

- Art. VII §7(c)(4) allows a trade-related amendment "notwithstanding anything
  to the contrary in Article XII, Section 2(a)", even for Team Options. That is
  correct, because the only timing restriction is in §2(a): the bar on early
  exercise of language (B) Options. §1 has no such restriction.
- Art. VIII §1(a) Rookie Scale Option deadlines (October 31 of the prior
  Season) come before the Art. XII §4 deadline, and Art. XII §1 excepts
  Art. VIII §1. The two rules are consistent.
- Art. VII §6(k) Second Round Pick Exception contracts carry a Team Option at
  the applicable minimum salary, which rises with Years of Service. That
  satisfies the 100% floor of §1(iv), and §1(v) exempts them from the "other
  terms unchanged" rule.
- Art. IX §1 counts Option Years in the maximum term. Because §2(b) puts an ETO
  no earlier than the end of the fourth Season, ETOs fit only five-Season
  Prior Team contracts and Rookie Scale Extensions (in the fifth extended
  Season), and §2(b) bars them in Veteran Extensions. Lean:
  `standardContractCannotHoldPermittedEto`,
  `rookieScaleExtensionEtoFallsInFifthExtendedSeason`.
- Art. XII §2(b) bars adding an ETO during the original term but then allows
  one in a Rookie Scale Extension "simultaneously". The later sentence is a
  specific exception, so this is not a contradiction.
- Art. XIV §9(b) and §9(c) both apply when one Team is a second-time and
  another a third-time violator. Both give three times compensatory damages,
  and §9(c) adds the $4 million fines, so the totals agree
  (`thirdTimeTeamAddsOneFine`).
- Art. XIV §15(a) says "caused injury" where §15(b) and §15(c) say "economic
  injury". The termination procedure in Art. XXXIX §3 does not depend on the
  difference, which this review treats as loose wording.
- Art. XIII §5(b)(ii) rescinds a retired player transaction when the excess
  exceeds the Team's Room. Art. I §1(kkk) defines Room to include available
  Exceptions, so a Team over the Cap is not always forced to rescind.
- Art. XIII §2(c) excludes only interests of "more than" 12.5%, so an interest
  of exactly 12.5% is safe (`exactCeilingInterestIsSafe`).

Cross-references checked (each exists and says what the citing text
claims):

- Art. XII: Art. I §1(ss), §1(u); Art. VIII §1.
- Art. XIII: Art. VI §6(a); Art. XXXI §7 (§7(b) holds the fallback selection);
  Art. XXXII.
- Art. XIV: Art. VII §8(e); Art. X; Art. XI §4(a) and §5(b); Art. XXXIX §3.
- Art. XV: Art. XIV §1; Art. XIII §2.
- Art. XVII: Art. XXXI §13(c) (the 24-hour award that Art. XVII waives).
- Art. XIX: UPC ¶3(a) and Exhibit 1.

## Coverage

Art. XII:

- §1 Team Options: formalized (`OptionClauses.isPermittedOption`).
- §2(a) player Options: formalized (`isPermittedOption`,
  `PlayerOptionYearProtection`, `ExercisePeriod.computeEarliestExerciseMinute`).
- §2(b) ETOs: formalized (`isPermittedEto`, `allowsEtoFrom`, and the Art. IX
  cross-check).
- §3 No conditional Options: formalized (`ExerciseRight` in both predicates).
- §4 Exercise period: formalized (`ExercisePeriod.computeDeadline`,
  `computeRolledJune29Deadline`).
- §5 Exercise notices: not formalized. It sets a two-business-day notice duty
  of the NBA to the Players Association, which no other rule reads.

Art. XIII:

- §1(a)-(d): not formalized. The standards ("designed to serve the purpose of
  defeating", "substantially in excess of fair market value") are not
  decidable.
- §2(a)-(b), (d)-(f): not formalized. They prohibit agreements and set
  evidence rules, with no numeric content.
- §2(c): formalized (`isSafeHarborInvestment`).
- §3: partially formalized. `computeMaximumTeamFine`, `maximumPlayerFine`,
  `splitFine`, and `computePlayerRemedies` cover the fines and the voiding
  remedies. Draft pick forfeiture, suspensions, and the §3(c) minimum
  one-year agent suspension are not modeled.
- §4 Tax materials: not formalized (procedural).
- §5: partially formalized (`mayNbaChallenge`, `computeChallengeOutcome`). The
  15-, 10-, and 20-day hearing periods and the valuation itself are not
  modeled.
- §6: formalized (`isWithinTeamDonationCaps`, `isWithinPlayerDonationCap`).

Art. XIV:

- §1-§4: not formalized. They prohibit conduct and have no decidable content.
- §5-§7 (burden of proof, summary judgment): not formalized. They set
  evidentiary standards.
- §8: formalized (`isTimelyExercise`, `computeEffectiveDate`,
  `hasReinstatementWindow`).
- §9-§11: formalized (`classifyTier`, `computeAward`, `DamagesAward`).
- §12: formalized (`isContributionAppealable`).
- §13-§14: not formalized (no decidable content).
- §15: formalized (`meetsSingleSeasonThreshold`, `meetsTwoSeasonThreshold`,
  `meetsTenTeamThreshold`).
- §16: partially formalized (`discoveryOnRequestProceedings`). §16(a) is a
  discretionary standard.
- §17: formalized (`computeFilingDeadline`).

Art. XV:

- §1(a): formalized (`needsSigningCertification`, `listSigningCertifiers`).
- §1(b): formalized under two readings (`needsPreAssignmentCertification`).
- §1(c): formalized (`needsPostAssignmentCertification`,
  `postAssignmentCertificationDays`).
- §1(d), §2, §3: not formalized. They govern the consequences and contents of
  sworn statements.

Art. XVI: not formalized. It reserves legal rights and has no decidable
content.

Art. XVII: not formalized. It is an inspection and arbitration procedure; its
cross-reference to Art. XXXI was checked.

Art. XVIII:

- §1: partially formalized (`willfulViolationFine`, `appliesToTrip`). The
  "best efforts" duties are not decidable.
- §2: formalized (`needsFirstClass`, `mayHeadCoachTakePlayerSeat`,
  `computeDisplacedPlayerPayment`).
- §3-§4: not formalized ("suitable" facilities, free parking; no numeric
  content).
- §5: formalized (`computeIncidentalsDiscipline`).
- §6: formalized (`appliesToTrip`).

Art. XIX:

- §1: partially formalized (`computeFinancialCoreFeeDay`). The membership duty
  itself is not modeled.
- §2: formalized (`computeCheckOffSchedule`, `computeInterestStartDay`). The
  CBA does not place the remainder of an amount that four equal whole-dollar
  installments cannot carry (`checkOffLeavesRemainder`). Dues are small, so
  this is not recorded as a finding.
- §3: partially formalized (`computeSuspensionRequestDay`). Notices are not
  modeled.
- §4: not formalized (liability and indemnity).
