# Findings: Minimum and Maximum Annual Salary

This file covers Art. II §6 (Minimum Player Salary), Art. II §7 (Maximum
Annual Salary), the Art. I §1 definitions they use, and Exhibit C.

Lean modules:

- `NbaCba/ArticleII/MinimumSalary.lean` (namespace
  `NbaCba.ArticleII.MinimumSalary`)
- `NbaCba/ArticleII/MaximumSalary.lean` (namespace
  `NbaCba.ArticleII.MaximumSalary`)

The Exhibit C amounts in the Lean model were checked against PDF page C-1.
They match the Markdown conversion.

## Minimum salary

### MIN-1: Exhibit C does not say which Years of Service select the row

- Kind: ambiguity
- Text: Art. II §6(a): "The Minimum Annual Salary Scale applicable to a
  player's Contract is determined by the Salary Cap Year encompassing the
  first Season covered by the Contract. ... shall apply for each Season of
  the Contract." Exhibit C is a table of "Years of Service" rows and
  "Year 1" to "Year 5" columns, with blank cells above the diagonal.
- Lean: `scaleRowReadings_disagree`
- Why it matters: Neither §6(a) nor Exhibit C says whether the row is the
  Years of Service at signing or in the Season being paid. They also do not
  say that "Year k" is the k-th Season of the Contract. Under the
  at-signing reading, the second Season of a two-Season Contract for a
  0-year player is a blank cell. Under the in-Season reading, it is
  $1,719,864. Only practice, not the text, picks the second reading.

### MIN-2: A blank Exhibit C cell is reachable

- Kind: gap
- Text: Art. I §1(iiii): "a player will not receive credit for a Year of
  Service for any year in which he: (i) withholds playing services ... for
  more than thirty (30) days after the Season begins". Exhibit C has no
  amount for 1 Year of Service in "Year 3".
- Lean: `exhibitC_blankCell_reachable`
- Why it matters: Even under the in-Season reading of MIN-1, a player who
  loses credit for one Season can play the third Season of a Contract with
  one Year of Service. Exhibit C gives no minimum for that Season. The same
  gap occurs for "Year 6" of any Contract, because the table stops at Year 5.

### MIN-3: The yearly scale adjustment has no rounding rule

- Kind: ambiguity
- Text: Art. I §1(jj): the scale is "adjusted by applying the percentage
  increase in the Salary Cap from the preceding Salary Cap Year to the
  then-current Salary Cap Year". Compare Art. III §2(a)(ii), which says the
  meal allowance "shall be rounded off to the nearest whole dollar".
- Lean: `scaleAdjustmentRounding_matters`
- Why it matters: The text does not say whether the percentage is rounded
  before it is applied, or how the dollar result is rounded. With the CBA's
  own example caps ($123.655M to $134M), the 0-year minimum is $1,102,928
  with an exact ratio and $1,102,969 with a percentage rounded to 0.01%.
  §1(jj)(ii) chains each year from the previous year's scale, so the
  differences compound.

### MIN-4: "Days remaining" may or may not count the signing day

- Kind: ambiguity
- Text: Art. I §1(kk)(ii): "the number of days remaining in the NBA
  Regular Season as of the date such Contract is entered into". Compare
  Art. II §9(e): "the number of days remaining in such Regular Season
  (including the day on which the 10-Day Contract is signed)".
- Lean: `dayCountConvention_matters`
- Why it matters: §9(e) spells out the inclusive count, but §1(kk)(ii) does
  not. On day 100 of a 174-day season with a $2M Minimum Annual Salary, the
  two counts give $862,068 and $850,574. The CBA also gives no rounding rule
  for the fraction.

### MIN-5: A Rest-of-Season Contract signed after the Regular Season has a zero minimum

- Kind: gap
- Text: Art. II §10(a): "At any time after the first day of an NBA Regular
  Season, a Team may enter into a Player Contract that may provide
  Compensation to a player for the remainder of that Season". Art. I
  §1(kk)(ii) multiplies by the days remaining.
- Lean: `restOfSeasonMinimum_zero_afterLastDay`
- Why it matters: §10(a) sets no end date, so a Rest-of-Season Contract
  can be signed after the last Regular Season day. Then zero days remain,
  and the Minimum Player Salary is $0 under either day count. Nothing in
  §6 or §10 says whether such a Contract needs any minimum.

### MIN-6: A Rest-of-Season Contract after a 10-Day Contract counts days twice

- Kind: inconsistency
- Text: Art. II §9(h): the Rest-of-Season Contract "will take effect on the
  day following the date on which the stated term of such 10-Day Contract
  expires". Art. I §1(kk)(ii) counts days remaining "as of the date such
  Contract is entered into".
