# Findings: Miscellaneous, No-Strike, and Grievance Procedure

This file records findings from these modules:

- `NbaCba/ArticleXXIX/RosterSize.lean` models the Active List and roster
  size rules (Art. XXIX §1-§5) and the §3(b) cross-references.
- `NbaCba/ArticleXXIX/LeagueHonors.lean` models the games played
  requirement for league honors (Art. XXIX §6).
- `NbaCba/ArticleXXIX/OwnershipAndFines.lean` models tickets, ownership
  limits, Team Fine remittances, and pro days (Art. XXIX §9, §12, §13, §19,
  §21).
- `NbaCba/ArticleXXX/NoStrikeNoLockout.lean` checks the termination
  carve-outs of Art. XXX §1-§2 against Art. XXXIX.
- `NbaCba/ArticleXXXI/DisciplineRouting.lean` decides the forum for a
  discipline dispute (Art. XXXI §1(b)(ii), §9, §14, §15(c)).
- `NbaCba/ArticleXXXI/Deadlines.lean` computes grievance deadlines
  (Art. XXXI §2-§7, §9(a), §11, §13).
- `NbaCba/ArticleXXXI/ArbitratorSelection.lean` models the arbitrator
  selection procedures (Art. XXXI §7(b), §9(a)(5)(d)).

Page numbers are the printed page numbers of `nba_cba.pdf`.

## 1. Art. XXIX §3(b) cites the wrong subsections of Art. II §11

Kind: inconsistency.

> a player who was previously a Two-Way Player but who, prior to the start
> of the Team's last Regular Season game, either signs a Standard NBA
> Contract in accordance with Article II, Section 11(h) or has his Two-Way
> Contract converted by the Team to a Standard NBA Contract pursuant to
> Article II, Section 11(g), is eligible to be designated on an NBA Team's
> postseason roster (Art. XXIX §3(b), p. 430-431)

Lean: `NbaCba.ArticleXXIX.RosterSize.section3b_citesWrongSubsections`

In the 2023 text, Art. II §11 is lettered as follows:

- §11(f) "Standard NBA Contract Conversion Option" lets the Team convert a
  Two-Way Contract.
- §11(g) "Exclusive Rights" lets the Team and the Two-Way Player sign a
  Standard NBA Contract (§11(g)(ii)).
- §11(h) "Exhibit 10" converts a Standard Contract into a Two-Way Contract,
  the opposite direction.

Both citations in §3(b) are one letter too far. Other provisions cite the
conversion option correctly as §11(f) (Art. I §1, Art. II §3, and Art. II
§15). Read literally, §3(b) restores postseason eligibility for a signing
"in accordance with" the Exhibit 10 rules, which never produce a Standard
NBA Contract. The intended rule is clear, so the practical risk is low, but
a converted player's postseason eligibility rests on this sentence.

Confidence: high.

## 2. Art. XXIX §13(a)(viii) cites a nonexistent "Section 13(a)(1)"

Kind: inconsistency.

> For clarity, in the event an Independent WNBA Team in which an NBA player
> is invested proposes to sell less than a controlling ownership interest to
> a Team Owner [...], such proposed transaction will not be in compliance
> with Section 13(a)(1) above unless such NBA player disposes of his entire
> ownership interest (Art. XXIX §13(a)(viii), p. 445)

Lean: `NbaCba.ArticleXXIX.OwnershipAndFines.section13aViii_citesMissingSubparagraph`

§13(a) labels its conditions (i) through (viii). There is no "(1)". If the
citation means §13(a)(i), it points at the 4% per-player cap, which a sale of
a minority stake to a Team Owner does not affect. The likely target is the
§13(a) lead-in, which allows investment only in a WNBA team "in which no Team
Owner [...] has a direct or indirect beneficial ownership interest".

The cross-reference matters because §13(a)(vii) lets the NBA require
divestment only when "any of the conditions set forth in subparagraphs
(i)-(vi)" cease to be met. The sentence that should tie the minority-sale
case to a violation points at nothing.

Confidence: high for the drafting error; medium for its effect.

## 3. Art. XXIX §6(c) skips subparagraph (ix)

