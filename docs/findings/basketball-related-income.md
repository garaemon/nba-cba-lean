# Findings: Basketball Related Income (Art. VII §1 and Exhibit D)

This file covers the definitions in Art. VII §1 (lines 5056-6521 of
`docs/nba_cba.md`, PDF pp. 138-169) and Exhibit D (PDF p. D-1).

The Lean modules are the following:

- `NbaCba/ArticleVII/BasketballRelatedIncome.lean`
- `NbaCba/ArticleVII/BriContentAmortization.lean`

Finding 3 of `term-expansion-and-g-league.md` already covers which content
expenses the Art. XXXIX §7(a) test counts. This file does not repeat it.

## 1. What "the highest actual ratio" of content expenses means for the Rollover Ratio

Kind: ambiguity. Confidence: medium.

> To the extent that, for a Salary Cap Year, total Team Content Expenses and
> League Content Expenses (inclusive of NBAE and ITV expenses after
> application of caps) exceeds the product of Team Content Revenues and
> League Content Revenues (inclusive of NBAE and ITV revenues) multiplied by
> the Rollover Ratio (as defined below), that excess would be amortized over
> such Salary Cap Year and the next two Salary Cap Years. The "Rollover
> Ratio" shall be eighteen and one-half percent (18.5%), except that,
> beginning in the 2026-27 Salary Cap Year, the Rollover Ratio shall be the
> higher of (A) eighteen and one-half percent (18.5%) or (B) the highest
> actual ratio of Team Content Expenses and League Content Expenses to Team
> Content Revenues and League Content Revenues in any of the preceding
> Salary Cap Years under the CBA. (Art. VII §1(a)(6)(vi), lines 5858-5872,
> PDF p. 152)

The "actual ratio" of a past year has two readings:

- Gross reading: the year's full content expenses over its content revenues.
- Deducted reading: only the part of the year's own expenses that BRI
  deducted in that year, that is, the threshold plus the first third of the
  excess.

Both readings are plausible. "Actual" points to the gross figure. However,
the sentence "Any amortized amount would be excluded from each Salary Cap
Year's rollover threshold calculation" shows that the drafters measure the
ratio on deducted amounts for at least one purpose.

Example: content revenues are $5 billion in both 2025-26 and 2026-27, and
content expenses are $1.3 billion (26%) in both years.

- 2025-26: the threshold is $925 million, the excess is $375 million, and
  each year's slice is $125 million.
- Gross reading: the 2026-27 Rollover Ratio is 26%. The 2026-27 expenses
  have no excess. BRI deducts $1.3 billion plus the $125 million slice, which
  is $1.425 billion.
- Deducted reading: the 2026-27 Rollover Ratio is 21% ($1.05 billion of $5
  billion). The 2026-27 excess is $250 million. BRI deducts $1.05 billion,
  plus $83.3 million, plus the $125 million slice, which is $1.258 billion.

The gap is $166.7 million of 2026-27 BRI, about $85 million of player share
at the 50-51% Designated Share. Under the gross reading, a single spike year
also switches the spreading off for every later year at the same spending
level. So the ratchet decides whether §1(a)(6)(vi) smooths a lasting rise in
content spending or only a one-year spike.

No definition, example, or Art. XXXVIII rule resolves the question. The
worked example of §1(a)(6)(vi) covers 2025-26 only, before the ratchet
starts.

Lean:

- `NbaCba.ArticleVII.BriContentAmortization.workedExample_threeYearSchedule`
  (the model reproduces the $25 million, $26 million, and $27.04 million
  deductions of the worked example)
- `NbaCba.ArticleVII.BriContentAmortization.spike_ratchetReadingsDiffer`
- `NbaCba.ArticleVII.BriContentAmortization.repeatedSpike_briGap`
- `NbaCba.ArticleVII.BriContentAmortization.grossReading_repeatedSpikeHasNoExcess`

Why it matters: content spending is rising across the league as Teams move
from regional sports networks to their own direct-to-consumer media. The
Rollover Ratio from 2026-27 on changes BRI, and so the Salary Cap and the
Designated Share, by hundreds of millions of dollars in a realistic year.

## 2. Whether the 11.1% uniform expense cap applies per Team or league-wide

