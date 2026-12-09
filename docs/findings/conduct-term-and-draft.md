# Findings: player conduct, contract length, and the NBA Draft

This file records findings from these modules:

- `NbaCba/ArticleVI/Suspensions.lean`: per-game pay reductions and carried
  suspensions (Art. VI §1, §6(a), §21(b)).
- `NbaCba/ArticleVI/Discipline.lean`: fixed fines, counseling, the violent
  felony rule, and the One Penalty rule (Art. VI §2-§10, §12(b), §18).
- `NbaCba/ArticleVI/GamingAndCannabis.lean`: Gaming Company and cannabis
  rules (Art. VI §15(b), §19, §20).
- `NbaCba/ArticleIX/ContractLength.lean`: maximum terms and the counting of
  Seasons (Art. IX).
- `NbaCba/ArticleX/Eligibility.lean`: Draft eligibility and Early Entry
  withdrawals (Art. X §1, §8(c), §9).
- `NbaCba/ArticleX/DraftRights.lean`: Required Tender deadlines, Non-NBA
  Signings, and Combine dispute deadlines (Art. X §4, §5, §10).

## 1. Art. VI §12(b)(iii) cites the wrong Section for uniforms

Kind: inconsistency (wrong cross-reference).

> Nothing in Section 12(a) above shall be construed to modify or alter [...]
> (iii) Article XXXVII, Section 2 of this Agreement governing player
> uniforms. (Art. VI §12(b))

Article XXXVII has four Sections:

- §1 Player Activities on Behalf of the NBA.
- §2 Additional Content Opportunities for the NBA and Players.
- §3 Indemnity.
- §4 Uniform.

Lean: `NbaCba.ArticleVI.Discipline.cited_section_does_not_govern_uniforms`

Section 2 says nothing about uniforms. Section 4 holds the uniform rules
("a player shall wear only the Uniform as supplied by his Team"). The
reference was probably not renumbered when the content Section was added.
Read literally, the carve-out protects the content-session rules and leaves
the uniform rules open to the on-court bargaining duty of §12(a).

Confidence: high that the citation is wrong (checked against the PDF, page
145). The intended meaning is clear.

## 2. July 31 falls in no Art. X §5(a)(ii) notice period

Kind: gap.

> (ii) the date of the NBA Draft occurring in the twelve-month period from
> August 1 to July 30 in which the player notifies such Team of his
> availability and intention to play in the NBA during the Season
> immediately following said twelve-month period [...] (Art. X §5(a)(ii))

Lean:

- `NbaCba.ArticleX.DraftRights.july_thirty_first_is_in_no_notice_period`
- `NbaCba.ArticleX.DraftRights.only_july_thirty_first_is_uncovered`
- `NbaCba.ArticleX.DraftRights.notice_period_is_one_day_short`

August 1 through July 30 covers 364 days. A drafted player with a Non-NBA
Signing who notifies his Team on July 31 is in no "twelve-month period".
Clause (ii) then names no Draft, so his one-year exclusive period has no
start under (ii). Only clause (i) can still apply, and only if he is free to
sign immediately. The PDF (page 325) has the same "July 30".

Confidence: high on the text. The practical effect is small, because most
notices come by the July 1 date of §5(b).

## 3. §20(b)(i) permits a controlling stake in some Marijuana Companies

Kind: ambiguity.

> (iii) "Marijuana Company" means an entity that [...] (B) produces or sells
> CBD Products and has an affiliate that produces or sells one or more
> Marijuana Products under the same or a substantially similar brand [...]
> (Art. VI §20(a)(iii))

> (i) Subject to Section 20(b)(ii) below and Article XIII, a player may hold
> a direct or indirect ownership interest (whether controlling or
> non-controlling) in an entity that produces or sells CBD Products, provided
> that (A) such entity does not also produce or sell one or more products
> containing any Prohibited Substance or any other Schedule I or II substance
> [...] (Art. VI §20(b)(i))

> (ii) [...] a player may hold a direct or indirect ownership interest in a
> Marijuana Company, provided that: (A) Such interest is passive [...] (B)
> [...] less than a fifty percent (50%) beneficial interest [...]
> (Art. VI §20(b)(ii))