Kind: inconsistency.

> (viii) The Challenge Expert shall render a decision [...]
> (x) Should circumstances warrant, each of the deadlines set forth in this
> Section 6(c) may be reasonably modified (Art. XXIX §6(c), p. 438)

Lean: `NbaCba.ArticleXXIX.LeagueHonors.section6c_skipsNine`

§6(c) runs (i) to (viii), then (x). The parallel §6(b) runs (i) to (ix), and
its (ix) is the same deadline-modification clause. The clause was likely
copied from §6(b) with the label changed by one too many. The error is
cosmetic, but any citation of "§6(c)(ix)" has no target.

Confidence: high.

## 4. The roster day-count threshold ignores the League-Wide Roster Increase and the Two-Way adjustment

Kind: contradiction.

> A day shall count toward the limits set forth in Section 2(b)(i) above if
> the Team had fewer than fourteen (14) players, in aggregate, on its Active
> List and Inactive List at the end of such day. (Art. XXIX §2(b), p. 430)

> The rule set forth in Section 2(b)(i) above allowing a Team to have twelve
> (12) or thirteen (13) players [...] shall be modified so that each Team
> would for the remainder of the term of this Agreement be permitted to have
> thirteen (13) or fourteen (14) players, in aggregate, on its Active List and
> Inactive List for such time periods (Art. XXIX §5(a)(ii))

> For each Two-Way Player that a Team places on the Active List or Inactive
> List, the minimum and maximum roster size limits set forth in Sections 2(a)
> and 2(b) above shall be increased by one (1) player for that Team.
> (Art. XXIX §2(c))

Lean: `NbaCba.ArticleXXIX.RosterSize.leagueWideIncrease_fourteenNeverCounts`,
`twoWayAdjustment_fourteenNeverCounts`, and, for contrast,
`baseRules_countMatchesShortHanded`

Under the base rules, the "fewer than fourteen" test matches the short-handed
range exactly. Two later rules move the range but not the test:

- After the League-Wide Roster Increase, the minimum is fifteen and fourteen
  players is short-handed. A fourteen-player day never counts, so a Team can
  carry fourteen players for the whole Regular Season. §5(a)(i) says each
  Team would be "required to have fifteen (15) players", and §5(a)(ii) says
  fourteen is allowed only "for such time periods". The day-count sentence
  defeats both.
- Under §2(c), a Team with thirteen standard players and one Two-Way Player
  on the Active List has a minimum of fifteen. The day counts nothing,
  because the aggregate is fourteen. The CBA elsewhere excludes Two-Way
  Players from such counts explicitly when it wants to (Art. II §10(c), the
  10-Day Contract table). Here it does not.

§5(a)(ii) says the limits apply "for such time periods", which supports a
purposive reading that moves the threshold to fifteen. The text does not say
so, and §5 amends §2(a) and §2(b)(i) by name without touching the
day-count sentence.

Confidence: high for the League-Wide Roster Increase case (the literal
consequence is unavoidable); medium for the Two-Way case (§2(c) may be read
as raising "the limits" including the counting threshold).

## 5. A fine within $50,000 plus a long suspension falls under both §9(a) and §9(b)

Kind: ambiguity.

> A dispute involving (i) a fine of $50,000 or less or a suspension of twelve
> (12) games or fewer (or both such fine and suspension) imposed upon a player
> by the Commissioner [...] shall not give rise to a Grievance [...] but
> instead shall be processed exclusively as follows (Art. XXXI §9(a), p. 461)

> A dispute involving (i) a fine of more than $50,000 and/or a suspension of
> more than twelve (12) games [...] shall be processed and determined in the
> same manner as a Grievance under Sections 2-7 above; provided, however,
> that the Grievance Arbitrator shall apply an "arbitrary and capricious"
> standard of review. (Art. XXXI §9(b), p. 464)

Lean: `NbaCba.ArticleXXXI.DisciplineRouting.literalReading_overlaps`,
`bothWithinReading_partitions`

Take a $40,000 fine with a 20-game suspension for conduct on the playing
court. §9(a)(i) applies literally, because the penalty includes "a fine of
$50,000 or less". §9(b)(i) applies too, because of "a suspension of more
than twelve (12) games". §9(a) says the dispute goes "exclusively" to the
Commissioner; §9(b) sends it to the Grievance Arbitrator.