Kind: ambiguity. Confidence: medium-low.

> In each Salary Cap Year, except for (A) Team Content Revenues and Team
> Content Expenses (as defined below) and (B) Playoff-Related Revenues and
> Expenses (as defined below), all Team and Related Party revenues included
> in, and all Team and Related Party expenses deducted from, BRI are subject
> to an aggregate uniform percentage-of-revenues expense cap of eleven and
> one-tenth percent (11.1%) (see also Exhibit D hereto), with any such
> expenses disallowed to the extent they exceed that cap. (Art. VII
> §1(a)(6)(v), lines 5822-5830, PDF p. 151)

"Aggregate" can mean either of the following:

- Per-Team reading: the cap aggregates one Team's categories, so each Team's
  capped expenses must stay within 11.1% of that Team's capped revenues.
- League-wide reading: the cap aggregates all Teams and Related Parties, so
  one Team's unused room offsets another Team's excess.

The text supports both readings. The per-Team reading matches the way BRI
Reports work: each Team files its own report (§10(b)), and §10(d) reviews
each Team's deductions. The league-wide reading matches the next sentence,
which fixes "the total Team and Related Party revenues and expenses that
would have been subject to the new ... cap" for 2021-22 by one letter
agreement.

Example: two Teams each have $500 million of capped revenues. One spends 15%
and the other 7%. The per-Team reading disallows $19.5 million. The
league-wide reading disallows nothing, because the combined ratio is 11%. In
general, the per-Team reading never yields less BRI than the league-wide
reading.

Lean:

- `NbaCba.ArticleVII.BasketballRelatedIncome.perTeamAndAggregateReadingsDiffer`
- `NbaCba.ArticleVII.BasketballRelatedIncome.perTeamReading_neverLowerForTwoTeams`