Lean:
`NbaCba.ArticleVI.GamingAndCannabis.controlling_stake_in_affiliate_marijuana_company_is_contested`

Take a CBD brand whose affiliate sells THC products under the same brand.
The brand entity sells only CBD Products, so:

- It is a Marijuana Company under §20(a)(iii)(B).
- It meets every condition of §20(b)(i), because it does not "also produce
  or sell" a Prohibited or Schedule I substance. Only its affiliate does.

§20(b)(i) expressly allows a "controlling" interest, so §20(d) does not
prohibit it. §20(b)(ii) allows only a passive stake below 50%. The only link
between the two clauses is "Subject to Section 20(b)(ii)". That phrase can
mean that (ii) controls every Marijuana Company, or only that (ii) is a
separate permission.

The endorsement rules show that the drafters knew how to exclude a Marijuana
Company: §20(c)(i)(A) requires that the entity "is not a Marijuana Company".
§20(b)(i) has no such clause. The affiliate structure is common in the
cannabis industry, so the question is realistic.

Confidence: medium.

## 4. Per-game reductions can exceed the whole Base Compensation

Kind: gap.

> the Current Base Compensation payable to the player for the year [...]
> shall be reduced by 1/91.6th of the player's Base Compensation for each
> missed Exhibition, Regular Season, Play-In, or playoff game
> (Art. VI §1(a)(i))

> [...] 1/110th of the player's Base Compensation for each missed
> Exhibition, Regular Season, Play-In, or playoff game for any suspension of
> twenty (20) games or more (Art. VI §1(a)(ii))

Lean:

- `NbaCba.ArticleVI.Suspensions.holdout_reduction_exceeds_whole_salary`
- `NbaCba.ArticleVI.Suspensions.long_suspension_reduction_exceeds_whole_salary`
- `NbaCba.ArticleVI.Suspensions.force_majeure_share_never_exceeds_whole`

The fractions count actual games, and a Team can play many games:

- Art. XX §2(a) allows up to six Exhibition games before a Regular Season
  and three during it.
- A Team plays 82 Regular Season games, up to two Play-In games, and up to
  28 playoff games.

A player who holds out all Season with a Team that plays four Exhibition
games and a six-game first-round series misses 92 games. The reduction is
92/91.6 of his Base Compensation. A suspension that covers a Season of a
Finals Team can pass 110 games. §1(a) does not say whether the reduction
stops at the amount payable, or whether the excess carries to other
Compensation or later years.

The CBA handles the same problem elsewhere. The Force Majeure reduction of
Art. XXXIX §5(b) uses 1/92.6th, but it deems a fixed schedule "notwithstanding
the actual number of games", so it never passes 100%. Article VI has no such
cap.

A second, smaller mismatch: the reduction is a share of Base Compensation,
which includes Deferred Base Compensation, but it comes out of Current Base
Compensation. A player with deferred salary loses his current salary in
fewer games.

Confidence: medium-low. The over-100% case needs a full-Season absence on a
playoff Team.

## 5. Signing early ends an odd-length carried suspension one game sooner

Kind: inconsistency.

> (i) The player's suspension shall be deemed to have been served as of the
> day following the day on which the Team [...] has played a number of
> games in such Regular Season equal to one and one-half (1.5) times the
> number of games that remained to be served [...] (rounded up to the
> nearest whole number) (Art. VI §1(c)(i))

> For clarity, if a player [...] signs a Player Contract before his
> suspension has been deemed to have been served pursuant to Section 1(c)(i)
> above, the number of games of the suspension that will be deemed to have
> been served as of the date he signs such Player Contract shall equal
> two-thirds (2/3) of the number of games played by his prior Team [...]
> (rounded to the nearest whole number). (Art. VI §1(c))

Lean:

- `NbaCba.ArticleVI.Suspensions.signing_one_game_early_completes_odd_suspension`
- `NbaCba.ArticleVI.Suspensions.signing_credit_never_overshoots`

