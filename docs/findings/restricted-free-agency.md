# Findings: Qualifying Offers and Restricted Free Agency

This file records findings from these modules:

- `NbaCba/ArticleXI/QualifyingOffer.lean` models eligibility for a
  Qualifying Offer (Art. XI §4(a), §4(b)), its amount (Art. XI §1(e)), its
  deadlines (Art. XI §4(c)), and its reassertion (Art. XI §5(a)).
- `NbaCba/ArticleXI/RestrictedFreeAgency.lean` models the matching deadline
  (Art. XI §5(g), §5(i)), whether an Offer Sheet can be matched (Art. XI
  §5(c), §5(d)), and the physical examination rules (Art. XI §5(k)).

Days inside a Salary Cap Year count from July 1. Clock times in July count
in minutes from 12:00 a.m. eastern time on July 1. Dollar amounts marked
"illustrative" are not in the CBA.

## 1. A three-part amount is compared with a single amount

Kind: ambiguity.

> the Salary (excluding Incentive Compensation), Likely Bonuses, and Unlikely
> Bonuses contained in a Qualifying Offer shall be one hundred thirty-five
> percent (135%) [...] of the player's Salary (excluding Incentive
> Compensation), Likely Bonuses, and Unlikely Bonuses, respectively, [...]
> (the "Prior Salary Qualifying Offer Amount"), provided that if [...] the
> sum of the Minimum Annual Salary applicable to the player [...] plus
> $200,000 (the "Minimum-Plus Qualifying Offer Amount") is greater than the
> Prior Salary Qualifying Offer Amount, then such a Qualifying Offer shall be
> deemed amended [...] (Art. XI §1(e)(iv))

Lean: `minimumPlusTest_dependsOnReading`

The Prior Salary Qualifying Offer Amount is three amounts. The text compares
it with one dollar figure and does not say how. The same gap appears in two
more places:

- §1(e)(iv) gives the twenty-first player's amount "if such amount exceeds
  the greater of the Prior Salary Qualifying Offer Amount or the Minimum-Plus
  Qualifying Offer Amount".
- §1(e)(ii)(B) takes "the lesser of" the three scaled components and a single
  Base Compensation figure.

The Lean file defines three readings: Salary only, Salary plus Likely
Bonuses, and all three components. Take a prior Contract with $1,300,000 of
Salary and $195,000 (15%) of Unlikely Bonuses, and a $1,637,966 minimum
(illustrative, the Exhibit C baseline for one Year of Service):

- Salary only: $1,755,000 is below $1,837,966, so the offer becomes
  $1,837,966 of Base Compensation with no bonuses.
- All components: $2,018,250 exceeds $1,837,966, so the offer keeps
  $1,755,000 of Salary and $263,250 of Unlikely Bonuses.

Confidence: high.

## 2. The "Rookie Scale Amount" of the ninth player is undefined, and the Starter Criteria can lower an offer

Kind: ambiguity.

> the Qualifying Offer shall instead contain Base Compensation (with no
> bonuses of any kind) equal to the amount of the Qualifying Offer applicable
> to the ninth player [...]. For purposes of calculating such Qualifying
> Offer amount, the Fourth Year Salary of the ninth player shall be deemed to
> equal one hundred twenty percent (120%) of the Rookie Scale Amount
> applicable to the ninth player. (Art. XI §1(e)(ii)(A))

Lean: `starterCriteria_canLowerQo`

Exhibit B lists dollar Rookie Scale Amounts for the first three years only.
The fourth year is a percentage over the third. So "the Rookie Scale Amount
applicable to the ninth player" can mean the first-year, the third-year, or
the derived fourth-year amount. §1(e)(ii)(B) (fifteenth player) and
§1(e)(iv) (twenty-first player) use the same phrase.

The reading matters because §1(e)(ii)(A) says "instead". Unlike §1(e)(iv), it
has no "if such amount exceeds" guard. With the Exhibit B baseline, the tenth
pick on a 120% Rookie Scale Contract has an own Qualifying Offer of
$9,862,986. The ninth player's amount is:

| Reading | Ninth player's Qualifying Offer |
| --- | --- |
| First-year amount | $7,367,421 |
| Third-year amount | $8,104,408 |
| Derived fourth-year amount | $10,325,014 |