The "and/or" of §9(b) and the parenthetical "(or both such fine and
suspension)" of §9(a) suggest that §9(a) covers only penalties where every
component is within its threshold. The Lean file proves that this reading
partitions all penalties, so the drafting can be fixed by replacing "or" with
"and" in §9(a)(i). Nothing else in the CBA resolves the overlap.

Confidence: medium. The intended reading is fairly clear, but the forum and
the standard of review both depend on it.

## 6. The §4(e) exception tests whether dismissal "without prejudice" would be unjust

Kind: ambiguity.

> then the Grievance shall, upon written notice to the party or parties
> filing such Grievance, be deemed to have been dismissed with prejudice as
> of the thirtieth (30th) day following the delivery of such notice [...]
> unless, upon written application made by the party or parties filing such
> Grievance within such thirty-day period, the Grievance Arbitrator
> determines that dismissal of the Grievance without prejudice would be
> unjust. (Art. XXXI §4(e), p. 456)

Lean: `NbaCba.ArticleXXXI.Deadlines.dismissalException_readingsDiverge`,
`literalReading_neverDismissesWithoutPrejudice`

The default outcome is dismissal with prejudice, but the exception asks
whether dismissal without prejudice would be unjust. Two readings fit:

- Literal: the Grievance survives only if even a dismissal without prejudice
  would be unjust. Otherwise it is dismissed with prejudice. Under this
  reading, "without prejudice" names a test, never an outcome.
- Corrected: if dismissal with prejudice would be unjust, the arbitrator
  dismisses without prejudice, and the grievant may refile.

In the common case, a stale Grievance that should not be lost forever but
need not proceed now, the readings give opposite results. The grievant's
claim survives under one and is extinguished under the other.

Confidence: medium.

## 7. The Player Discipline Arbitrator strike procedure always yields the coin-flip winner's nominee

Kind: gap.

> each party shall simultaneously serve upon the other a list of the names of
> five (5) individuals meeting the criteria set forth in this Section
> 9(a)(5)(d) and shall alternate in striking names from such list until only
> one (1) such name remains [...] (A coin-flip or such other procedure as
> agreed upon by the NBA and the Players Association shall determine which
> of such parties shall exercise the first strike.) (Art. XXXI §9(a)(5)(d),
> p. 463)

Lean: `NbaCba.ArticleXXXI.ArbitratorSelection.firstStriker_alwaysKeepsOwnNominee`

Ten names need nine strikes, so the first striker strikes five times and the
second four times. If the first striker spends its five strikes on the other
party's five nominees, the last name is always one of its own nominees,
whatever the second striker does. The result holds whether "such list" means
one combined list or each party striking from the other's list.

Strike procedures normally work from a neutral list, as §7(b) does with the
CPR Institute list. Here each party nominates, so the procedure reduces to a
coin flip that hands one party its own choice. The Player Discipline
Arbitrator then reviews every §9(a)(5) dispute for the term of the
Agreement, subject to annual discharge under §9(a)(5)(e).

Confidence: high for the consequence; medium that it is unintended.

## 8. The 85% test of §6(a) does not say whether the injury game counts

Kind: ambiguity.

> the player (A) played in at least sixty-two (62) Regular Season games, (B)
> suffered a "season-ending injury" (as defined below), and (C) played in at
> least eighty-five percent (85%) of the Regular Season games played by his
> Team prior to the player suffering such injury. (Art. XXIX §6(a), p. 432)

Lean: `NbaCba.ArticleXXIX.LeagueHonors.injuryGame_decidesEligibility`

Players are often hurt during a game. The Team's games "played [...] prior
to the player suffering such injury" may or may not include the game in
which the injury happened. Take a player who played 62 of his Team's first
72 games and is hurt early in game 73:

- Without the injury game: 62 / 72 = 86.1%, so he is eligible.
- With the injury game: 62 / 73 = 84.9%, so he is not.