Clause (i) rounds up, and the clarifying sentence rounds to the nearest
number. For every odd number r of remaining games, the two disagree. Take
r = 1:

- Clause (i): the suspension is served after the prior Team plays
  ceil(1.5) = 2 games.
- After the prior Team plays one game, the player signs. The clarifying
  sentence credits round(2/3) = 1 game, so nothing is left to serve.

The player who signs plays one game earlier than clause (i) allows a player
who waits. The theorem proves this for every odd r. The credit never
exceeds r, so the effect is at most one game.

Confidence: medium. The arithmetic is certain. The effect is one game of
eligibility.

## 6. A conviction can require an NBA suspension that the One Penalty rule bars

Kind: contradiction (under a realistic sequence).

> When a player is convicted of (including by a plea of guilty, no contest,
> or nolo contendere to) a violent felony, he shall immediately be suspended
> by the NBA for a minimum of ten (10) games. (Art. VI §7)

> If the NBA does not prohibit or rescind the Team's discipline, [...] and,
> if the Team's discipline becomes effective or remains in effect, the NBA
> may not thereafter impose discipline on the player for that act or
> conduct. (Art. VI §10(b))

Lean:

- `NbaCba.ArticleVI.Discipline.team_discipline_then_conviction_conflicts`
- `NbaCba.ArticleVI.Discipline.conflict_requires_team_discipline_left_in_effect`

Consider this sequence:

1. A Team suspends a player for violent off-court conduct. Art. VI §16(a)
   allows this when the Team has an independent basis.
2. The NBA does not rescind the Team's discipline within 48 hours.
3. Months later, the player is convicted of a violent felony for that
   conduct.

§7 then says the NBA "shall" suspend him for at least ten games, and
§10(b) says the NBA "may not" discipline him for that conduct. §10(c) lists
only two exceptions: termination for egregious conduct and a failure to
report after a trade. Neither covers a conviction. The NBA can avoid the
clash only by rescinding every Team discipline for violent conduct within
48 hours, before it knows whether a conviction will follow.

The clash disappears if a conviction is a separate "act or conduct", or if
the conduct falls under the Domestic Violence Policy (Art. VI §17).
Neither reading has support in §10.

Confidence: low-medium.

## 7. The pre-2024 Second Round tender deadline is a window, not a date

Kind: ambiguity.

> provided that, [...] (ii) in the two (2) weeks before the September 5
> immediately following the Initial Draft (for a Second Round Pick selected
> in an NBA Draft prior to the 2024 NBA Draft) [...] such Team has made a
> Required Tender to such player. (Art. X §4(a))

> "Required Tender" means an offer [...] that: (i) on or before the date
> specified in Article X is either personally delivered [...]
> (Art. I §1(ddd))

> [...] the player will become a Rookie Free Agent on [...] (ii) on the
> September 6 following such Draft (for a Second Round Pick selected in an
> NBA Draft prior to the 2024 NBA Draft) [...] (Art. X §4(e))

Lean:

- `NbaCba.ArticleX.DraftRights.early_tender_accepted_by_definition_but_not_by_window`
- `NbaCba.ArticleX.DraftRights.september_fifth_is_orphaned`
- `NbaCba.ArticleX.DraftRights.free_agency_follows_deadline_for_single_date_categories`

The other two categories pair a deadline with the next day: July 15 with
July 16, and August 5 with August 6. The pre-2024 Second Round category
does not:

- §4(a)(ii) sets a window, "in the two (2) weeks before the September 5".
  Read literally, a tender on August 1 is too early. Art. I §1(ddd) asks
  only for delivery "on or before the date specified", so the August 1
  tender is valid under the definition.
- September 5 itself is "before" no September 5, so a tender that day
  misses the window. Yet §4(e) frees the player only on September 6.

The rule still matters, though pre-2024 picks are past their first summer.
Art. X §6(a) requires an Early Entry player's Team to tender "each year by
the date specified in Section 4(a)", and Art. X §7(b) and §7(c) use "the
applicable date set forth in Section 4(a)". For a pre-2024 Second Round
Pick, §4(a) gives no single date.

Confidence: medium-low.

