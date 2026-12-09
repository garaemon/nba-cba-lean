# Findings: Rookie Scale

This file covers Art. VIII (Rookie Scale), Exhibit B, the Art. I §1
definitions they use ((hhh) to (jjj)), and the parts of Art. II §6, Art. X
§4, and Art. XI §1(e) that read Rookie Scale Amounts.

Lean module:

- `NbaCba/ArticleVIII/RookieScale.lean` (namespace
  `NbaCba.ArticleVIII.RookieScale`)

The Exhibit B amounts in the Lean model were checked against PDF page B-1.
They match the Markdown conversion.

## RS-1: A §2(b) Contract is a Rookie Scale Contract, but it breaks §1

- Kind: contradiction
- Confidence: high
- Text: Art. I §1(jjj): "'Rookie Scale Contract' means the initial Uniform
  Player Contract entered into, in accordance with Article VIII, Section 1
  or 2, between a First Round Pick and the Team that holds his draft
  rights." Art. VIII §1(a): "Each Rookie Scale Contract ... shall cover a
  period of two (2) Seasons, but shall have an Option in favor of the Team
  for the player's third Season and a second Option ... for the player's
  fourth Season." Art. VIII §1(c)(i): "in no event may Salary plus Unlikely
  Bonuses for any Salary Cap Year exceed one hundred twenty percent (120%)
  of the applicable Rookie Scale Amount". Art. VIII §2(b): "a Contract
  covering no fewer than three (3) Seasons (not including any Option Year)
  that provides for Base Compensation in the first Season greater than one
  hundred twenty percent (120%) of the applicable first-year Rookie Scale
  Amount."
- Lean: `sectionTwoBContract_violatesSectionOne`
- Why it matters: A §2(b) Contract is "entered into, in accordance with ...
  Section ... 2", so §1(jjj) makes it a Rookie Scale Contract. Every such
  Contract then violates both the §1(a) term and the §1(c)(i) ceiling. The
  heading of §2 ("Rookie Contracts", not "Rookie Scale Contracts") suggests
  that §2(b) was meant to be outside the definition, but the definition says
  otherwise. Art. I §1(ddd)(ii)(B) repeats the problem: a Required Tender
  must satisfy "the requirements of a Rookie Scale Contract set forth in
  Article VIII, Section 1 or 2". If a §2(b) Contract is a Rookie Scale
  Contract, other rules that assume the four-Season shape have no meaning
  for it:
  - Art. XI §1(e)(ii) bases the Qualifying Offer on "the fourth Salary Cap
    Year of the Rookie Scale Contract", which a three-Season Contract lacks.
  - Art. XI §4(a)(i) opens the Qualifying Offer window "the day following
    the Season covered by the second Option Year", which does not exist.
  - Art. II §7(d)(ii) tests the Higher Max Criteria "during the fourth
    Season of his Rookie Scale Contract".

## RS-2: A forfeiture removes the 15th pick's amounts from every later scale

- Kind: gap
- Confidence: medium
- Text: Art. VIII §1(b)(ii)(A): "the Rookie Salary Scale for the Salary Cap
  Year immediately following such Draft ... shall be adjusted by removing
  one (1) or more Rookie Scale Amounts from the middle of the Rookie Salary
  Scale". Art. I §1(iii)(ii): the Rookie Scale Amounts for each later Salary
  Cap Year are "the Salary amounts set forth in the preceding Salary Cap
  Year's Rookie Salary Scale adjusted by applying the percentage increase in
  the Salary Cap".
- Lean: `forfeitureRemoval_carriesIntoLaterYears`
- Why it matters: §1(b)(ii) adjusts the Rookie Salary Scale itself, not a
  copy used only for one Draft. The next year's amounts derive from that
  adjusted scale. After one forfeiture, the next year's scale has 29 rows,
  and its 15th row is the old 16th pick's amount grown by the Salary Cap
  increase. A full 30-pick Draft in that year then has no Rookie Scale
  Amount for the 30th pick, and every pick from 15 on is paid one slot
  lower. Nothing restores the removed amounts. The intent is surely that
  only the Draft with the forfeiture uses the shortened scale, but the
  chained definition does not say so.

## RS-3: The removal order past three forfeited picks is undefined

- Kind: ambiguity
- Confidence: medium
- Text: Art. VIII §1(b)(ii)(A): one forfeiture removes the 15th Pick, two
  remove the 15th Pick "and the pick immediately following", three remove
  the 15th Pick "and the picks immediately preceding and immediately
  following", "and if more than three picks are forfeited, additional
  Rookie Scale Amounts shall be removed ... in accordance with the foregoing
  procedure".
- Lean: `fourthForfeitureRemoval_ambiguous` (and
  `forfeitureRule_matchesText` for the first three)