- Lean: `restOfSeasonMinimum_doubleCountsTenDayDays`
- Why it matters: The Rest-of-Season Contract is entered into during the
  10-Day Contract but takes effect later. Its minimum counts days that the
  10-Day Contract already pays for. The two minimums together exceed the
  prorated minimum for the days that the player is actually under contract.

### MIN-7: The prorated minimums refer to §6(a), which exempts those Contracts

- Kind: gap
- Text: Art. II §6(a): "Except with respect to 10-Day Contracts ...,
  Rest-of-Season Contracts ..., and Two-Way Contracts ..., no Player
  Contract shall provide for a Salary of less than the applicable scale
  amount". Art. I §1(kk)(ii)-(iii) use "the Minimum Annual Salary called
  for under Article II, Section 6(a)" for exactly those Contracts.
- Lean: `minimumPlayerSalary_refersTo_exemptKinds`
- Why it matters: §6(a) calls for no amount for a 10-Day or Rest-of-Season
  Contract. A reader must assume that §1(kk) means the amount §6(a) would
  call for if the Contract were not exempt. The text also does not say which
  Exhibit C column a 10-Day Contract uses.

### MIN-8: §6(a) requires a full-season amount from a mid-season Standard Contract

- Kind: inconsistency
- Text: Art. II §6(a) applies the full scale amount to every Contract
  other than 10-Day, Rest-of-Season, and Two-Way Contracts. Art. I §1(kk)(ii)
  and Art. II §6(d) use a prorated minimum for any Contract "that covers less
  than the entire Regular Season".
- Lean: `standardMidSeasonContract_scaleConflict`
- Why it matters: A multi-Season Standard Contract signed on day 100 is not
  exempt from §6(a). A first-Season Salary of $900,000 meets the prorated
  minimum of a $2M scale amount but fails the literal §6(a) floor. Confidence
  is medium: the CBA may intend "Salary" for a partial Season to mean the
  full-season rate, but it does not say so here.

## Maximum salary

### MAX-1: Exactly 30% fits a Designated Veteran Extension but not a Designated Veteran Contract

- Kind: inconsistency
- Text: Art. I §1(q): a Designated Veteran Player Contract provides "such
  percentage above thirty percent (30%) but not greater than thirty-five
  percent (35%)". Art. I §1(r) and Art. II §7(e) allow "thirty percent (30%)
  or thirty-five percent (35%) (or such other percentage between 30% and
  35%)" and "no less than thirty percent (30%)" for the Extension. Art. II
  §7(a)(ii) allows the Contract "up to thirty-five percent (35%)".
- Lean: `thirtyPercent_designatedVeteran_inconsistent`
- Why it matters: The lower bound is exclusive for the Contract and
  inclusive for the Extension, and §7(a)(ii) states no lower bound at all.
  A Contract at exactly 30% satisfies §7(a)(ii) but is not a Designated
  Veteran Player Contract under §1(q). Other rules that key on that term,
  such as the term of five Seasons and the §7(f)(ii) trade bonus limit, then
  do not apply.

### MAX-2: "Designated Veteran Player" and its Contract define each other

- Kind: ambiguity
- Text: Art. I §1(p): a "Designated Veteran Player" is "a player with whom a
  Team has ... entered into either a Designated Veteran Player Extension or
  Designated Veteran Player Contract". Art. I §1(q): a "Designated Veteran
  Player Contract" is "a Contract entered into between a Team and its
  Designated Veteran Player". §1(r) has the same shape.
- Lean: `designationDefinitions_circular`
- Why it matters: For one Contract that meets every other term, both "it
  is a Designated Veteran Player Contract" and "it is not" satisfy the two
  definitions. The definitions do not decide the status. The eligibility
  test lives only in Art. II §7(a)(ii) and §7(c)(ii).

### MAX-3: The 105% clause and the Designated Veteran proviso

- Kind: ambiguity
- Text: Art. II §7(a)(ii): "the greater of (x) thirty percent (30%) of the
  Salary Cap ..., or (y) one hundred five percent (105%) of the Salary for
  the final Season of the player's prior Contract; provided, however, that
  a player who has eight (8) or nine (9) Years of Service ... shall be
  eligible to enter into a Designated Veteran Player Contract pursuant to
  which he receives from his Prior Team up to thirty-five percent (35%)".