Why it matters: the cap is new in the 2023 CBA ("the new eleven and
one-tenth percent (11.1%) expense cap"), so §1(a)(3)(ii) gives no past
practice to fall back on. Teams' expense ratios vary, so the two readings
move BRI by tens of millions of dollars each year.

## 3. The seven-year limit on lump sum amortization against the 20- and 15-year allocations

Kind: contradiction. Confidence: medium.

> Except as otherwise provided in the case of luxury suites and premium seat
> licenses, in no event shall the amortization period for any lump sum
> payment exceed seven (7) years. (Art. VII §1(b)(2), lines 6400-6402,
> PDF p. 166)

> ... the amount(s), if any, to be included in BRI shall be allocated (with
> an appropriate interest adjustment to reflect the time value of money
> where the thing of value received by the Team or Related Party is in the
> form of cash or a cash equivalent, such as a check or wire transfer) over
> the Salary Cap Years in which the arena-generated BRI revenues foregone
> would have been received by the Team or Related Party (up to a maximum of
> twenty (20) Salary Cap Years) and not on a lump-sum basis
> (Art. VII §1(a)(2)(xi), lines 5571-5579, PDF p. 144)

§1(a)(2)(xii) has the same rule for relocation inducements, with "up to a
maximum of fifteen (15) Salary Cap Years" (lines 5599-5606, PDF p. 145).

A cash payment to a Team in exchange for foregone arena revenue is a lump sum
payment that constitutes BRI. §1(b)(2) names two exceptions to its seven-year
limit, luxury suites and premium seat licenses, and §1(a)(1)(vii) and (x)
give those two their 20-year periods. §1(b)(2) does not name the §1(a)(2)(xi)
or (xii) allocations. The "Subject to ... any provision hereof that
expressly provides for an alternative accounting treatment" proviso sits in
§1(b)(1) only and does not reach §1(b)(2). Art. XXXVIII has no "specific
controls general" rule.

A reader can argue that the specific allocation rule prevails, or that the
allocation is not "amortization". However, the express list of exceptions in
§1(b)(2) supports the opposite inference, and the allocation spreads a lump
sum over years exactly as amortization does.

Example: a city pays a Team $100 million in cash in 2025-26 in exchange for
20 years of foregone arena revenue. Five Salary Cap Years remain in the term
(2025-26 through 2029-30).

- A 20-year allocation puts $25 million into BRI during the term.
- A 7-year amortization puts $71.4 million into BRI during the term.

Lean:

- `NbaCba.ArticleVII.BasketballRelatedIncome.arenaAllocation_conflictsWithSevenYearLimit`
- `NbaCba.ArticleVII.BasketballRelatedIncome.arenaAllocation_termImpact`

Why it matters: public arena subsidies and relocation inducements are common
and large. The amortization period decides how much of them lands in BRI
during this Agreement, which §1(a)(9)(ii) also treats as a sensitive question.

## 4. Incremental Content Expenses has no floor, so licensing can reduce BRI

Kind: gap. Confidence: medium (drafting); low (likelihood).

> Licensing revenues from League and Team licensed products ... ("Net
> Licensing Revenues"), for an amount equal to, for each Salary Cap Year,
> the lesser of: (A) Net Licensing Revenues in such Salary Cap Year, or
> (B) the Incremental Content Expenses for such Salary Cap Year (as defined
> below). For purposes of this Article VII, Section 1, Incremental Content
> Expenses means, for each Salary Cap Year, an amount determined by the
> following calculation: (1) total deductible Team Content Expenses for that
> Salary Cap Year, less (2) an amount equal to the total deductible Team
> Content Expenses for the 2021-22 Salary Cap Year (i.e., $78,862,052),
> growing at a rate of three percent (3%) per Salary Cap Year, compounded.
> (Art. VII §1(a)(1)(xviii), lines 5445-5459, PDF p. 141)

Incremental Content Expenses is a difference with no floor. If Team Content
Expenses fall below the grown baseline, the difference is negative, and "the
lesser of" Net Licensing Revenues and a negative number is negative. BRI then
"includes" a negative licensing amount.

Other items of §1(a)(1) state a floor when they need one. Examples are the
championship parade in §1(a)(1)(xiv) and the Store and New Ventures in
§1(a)(6)(iii): "in no event shall ... be less than zero (0)". Item (xviii) has
no such clause. §1(a)(2)(xvi)(B)(1) excludes other licensing revenue "other
than Net Licensing Revenues to the extent included in BRI pursuant to Section
1(a)(1)(xviii)", which does not say what happens below zero.

The model reproduces the worked example: $180 million of Net Licensing
Revenues and $250 million of Team Content Expenses in 2025-26 give
$161.24 million. With $80 million of Team Content Expenses in 2025-26, the
literal rule includes -$8.76 million.

Lean:

- `NbaCba.ArticleVII.BasketballRelatedIncome.licensingExample_reproduced`
- `NbaCba.ArticleVII.BasketballRelatedIncome.licensingInclusion_canBeNegative`

Why it matters: the rule lets licensing revenue pay for new Team content
spending. The intent is plainly an inclusion between zero and Net Licensing
Revenues. A Team that drops costly local media production below the grown
baseline would, read literally, lower BRI through licensing. The case is
unlikely while content spending grows, so the confidence of real impact is
low.

## 5. Expansion Team local revenue in Projected BRI

Kind: gap and drafting error. Confidence: medium.

> "Local Expansion Team BRI" means the BRI of the Expansion Teams during
> their first two (2) Seasons, but not including the Expansion Teams' share
> of League-wide revenues that are otherwise included in BRI (including, but
> not limited to, their share of national television, cable, radio and other
> broadcast revenues). (Art. VII §1(d), lines 6497-6501, PDF p. 168)

> With respect to BRI sources other than national broadcast, national
> telecast or network cable television contracts, Projected BRI shall
> include BRI for the preceding Salary Cap Year, increased by four and
> one-half percent (4.5%). (Art. VII §1(c)(1), lines 6454-6457, PDF p. 167)

Two problems arise from the same rule in §1(a)(1). BRI leaves out "NBA Teams
other than Expansion Teams during their first two (2) Salary Cap Years (but
including the Expansion Teams' shares of ... League-wide revenues)":

- Drafting error in §1(d). An Expansion Team's BRI in its first two years
  is, by §1(a)(1), only its League-wide share. §1(d) then subtracts that
  share, so Local Expansion Team BRI is zero when read literally. With a zero
  Projected Local Expansion Team BRI, the §2(a)(2) alternative Salary Cap can
  never exceed the §2(a)(1) Salary Cap, because it divides the same amount
  by more Teams and subtracts more Benefits. §2(a)(2) would then never apply.
  The intended meaning, the revenues that would be BRI if the Team were
  counted, is clear, so this is a drafting error, not a real dispute.
- Gap in the third Salary Cap Year. §2(a)(1) counts an Expansion Team in the
  divisor from its third Salary Cap Year. The default Projected BRI of
  §1(c)(1) still rests on the preceding year's BRI, which left out the
  Expansion Teams' local revenues. §2(a)(2) fixes the analogous problem for
  the second Season only. No clause adds Local Expansion Team BRI in the
  third year.

Example of the gap: two Expansion Teams each have $300 million of local
revenues in their second year. Preceding BRI is $11 billion, and Projected
Benefits are $500 million. The default Salary Cap for the third year is
$145.09 million across 32 Teams. A projection that counts the local revenues
gives $153.86 million, which is $8.77 million (about 6%) higher.

Searches for "Expansion" in Art. VII §2, §12, and Art. XL found no clause
that adjusts Projected BRI for the third year. The parties can still agree on
a different Projected BRI under §1(c), and the Designated Share true-up of
§12 later corrects the players' share of actual BRI. The gap therefore
affects the Salary Cap and other levels for one Salary Cap Year, not the
final player share.

Lean:

- `NbaCba.ArticleVII.BasketballRelatedIncome.localExpansionBriLiteral_isZero`
- `NbaCba.ArticleVII.BasketballRelatedIncome.literalReading_makesExpansionAlternativeDead`
- `NbaCba.ArticleVII.BasketballRelatedIncome.thirdExpansionYear_capUnderstated`

Why it matters: the league is studying expansion during the term of this
Agreement. A Salary Cap about 6% too low in the third year limits every Team's
Room and the levels derived from the Salary Cap.

## 6. Drafting errors

Kind: inconsistency (editorial). Confidence: high. Each item was checked
against the PDF.

- §1(a)(15)(v)(B) cites "Section (1)(a)(6)(v) above" (line 6373, PDF
  p. 165). The intended citation is "Section 1(a)(6)(v)".
- §1(a)(1)(xix) reads "and twenty-five (25%) of reasonable and customary
  Team and Related Party expenses" (line 5479, PDF p. 142). The word
  "percent" is missing. The parallel items (vi), (vii), (viii), and (xi) say
  "fifty percent (50%)".

## Checks that found no defect

- §1(a)(3) cites "Section 1(a)(1)(i) through (xx)" and "Section 1(a)(2)(i)
  through (xxiv)". The lists have exactly 20 and 24 items
  (`listRangesMatchSection3`).
- §1(a)(6)(v) lists the items whose Taxes come off before the 11.1% cap:
  (i), (iii), (vi), (vii), (viii), (x), (xi), (xiii), (xiv), (xviii), and
  (xix). These are exactly the items that net Taxes separately from expenses.
  The one exception is (iv), playoff gate receipts, which the cap does not
  reach. Items (v), (ix), (xv), and (xx) net "expenses (including Taxes)",
  so their Taxes count toward the cap (`taxesBeforeCapListIsConsistent`).
- Exhibit D (PDF p. D-1) matches §1(a)(6)(v) (11.1%) and §1(a)(15)(v)(B)
  (Special Events 100%). It sets Sponsorships 19%, NBA Entertainment 35%, and
  International Television 22%, the categories that §1(a)(1)(ix)(A)-(C) and
  §1(a)(6)(vi) ("NBAE and ITV expenses after application of caps") name.
  Exhibit D sets no ratio for §1(a)(1)(ix)(F), "all other sources", so
  §1(a)(6)(ii)(2) caps nothing there. That reading is consistent with
  §1(a)(6)(iv), which allows all reasonable and customary expenses for
  miscellaneous BRI.
- The worked examples reproduce exactly: Excluded Complimentary Tickets
  (21,000 tickets), Net Licensing Revenues ($161.24 million), content
  amortization ($25 million, $26 million, $27.04 million), and the
  §1(a)(10) fines ($3 million, $4.5 million, $6 million).
- The 5-year equity amortization of §1(a)(13)(ii) and the 3-year content
  amortization of §1(a)(6)(vi) stay within the 7-year limit of §1(b)(2).
- BRI (§1(a)(1)) and Total Salaries (Art. I §1(vvv)) both leave out
  Expansion Teams during "their first two (2) Salary Cap Years", so the
  Designated Share of §12 compares like with like.
- Cross-references exist and say what §1 claims: §1(a)(1)(v)(K) to
  §1(a)(2)(xx); §1(a)(2)(xv) to §10(b) "BRI Reports" (line 10092);
  §1(a)(3) to §1(a)(14); §1(a)(6) to §10 and §11; §1(a)(7)(ii) to §11(c)
  (Confidentiality); §1(a)(2)(xiii) to §12 (Designated Share Arrangement);
  §1(a)(10) to Art. VI §6 ("NBPA-Selected Charitable Organization", line
  4554); §1(a)(15)(v)(B) to Art. XX §4(c) (line 13566); §1(c)(2)(iv) to
  §1(a)(1)(ii)(A)-(D); §1(h) to §10(a) ("Interim Audit Report", line 10036).

## Coverage

Each subsection of Art. VII §1 has one of the following statuses:

- §1(a)(1) preamble: partially formalized. BRI is a sum over typed, listed
  categories (`computeListedBri`). The rules for League-related entity
  ownership shares and the definition of "Player" are not formalized; they
  turn on facts outside the text.
- §1(a)(1)(i)-(xx): partially formalized. Every item has a category and an
  inclusion percentage (100%, 50%, or 25%) and a Tax treatment. Item (i)
  (the Excluded Complimentary Tickets increase), item (xviii) (Net Licensing
  Revenues), and the amortization limits of items (vii) and (x) are
  formalized in full. The other items are qualitative.
- §1(a)(2)(i)-(xxiv): partially formalized. Every item has a category in a
  sum type, so no item is both included and excluded. The allocation periods
  of items (xi) and (xii) are formalized. The other items are qualitative.
- §1(a)(3): partially formalized (the cited ranges). The rules on past
  practice are interpretive.
- §1(a)(4): not formalized. The amount is an Accountants' fair market value
  judgment.
- §1(a)(5): not formalized. The double-counting bar is a principle, not a
  computation. The sum type covers double classification only.
- §1(a)(6)(i)-(iv): partially formalized (the Exhibit D ratios). The
  presumptions of reasonableness are procedural.
- §1(a)(6)(v): formalized (the cap under two readings, the Tax list).
- §1(a)(6)(vi): formalized (threshold, three-year slices, interest, ratchet
  under two readings).
- §1(a)(7): not formalized. Related Party attribution and the TV Expert are
  valuation judgments; the Knicks rules of §1(a)(7)(iii) depend on Lakers
  and league figures.
- §1(a)(8): not formalized (allocation by agreement or Accountants).
- §1(a)(9): not formalized (a good-faith covenant).
- §1(a)(10): partially formalized (the fine schedule). The understatement
  threshold of $5,511,614 growing 4.5% a year was read but not modeled.
- §1(a)(11)-(12): not formalized (covenants with no computation).
- §1(a)(13): not formalized beyond the check that its 5-year period stays
  within §1(b)(2).
- §1(a)(14): not formalized. The 10% cap rests on figures in a side letter.
- §1(a)(15): partially formalized (the citation in (v)(B) checked). The
  other rules point to past audit methods.
- §1(b)(1)-(2): formalized (the seven-year limit and its exceptions).
- §1(b)(3)-(5): not formalized (timing rules that turn on likelihood
  judgments).
- §1(c): partially formalized (the §1(c)(1) default). §1(c)(2)-(3) list
  contract amounts and are not formalized.
- §1(d)-(e): formalized.
- §1(f)-(k): not formalized. They are pointers to the Interim Audit Report;
  their cross-references were checked.
- Exhibit D: formalized.

The task also named Total Salaries, Adjusted Total Salaries, Designated
Share, and the escrow terms. Art. VII §1 does not define them. Art. I
§1(vvv) and Art. VII §12(a) define them, and another review covers §12.
