# Findings: System Arbitration and general provisions

This file records findings for Articles XXXII and XXXIV through XXXVIII. The
findings come from these modules:

- `NbaCba/ArticleXXXII/Jurisdiction.lean` models which forum hears a dispute,
  who may start a System Arbitration, and who decides a jurisdiction
  disagreement.
- `NbaCba/ArticleXXXII/Procedure.lean` models deadlines, appealability,
  selection lists, hold-over jurisdiction, and the Adjustment Schedule filing
  window.
- `NbaCba/ArticleXXXII/InterimAudit.lean` models the 30-day bar for Interim
  Audit Report claims, the routing of Disputed Adjustments, and fee shifting.
- `NbaCba/ArticleXXXIV/Recognition.lean` models the bargaining unit.
- `NbaCba/ArticleXXXVI/PlayerAgents.lean` models agent fines and approval.
- `NbaCba/ArticleXXXVII/Appearances.lean` and
  `NbaCba/ArticleXXXVII/Content.lean` model appearances, NBA Player Days,
  and Player-Produced Content.
- `NbaCba/ArticleXXXVIII/Interpretation.lean` models the bar on references
  to NBA G League (NBAGL) sources.

## 1. The awareness exception to the 30-day audit bar swallows the "should have known" standard

Kind: inconsistency (drafting error).

> (b) A proceeding before the System Arbitrator shall be commenced [...] no
> more than thirty (30) days following the delivery by the Accountants [...]
> of the Interim Audit Report with respect to any dispute or claim
> concerning [...] (iv) all other disputes [...] of which the parties were
> aware or reasonably should have been aware [...].
> (Art. XXXII §9(b))

> (c) A party's failure to commence a proceeding [...] within the thirty
> (30) day period [...] shall forever bar that party [...]; provided,
> however, that [...] this Section 9(c) shall not bar a party [...]:
> (i) With respect to a dispute or claim concerning an Interim Audit Report
> as to which such party was not aware or reasonably should not have been
> aware [...].
> (Art. XXXII §9(c)(i); checked against PDF page 477)

Lean:

- `constructive_knowledge_is_in_bar_and_exception`
- `literal_bar_requires_actual_knowledge`
- `complement_reading_bars_constructive_knowledge`
- `complement_reading_partitions`

§9(b)(iv) reaches a claim when the party was aware OR reasonably should have
been aware. The exception in §9(c)(i) saves a claim when the party was not
aware OR reasonably should not have been aware. Under the printed "or", the
two overlap:

- A party that reasonably should have been aware, but was not actually
  aware, falls inside §9(b)(iv) and is also saved by §9(c)(i).
- As a result, the bar applies only when the party had both actual and
  constructive knowledge. The "reasonably should have been aware" prong of
  §9(b)(iv) never bars a claim by itself.

The exception was almost certainly meant to be the complement of the bar:
"was not aware and reasonably should not have been aware". Under that
reading, the bar and the exception partition every case, as
`complement_reading_partitions` shows. §9(c)(ii) uses the positive form
"was or reasonably should have been aware", which supports the intended
reading.

The stakes are the league-wide BRI and salary figures behind the
Designated Share and escrow calculations. A party that missed the 30 days
could argue, on the literal text, that it lacked actual knowledge.

Confidence: high that the text reads this way; medium that an arbitrator
would apply the literal reading.

## 2. The Adjustment Schedule filing window in Art. XXXII §10(b) drops the event trigger of Art. VII §12(c)(4)

Kind: contradiction.

> (4) Within seven (7) days after receiving any set of Adjustment Schedules
> from the NBA, or within seven (7) days after any event that the Players
> Association believes warrants a change in any previously-issued Adjustment
> Schedules, the Players Association may bring a proceeding before the
> System Arbitrator, in accordance with Article XXXII, Section 10 [...].
> (Art. VII §12(c)(4))

> (a) Notwithstanding any of the other provisions of this Agreement [...]
> If [...] there is any conflict between the procedures set forth in this
> Section 10 and those set forth elsewhere in this Agreement, the procedures
> set forth in this Section shall control.
> (b) [...] the proceeding before the System Arbitrator shall be commenced
> [...] no more than seven (7) days following the transmittal to the Players
> Association of any of such schedules.
> (Art. XXXII §10(a)-(b))

