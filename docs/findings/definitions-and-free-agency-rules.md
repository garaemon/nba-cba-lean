# Findings: Art. I definitions audit and Art. XI §1-§3 free agency rules

This file records findings from these modules:

- `NbaCba/ArticleI/Definitions.lean`: a table of all 87 items of Art. I §1,
  with the terms each item defines, the provisions it cites, and the other
  items it uses. The module checks the lettering, the alphabetical order, the
  cross-references, and the cycles of the uses relation.
- `NbaCba/ArticleI/TermUsage.lean`: undefined terms, terms defined twice, and
  the money effect of the undefined "Maximum Player Salary".
- `NbaCba/ArticleI/DesignatedVeteran.lean`: the circular Designated Veteran
  Player definitions (Art. I §1(p)-(r)).
- `NbaCba/ArticleXI/NegotiationTiming.lean`: negotiation and signing times
  (Art. XI §1(a)), the tampering fine (§1(b)), the statement bans (§1(c),
  §1(f)), and the Right of First Refusal limits (§1(d), §2).
- `NbaCba/ArticleXI/WithholdingServices.lean`: withholding services
  (Art. XI §3).

Method: a throwaway scan of `docs/nba_cba.md` built the Art. I table, listed
quoted definitions in all Articles, and listed capitalized phrases that never
appear in quotation marks. Each candidate was then checked by hand against
the text, and each finding below was checked against `nba_cba.pdf`. The Lean
modules encode the results and the checks. Page numbers are the printed page
numbers of the PDF.

The Free Agent classes of Art. I §1(t), (yy), (rr), (ww), and (fff)-(ggg) are
covered in `free-agency.md` and are not repeated here.

## 1. Art. I §1(ll) cites Art. VII §2(b) for the Minimum Team Salary

Kind: inconsistency (wrong cross-reference).

> (ll) "Minimum Team Salary" means the minimum Team Salary a Team must have
> for a Salary Cap Year as determined in accordance with Article VII,
> Section 2(b). (Art. I §1(ll), p. 5)

> (b) Operation of Salary Cap. (1) Basic Rule. A Team's Team Salary may not
> exceed the Salary Cap at any time [...] (2) Room. [...] (Art. VII §2(b))

> (4) For each Salary Cap Year covered by the term of this Agreement, there
> shall be: (i) a Minimum Team Salary equal to ninety percent (90%) of the
> Salary Cap for such Salary Cap Year (Art. VII §2(a)(4)(i))

Lean: `Definitions.only_minimum_team_salary_reference_misses`