## 8. §1(b) grants eligibility in one Draft only, so re-entry after withdrawal has no basis

Kind: ambiguity. This extends finding 6 of `docs/findings/free-agency.md`.

> (b) A player shall be eligible for selection in the first NBA Draft with
> respect to which he has satisfied all applicable requirements of
> Section 1(b)(i) below and one of the requirements of Section 1(b)(ii)
> below (Art. X §1(b))

> An Early Entry player who is eligible to be selected in the next NBA Draft
> pursuant to Section 1(b)(ii)(G) above shall be entitled to withdraw from
> such Draft [...]. A player shall not be entitled to withdraw from more
> than two (2) NBA Drafts. (Art. X §8(c))

> [...] he will be deemed to have withdrawn from such Draft in accordance
> with Section 8(c) above (even if such player had previously withdrawn, or
> had previously been deemed to have withdrawn, from two (2) or more NBA
> Drafts) (Art. X §9(b)(i))

Lean:

- `NbaCba.ArticleX.Eligibility.redeclared_player_is_not_eligible_literally`
- `NbaCba.ArticleX.Eligibility.literal_reading_allows_at_most_one_withdrawal`
- `NbaCba.ArticleX.Eligibility.second_withdrawal_is_unreachable`

A freshman who files an Early Entry request satisfies §1(b)(i) and
§1(b)(ii)(G) for that Draft. That Draft is "the first NBA Draft with respect
to which he has satisfied" the requirements. A withdrawal does not undo
the written request, so the first such Draft stays the same. §1(b) grants
eligibility for that one Draft only.

The rest of Article X assumes more:

- §8(c) caps withdrawals at two, which needs eligibility in a second Draft.
- §9(b)(i) contemplates players who withdrew from "two (2) or more" Drafts.
- §6(a) and §6(b) refer to the Draft in which the player "would, absent his
  becoming an Early Entry player, first have been eligible", which is also
  a later Draft.

Under the literal §1(b), no player can withdraw twice. Some implied rule
must restore eligibility after a withdrawal, but the text never states it.
The text also does not say whether that later eligibility counts toward the
two-Draft cap of §1(a). The earlier review of finding 6 noted that the cap
works only if a withdrawn Draft does not count.

Confidence: medium-low. Practice is clear, but the text needs an unstated
rule.

## 9. §5(c) frees a player whom §5(b) did not require the Team to tender

Kind: gap.

> (ii) If, by July 1 of any year following 2023, the player notifies the
> Team [...] that by August 1 of such year he will [...] be under no
> contractual or other legal impediment [...], and provided that on such
> August 1 the player is in fact under no such contractual or other legal
> impediment, then, in order to retain the exclusive NBA rights [...], such
> Team must make a Required Tender to the player by August 10 of such year.
> (Art. X §5(b))

> (c) If the player gives the required notice by July 1 of any year, and the
> Team that drafted him fails to make a Required Tender by [...] August 10
> of such year [...], the player shall thereupon become a Rookie Free Agent.
> (Art. X §5(c))

Lean: `NbaCba.ArticleX.DraftRights.section_5c_frees_player_without_section_5b_duty`

§5(b) imposes the tender duty only if the player is "in fact" free on
August 1. §5(c) repeats the notice condition but drops that proviso. Take a
player whose European buyout falls through in late July. He sent a notice,
but he is not free on August 1. Read literally, §5(c) makes him a Rookie
Free Agent on August 10 unless the Team tenders, although §5(b) never
required a tender.

The opposite reading treats "the required notice" as a notice that §5(b)
made effective. §5(a) supports it: a notice "will not be effective until the
player is under no contractual or other legal impediment".

Confidence: low.

## 10. The kratom rule may not reach the facility ban of §15(b)

Kind: ambiguity.

> (b) No player shall use any Marijuana Product (defined below) while he is
> physically present at a facility or venue owned, operated, or being used
> by a Team, the NBA, or any Team- or League-related entity.
> (Art. VI §15(b))