Lean:

- `event_triggered_challenge_is_barred_by_section_ten`
- `receipt_and_transmittal_windows_differ`

Art. VII gives two windows: 7 days after receipt of a schedule, and 7 days
after a later event that warrants a change. Art. XXXII §10(b) gives one
window: 7 days after transmittal. §10(a) says §10 controls any conflict. So
read literally:

- The event trigger is void. A challenge filed 5 days after a trade that
  changes a schedule issued 3 weeks earlier is timely under Art. VII and
  untimely under Art. XXXII.
- The receipt-based window shrinks to a transmittal-based window. A
  schedule received 2 days after transmittal loses 2 of its 7 days.

Art. VII §12(c)(4) itself says the proceeding is brought "in accordance with
Article XXXII, Section 10". That cross-reference suggests the drafters meant
§10 to supply the procedure, not to cut the Art. VII windows.

The practical damage is limited. The NBA issues Adjustment Schedules before
each semi-monthly payment (Art. VII §12(a)(8)), so a fresh 7-day window
usually opens within about two weeks. The event trigger matters most after
the last schedule of a Salary Cap Year, when no new schedule follows.

Confidence: high that the texts conflict; medium on practical impact.

## 3. Art. XXXVIII §2(c) bars references that other Articles require

Kind: contradiction.

> (c) The parties agree that they will make no reference to any of the
> WNBA Agreements, NBAGL Agreements, contracts, or decisions [...] or to any
> practice or policy of the WNBA [...], the NBAGL [...] in any arbitral,
> judicial, administrative, or other proceeding concerning the
> interpretation or enforcement of this Agreement, including, without
> limitation, a proceeding brought under Articles XXXI or XXXII of this
> Agreement. The parties further agree that no such agreement, contract,
> provision (or absence of provisions), decision, practice, or policy may be
> relied upon by any decision maker in such proceedings.
> (Art. XXXVIII §2(c))

§2(b)(ii) defines "NBAGL Agreements" to include "any past, present, or
future employment or marketing agreements between the NBAGL and the players
in the NBAGL".

Several provisions turn on exactly those sources:

- Art. II §3(s)(i) pays the Exhibit 10 Bonus only if the player signs
  "prior to the deadline set by the NBAGL for NBAGL teams to designate
  affiliate players" and does not leave the NBAGL, "e.g., by buying out his
  contract with the NBAGL".
- Art. II §3(s) makes the Designating Team pay the bonus "In the event that
  NBAGL rules permit" it to designate the player.
- Art. VI §21(a) lets the NBA discipline a player "for violations of NBAGL
  rules pertaining to gambling".
- Art. XLI §4(d) gives assigned players the travel accommodations provided
  "pursuant to applicable NBAGL policies".
- Art. XLI §4(e)(i)-(ii) requires compliance with "all rules and policies of
  the NBAGL" and allows fines for violating them.

Lean: `every_nbagl_dependent_provision_needs_a_barred_source`.

A System Arbitrator deciding an Exhibit 10 Bonus claim (Art. II is in Art.
XXXII §1) must find the NBAGL designation deadline and the terms of the
player's NBAGL contract. A Grievance Arbitrator reviewing Art. VI §21
discipline must identify the NBAGL gambling rule. Read literally, §2(c)
forbids both parties to mention those sources and forbids the decision
maker to rely on them.

The likely purpose of §2 is narrower: to stop parties from using the WNBA
and NBAGL agreements as aids to interpret this Agreement (§2(b)). §2(c),
however, covers "enforcement" as well as interpretation, and it names
"any practice or policy" of the NBAGL with no exception for provisions that
incorporate them. Nothing in Art. II, VI, or XLI says "notwithstanding
Article XXXVIII".

Confidence: high that the text conflicts; low to medium that a tribunal
would exclude the evidence.

## 4. Three bodies can claim to decide whether a dispute belongs to the System or Grievance Arbitrator

Kind: ambiguity (overlapping scope).

> In addition, in the event of a disagreement between the NBA and the
> Players Association, the System Arbitrator shall have exclusive
> jurisdiction to determine whether the System Arbitrator, the Grievance
> Arbitrator, or some other arbitrator provided for by the provisions of
> this Agreement has jurisdiction to hear or resolve a particular dispute.
> (Art. XXXII §1)