- Why it matters: The pattern 15, 16, 14 can continue with 17 (keep
  alternating, following side first) or with 13 (grow symmetrically from
  the preceding side). With four forfeitures the two readings remove the
  13th or the 17th pick's amounts, which changes the amounts of picks 13 to
  16 in the adjusted scale.

## RS-4: Exhibit B has no Rookie Scale Amount for the fourth Season

- Kind: gap
- Confidence: high for the gap, medium for its effect on Qualifying Offers
- Text: Art. I §1(iii): Rookie Scale Amounts are "the Salary amounts set
  forth in the Baseline Rookie Salary Scale". Exhibit B lists Salary amounts
  for the 1st Year, 2nd Year, and 3rd Year Option only, plus a "4th Year
  Option: Percentage Increase Over 3rd Year Salary". Art. VIII §1(c)(i)
  caps Salary plus Unlikely Bonuses "for any Salary Cap Year" at 120% of
  "the applicable Rookie Scale Amount". Art. VIII §1(d) caps a trade bonus
  at "120% of the player's applicable Rookie Scale Amount for such Salary Cap
  Year". Art. XI §1(e)(ii)(A): "the Fourth Year Salary of the ninth player
  shall be deemed to equal one hundred twenty percent (120%) of the Rookie
  Scale Amount applicable to the ninth player." §1(e)(ii)(B) says the same
  for the fifteenth player.
- Lean: `fourthYearScaleAmount_missing`
- Why it matters: For the fourth Season (the second Option Year), the scale
  sets forth no amount, so the §1(c)(i) ceiling and the §1(d) trade bonus
  limit have nothing to apply to. The Qualifying Offer rules of Art. XI
  §1(e)(ii)(A)-(B) presume such an amount. Two readings exist:
  - The third-year amount raised by the 4th Year Option percentage. With the
    baseline scale, the ninth player's Qualifying Offer is $10,325,014.
  - The last listed amount, the 3rd Year Option Salary. The same Qualifying
    Offer is $8,104,408.
  Under the second reading, a tenth pick who meets the Starter Criteria and
  whose Salary is at the 120% ceiling receives $8,104,408 instead of his own
  $9,862,986, because §1(e)(ii)(A) says the Qualifying Offer "shall instead"
  equal the ninth player's. Meeting the Starter Criteria would then lower his
  Qualifying Offer.

## RS-5: The Exhibit B heading says thousands, but the table prints dollars

- Kind: inconsistency
- Confidence: high
- Text: Exhibit B is headed "BASELINE ROOKIE SALARY SCALE ($000'S)". The
  first pick's 1st Year Salary is printed as "9,212,600".
- Lean: `exhibitB_unitLabel_inconsistent`
- Why it matters: Read as the heading says, the first pick's 1st Year Salary
  is $9.2 billion. Even the 80% floor of §1(c)(i) for the 30th pick would
  exceed the 25% Maximum Annual Salary of Art. II §7(a)(i) under the
  2022-23 Salary Cap. Only the whole-dollar reading is consistent, so the
  heading is a drafting error. Exhibit C, by contrast, has no unit heading.

## RS-6: Exhibit B has no amounts past the 30th pick

- Kind: gap
- Confidence: medium
- Text: Exhibit B lists picks 1 to 30. Art. VIII §1(b)(i): "a First Round
  Pick's applicable Rookie Scale Amounts are determined by the player's
  selection number in the NBA Draft." Art. XL §1: "The NBA may determine
  during the term of this Agreement to expand the number of Teams".
- Lean: `baselineScale_noThirtyFirstPick`
- Why it matters: Art. XL §1 deals only with the assignment of Veteran
  Contracts to Expansion Teams. If the league expands during the term, a
  first round with 31 or 32 picks has no Rookie Scale Amount for the extra
  picks, and the Art. XI §1(e)(ii) Qualifying Offer table has no percentage
  for them. Confidence is medium because an expansion would likely come with
  a side agreement.

## RS-7: The daily reduction of an unsigned pick has no day count or rounding rule

- Kind: ambiguity
- Confidence: high
- Text: Art. VIII §1(b)(i): "beginning on January 10 of each Season, an
  unsigned First Round Pick's applicable Rookie Scale Amount for such Season
  shall be reduced daily through the end of the Regular Season by an amount
  equal to the applicable Rookie Scale Amount ... multiplied by a fraction,
  the numerator of which is one (1) and the denominator of which is the
  total number of days in such Regular Season."
- Lean: `dailyReduction_conventionsDiffer`
- Why it matters: The text does not say whether January 10 is itself a day
  of reduction, or whether the daily amount is rounded before or after it
  is summed. One day's reduction for the first pick is about $52,946. For a
  signing 30 days after January 10 in a 174-day Regular Season, the reduced
  first-year amount is $7,571,275, $7,571,305, or $7,624,221 depending on the
  convention. The same missing rule affects the 4th Year Option raise of
  §1(c)(iii) and the 80% and 120% bounds of §1(c)(i), which are fractions of
  amounts that Exhibit B rounds to $100. The yearly adjustment in Art. I
  §1(iii) has the same gap as MIN-3 and is not repeated here.