> (a) As used in this Section 20, the following terms shall have the
> following meanings: [...] (iv) [...] For purposes of this Section 20, any
> products containing both CBD and a non-CBD form of cannabis, and any
> products containing kratom, shall be Marijuana Products.
> (Art. VI §20(a))

Lean: `NbaCba.ArticleVI.GamingAndCannabis.kratom_product_depends_on_definition_scope`

§15(b) borrows the definition "below", but §20(a) defines its terms "As used
in this Section 20". The kratom sentence repeats the limit: "For purposes of
this Section 20". So a kratom product may not be a Marijuana Product under
§15(b), and kratom use at an arena may fall outside the ban. The CBD and
cannabis mix needs no deeming, because §20(a)(iv)(A) already covers any
product with a non-CBD form of cannabis. Only kratom depends on the scope.

Confidence: low.

## Checked without a finding

- Art. IX is consistent with the rest of the CBA:
  - A final-year Veteran Extension adds at most four new Seasons, whether
    it is signed during the Season, in June, or in the summer
    (`veteran_extension_adds_at_most_four_new_seasons`).
  - Art. II §7(g) requires at least four new Seasons for a higher-max Rookie
    Scale Extension, which fits the six-Season cap of §1(b)
    (`higher_max_rookie_extension_minimum_fits_maximum`).
  - Art. I §1(r) and Art. IX §1(d) agree on six Seasons for a DVPE
    (`designated_veteran_extension_adds_exactly_five_new_seasons`).
  - The four-Season extend-and-trade limit of Art. VII §8(e)(2) is a
    "shorter term [...] expressly provided" (`extend_and_trade_limit_is_stricter`).
  - The Rookie Scale Extension window of Art. VII §7(b)(1) opens after June
    30, so §2's June rule never applies to it.
  - The references to Art. VII §9(a)(1) and §9(a)(2) exist and say what
    Art. IX claims.
- The Combine dispute deadlines of Art. X §10(c)-(f) always yield a decision
  at least two days before the Draft (`timely_dispute_is_decided_before_draft`).
- Art. X §1(b)(ii)(F) says "is or will be twenty-two" without "at least",
  unlike (E). The gap is harmless: the Draft of the year he turns 22 is
  already his first eligible Draft
  (`international_route_requires_exactly_twenty_two`,
  `international_player_is_eligible_at_twenty_two`).
- Art. VI §21(b) names the reference Team only when the player signs. Until
  then §1(c)(i) has no Team to count, but nothing depends on the count before
  he signs.
- Art. VI §4(b)'s Rookie Transition Program proviso has no excuse clause of
  its own. The proviso modifies the main clause, so the "without proper and
  reasonable excuse" condition carries over. §4(c) confirms that a late-signed
  rookie receives materials instead.
- CBD Products and Marijuana Products are disjoint, and the 0.3% THC
  boundary is consistent (`cbd_and_marijuana_products_are_disjoint`).
- The Gaming Company ceilings of §19(b)(i)(B) are exclusive. "Equal to less
  than a one percent" is awkward but means "less than 1%".
- Art. X §3(b)'s example (30 Teams, one forfeited first-round pick, 29
  selections) agrees with the rule.
- Cross-references checked: Art. VI §1(b) and §12 to Art. XXXI §9(c); Art. VI
  §3 to Art. II §8; Art. VI §6(b) to Art. VII §10(a)(1); Art. X §3(b) to
  Art. VIII §1(b)(ii); Art. X §4(g) to Art. I §1(ddd); Art. X §4(h) to
  Art. II §15; Art. X §9 to Art. XXII §14. All exist and match the stated
  subject.

## Coverage

Article VI:

| Section | Status | Notes |
| --- | --- | --- |
| §1 Games | Formalized | `Suspensions`: `computeReductionShare`, `countGamesUntilServed`, `countGamesCreditedOnSigning`. §1(b)'s one-game share is not modeled. |
| §2 Practices | Formalized | `Discipline.computePracticePenalty`. |
| §3 Promotional Appearances | Formalized | `Discipline.computeAttendancePenalty`. |
| §4 Mandatory Programs | Partially formalized | Penalties in `computeAttendancePenalty`. Program content in §4(a) and §4(c) is prose. |
| §5 Training | Partially formalized | Fines in `computeAttendancePenalty`. §5(d) is prose. |
| §6 Charitable Contributions | Partially formalized | `countMinimumCollectedGames`. The 50/50 split and remittance timing are not modeled. |
| §7 Unlawful Violence | Formalized | `Discipline.mustNbaSuspend`. |
| §8 Counseling | Partially formalized | `IsValidSessionCount`, `computeCounselingRefusalFine`. §8(a) is a joint-agreement procedure. |
| §9 Firearms | Not formalized | Prohibitions with no numeric content; discipline is under the NBA Constitution. |
| §10 One Penalty | Formalized | `Discipline.mayNbaDiscipline`. |
| §11 League Investigations | Not formalized | Procedural notice rules. |
| §12 On-Court Conduct | Partially formalized | Only the §12(b)(iii) cross-reference (`cited_section_does_not_govern_uniforms`). The rest is a bargaining duty and a hearing procedure. |
| §13 Off-Court Conduct | Not formalized | Procedural disclosure duty. |
| §14 Motor Vehicles | Not formalized | Document duty; the only number is a 14-day deadline. |
| §15 Alcohol and Controlled Substances | Partially formalized | §15(b)'s definition scope (`isMarijuanaProductOutsideSection20`). §15(a) is a referral rule. |
| §16 Player Arrests | Not formalized | Prose; used as context for finding 6. |
| §17 Domestic Violence Policy | Not formalized | Incorporates Exhibit F. |
| §18 Trades | Formalized | `maximumTradeDemandFine`. |
| §19 Gaming Companies | Partially formalized | §19(b) ownership (`mayHoldGamingInterest`). Endorsement rules in §19(c) are not modeled. |
| §20 Cannabis Companies | Partially formalized | §20(a) and §20(b) (`isCbdProduct`, `isMarijuanaProduct`, `isMarijuanaCompany`, `isPermittedLiterally`). The endorsement approval process of §20(c) is not modeled. |
| §21 Former NBAGL Players | Partially formalized | §21(b)'s reference Team (`findReferenceTeam`). §21(a) is a scope rule. |

Article IX:

| Section | Status | Notes |
| --- | --- | --- |
| §1 Maximum Term | Formalized | `ContractLength.computeTermLimit`, `isTermPermitted`. |
| §2 Computation of Time | Formalized | `ContractLength.countSeasonsAtSigning`, `countTerm`. |

Article X:

| Section | Status | Notes |
| --- | --- | --- |
| §1 Player Eligibility | Formalized | `Eligibility.satisfiesRequirements`, `isEligibleLiterally`. Education routes (A)-(D) are inputs, not derived from school records. §1(a)'s two-Draft cap is discussed in finding 8 but not modeled. |
| §2 Timing of Draft | Partially formalized | The July 10 bound is used in `isTimelyTenderLiterally`. |
| §3 Number of Choices | Not formalized | Checked by hand; Art. VIII rookie scale modules cover forfeitures. |
| §4 Negotiating Rights | Partially formalized | Tender deadlines and Rookie Free Agent dates (`isTimelyTenderLiterally`, `computeRookieFreeAgentDay`). The Initial and Subsequent Draft state machine is not modeled. |
| §5 Non-NBA Signings | Partially formalized | §5(a)(ii) period (`findNoticePeriodOffset`) and §5(b)-(c) (`isTenderRequiredUnderB`, `becomesRookieFreeAgentUnderC`). The renewal rules of §5(d)-(f) are not modeled. |
| §6 Early Entry | Not formalized | Discussed in findings 7 and 8. |
| §7 Assignment of Draft Rights | Not formalized | Its "later of" deadlines are simple; finding 7 covers its reference to §4(a). |
| §8 General | Partially formalized | §8(c) withdrawals (`countWithdrawableDrafts`). §8(a), (b), (d), (e) are prose. |
| §9 Draft Combine | Not formalized | Discussed in finding 8. |
| §10 Combine Disputes | Formalized | `DraftRights.IsTimely`, `timely_dispute_is_decided_before_draft`. |