Under the first two readings, a tenth pick who meets the Starter Criteria
gets a lower Qualifying Offer than if he had failed them. The Starter
Criteria are meant to raise the offer, so only the third reading fits the
purpose. The text does not choose it.

Confidence: high for the undefined reference; medium that a lower offer
results in practice.

## 3. The §4(b) exclusion of First Round Picks has no time limit

Kind: ambiguity.

> Any Veteran Free Agent (other than a First Round Pick whose first Option
> Year or second Option Year was not exercised) who (i) will have three (3)
> or fewer Years of Service [...] or (ii) is completing a Two-Way Contract
> will be a Restricted Free Agent if his Prior Team makes a Qualifying Offer
> (Art. XI §4(b))

Lean: `declinedOptionExcludesEveryLaterContract`,
`declinedOptionExcludesLaterTwoWay`

§4(a)(i) already makes such a player an Unrestricted Free Agent when his
Rookie Scale Contract ends. The parenthetical in §4(b) is not limited to that
moment. Read literally, it also bars every later Contract. Take a First Round
Pick whose third-year Option was declined, and who then finishes a
one-Season Contract with another Team with three Years of Service. A Second
Round Pick with the same career can be made a Restricted Free Agent. The
First Round Pick cannot, and neither can he after a later Two-Way Contract.

Confidence: medium.

## 4. A reasserted Qualifying Offer keeps amounts that the amount rules recompute

Kind: contradiction.

> his ROFR Team may reassert its Right of First Refusal for the following
> Season by extending another Qualifying Offer (with the same terms,
> including the amount of Salary (excluding Incentive Compensation), Likely
> Bonuses, and Unlikely Bonuses, respectively, that were included in the
> prior Qualifying Offer) (Art. XI §5(a))

> For purposes of this Agreement, "Qualifying Offer" means an offer [...]
> that: [...] (3) provides for Salary (excluding Incentive Compensation),
> Likely Bonuses, and Unlikely Bonuses in the amounts described in (ii),
> (iii), and (iv) below (Art. XI §1(e)(i))

Lean: `reassertedQo_conflictsWithMinimumPlus`,
`reassertedMinimumQo_fallsBelowNewMinimum`

Every Qualifying Offer must carry the §1(e) amounts, and two of those amounts
move each year:

- §1(e)(iv) fixes the Minimum-Plus amount "on the July 1 immediately
  following the date on which such a Qualifying Offer was made". For a
  reasserted offer, that is the next July 1.
- §1(e)(iii)(A) pays "the Minimum Player Salary applicable to the player for
  the next Salary Cap Year".

The Minimum Annual Salary rises with the Salary Cap (Art. II §6). A
reasserted offer with "the same terms" then differs from the recomputed
§1(e) amount. A reasserted Two-Way Qualifying Offer under §1(e)(iii)(A) even
pays less than the new minimum. The Lean file proves this for any rise in
the minimum.

Confidence: medium. The parties likely mean "same terms" to win, but the
result then conflicts with the minimum salary rules.

## 5. Extensions of the acceptance date must all happen before October 1

Kind: ambiguity.

> A player may not accept a Qualifying Offer after the October 1 following
> the issuance thereof, unless the Team, prior to October 1, extends the date
> by which the player may accept the Qualifying Offer. [...] For clarity,
> there shall be no limit on the number of times a Team may extend the date
> (Art. XI §4(c)(i))

Lean: `secondExtensionAfterOctober1_isBarred`

Only an extension made "prior to October 1" is authorized. Suppose that a
Team extends the date to November 15 in August, then wants to extend it to
December 15 on October 15. The deadline is open and March 1 is months away,
but the text gives no authority to extend. "No limit on the number of times"
then holds only for extensions made before October 1. Practice probably
reads "prior to October 1" as "prior to the current acceptance date".

Confidence: medium.

## 6. §5(l)(ii) withdraws and relinquishes outside the rules it cites

Kind: inconsistency.

> Decline to continue to possess such rights [...], in which case any
> Qualifying Offer given to the player by the Team shall be deemed withdrawn
> pursuant to Section 4(c)(i) above, and the Team's Right of First Refusal
> shall be deemed relinquished pursuant to Section 5(o) below.
> (Art. XI §5(l)(ii))