> (a) A party to a Grievance may file a pre-hearing motion with the
> Grievance Arbitrator [...] if that party is seeking to have the Grievance
> dismissed (i) because the Grievance Arbitrator does not have jurisdiction
> to hear the matter under Section 1 above [...].
> (Art. XXXI §3(a))

> Nor, in the absence of agreement by the NBA and the Players Association,
> shall the Grievance Arbitrator have jurisdiction or authority to resolve
> questions of substantive, as opposed to procedural, arbitrability.
> Questions of substantive arbitrability shall include the question of
> whether an arbitrator [...], as opposed to the Commissioner [...], has
> jurisdiction [...] and such questions shall be determined in a judicial
> proceeding [...] in the United States District Court for the Southern
> District of New York.
> (Art. XXXI §6(b))

Lean:

- `three_bodies_claim_which_arbitrator_question`
- `commissioner_question_goes_only_to_court`

Art. XXXII §3(e) treats the which-arbitrator question as one of substantive
arbitrability: it has to carve the §1 power out of the System Arbitrator's
general bar on substantive arbitrability. With that classification, a
Grievance in which the NBA and the Players Association disagree about the
forum has three candidate deciders:

- the System Arbitrator, "exclusive[ly]", under Art. XXXII §1;
- the Grievance Arbitrator, on a §3(a)(i) motion that the matter falls
  under Art. XXXI §1(b)(i) instead;
- the Southern District of New York, under Art. XXXI §6(b), because the
  question is substantive arbitrability and Art. XXXI §6(b) has no carve-out
  for Art. XXXII §1.

