# Findings: Salary Cap Exceptions, trade rules, and apron restrictions

This file covers the apron restrictions (Art. VII §2(e)), the Salary Cap
Exceptions (Art. VII §6), and the trade rules (Art. VII §8).

The Lean modules are:

- `NbaCba/ArticleVII/Aprons.lean`: the Transaction Restrictions Table and the
  §2(e)(2) tests.
- `NbaCba/ArticleVII/Exceptions.lean`: the Mid-Level family, the §6(f)(5)
  deemed use, and Room for a sign-and-trade.
- `NbaCba/ArticleVII/TradeRules.lean`: Traded Player Exception matching, the
  §6(j)(3) cushion, and trade cash.

Line numbers refer to `docs/nba_cba.md`.

## 1. The 2023-24 relief in §2(e)(5) is narrower in text than in Example 5

- Kind: ambiguity (text and official example disagree).
- Lean: `NbaCba.ArticleVII.Aprons.exampleFive_dependsOnReadingOfRelief`,
  `NbaCba.ArticleVII.Aprons.readings_agree_outsideRelief`.

Art. VII §2(e)(5) (line 7296):

> Notwithstanding anything to the contrary in Section 2(e)(2) above, a Team
> that engages in one or more of the transactions set forth in rows F through
> J ... during the 2023-24 Salary Cap Year will not by virtue of engaging in
> any such transaction(s) be prohibited from having an Apron Team Salary in
> the 2023-24 Salary Cap Year that exceeds the Applicable Apron Level.

§2(e)(2)(i) has two parts:

- Part (A) bars a Team from engaging in the transaction if the Apron Team
  Salary immediately after it would exceed the level.
- Part (B) bars a Team that engaged in it from having a higher Apron Team
  Salary for the rest of the year.

The text of (5) relieves only "having" a higher salary, which is part (B). Part
(A) restricts "engaging" and is untouched. Example 5 says otherwise. Team E
ends a Transition Traded Player Exception trade at $175 million, above the
$170 million First Apron. The example states the trade "is not prohibited by
Section 2(e)(2)(i)(A) ... pursuant to Section 2(e)(5)".

The Lean model evaluates Example 5 under both readings. The trade is
prohibited under the literal reading and permitted under the example's
reading. The second theorem shows that the readings differ only for rows that
(5) relieves. Outside the relief, part (A) is implied by part (B) at the
instant after the transaction.

Why it matters: the text and the official example give opposite results for
every 2023-24 row F-J transaction that ends above its apron.

## 2. Row G never limits the current year under the Example 5 reading

- Kind: inconsistency (a table entry with no current-year effect).
- Lean: `NbaCba.ArticleVII.Aprons.transitionRow_neverLimitsCurrentYear`.

Art. VII §6(j)(1)(iii) (line 9063) makes the Transition Traded Player
Exception available "During the 2023-24 Salary Cap Year only". Example 3
(line 7371) confirms that row G "can occur only during the 2023-24 Salary Cap
Year". §2(e)(5) relieves rows F-J in exactly that year.

Under the reading of Example 5 (finding 1), row G's First Apron Level never
blocks a Transition trade and never sets a hard cap in 2023-24. Its only
effect is the post-season test against 2024-25 under §2(e)(2)(ii). The Lean
theorem shows both parts for any apron levels, salary, and history.

Why it matters: a reader of the table expects row G to hard-cap a Team at the
First Apron in 2023-24. It never does under the reading the examples use.

## 3. The §6(j)(3) cushion reduction is dead text for the Expanded exception

- Kind: inconsistency (dead clause).
- Lean: `NbaCba.ArticleVII.TradeRules.expandedTpe_cushionReductionNeverApplies`,
  `NbaCba.ArticleVII.TradeRules.transitionTpe_cushionReductionDeadUnderLiteralReading`,
  `NbaCba.ArticleVII.TradeRules.transitionTpe_cushionReductionLiveUnderExampleReading`.

Art. VII §6(j)(3) (line 9108):

> if a Team's post-assignment Apron Team Salary would exceed the First Apron
> Level, then the $250,000 allowance referenced in each of Sections
> 6(j)(1)(i)-(v) above shall be reduced to $0.

Row E of the Transaction Restrictions Table bars any Expanded Traded Player
Exception trade that ends above the First Apron Level. §2(e)(5) never relieves
row E. So every permitted Expanded trade keeps the full $250,000, and the
reference to §6(j)(1)(iv) in §6(j)(3) never applies.

The same is true for the Transition exception (§6(j)(1)(iii)) under the literal
reading of §2(e)(5). Under the Example 5 reading the reduction does apply:
Example 5's trade ends at $175 million and gets no cushion. This dead-text
result is evidence that the drafters meant the Example 5 reading.

Why it matters: the clause suggests that a Team above the First Apron can use
the Expanded exception at a reduced allowance. It cannot use it at all.

## 4. A deemed Taxpayer Mid-Level use violates the Taxpayer Mid-Level proviso

- Kind: ambiguity.
- Lean: `NbaCba.ArticleVII.Exceptions.deemedTaxpayerMle_neverMeetsProviso`.

Art. VII §6(f)(1) (line 8939) allows a Taxpayer Mid-Level signing:

> provided that the Team's Apron Team Salary immediately following the Team's
> use of such Exception exceeds the First Apron Level

Art. VII §6(f)(5) (line 8979) converts an earlier Non-Taxpayer Mid-Level
signing:

> whereupon the Team will be deemed to have used the Taxpayer Mid-Level Salary
> Exception instead of the Non-Taxpayer Mid-Level Salary Exception for all
> purposes under this Article VII

The earlier signing is row B of the table, so it passed the test "Apron Team
Salary at or under the First Apron". The theorem shows that any such signing
fails the §6(f)(1) proviso. "For all purposes under this Article VII" includes
§6(f)(1), so the deemed use is one that §6(f)(1) forbids.

Two readings remain open:

- The deeming waives the proviso. The Team then carries a row K hard cap at
  the Second Apron instead of the row B hard cap.
- The deeming does not waive the proviso. Then §6(f)(5) can never operate.

Why it matters: the outcome decides whether the Team's hard cap moves from the
First Apron to the Second Apron.

## 5. Three listed sources of "Room" can never absorb a sign-and-trade

- Kind: inconsistency (unreachable reference).
- Lean: `NbaCba.ArticleVII.Exceptions.signAndTradeRoom_unreachableSources`,
  `NbaCba.ArticleVII.Exceptions.signAndTradeRoom_roomMleOnlyThreeSeasons`.

Art. I §1(kkk) (line 790) defines "Room" to include the Disabled Player,
Bi-annual, Non-Taxpayer Mid-Level, Taxpayer Mid-Level, Room Mid-Level, and
Traded Player Exceptions. Art. VII §8(e)(1)(vii) (line 9855) requires that
"the acquiring Team has Room for the player's Salary". A sign-and-trade
Contract runs 3 or 4 Seasons and is signed before the Regular Season
(§8(e)(1)(ii), (v)).

Three of the listed exceptions can never meet this requirement:

- Disabled Player Exception: the acquired Contract must have one Season left
  (§6(c)(1)(iii)).
- Bi-annual Exception: the acquired Contract may have at most two Seasons left
  (§6(d)(2)). Before 2024-25 it cannot acquire at all (§6(d)(1)).
- Taxpayer Mid-Level Exception: it can only sign players (§6(f)(1)). Row C also
  caps the acquirer at the First Apron, while §6(f)(1) needs it above.

The Room Mid-Level Exception can absorb only a 3-Season Contract (§6(g)(2)).

Why it matters: this is low severity, since "Room" is a general definition.
Still, a reader could think these exceptions support a sign-and-trade.

## 6. Row I and a signing bonus in a sign-and-trade

- Kind: ambiguity.
- Lean: `NbaCba.ArticleVII.TradeRules.signingBonus_rowIDependsOnReading`.

Art. VII §8(a) (line 9752) treats a signing bonus paid by the signing Team of a
sign-and-trade "as a reimbursement of a Compensation obligation of the
assignee Team" that "shall be subject to this Section 8(a)". Row I of the
table covers a "Team [that] pays cash to another Team in connection with a
trade in accordance with Section 8(a)".

The signing Team pays the bonus to the player, not to another Team. One
reading needs a payment to a Team, so the bonus is outside row I. The other
reading covers every amount that §8(a) counts, so the bonus hard-caps the
signing Team at the Second Apron.

Why it matters: the readings decide whether a sign-and-trade with a signing
bonus hard-caps the signing Team.

## 7. Editorial: Example 2 names the wrong Team

- Kind: inconsistency (editorial).
- Lean: none. The error is in a name, not in a rule.

Example 2 of §2(e) (line 7339) is about Team B. Its clause (a) says the trade
"is not prohibited by Section 2(e)(2)(iii)(B) above because Team A had not
previously signed a Player Contract pursuant to the Taxpayer Mid-Level Salary
Exception". It should say Team B.

## Checks that found no defect

These checks passed, and each has a Lean theorem:

- Every table row that can occur after the Regular Season is in rows E-J. The
  Bi-annual and Mid-Level Exceptions expire at the start of the last Regular
  Season game, a sign-and-trade precedes the Regular Season, and row D occurs
  during it. So §2(e)(2)(ii) leaves no gap.
  (`Aprons.postSeasonRows_coveredBySubsequentYearTest`)
- The §2(e)(2)(iii) bar after a Taxpayer Mid-Level signing adds row F from
  2024-25. Row F is exactly the row that §2(e)(5) relieves in 2023-24.
  (`Aprons.taxpayerMleBar_alignedWithRelief`)
- From 2024-25, a Taxpayer Mid-Level signing and rows A-F exclude each other
  in either order. (`Exceptions.taxpayerMle_excludesRowsAThroughF_inEitherOrder`)
- The row B test ("at or under the First Apron") and the Taxpayer Mid-Level
  proviso ("exceeds the First Apron") split every salary with no gap and no
  overlap. (`Exceptions.midLevelApronTests_partition`)
- Traded Player Exception matching is downward closed in the incoming Salary,
  even with the §6(j)(3) cliff at the First Apron.
  (`TradeRules.matching_downwardClosed`)
- The Expanded limit is never below the Standard limit, and it grows with the
  outgoing Salary, so its 200%, 100%-plus-fixed, and 125% pieces join without
  a gap. (`TradeRules.expandedLimit_atLeastStandard`,
  `TradeRules.expandedLimit_monotone`)
- The model reproduces Examples 2 and 4 of §2(e).
  (`Aprons.examplesTwoAndFour_reproduced`)
- Each exception amount depends only on the Salary Cap, so it is defined for
  every team state. The Taxpayer Mid-Level amount has no stated rounding rule;
  the model rounds down.