> A Team that holds the Right of First Refusal [...] may relinquish such
> Right of First Refusal at any time except during the period that the player
> has been given to accept a Qualifying Offer. (Art. XI §5(o))

Lean: `fiveLTwo_actsOutsideItsReferencedRules`

Suppose that the New Team's physical fails on July 20 and the Qualifying
Offer is open until October 1. On that day:

- §4(c)(i) allows withdrawal only "if the player agrees in writing".
- §5(o) forbids relinquishment, because the acceptance period is running.

§5(l)(ii) still lets the Team do both alone, "pursuant to" the very rules
that forbid them. The word "deemed" probably overrides the conditions, but
§5(l)(ii) does not say "notwithstanding". It also leaves open whether the
July 14 rule of §4(c)(i) applies, which deems the player renounced.

Confidence: low.

## 7. The tender window misbehaves when the NBA Finals end after June 29

Kind: gap.

> the player's Team may make a Qualifying Offer to the player [...] from the
> day following the Season covered by the second Option Year [...] through
> 5:00 p.m. eastern time on the immediately following June 29. If such a
> Qualifying Offer is made, then, on the July 1 following such Season, the
> player shall become a Restricted Free Agent (Art. XI §4(a)(i); §4(b) is
> the same)

Lean: `lateFinals_stretchTenderWindow`

A Season ends "immediately after the last game of the NBA Finals" (Art. I
§1(ooo)). Finals that end on June 18 leave an eleven-day window. Finals that
end on July 5 move "the immediately following June 29" and "the July 1
following such Season" into the next year. The player then stays in neither
status for almost a year. The 2019-20 Season ended in October, so the case is
not hypothetical. The CBA has no fallback rule.

Confidence: low. A side letter would handle such a Season.

## 8. At 12:00 p.m. on July 6, §5(i) shortens the matching period

Kind: inconsistency.

> (ii) for an Offer Sheet received by the ROFR Team on or after 12:00 p.m.
> eastern time on a day, by 11:59 p.m. eastern time on the day that is two
> (2) days following such day (Art. XI §5(g))

> Notwithstanding anything contained herein to the contrary, for any Offer
> Sheet received by the ROFR Team during the Moratorium Period, the ROFR Team
> shall have until 11:59 p.m. eastern time on the July 7 immediately
> following such Moratorium Period (Art. XI §5(i))

> the period from 12:01 a.m. eastern time on July 1 [...] through 12:00 p.m.
> eastern time on the following July 6 (Art. I §1(mm))

Lean: `noonOfJuly6_isCoveredByBothRules`,
`fiveGAlone_expiresBeforeVfaException`

The Moratorium Period includes 12:00 p.m. on July 6, and §5(g)(ii) starts
at 12:00 p.m. An Offer Sheet received at exactly that minute falls under
both rules:

- §5(g)(ii) gives a deadline of 11:59 p.m. on July 8.
- §5(i) applies "notwithstanding" and gives 11:59 p.m. on July 7.

§5(i) exists to extend the matching period. At this one minute, it shortens
it by a day.

§5(i) is otherwise needed. Without it, an Offer Sheet received at 1:00 p.m.
on July 1 would expire on July 3. The Veteran Free Agent Exception starts
only at 12:01 p.m. on July 6 (Art. VII §6(b)). §5(i) still does not say
whether a ROFR Team may exercise before the Moratorium Period ends. Art. II
§15 forbids entering into any agreement during that period and lists no
exception for a First Refusal Exercise Notice.

Confidence: high that the text overlaps; low that it matters.

## 9. Offer Sheets to players with zero or three Years of Service can be unmatchable

Kind: gap.

> The following rules shall govern the signing of an Offer Sheet by a
> Restricted Free Agent who has one (1) or two (2) Years of Service: (i) [...]
> no such Offer Sheet may provide for Salary plus Unlikely Bonuses in the
> first Salary Cap Year totaling more than the amount of the Non-Taxpayer
> Mid-Level Salary Exception (Art. XI §5(d)(i))

> The ROFR Team may match an Offer Sheet by using, as applicable, Room, a
> Veteran Free Agent Exception set forth in Article VII, Section 6(b), or the
> Minimum Player Salary Exception. (Art. XI §5(c))