The arbitrator-versus-Commissioner question is consistent: both Articles
send it to court. The scope lists themselves match (see "Checked without a
finding"), so the overlap is only about who resolves a disputed
classification.

A narrower reading limits Art. XXXI §3(a)(i) to Grievances where the NBA
and the Players Association do not disagree. The text does not say so.

Confidence: medium.

## 5. Art. XXXII §2(a) does not let a Team or retired player start the appeal that Art. XIII §5 grants them

Kind: inconsistency.

> (a) Subject to Article XIV, Section 5 and Article XXIX, Section 6(b),
> System Arbitrations may be initiated, as set forth below, only by the NBA
> or the Players Association.
> (Art. XXXII §2(a))

> The business valuation expert shall conduct a hearing in which the
> retired player, the Team and/or Team Affiliate, the Players Association,
> and the NBA are afforded the opportunity to appear and participate. [...]
> Within ten (10) days of any decision by the business valuation expert,
> any of the parties may file an appeal with the System Arbitrator, who
> shall conduct a hearing and render a decision within twenty (20) days of
> the filing of the appeal.
> (Art. XIII §5(b)(i))

Lean: `team_valuation_appeal_conflicts_with_section_two`.

The two exceptions in §2(a), Art. XIV §5 and Art. XXIX §6(b), are the only
provisions that §2(a) lets someone other than the NBA or the Players
Association invoke. Art. XIII §5(b)(i) lets "any of the parties", including
the Team and the retired player, file an appeal with the System Arbitrator,
which leads to a new hearing. Art. XXXII §3(a) lists Art. XIII §5 among its
exceptions to Appeals Panel review, so the drafters considered Art. XIII §5
when they wrote Art. XXXII, but they did not add it to §2(a).

The case is realistic. If the NBA wins before the expert, the Team faces
added Team Salary or rescission (Art. XIII §5(b)(ii)). The NBA will not
appeal its own win, and the Team then depends on §2(a) being read to yield.
The specific grant in Art. XIII will likely control, but the text gives the
NBA an argument to dismiss.

Confidence: medium.

## 6. A terminated System Arbitrator loses cases filed after the notice of termination

Kind: gap.

> Notice of termination of the System Arbitrator shall be given [...]
> during the period May 10 through May 15 immediately preceding the end of
> any term. [...] A System Arbitrator as to whom a notice of termination has
> been given shall continue to have jurisdiction only with respect to
> (i) System Arbitrations in which a hearing has been commenced or scheduled
> for a date certain, and (ii) System Arbitrations initiated [...] within the
> thirty (30) day period preceding the service of the notice of termination
> [...].
> (Art. XXXII §6(b))

Lean:

- `case_filed_after_notice_is_orphaned`
- `older_unscheduled_case_is_dropped`

The two-year term ends on June 30, about seven weeks after the notice. The
clause speaks from the moment notice "has been given". Read literally, a
case initiated between the notice and June 30, with no hearing yet
scheduled, is in neither (i) nor (ii). The successor is chosen under §6(a)
only "Following the giving of such notice", so no arbitrator clearly holds
the case. The period matters: Art. XI §5(p) offer-sheet disputes must be
resolved "within five (5) days", and free agency opens right after June 30.

A second oddity follows from the same words. An unscheduled case initiated
40 days before the notice is dropped, while one initiated 15 days before is
kept.

A charitable reading applies "continue to have jurisdiction only" from the
end of the term, so the outgoing arbitrator keeps full jurisdiction until
June 30. Art. XXXI §7(a) uses the same wording for the Grievance Arbitrator,
so the question affects both Articles.

Confidence: medium-low.

## 7. Player-Produced Content must be produced during the Season, but Content Participants get footage in the offseason to put into it

Kind: inconsistency.

> (a) [...] A player shall, upon request, receive footage [...] for the
> purpose of incorporating such footage into content produced by or on
> behalf of such player during such Season ("Player-Produced Content") [...].
> (b) [...] A Content Participant for a Season shall, upon request, receive
> footage [...] and game footage and game photos [...] for the purpose of
> incorporating such footage and photos into Player-Produced Content [...]
> during such Season and the immediately following offseason [...].
> (Art. XXXVII §2(a)-(b); checked against PDF page 533)

Art. I §1(ooo) defines a "Season" as running from the first day of training
camp through the last game of the NBA Finals.

Lean: `offseason_footage_cannot_reach_player_produced_content`.

§2(a) defines Player-Produced Content by when it is produced: "during such
Season". Content produced in the offseason is therefore not Player-Produced
Content. §2(b) nevertheless gives Content Participants footage in the
offseason "for the purpose of incorporating" it into Player-Produced
Content. The consequences:

- Offseason content is outside the license in §2(e) and the posting right
  in §2(f), which both cover only Player-Produced Content (besides unedited
  game footage and photos).
- NBA Player Days often happen in the offseason (§1(b)(i)(1)). A player who
  edits that footage in August is not producing Player-Produced Content.
- "such Season" in §2(a) has no antecedent; no Season is named earlier in
  §2(a) or in §1(c).

The likely intent is that Player-Produced Content is any content a player
produces, with the Season limiting only the footage access window.

Confidence: medium.

## 8. The fee-shifting rule for $10-15 million audit disputes has no rule for partial success

Kind: ambiguity.

> (g) If the Disputed Adjustments for all Teams are adverse to the party
> asserting the dispute in an aggregate amount of $10 million or more but
> less than $15 million [...], and if the party asserting such dispute does
> not prevail before the System Arbitrator, then that party shall pay all of
> the fees and expenses of the System Arbitrator and the reasonable costs
> and expenses, including attorneys' fees, of the other party [...].
> (Art. XXXII §9(g))

Lean: `partial_success_has_no_fee_rule`.

Disputed Adjustments are disputes over amounts (§9(e)). An arbitrator
deciding an amount often lands between the two positions. "does not
prevail" is binary, and the text does not say whether winning, say, $4
million of a $12 million claim counts as prevailing. The answer moves all
arbitrator fees and the other side's attorneys' fees. The proviso covers
only the case where "each party has asserted a dispute upon which it has
not prevailed".

Confidence: medium-low.

## 9. The offseason NBA Player Day window can open in the previous Salary Cap Year

Kind: inconsistency (minor).

> A player may [...] be required to participate one (1) time each Salary Cap
> Year [...] in an NBA-arranged "NBA Player Day" [...].
> (i) [...] A player's NBA Player Day for a Salary Cap Year may take place
> during [...] (1) [...] the off-season preceding the applicable Season [...]
> (ii) [...] within the period beginning one (1) week after the Draft and
> ending at the start of training camp for the following Season.
> (Art. XXXVII §1(b))

Lean: `window_opened_in_june_2023`.

The Draft is held in late June. When it falls on or before June 23, the
window opens on or before June 30, inside the previous Salary Cap Year. The
2023 Draft was held on June 22, so the window opened on June 29. A Player
Day held on June 29 or 30 is "for" the next Salary Cap Year under §1(b), but
it takes place "during" the current one for the appearance count of Art. II
§8(a)(iii). A player could then attend two Player Days within one Salary Cap
Year: one at All-Star Weekend and one in late June.

Confidence: high that the window can open in June; low impact.

## Notes without a Lean theorem

- Art. XXXVII §3 refers to "the Group License (as defined in the Uniform
  Player Contract)". The UPC defines "Group License Agreement" (¶14(a)) and
  refers to "the Group License as described in the Group License
  Agreement". It never defines "Group License". The indemnity carve-out
  therefore points at a term defined only outside the Agreement.