The table holds 63 cross-references (`article_one_has_63_cross_references`).
Each target was read and recorded with its heading. Only one target does not
govern its term. Art. VII §2(b) covers the Salary Cap and Room. The Minimum
Team Salary is set in §2(a)(4)(i), and §2(c) ("Operation of Minimum Team
Salary") enforces it.

Why it matters: the definition sends the reader to a provision that says
nothing about the Minimum Team Salary. The phrase "must have" also misleads.
Under §2(c) a Team may fall short and pay the difference (§2(c)(2), §2(c)(5)).
No provision requires a Team to "have" the amount. The money effect is small,
because §2(a)(4)(i) and §2(c) are clear on their own. The fix is "Article VII,
Sections 2(a)(4)(i) and 2(c)".

Confidence: high (drafting error).

## 2. The Designated Veteran Player definitions are circular

Kind: ambiguity (circular definition).

> (p) "Designated Veteran Player" means a player with whom a Team has,
> pursuant to Article II, Sections 7(a)(ii) or 7(e) and Article VII,
> Section 7(a), entered into either a Designated Veteran Player Extension or
> Designated Veteran Player Contract.
> (q) "Designated Veteran Player Contract" means a Contract entered into
> between a Team and its Designated Veteran Player who is a Qualifying
> Veteran Free Agent that covers five (5) Seasons [...]
> (r) "Designated Veteran Player Extension" means an Extension of a Contract
> entered into between a Team and its Designated Veteran Player [...]
> (Art. I §1(p)-(r), p. 2)

Lean:

- `Definitions.circular_items`
- `Definitions.only_designated_veteran_cycle_is_ungrounded`
- `DesignatedVeteran.literal_reading_designates_nothing`
- `DesignatedVeteran.eligibility_reading_designates_supermax`

A player becomes a Designated Veteran Player only by entering into one of the
two instruments. Each instrument must be signed with a player who is already
a Designated Veteran Player. `literal_reading_designates_nothing` proves by
induction that, read literally, no signing in any career is ever a Designated
Veteran Player Contract or Extension.

The uses graph of Art. I has six cycles. Five of them are grounded or already
reported:

- (t), (rr), (ww), (yy): the Prior Team cycle is finding 5 of
  `free-agency.md`.
- (s), (fff): only the sub-term "Draft Rookie" uses the Draft; "Rookie" does
  not.
- (hhh), (iii): the scale recursion runs over Salary Cap Years from the
  2023-24 base in Exhibit B.
- (lll), (eeee): Art. VII §3(d) classifies each bonus from the prior Season's
  results, without using "Salary".
- (ii), (kk), (qqq), (rrr), (yyy), (aaaa): Art. II §11(a)(i) defines a Two-Way
  Contract by its Salary and services.

Art. II §7(a)(ii) and §7(c)(ii) say who "shall be eligible to enter into" each
instrument. They do not define a Designated Veteran Player. Several rules
turn on the status: the one-year trade ban of Art. VII §8(f)(ii), the trade
bonus cap of Art. II §7(f)(ii), and the six-Season term of Art. IX. These
rules work only if the reader substitutes the Art. II eligibility conditions
for the definition.

A related asymmetry: §1(q) requires a first-year Salary "above thirty percent
(30%)", while §1(r) and Art. II §7(c)(ii) allow exactly 30% for an Extension
(`DesignatedVeteran.thirty_percent_floor_differs`). A five-Season 30% Contract
with an eligible player is therefore not a Designated Veteran Player Contract
and escapes the Art. VII §8(f)(ii) one-year trade ban. A 30% Extension does
not. This may be deliberate, since 30% is the ordinary maximum for 7-9 Years
of Service.

Why it matters: the practical reading is clear, so the impact is low. But the
definition is a textbook circular definition, and a fix is simple. For
example: "a player who meets the requirements of Article II, Section 7(a)(ii)
or 7(c)(ii)".

Confidence: high that the text is circular; low practical impact.

## 3. "Maximum Player Salary" is undefined, and it caps the Free Agent Amount

Kind: gap (undefined term).

> (5) Notwithstanding Sections 4(d)(1)-(3) above, at no time shall a player's
> Free Agent Amount exceed the Maximum Player Salary applicable to such player
> [...] (Art. VII §4(d)(5), p. 218)

> (gg) "Maximum Annual Salary" means the maximum amount of Salaries and
> Unlikely Bonuses a player is eligible to receive in the first Salary Cap
> Year covered by a Contract or Extension as calculated in accordance with
> Article II, Section 7. (Art. I §1(gg))

Lean:

- `TermUsage.maximumPlayerSalary_is_undefined`
- `TermUsage.maximumPlayerSalary_reading_changes_cap_hold`

"Maximum Player Salary" appears twice: in Art. VII §4(d)(5) and in the
statement of intent in Art. XIII §1(a). No Article defines it. Art. I defines
"Maximum Annual Salary", and its parallel "Minimum Player Salary" is a
different defined term, so the name invites a search for a definition that
does not exist.

The intended meaning is probably the Maximum Annual Salary. Even then, Art.
II §7 gives one player several maxima, and §4(d)(5) does not say which one
applies. Take a Qualifying Veteran Free Agent with 8 Years of Service, a $32
million prior Salary, and the Higher Max Criteria. His 150% Free Agent Amount
is $48 million before the cap. With the 2023-24 Salary Cap of $136,021,000:

- The 30% tier maximum caps the hold at $40,806,300.
- The 35% Designated Veteran Player Contract maximum, available only from his
  Prior Team (the Team holding the Free Agent Amount), caps it at $47,607,350.
- If the undefined cap does not apply, the hold is $48,000,000.

Why it matters: the Free Agent Amount counts in the Prior Team's Team Salary
until the player signs or is renounced. A $6.8 million difference changes
the Team's Room and its apron position in July.

Confidence: high that the term is undefined; medium that the choice of
maximum is disputed in practice.

## 4. Art. XI §3 gives the consent right to the Team for which the player "last played"

Kind: gap.

> A player who withholds playing services called for by a Player Contract for
> more than thirty (30) days after the start of the last Season covered by
> his Player Contract shall be deemed not to have "complet[ed] his Player
> Contract by rendering the playing services called for thereunder."
> Accordingly, such a player shall not be a Veteran Free Agent and shall not
> be entitled to negotiate or sign a Player Contract with any other
> professional basketball team unless and until the Team for which the player
> last played expressly agrees otherwise. (Art. XI §3, p. 317)

Lean: `WithholdingServices.consent_misses_holding_team`

The rule ties the consent to the Team "for which the player last played", not
to the Team that holds the Contract. The two differ in realistic cases:

- A holdout is traded during the last Season and never reports to the new
  Team. The new Team holds the Contract, but the former Team, which has no
  stake left, decides whether he may sign elsewhere.
- A player signs a one-Season Contract with a new Team after playing for
  another, then withholds services for the whole Season. The former Team
  holds the consent right.
- A player who never played under any Contract has no Team that fits the
  text.

No other provision fills the gap. Art. XXXI §12 gives a Team damages while a
Contract is in effect but says nothing about consent after it ends. The rule
also has no time limit ("unless and until").

Why it matters: §3 removes the player from free agency and gives one Team a
veto over his next Contract. The text gives that veto to a Team that may no
longer have any interest in the player.

Confidence: medium.

## 5. Which June 30 and which Moratorium Period bind a player who is already a Free Agent

Kind: ambiguity.

> (i) other than as provided in Sections 1(a)(iii) and (iv) below, a player
> who is an Unrestricted Free Agent, or will become an Unrestricted Free Agent
> on the immediately following July 1, is free at any time beginning at
> 6:00 p.m. eastern time on June 30 to negotiate, and free at any time after
> the conclusion of the applicable Moratorium Period to enter into, a Player
> Contract with any Team; [...]
> (iv) a Non-Draft Rookie is free to negotiate a Player Contract with any Team
> beginning immediately following the conclusion of the NBA Draft for which
> he was first eligible and was not selected. (Art. XI §1(a), p. 310)

Lean:

- `NegotiationTiming.waived_player_depends_on_reading`
- `NegotiationTiming.latest_reading_makes_clause_iv_redundant`
- `NegotiationTiming.nonDraftRookie_june_signing_depends_on_reading`

For a player whose Contract expires on June 30, the dates are clear. For a
player who "is" already an Unrestricted Free Agent, such as a waived player
or a Non-Draft Rookie, §1(a)(i) does not say which June 30 or which
Moratorium Period applies. Neither reading works:

- The next June 30: a player waived in February could not negotiate or sign
  until the summer. That contradicts Art. II §9(a), which lets Teams sign
  Free Agents to 10-Day Contracts from January 5.
- The latest June 30: §1(a)(i) already lets a Non-Draft Rookie negotiate from
  the end of the Draft, so §1(a)(iv) adds nothing. It also lets him sign a
  Player Contract a few days after a late-June Draft, before the July
  Moratorium Period. The closing sentence of §1(a), which says §1(a)(iv)
  does not change "the time at which such Free Agents may begin entering into
  Player Contracts", suggests the drafters expected him to wait for July.

Why it matters: the answer decides whether an undrafted player may sign in the
last days of a Salary Cap Year, before the new Salary Cap and Minimum Annual
Salary Scale take effect. Art. II §15 regulates only the Moratorium Period
itself and does not resolve the question.

Confidence: medium-low. Practice probably applies "the next Moratorium" to
Non-Draft Rookies and "no wait" to waived players, which no single reading of
the text supports.

## Editorial notes

These notes have no legal effect:

- Art. VII §6(k)(2) and §6(k)(3) refer twice to "the Minimum Annual Scale"
  (pp. 246-247). The defined term is "Minimum Annual Salary Scale"
  (Art. I §1(jj)). Lean: `TermUsage.minimumAnnualScale_is_undefined`.
- Art. VII §6(k)(3)(i) reads "a player with two (2) Year of Service".
- Art. I §1 is alphabetical except (nn) "negotiate" before (oo) "NBAGL", and
  (bbbb) "Two-Way Player Salary" before (cccc) "Two-Way Player Conversion
  Option". Lean: `Definitions.only_two_alphabetical_order_breaks`.

## Checked without a finding

- The 87 items run (a)-(z), (aa)-(zz), (aaa)-(zzz), (aaaa)-(iiii) with no
  skipped or repeated letter, in the Markdown and in the PDF.
  (`Definitions.labels_follow_the_lettering_sequence`)
- Every item letter in the uses column names an item.
  (`Definitions.every_use_points_to_an_item`)
- 62 of the 63 cross-references point to a provision that governs the term,
  including §1(e) (Art. VII §10), §1(f) (Art. VII §2(c)(2)(i), 2(c)(5)),
  §1(q)-(r) (Art. VII §5(a)(2)-(3)), §1(vvv) (seven targets), §1(xx)
  (Art. XI §1(e)), and §1(iiii) (Art. XI §4(c)(i), which holds the March 1
  limit). (`Definitions.only_minimum_team_salary_reference_misses`)
- The six Exception names in §1(kkk) match the headings of Art. VII §6(c)-(g)
  and (j), in order. (`Definitions.room_exception_names_match_headings`)
- Ten Art. I terms are defined again elsewhere. Eight say the same thing (for
  example "Two-Way Contract" in Art. II §11(a)(i)). Two differ but limit
  themselves to their own provision: "Compensation" in Art. IV §2 ("and not
  Article I") and "Veteran Player" in Art. XXXIII §1(w) ("As used in this
  Article XXXIII").
  (`TermUsage.duplicates_name_article_one_items`,
  `TermUsage.veteranPlayer_meanings_differ_for_first_year_player`)
- Among the 400 most frequent capitalized phrases not covered by a quoted
  definition, the scan kept 279 that never appear in quotation marks. Almost all
  are local definitions (such as "Offer Sheet", "Starter Criteria", "Free
  Agent Amounts", "Applicable Apron Level"), proper names, or section
  headings. "Player Benefits" in Art. XXII §11(j), §12, and §13(d) points to
  Art. IV §6 "Additional Player Benefits", and §6(l) lists those costs.
- Art. XI §1(a)(ii)(2) and Art. II §15(b)(i) open the Offer Sheet window at
  the same moment. (`NegotiationTiming.offer_sheet_windows_agree`)
- Art. XI §1(a) allows a Free Agent to enter into a Player Contract only after
  the Moratorium Period. Art. II §15(a)(iii) and §15(b) allow earlier
  acceptances and minimum Contracts. §1(a) is "subject further to Article II,
  Section 15", and its closing sentence repeats that, so the earlier
  permissions prevail.
- Art. XI §1(d), §2(a), and Art. I §1(eee), §1(ffff) agree that only a
  Restricted Free Agent is subject to a Right of First Refusal.
  (`NegotiationTiming.only_restricted_league_right_survives`)
- Art. XI §3 and Art. I §1(iiii)(i) use the same "more than thirty (30) days"
  threshold. (`WithholdingServices.thresholds_agree`)

## Considered and dropped

- Salary (§1(lll)) excludes Unlikely Bonuses, and an Unlikely Bonus
  (§1(eeee)) is Incentive Compensation excluded from Salary. Art. VII §3(d)
  decides which bonuses are likely without using either term.
- Two-Way Contract (§1(yyy)) and Two-Way Player (§1(aaaa)) refer to each
  other. Art. II §11(a)(i) defines both together without circularity.
- §1(ee) cites Art. II §3(c), which covers pay for extra promotional
  appearances rather than a "bonus". The reference still identifies the
  intended amounts.
- Art. XI §1(b)(3) lets the Players Association appeal discipline imposed on
  a Team. The text is unusual but unambiguous.
- The "Rookie Scale Amount" of a pick in Art. XI §1(e) is finding 2 of
  `restricted-free-agency.md`.

## Coverage

Art. I:

| Section | Status | Notes |
| --- | --- | --- |
| §1 Definitions | Partially formalized | All 87 items are in the `Definitions` table (terms, 63 cross-references, uses). All 87 were checked for lettering, order, cross-references, and cycles. Semantics are formalized only for (p)-(r) here, (gg) and the Free Agent Amount cap in `TermUsage`, and (mm) in `NegotiationTiming`. The Free Agent classes are in `FreeAgent.lean`. |

Art. XI:

| Section | Status | Notes |
| --- | --- | --- |
| §1(a) | Formalized | `NegotiationTiming`: negotiation and entry times under two readings, §1(a)(iv), the Offer Sheet window. §1(a)(iii) (negotiating with one's own Team after the Season) is checked only in prose. |
| §1(b) | Formalized | `isPermittedTimingFine`. Draft pick forfeiture and suspensions have no numbers. |
| §1(c) | Formalized | `isAnnouncementBarred`, including the 2023-24 player carve-out. |
| §1(d) | Formalized | `mayCarryRightOfFirstRefusal`. |
| §1(e) | Not formalized here | Covered by `QualifyingOffer.lean`. |
| §1(f) | Not formalized | A ban on match statements with examples; no computable rule. |
| §2 | Formalized | §2(a) in `mayCarryRightOfFirstRefusal`. §2(b) (no ROFR from non-NBA contracts) is prose. |
| §3 | Formalized | `WithholdingServices`. |