Lean: `unprotectedServiceLevels_canBeUnmatchable`,
`arenasProvision_protectsOneAndTwoYears`

§5(d) caps Offer Sheets only for one or two Years of Service. §4(b) makes
Restricted Free Agents of players with zero to three Years of Service, and
of Two-Way players with up to four (Art. II §11(e)(ii)). A Two-Way player
who was never on an Active List has zero Years of Service (Art. I §1(iiii)).

A ROFR Team over the Salary Cap can match up to the larger of its Veteran
Free Agent Exception and its Non-Taxpayer Mid-Level Salary Exception, which
is part of "Room" (Art. I §1(kkk)). For an Early Qualifying or
Non-Qualifying Veteran Free Agent, that is far below the maximum salary.
With illustrative 2023-24 amounts, both of these players can receive a
$34,005,250 Offer Sheet that the ROFR Team can match only up to $12,405,115:

- A three-year Early Qualifying Veteran Free Agent on a $2,000,000 Contract.
- A zero-year Two-Way player.

The Lean file proves that §5(d) closes this gap for every player with one or
two Years of Service. The model ignores apron limits on the Mid-Level
exception, which only narrow the matching amount further.

Confidence: medium. The parties may accept the gap for three-year players,
but the zero-year Two-Way case looks unintended.

## 10. The §5(d)(ii) salary jump conflicts with the raise rules it invokes

Kind: contradiction.

> Annual increases or decreases in Salary and Unlikely Bonuses shall be
> governed by Article VII, Section 5(a)(1). (Art. XI §5(d)(i))

> the Offer Sheet may provide for Salary for the third Salary Cap Year of up
> to the maximum amount that the player would have been eligible to receive
> [...] had the player's Salary for the first two (2) Salary Cap Years been
> the maximum amount permitted under Article II, Section 7(a) and Article VII,
> Section 5(b)(1). [...] (A) the player's Salary for the fourth Salary Cap
> Year may increase or decrease in relation to the third Salary Cap Year's
> Salary by no more than four and five tenths percent (4.5%) of the Salary
> for the third Salary Cap Year (Art. XI §5(d)(ii))

Lean: `poisonPill_breaksFivePercentRule`,
`poisonPillFourthYearStep_breaksFivePercentRule`,
`citedLimits_leaveSecondYearUnbounded`

This finding has three parts:

- §5(d)(i) applies the Art. VII §5(a)(1) limit, which allows each change of
  at most 5% of the first-year Salary. §5(d)(ii) then permits a third year
  of about three times the first. With illustrative 2023-24 amounts, the
  schedule is $12,405,115, $13,025,370, $37,405,775, and $39,089,034. Neither
  the third-year jump nor the fourth-year step of $1,683,259 fits the 5%
  limit of $620,255. §5(d)(ii) does not say "notwithstanding".
- A ROFR Team over the Cap may match such a sheet with its Mid-Level
  exception (Art. VII §6(e)(5)). That provision overrides only §6(e)(3).
  Art. VII §6(e)(4) still subjects Mid-Level Contracts to §5(a)(1).
  In contrast, Art. VII §6(b)(3)(ii) overrides "Section 5(a)(2)" for the
  Early Qualifying exception.
- The cross-reference to Art. VII §5(b)(1) is wrong. That provision caps
  Unlikely Bonuses at 15% of Regular Salary and does not bound Salary. Art.
  II §7(a) bounds only the first Season. As written, no cited rule defines
  the "maximum amount permitted" for the second year. The intended reference
  is probably Art. VII §5(a)(1). The 4.5% rate also matches no raise rule in
  this CBA, whose non-Bird limit is 5%.

Confidence: high for the cross-reference; medium for the conflicts.

## 11. A failed Offer Sheet blocks reassertion but leaves the player restricted

Kind: gap.

> If a Restricted Free Agent does not sign an Offer Sheet with any Team by
> March 1 of the Season for which the Qualifying Offer is made, and does not
> sign a Player Contract with the ROFR Team before that Season ends, then his
> ROFR Team may reassert its Right of First Refusal for the following Season
> (Art. XI §5(a))

Lean: `failedOfferSheet_blocksReassertion`