- Art. XXXII §9(a) applies §9 "at the request of either the NBA or the
  Players Association", while §10(a) applies §10 unconditionally. The text
  does not say when the request must be made, so it is unclear whether the
  30-day bar of §9(c) applies to a claim filed after 30 days if neither
  party has yet requested §9.
- Art. XXXVII §1(a) promises "at least $3,500" per NBA Properties
  appearance but does not say who pays. Art. II §8(a)(i) makes the Team pay
  $3,500 only for appearances for a Team sponsor.

## Checked without a finding

- The scope lists of Art. XXXII §1 and Art. XXXI §1(b)(i) are word-for-word
  identical, including the Art. VII §3(d)(5) exception and the Unauthorized
  Sponsor Promotion clause. The Lean list models the Article and Section
  items only (`carve_out_matches_system_list`). Art. XXXI
  §1(a)(i) covers everything else, so the two scopes neither overlap nor
  leave a gap.
- The list item "XXII, Section 14(j)(iii)" can be parsed as all of Art. XXII.
  That parse would send wearables disputes to the System Arbitrator, against
  Art. XXII §13(h), which sends them to the Grievance Arbitrator. The
  section-only parse fits both Art. XXII §13(h) and §14(j)(iii)
  (`whole_article_reading_contradicts_wearables_clause`,
  `section_reading_agrees_with_wearables_clause`). Context resolves the
  parse.
- Every exception to Appeals Panel review in Art. XXXII §3(a) exists and
  makes the System Arbitrator's decision final: Art. X §10(f), Art. XI
  §5(p), Art. XIII §5(b)(i), and Art. XXIX §6(b)(viii).
- Art. XXXII §2(a) cites Art. XIV §5 and Art. XXIX §6(b); both let players
  start proceedings before the System Arbitrator.
- Art. XXXII §9 and §10 cite Art. VII §10(a) (Interim Audit Report,
  Accountants, Designated Share Information) and Art. VII §12 (Adjustment
  Schedules); all those definitions exist there. Art. VII §10 and §12 cite
  Art. XXXII §9(b), §9(c), and §10 correctly.
- The Disputed Adjustment bands of §9(e)-(h) are contiguous at $10 million
  and $15 million (`audit_bands_are_contiguous`). The §10(d) appeal
  threshold has no gap at $5 million (`five_million_is_not_appealable`).
- Selection arithmetic works: an 11-name list with up to 5 deletions per
  party always leaves a name (`system_arbitrator_list_never_empties`), and
  15 names struck to 3 give each party 6 strikes
  (`appeals_panel_strikes_are_even`).
- The §8(b) briefing window of 15 to 25 days is never empty
  (`general_brief_window_is_nonempty`).
- §3(b) lets the System Arbitrator issue a summary first and a full opinion
  later, but caps both at 30 days after the record closes. The cap and the
  "reasonable time" are consistent.
- Art. XXXVII §1(a) and Art. II §8(a)(i) agree that up to 2 of the 12
  appearances go to NBA Properties (`nba_properties_limits_agree`). Art.
  XXXVII §1(b) and Art. II §8(a)(iii)(A) agree that a Player Day counts as
  one appearance. UPC ¶13(c) and ¶13(e) cite Art. XXXVII §1(b) and
  §2(b)(ii) correctly. The 15-day All-Star notice meets the 14-day notice of
  Art. II §8(a)(ii)(E) (`all_star_notice_meets_appearance_notice`).
- Art. XXXVI §2 does not fine a Team that negotiates with a certified agent
  whom the player did not authorize, while §1 still bars approval
  (`unauthorized_certified_agent_blocks_approval_without_fine`). The list
  safe harbor overrides actual knowledge (`listed_agent_is_never_fined`).
  Both look deliberate.