- Lean: `designatedVeteranProviso_readingsDiffer`
- Why it matters: The proviso does not say whether the 105% clause survives.
  With a $140M Salary Cap and a $48M prior Salary, the proviso alone allows
  $49M, but the ordinary §7(a)(ii) route allows $50.4M. Art. I §1(q) caps a
  Designated Veteran Player Contract at 35%, so the "higher" route can allow
  less than the ordinary one. A prior Salary above a third of the Salary
  Cap is possible under the 8% raises of Art. VII §5(a)(2). Confidence is
  medium: the player can sign under the ordinary route instead, so the effect
  is mainly on which label the Contract carries.

### MAX-4: The §7(f)(ii) Designated Veteran trade bonus limit has two readings

- Kind: ambiguity
- Text: Art. II §7(f)(ii): "the greater of (x) thirty percent (30%) of the
  Salary Cap ..., or (y) one hundred five percent (105%) of the player's
  Salary for the Season prior ..., or in the case of a Designated Veteran
  Player who signed ... [__]% of the Salary Cap". §7(f)(i) has the same
  structure for 5th Year Eligible Players.
- Lean: `designatedTradeBonusLimit_readingsDiffer`
- Why it matters: The designated percentage can be a third option of "the
  greater of", or it can replace the whole test. For a player who signed at
  32%, with a $140M Salary Cap and a $47M prior Salary, the limits are
  $49.35M and $44.8M. Under the second reading, a Designated Veteran gets a
  lower limit than a non-designated player in the same tier.

### MAX-5: The trade bonus limit can be below the Salary without any bonus

- Kind: gap
- Text: Art. II §7(f): if a trade bonus would "cause the player's Salary
  plus Unlikely Bonuses ... to exceed" the limit, "such player's trade bonus
  shall be deemed amended to the extent necessary to reduce the player's
  Salary plus Unlikely Bonuses to the maximum amount". Art. VII §5(a)(2)
  allows raises of 8% of the first-year Salary. Art. VII §2(a)(6) only
  forbids the Salary Cap from falling.
- Lean: `tradeBonusLimit_belowSalaryWithoutBonus`
- Why it matters: A 10+ year player who signs for 35% of a $140M Salary Cap
  earns $52.92M in the second Season. If the Salary Cap rises 3% to $144.2M,
  the §7(f)(iii) limit is $51.45M. No reduction of the trade bonus can bring
  Salary plus Unlikely Bonuses down to the limit. §7(f) does not say whether
  the bonus drops to zero, whether the rest of the excess is allowed, or
  whether the rule does not apply because the bonus is not the "reason" for
  the excess.

### MAX-6: The Higher Max Criteria use two different time windows

- Kind: ambiguity
- Text: Art. II §7(a)(i): the criteria are met "as of the July 1 following
  the player's fourth Season", and (A) counts honors "in the immediately
  preceding Season or in two (2) Seasons during the immediately preceding
  three (3) Seasons". Art. II §7(d)(ii)-(iii): "if the player meets at least
  one of the applicable Higher Max Criteria during the fourth Season of his
  Rookie Scale Contract".
- Lean: `higherMaxCriteria_timingDiffers`
- Why it matters: A player named All-NBA Third Team in his second and third
  Seasons, and not in his fourth, meets the criteria as of the following
  July 1. He earns no honor "during the fourth Season". The text does not
  say whether the §7(d)(ii) contingent percentage then applies. The
  §7(d)(iii) example also lists only All-NBA First and Second Team and MVP,
  and omits the Third Team and Defensive Player of the Year that §7(a)(i)(A)
  counts. A related question is not modeled: the 5th Year Eligible test uses
  "four (4) Years of Service", but the criteria use "the player's fourth
  Season", and the two differ for a player who lost credit for a Season.

## Checked properties (no finding)

- The Years of Service tiers of §7(a), (b), (c), and (f) partition the
  natural numbers. Exactly 7 years falls in tier (ii) and exactly 10 years in
  tier (iii). Lean: `serviceTier_matchesText`.
- A Minimum Annual Salary Scale amount cannot exceed the Maximum Annual
  Salary for the same Salary Cap. Every Exhibit C amount is at most
  $3,487,023, a quarter of that is far below the 2022-23 Salary Cap, and
  every tier allows at least 25% of the Salary Cap. The proof assumes
  exact-ratio rounding (MIN-3) and that the Salary Cap never falls (Art. VII
  §2(a)(6)). Lean: `baselineMinimum_bounded`,
  `scaleAdjustment_preservesProportion`, `minimum_le_maximum`.
  - Caveat: §6(a) takes the minimum scale from the first Season's Salary Cap
    Year, but §7(a) takes the maximum from the Salary Cap "in effect at the
    time the Contract is executed". The two can be different Salary Cap
    Years. The margin (about 2.8% of the Salary Cap against 25%) makes this
    harmless in practice.