Several rules leave a player restricted and unsigned after he signs an Offer
Sheet:

- §5(n) lets the three parties revoke an Offer Sheet, "subject only to the
  ROFR Team's renewed Right of First Refusal".
- §5(k)(ii)(1) invalidates the Offer Sheet when the ROFR Team withdraws its
  First Refusal Exercise Notice.
- §5(l)(i) lets the ROFR Team keep its rights after the player fails the New
  Team's physical.

In each case the player "signed an Offer Sheet", so §5(a) does not let the
Team reassert for the next Season. No rule makes the player an Unrestricted
Free Agent either. His status after the next June 29 is undefined.

Confidence: medium.

## 12. §5(k) states no result for a player who passes the physical

Kind: gap.

Lean: `passedPhysical_hasNoStatedConsequence`

§5(k)(ii) covers a player who does not submit to the physical. §5(k)(iii)
covers a player who submits and fails. Neither covers a player who submits
and passes. The result follows only by implication from §5(g), which forms
the Contract "subject to Section 5(k)".

Confidence: low.

## Checked without a finding

- The §1(e)(ii)(A) and §1(e)(ii)(B) conditions are disjoint for every pick
  and Starter Criteria result (`firstRoundQoConditions_disjoint`). §1(e)(ii),
  (iii), and (iv) apply to disjoint Contract kinds, and (iv) is a residual
  "all other players" clause. So each eligible player gets exactly one amount
  rule, apart from the comparison ambiguity in finding 1. In §1(e)(iii),
  (C) overrides (A) and (B) by "notwithstanding", and (B) is the residual of
  (A).
- With §5(i), the matching deadline never moves earlier for a later receipt
  (`matchingDeadline_isMonotone`). Every deadline also falls after the
  Veteran Free Agent Exception starts
  (`matchingDeadline_followsVfaExceptionStart`).
- §5(g) uses calendar days with explicit clock times, and Art. I §1(mm) sets
  July 6 "regardless of whether July 6 is a business day". Weekends therefore
  change no deadline in §4 or §5(g)-(i). §4(d) uses "ten (10) days" and
  "five (5) business days" deliberately.
- "Three (3) or fewer Years of Service as of the June 30 following the end
  of the last Season" (§4(b)(i)) counts the just-finished Season. Art. II
  §7(a) uses the same phrase that way for "5th Year Eligible Players".
- §4(c)(i) and §5(o) fit together. A Team may withdraw a Qualifying Offer
  alone through July 13. After that, it needs the player's consent until the
  acceptance date passes, and it may relinquish only after that date.
- The March 1 limits agree. These three rules all stop on the March 1 of
  the Season covered by the offer:
  - The last acceptance date (§4(c)(i)).
  - The reassertion test (§5(a)).
  - The bar on giving an Offer Sheet (§5(q)).
- §5(c) lists Room, the Veteran Free Agent Exception, and the Minimum
  Player Salary Exception. "Room" includes the Non-Taxpayer Mid-Level
  Salary Exception (Art. I §1(kkk)), so Art. VII §6(e)(5) is consistent
  with §5(c).
- These cross-references exist and say what the citing text claims:
  - Art. II §7(a) and §11(e).
  - Art. II §13(h), which covers Exhibit 6 physicals.
  - Art. VII §4(g), which covers renouncing.
  - Art. VII §6(b)(3)(ii) and §6(e)(5), which cover matching.
  - Art. VII §8(e), which covers sign-and-trade.
  - §4(c)(i), §5(a), §5(b), §5(e), §5(g), §5(h), §5(k), §5(l), §5(o), and
    §5(t).
- The Offer Sheet term rule ("more than one (1) Season", §5(b)) is
  compatible with the two-Season minimum of the Early Qualifying exception
  (Art. VII §6(b)(3)(i)) and the four-Season limit of Art. IX §1.
- Exhibit G and Exhibit H match §5(b) and §5(g):
  - Exhibit G attaches an unsigned Player Contract and carries the player's
    email address, which §5(u)(i)(4) needs.
  - Exhibit H binds the ROFR Team to the Principal Terms only.
  - Exhibit G mentions only the Principal Terms, while §5(b)(ii) also
    requires the non-Principal Terms. This is editorial.