- Art. XXXIV's four classes cover every present or prospective player,
  given the Art. I §1(fff) definition of "Rookie"
  (`recognized_classes_cover_prospective_players`).

## Coverage

Art. XXXII (System Arbitration):

- §1 Jurisdiction: formalized (`Jurisdiction.systemArbitratorList`,
  `assignForum`, `decidersUnderArticleXXXII`).
- §2 Initiation: partially formalized. (a) is formalized
  (`mayInitiateUnderSectionTwo`). The 3-year limitation in (c) is not
  formalized, because Core `Date` has no order and the rule has no
  interaction to check. (b) and (d) are service formalities.
- §3 Hearings: partially formalized. The award and appeal-notice deadlines
  of (b) and (d) are in `Procedure.awardDeadline` and
  `appealNoticeDeadline`. The arbitrability limit of (e) is in
  `decidersUnderArticleXXXII`. The remedies of (b) and the discovery powers
  of (c) are not formalized, because they have no decidable structure.
- §4 Costs: formalized (`Procedure.allocatePostponementFee`).
- §5 Procedure: not formalized. The 72-hour notice and service list do not
  interact with other rules.
- §6 Selection of System Arbitrator: formalized
  (`remainingSystemArbitratorNames`, `keepsJurisdiction`).
- §7 Selection of Appeals Panel: partially formalized. The strike arithmetic
  is checked. The one-year terms and the June 30 discharge are not.
- §8 Appeals: formalized (`appealNoticeDeadline`, `generalBriefWindow`,
  `appealDecisionDeadline`). The Second Circuit standard of review in (c) is
  not formalized.
- §9 Interim Audit Reports: formalized for (b), (c)(i), and (e)-(h)
  (`InterimAudit`). The (d) deadlines are in `Procedure`. (c)(ii) and
  (c)(iii) are not formalized.
- §10 Adjustment Schedules: formalized (`isTimelyUnderArticleXXXII`,
  `isAdjustmentAwardAppealable`, `Procedure` deadlines). The 2-day hearing
  limit in (c) is not formalized.

Art. XXXIV (Recognition Clause): formalized
(`Recognition.isInBargainingUnit`).

Art. XXXV (Savings Clause): not formalized. It states an obligation to
renegotiate and has no decidable structure.

Art. XXXVI (Player Agents):

- §1 Approval: formalized (`mayApproveContract`).
- §2 Fines: formalized (`assessTeamFine`).
- §3 Players as agents: not formalized; a plain prohibition with no stated
  penalty.
- §4 Indemnity: not formalized; the 5-day notice condition does not
  interact with other rules.
- §5 Agent lists: formalized (`maximumDaysBetweenListUpdates`).
- §6 Confirmation: formalized as a constant
  (`confirmationResponseBusinessDays`).
- §7 Agent rules compliance: (b) formalized as a constant
  (`maximumAgentFine`); (a) is a process obligation.

Art. XXXVII (Player Appearances, Content, Uniform):

- §1 Player activities: formalized for (a), (b), and (d)
  (`Appearances.nbaPropertiesAppearanceLimit`, `isRequirablePlayerDay`,
  `doesWindowOpenInPriorSalaryCapYear`, `maximumFailureToAppearFine`). The
  footage access of (c) is not formalized.
- §2 Content: partially formalized. (a), (b), and (c)(iii)(2) are in
  `Content`. The posting platforms, sponsorship limits, and process terms
  of (d)-(j) are not formalized, because they are qualitative.
- §3 Indemnity: not formalized; see the note on "Group License".
- §4 Uniform: formalized for (a) (`isPermittedWornItem`); (b) is a
  qualitative ban.

Art. XXXVIII (Integration, Interpretation, Choice of Law):

- §1 Integration: formalized as a reference rule
  (`Interpretation.mayReferTo`, `negotiatingHistory`).
- §2 Interpretation: formalized (`mayReferTo`,
  `every_nbagl_dependent_provision_needs_a_barred_source`).
- §3 Choice of law: not formalized. New York law matches the New York
  C.P.L.R. in Art. XXXII §3(c) and the Southern District of New York venue
  in Art. XXXII §3(e).