## RS-8: A late signing can leave no Salary that meets both the ceiling and §6(a)

- Kind: contradiction
- Confidence: low
- Text: Art. VIII §1(b)(i) (the daily reduction quoted in RS-7). Art. VIII
  §1(c)(i)(1): Salary plus Unlikely Bonuses may not "exceed one hundred
  twenty percent (120%) of the applicable Rookie Scale Amount". Art. II
  §6(a): no Player Contract other than a 10-Day, Rest-of-Season, or Two-Way
  Contract "shall provide for a Salary of less than the applicable scale
  amount".
- Lean: `lateSigning_noValidSalary`
- Why it matters: The 30th pick who signs on the last day of a 174-day
  Regular Season keeps 78 or 79 days' worth of his first-year amount,
  $819,583 to $830,135. 120% of that is below $1,017,781, the Exhibit C
  amount for 0 Years of Service, under every day count and rounding
  convention.
  Both exhibits grow by the same Salary Cap percentage, so the gap persists
  in later years. If §6(a) requires the full scale amount of a multi-Season
  Contract signed mid-season (finding MIN-8), no first-Season Salary meets
  both rules. Confidence is low because §1(c)(i)(B) points to the "Minimum
  Player Salary", which Art. I §1(kk)(ii) prorates. Under that reading the
  floor is tiny and there is no conflict.

## Checked properties (no finding)

- Exhibit B lists exactly one row for each pick from 1 to 30. Every salary
  column, including the fourth-year amount derived from the raise, falls
  strictly with the pick number. Both percentage columns never fall. Lean:
  `baselineScale_ordered`, `baselineScale_noThirtyFirstPick`.
- The 80% floor and the 120% ceiling of §1(c)(i) never cross the Minimum
  Player Salary. For each pick and each of the first three Seasons, 120% of
  the baseline amount is at least the in-Season Exhibit C cell (Years of
  Service one less than the Season number). Lean: `ceiling_coversMinimum`.
  - The 80% floor is below the minimum for picks 25 to 30 in the second
    Season and picks 22 to 30 in the third. The 30th pick's 3rd Year Option
    Salary ($2,011,300) is itself below the in-Season minimum ($2,019,699).
    The "greater of" in §1(c)(i) absorbs both cases. Lean:
    `minimumBinds_forLatePicks`. The result depends on the row reading of
    Exhibit C (MIN-1); under the at-signing reading the cells are blank.
- A fourth-year Salary raised from the 80% floor of the third year is above
  every Exhibit C amount for 3 Years of Service, so §1(c)(iii) never forces
  a fourth-year Salary below the minimum. Lean:
  `fourthYearFloor_coversMinimum`.
- 120% of every baseline amount, including the derived fourth-year amount,
  is below 25% of the 2022-23 Salary Cap, the lowest Maximum Annual Salary
  of Art. II §7(a). Lean: `ceiling_belowMaximum`. Exhibits B and C and the
  Salary Cap all grow by the same percentage, so the baseline comparisons
  carry over to later years up to rounding (MIN-3, RS-7).
- The §1(b)(ii)(B) example matches the rule: with one forfeiture, picks 1 to
  14 keep their amounts and picks 15 to 29 take the amounts of the old picks
  16 to 30. Lean: `forfeitureRule_matchesText`.
- The Qualifying Offer percentage column covers picks 1 to 30 with one
  value each. The Art. XI §1(e)(ii) thresholds ("first nine (9) picks",
  "first through fourteenth picks") split picks 1 to 30 with no gap or
  overlap.
- Every signing time of a First Round Pick has a scale. §1(b)(i) picks the
  scale by the first Season of the Contract, the daily reduction covers
  signings after January 10, and §2 adds an alternative only after three
  unsigned Seasons. Art. X §5 is what lets draft rights last that long.
- The two Option windows of §1(a) are well formed. The third-Season Option
  closes on October 31 after the first Season, and the fourth-Season Option
  closes on October 31 after the second Season.
- The cross-references in Art. VIII exist and say what Art. VIII claims:
  - Art. XLII §2 moves a weekend or Federal Holiday deadline to the next
    business day.
  - Art. VII §3(e) governs International Player Payments and the Excluded
    International Player Payment Amount.
  - Art. II §4(l) allows individually negotiated conditions on protection.
  - Art. X §4(b), (e), (f), and (g) cover the four §3 triggers: an unsigned
    pick from a Subsequent Draft, no Required Tender, a withdrawn Required
    Tender, and a renunciation.
  - Art. X §3 refers back to §1(b)(ii), and Art. I §1(hhh) refers to
    "Section 1(iii)", the Rookie Scale Amounts definition.