Eligibility for All-NBA and MVP feeds the Higher Max Criteria of Art. II
§7(a) (see §6(b)(iv)), so the reading can move a Designated Veteran or
5th Year Eligible maximum by 5% of the Salary Cap. §6(a)(i) defines a
"season-ending injury" and a game "played", but not the game count of the
Team.

Confidence: medium-low. The case needs a narrow game count, but such
cases occur at the margin of the threshold.

## Checked and not recorded

- "Section 12. If in connection with such disputes, there is any conflict
  between the procedures set forth in this Section 10 [...]" is not in
  Art. XXXI. It is Art. XXXII §10(a): "[...] described in Article VII,
  Section 12. If in connection with such disputes [...]". A line break after
  "Article VII," made "Section 12." look like a heading in an earlier
  conversion. There is no misnumbering.
- Art. XXX §1 and §2 preserve the termination rights of Art. XXXIX §3-§9 but
  not the sixth-season option of §2
  (`NbaCba.ArticleXXX.NoStrikeNoLockout.sixthSeasonOption_isNotListed`).
  Exercising that option is a notice, not a strike or lockout, so the
  omission has no effect. Every listed right belongs to the party it is
  preserved for (`preservedRights_areHeld`).
- Commissioner discipline for off-court conduct with a financial impact of
  $50,000 or less has no arbitral forum: §14 excludes the Grievance
  Arbitrator, and §9(a) covers only on-court conduct and integrity actions.
  The heading "Threshold Amount" shows the exclusion is intended, as with
  the $5,000 threshold for Team discipline
  (`NbaCba.ArticleXXXI.DisciplineRouting.teamThreshold_isStrict`).
- §13(b) sends an expedited dispute to the §7(b) selection procedure when
  the Grievance Arbitrator is unavailable, and §7(b) allows seven days after
  the CPR list arrives. The 24-hour clock of §13(b) runs from "his receipt
  of such notice", so it restarts with the new arbitrator. The result is a
  delay, not a contradiction.
- §9(a)(5)(a) requires the review meeting in "the month of September
  following the conclusion of the Season". A Commissioner decision that
  issues late in September after playoff conduct could leave no September
  date. The Commissioner hearing has no fixed deadline, so the case is
  speculative.
- Cross-references verified against the text: Art. XXXI §1(b)(i) (Art. XXII
  §14(j)(iii), Art. XXIX §6(b), Art. VII §3(d)(5)); §6(b) (Art. VII
  §3(d)(5), Art. XXVI, Art. XXXIII, UPC ¶16(a)); §8(a) (UPC ¶7, ¶16);
  §11(b) (Art. VII §7(c)); §13(a) (Art. XVII, Art. XXX, §12, UPC ¶9, ¶15);
  Art. XXIX §5(b) (Art. II §11(b)(i), three Two-Way Players); §6(b)(iv)
  (Art. II §7(a)(i), §7(a)(ii), §7(e)); §19 (Art. VI §6(a), Art. VII
  §10(a)); Art. XXX §1-§2 (Art. XXXIX §3-§9 headings).

## Coverage

Art. XXIX:

| Section | Status | Lean definitions or reason |
| --- | --- | --- |
| §1 Active List | partially formalized | `classifyActiveList`; the bench minimum and offseason maximum of 21 are not modeled |
| §2 Roster Size | formalized | `classifyRosterDay`, `countsTowardShortHandedLimits`, `respectsShortHandedLimits`; §2(b)(ii) hardship exceptions and §2(d) are not modeled |
| §3 Two-Way Roster | partially formalized | cross-references only (`describeTwoWaySubsection`, `section3b_citesWrongSubsections`) |
| §4 Postseason Eligibility Waiver Deadline | formalized | `isPostseasonEligibleAfterWaiver` |
| §5 Minimum League-Wide Roster | formalized | `RosterRegime`, `isBelowThreshold`, `isTriggered`; the §5(b) 45-day option window is not modeled |
| §6 Games Played Requirement | formalized | `countGamesPlayed`, `meetsAwardEligibilityCriteria`, `computeGrievanceDeadline`, `isWithinChallengeWindow`, `isHigherMaxHonor`; burdens of proof are not decidable |
| §7 Playing Rules and Officiating | not formalized | committee membership and meetings; no computable rule |
| §8 Postseason | not formalized | bracket format; no interaction with other articles found |
| §9 Game Tickets | partially formalized | `isAllowedComplimentaryCount`, `isAllowedRoadAllocation`; seat rules are not modeled |
| §10 League Pass | not formalized | a single benefit |
| §11 Release for Fighting | not formalized | a waiver of claims |
| §12 Limitation on Player Ownership | partially formalized | `isAllowedPublicHolding`, `isAllowedFundInvestment`; the Investment Committee is procedural |
| §13 Player Ownership in Independent WNBA Teams | partially formalized | `meetsWnbaLimits`, `section13aViii_citesMissingSubparagraph`; §13(a)(iv)-(vi) and §13(b)-(c) are qualitative |
| §14 Nondisclosure | not formalized | a confidentiality covenant |
| §15 Implementation of Agreement | not formalized | a best-efforts covenant |
| §16 Additional Canadian Provisions | not formalized | statutory acknowledgments |
| §17 Gate Reports | not formalized | report dates only |
| §18 Public Service Campaigns | not formalized | a two-week notice only |
| §19 Fines Imposed on Teams | formalized | `computeTeamFineRemittance`; the remittance date is not modeled |
| §20 Quarterly FIBA Meetings | not formalized | meetings only |
| §21 Pro Days | formalized | `meetsProDayLimits`; §21(b) single facility is not modeled |

Art. XXX:

| Section | Status | Lean definitions or reason |
| --- | --- | --- |
| §1 No Strike | partially formalized | carve-outs only: `listPreservedRights`, `holdsRight` |
| §2 No Lockout | partially formalized | carve-outs only: `listPreservedRights`, `holdsRight` |
| §3 No Breach of Player Contracts | not formalized | a covenant |
| §4 Best Efforts of Players Association | not formalized | a covenant |
| §5 No Discrimination | not formalized | a covenant |

Art. XXXI:

| Section | Status | Lean definitions or reason |
| --- | --- | --- |
| §1 Scope | partially formalized | §1(b)(ii) routing in `routeDispute`; §1(b)(i) cross-references checked by hand |
| §2 Initiation | formalized | `computeInitiationDeadline`; who may initiate is not modeled |
| §3 Pre-Hearing Motions | partially formalized | `computeAwardDeadline` covers §3(d) |
| §4 Hearings | formalized | `computeEarliestHearing`, `countPriorityHearings`, `isDismissalNoticeAvailable`, `computeDeemedDismissalDay`, `decideDismissal`; §4(c)-(d) postponement fees are not modeled |
| §5 Procedure | partially formalized | `computeJointStatementDeadline`, `computePostHearingBriefDeadline`; business-day deadlines are not modeled |
| §6 Arbitrator's Decision and Award | partially formalized | `computeAwardDeadline`; §6(b) jurisdiction limits are not modeled |
| §7 Appointment and Replacement of Grievance Arbitrator | formalized | `isTimelyDischargeNotice`, `isRetainedFiling`, `countRemainingCprNames` |
| §8 Injury Grievances | not formalized | medical-expert procedure; no computable rule |
| §9 Special Procedures for Player Discipline | formalized | `isCoveredBy9a`, `isCoveredBy9b`, `routeDispute`, `computeAppealDeadline`, `computeCommissionerDecisionDeadline`, `computeReviewRequestDeadline`, `runStrikes`; §9(d) withdrawal is not modeled |
| §10 Fine and Suspension Amounts | not formalized | escrow and interest allocation are left to the decision maker |
| §11 Disputes on Player Contract Terms | partially formalized | `computeContractTermDeadline`; §11(b) reformation is not modeled |
| §12 Players Who Withhold Services | not formalized | damages proceeding; no computable rule |
| §13 Expedited Procedure | formalized | `computeExpeditedHearingDeadline`, `computeExpeditedAwardDeadline` |
| §14 Threshold Amount | formalized | `routeDispute` (`teamImposed`, `offCourtConduct`) |
| §15 Miscellaneous | partially formalized | §15(c) standards in `ReviewStandard`; the rest is procedural |
