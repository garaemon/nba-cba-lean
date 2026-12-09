# Findings: player expenses, benefits, and military duty

This file covers the following articles:

- Art. III: player expenses (moving, hotel, housing, and meal allowances).
- Art. IV: benefits (pension, 401(k), health and welfare, the Post-Career
  Income Plan, the Education Trust, additional benefits, Canadian Residents,
  Projected Benefits, and the Benefit Exclusion Amount).
- Art. V: compensation and expenses in connection with military duty.

The Lean modules are the following:

- `NbaCba/ArticleIII/PlayerExpenses.lean`
- `NbaCba/ArticleIV/Pension.lean`
- `NbaCba/ArticleIV/HealthAndWelfare.lean`
- `NbaCba/ArticleIV/PostCareerIncome.lean`
- `NbaCba/ArticleIV/AdditionalBenefits.lean`
- `NbaCba/ArticleIV/CanadianResidents.lean`
- `NbaCba/ArticleIV/BenefitAccounting.lean`
- `NbaCba/ArticleV/MilitaryDuty.lean`

All dollar figures in the examples are hypothetical unless the CBA states them.

## PCIP-1. The Additional Benefit Amount is spent more than once

Kind: contradiction. Confidence: medium.

> The Team Contribution for each Eligible Player for each Contribution Year
> shall equal (A) the Additional Benefit Amount (defined below) divided by the
> total number of Eligible Players for such Contribution Year [...] (such
> quotient, an Eligible Player's "Allocated Share") [...]. (Art. IV §4(a)(1))

> [...] the cost of such Allocated Share [...] shall be paid from the
> Additional Benefit Amount for the next Season [...]. In addition, the cost of
> any additional fees or expenses charged by the Insurer [...] shall also be
> paid from the Additional Benefit Amount for the next Season [...].
> (Art. IV §4(a)(2))

> [...] such Team shall instead be reimbursed for the lost tax benefit
> resulting from the disallowance of the deduction from the Additional Benefit
> Amount for the next Season [...]. (Art. IV §4(b)(1))

> For each Season, except as provided below, one percent (1%) of BRI for such
> Season (the "Additional Benefit Amount") shall be used to fund the Team
> Funding Pool (or the alternative arrangement referenced in Sections 4(b)(5)
> and 4(c)) [...]. In no event shall the Additional Benefit Amount be used for
> any purpose other than as set forth in the immediately foregoing sentence.
> (Art. IV §4(d)(1))

The text conflicts in two ways:

- The exclusive-use sentence of §4(d)(1) allows only the Team Funding Pool
  and the alternative arrangements. §4(b)(1) pays a Team's lost tax benefit
  from the same amount. That reimbursement goes to a Team, not to the Team
  Funding Pool. The "except as provided below" of §4(d)(1) points forward, and
  §4(a)(2) and §4(b)(1) come before it.
- §4(a)(1) divides the whole Additional Benefit Amount among the Eligible
  Players. When the division is even, the Allocated Shares use every dollar,
  so any late share, Insurer fee, or tax reimbursement charged to the same
  Season overspends it.

§4(d)(2) calls the Team Funding Pool "all or a portion" of the Additional
Benefit Amount, which suggests that the carried costs come out first. But the
Allocated Share formula divides the Additional Benefit Amount, not the Team
Funding Pool.

Lean:

- `NbaCba.ArticleIV.PostCareerIncome.taxReimbursementIsDirectedButForbidden`
- `NbaCba.ArticleIV.PostCareerIncome.allocatedSharesLeaveNothingForCarriedCosts`

Why it matters: the Additional Benefit Amount is about 1% of BRI each Season.
Every carried cost must either lower that Season's Allocated Shares, which
§4(a)(1) does not allow, or exceed 1% of BRI, which §4(d)(1) does not allow.

## PCIP-2. Full or reduced Additional Benefit Amount in Total Benefits

Kind: contradiction. Confidence: medium.

> For purposes of all calculations called for under this Agreement of, or
> relating to, Benefits (including, without limitation, for purposes of (i)
> preparing the Audit Report [...] and (ii) calculating Total Benefits, Total
> Salaries and Benefits, and Projected Benefits), the amount to be included
> with respect to the Additional Benefit Amount shall be the full Additional
> Benefit Amount specified in this Section 4(d) and not the reduced Additional
> Benefit Amount provided for under Article VII, Section 12(b)(1).
> (Art. IV §4(d)(1))

> Any reduction to the Additional Benefit Amount for a Salary Cap Year
> pursuant to this Section 12(b)(1) shall be deducted from Total Benefits
> (and, thus, Adjusted Total Benefits) for such Salary Cap Year (thus
> decreasing the Overage Amount and/or increasing the Shortfall Amount for
> such Salary Cap Year, as applicable). (Art. VII §12(b)(1))

Art. IV says that Total Benefits uses the full amount. Art. VII says that the
reduction comes out of Total Benefits. A reconciling reading exists: Art. IV
fixes the input to the reduction test ("prior to any reduction"), and Art. VII
then deducts. But the Art. IV sentence names "Total Benefits" and the Audit
Report explicitly, and neither provision says "notwithstanding". Art. XXXVIII
has no precedence rule that settles it.

In the Lean example (in millions), the reduction is $50, and the final Overage
is $500 under Art. IV but $450 under Art. VII.

Lean: `NbaCba.ArticleIV.PostCareerIncome.reducedAmountReadingsGiveDifferentOverage`

Why it matters: the Overage Amount decides how much escrow the players lose.
Under the Art. IV reading, players pay escrow for a benefit that was reduced
away. Art. VII §12(b)(2) handles the parallel question for Projected Benefits
consistently with Art. IV §8(c), so only the audited Total Benefits are in
doubt.

## HW-1. Whether the one-time $24,000 tuition increase counts toward the $125,000 cap

Kind: ambiguity. Confidence: medium.

> Each eligible player in respect of each Salary Cap Year during or after the
> 2023-24 Salary Cap Year shall be entitled to a Tuition Reimbursement Benefit
> equal to the lesser of (A) $41,667, and (B) the difference between $125,000
> and the sum of the amount of all Tuition Reimbursement Benefits previously
> earned by such player in respect of prior Salary Cap Years [...]. Each
> eligible player with three (3) or more Years of NBA Service as of the date of
> this Agreement shall receive a one-time increase in his Tuition Reimbursement
> Benefit equal to $24,000. (Art. IV §3(a)(6)(i))

The increase is an increase "in his Tuition Reimbursement Benefit", so it can
count as a benefit "previously earned". It is not earned "in respect of" any
prior Salary Cap Year, so it can also fall outside the sum. Take a veteran who
had earned $101,000 before the Agreement:

- Counted toward the cap: $101,000 + $24,000 = $125,000, and nothing more.
- Outside the cap: he still earns $24,000 more, for $149,000.

Lean: `NbaCba.ArticleIV.HealthAndWelfare.oneTimeIncreaseReadingChangesLifetimeBenefit`

Why it matters: $24,000 per veteran, drawn from the $4,276,185 league-wide
annual limit of §3(a)(6)(ii).

## EXP-1. Meal allowance rounding: partial days and half dollars

Kind: ambiguity. Confidence: low (about $1 per day).

> For purposes of this Section 2(b), the meal expense allowance for breakfast
> shall be deemed to be eighteen percent (18%) of the applicable daily meal
> expense allowance (rounded off to the nearest whole dollar); the meal expense
> allowance for lunch shall be deemed to be twenty-eight percent (28%) [...];
> and the meal expense allowance for dinner shall be deemed to be fifty-four
> percent (54%) [...]. (Art. III §2(b))

Two issues follow from the per-meal rounding:

- A partial day with no meal dropped, such as a return home at 11:00 p.m.,
  pays the sum of three rounded meals. That sum differs from the daily
  allowance for many amounts the §2(a)(ii) CPI adjustment can reach. At $159 a
  day the partial day pays $160, more than a full day; at $158 it pays $157.
  Paying "daily allowance less dropped meals" gives the daily amount instead.
- At $175 a day, breakfast is exactly $31.50 and dinner exactly $94.50. The CBA
  gives no rule for a half dollar. $175 is within reach of $156 at 3% a year
  before the Agreement expires.

The $156 amount for 2023-24 has neither problem.

Lean:

- `NbaCba.ArticleIII.PlayerExpenses.partialDayCanPayMoreThanFullDay`
- `NbaCba.ArticleIII.PlayerExpenses.mealAllowanceAt175DependsOnTieRule`

Why it matters: the amounts are small, but they recur for every player on
every travel day.

## ADD-1. The playoff expansion increase compounds through the "greater of" floor

Kind: ambiguity. Confidence: low.

> A Player Playoff Pool for each Salary Cap Year in an amount equal to the
> greater of: (i) $31,014,350 multiplied by a fraction [of BRI growth since
> 2021-22], and (ii) the amount of the Player Playoff Pool for the immediately
> preceding Salary Cap Year. (1) If, for a Salary Cap Year, the NBA increases
> the number of Teams participating in the playoffs above sixteen (16), then
> the Player Playoff Pool shall be calculated pursuant to Section 6(c) above
> and then increased by $615,000 for each Team added above sixteen (16) Teams.
> (Art. IV §6(c))

Prong (ii) uses the prior pool, which already includes the prior year's
increase. When BRI grows slowly, prong (ii) wins, and the $615,000 per Team is
added again on top. With eighteen playoff Teams and flat BRI, the pool grows
by $1.23 million every year: $32.24 million, $33.47 million, $34.70 million.
The likely intent is a fixed $1.23 million on top of the BRI-scaled amount.

Art. XXIX §8(a) lets the NBA add playoff Teams. Play-In Games do not count:
Art. XXIX §8(c) uses them to pick the seventh and eighth seeds among sixteen
playoff Teams.

Lean: `NbaCba.ArticleIV.AdditionalBenefits.playoffExpansionIncreaseCompounds`

Why it matters: the effect appears only after a playoff expansion, but then it
grows each year and is a Benefit under Art. IV §9(f).

## ADD-2. The In-Season Tournament example counts four knockout games

Kind: inconsistency (drafting error). Confidence: high.

> For example, if a Two-Way Player is on the Active or Inactive List of the
> Team that wins the In-Season Tournament for all four (4) of the Team's
> knockout stage games during the 2023-24 Salary Cap Year, then such player
> will receive a prize amount equal to $250,000 (i.e., $500,000 [...]
> multiplied by a fraction, the numerator of which is two (2) [...], and the
> denominator of which is four (4) (i.e., the total number of knockout stage
> games played by the Team)). (Art. IV §6(d)(1))

Art. XX §4(b) puts eight Teams in a single-elimination knockout stage: IST
Quarterfinals, IST Semifinals Games, and the IST Finals Game. Art. IV §6(d)(1)
itself lists the same three rounds. The winner plays three knockout games, not
four. The prize stays $250,000, because 1.5 of 3 equals 2 of 4.

Lean: `NbaCba.ArticleIV.AdditionalBenefits.istExampleCountsFourGamesButWinnerPlaysThree`

Why it matters: the example's arithmetic does not match the format. A reader
who trusts the example could misapply the fraction to a Team with a different
finish.

## Checked and consistent

- §1(a)(2)(ii) sets the New Monthly Benefit to the annual Code limit divided
  by 120. Ten Years of Credited Service reach the limit within rounding, and
  eleven exceed it, so the §1(d) caps bind for every player with more than ten
  years. This matches the 120-month denominator.
  `NbaCba.ArticleIV.Pension.tenYearsReachCodeLimit`,
  `NbaCba.ArticleIV.Pension.elevenYearsExceedCodeLimit`.
- §1(d)(1) and §1(d)(2) are two caps, current Code and frozen Code. Both
  apply, so the lower one governs; they do not conflict.
- §1(b) and §3(a)(7) use the same Two-Way Player test.
  `NbaCba.ArticleIV.Pension.isTwoWayPlayerCreditedForSeason`.
- Three annual tuition caps of $41,667 total $125,001. The $125,000 lifetime
  cap trims the third year to $41,666.
  `NbaCba.ArticleIV.HealthAndWelfare.threeAnnualCapsExceedLifetimeCap`.
- §8(c) (1% of Projected BRI) matches Art. VII §12(b)(2), which ignores
  expected reductions in Projected Benefits.
- The one-third cut in §9(b)(6), §9(b)(10), and §9(c) applies "for any Salary
  Cap Year following" the PA Third Two-Way Option. Art. XXIX §5(b) makes the
  option effective from the next Salary Cap Year, so the two agree.
- §6(h) subtracts "the Minimum Player Salary for a player with two (2) Years of
  Service". For a 10-Day or Rest-of-Season Contract, Art. I §1(kk) prorates
  the Minimum Player Salary, so the reimbursement does not vanish.
- The 2023-24 meal allowances ($28, $44, $84) add up to $156.
  `NbaCba.ArticleIII.PlayerExpenses.initialMealAllowancesAddUpToDaily`.
- Cross-references checked with `grep -n` and found to say what is claimed:
  - Art. VII §1(a)(7)(i)-(ii) (TV Expert).
  - Art. VII §1(a)(13) (equity transactions).
  - Art. VII §10(a) (Accountants).
  - Art. VII §12(b)(1) (Additional Benefit Amount reduction).
  - Art. XXII §§11-13 (Fitness-to-Play, player care survey, Wearables).
  - Art. XXIX §5(b) (PA Third Two-Way Option).
  - Art. XXXIII (Anti-Drug Program).
  - Internal: §1(j) to §9, §3(e) to §9(b)(12), §4(b)(5) to §4(d)(1),
    §5(d)(3) to §5(g), and §6(m) to §§1(i), 2(g), 3(e), 4(e).

## Considered and dropped

- §9(f) says that only the Benefit Exclusion Amount and the Two-Way Salary
  Exclusion Amount stay out of Benefits. §5(c) also excludes the NBA's and the
  Players Association's independent financial education costs. §9(f) is an
  "avoidance of doubt" clause, and §5(c) is specific, so the specific rule
  governs, and no realistic amount changes.
- §9(d)(1)-(2) leave out a former player who was never on an Active List or
  Inactive List during a Regular Season. Such a player is not in the Current
  Retiree Group, so the exclusion treats him like the Current Player Group.
  No amount changes.
- §7(a)(4) defines the Adjusted Gross Amount in terms of itself ("less the
  amount of EHT on such adjusted gross amount"). The equation has one exact
  solution, Gross Amount divided by (1 + EHT rate).
  `NbaCba.ArticleIV.CanadianResidents.computeAdjustedGrossAmount`.

## Editorial notes

- §7(a)(3)(iii) uses "Canadian Tax Resident", a term that the CBA never
  defines. §1(g)(1) defines "Canadian Resident", and §7 uses that term
  everywhere else.
- Art. V §2(a) reimburses "net out-of-pocket expenses", and §2(b) reimburses
  "out-of-pocket expenses" without "net".

## Coverage

Article III:

- §1(a) Moving Expenses: partially formalized. The automobile limit is
  `computeMaxReimbursableAutomobiles`. The consultation, estimate, and 10-day
  response steps are procedural.
- §1(b) Hotel Accommodations: formalized (`maxHotelDays`).
- §1(c) Housing Costs Reimbursement: formalized
  (`computeMonthlyHousingReimbursement`, `monthlyHousingReimbursementIsCapped`).
- §1(d) Proof of Expenses: not formalized. It sets procedure only.
- §1(e) Player Obligation to Minimize Potential Liability: not formalized. It
  is a best-efforts duty.
- §2 Meal Expense Allowance: formalized (`adjustDailyMealAllowance`,
  `computeMealAllowance`, `isMealPaid`, both partial-day readings). The
  75-mile "home city" rule is not formalized, because it needs geography.

Article IV:

- §1 Player Pension Benefits: partially formalized. `Pension.lean` covers the
  Monthly Benefit, the retirement ages, the New Monthly Benefit, the §1(d)(1)-(2)
  caps, and the §1(b) Two-Way test. §1(a)(2)(iii), §1(c), §1(d)(3), and §1(e)-(j)
  are not formalized. They cover benefit timing, the Pre-1965 plan terms,
  deductibility, administration, funding, Toronto, and tax status, and they
  defer to plan documents and the Code.
- §2 Player 401(k) Benefits: not formalized. Its amounts are set by the
  401(k) Plan and the Code, and the rest is procedure and deadlines.
- §3 Player Health and Welfare Benefits: partially formalized. The Tuition
  Reimbursement Benefit of §3(a)(6) is in `HealthAndWelfare.lean`, and §3(a)(7)
  reuses `Pension.isTwoWayPlayerCreditedForSeason`. The insurance policies,
  retiree medical terms, and termination rules are not formalized; they have
  no formula.
- §4 Post-Career Income Plan: partially formalized. `PostCareerIncome.lean`
  covers the Additional Benefit Amount, the Allocated Share, the exclusive-use
  clause, and the Art. VII §12(b)(1) interaction. The tax and termination
  triggers of §4(b)(2)-(5), §4(c), and the Equity Proceeds Funding Pool of
  §4(d)(4) are not formalized. They depend on tax law or on a future agreement.
- §5 Labor-Management Cooperation and Education Trust: partially formalized.
  The §5(d)(1)-(4) funding caps are `computeProgramCap`. The rest is trust
  administration.
- §6 Additional Player Benefits: partially formalized. `AdditionalBenefits.lean`
  covers §6(b), §6(c), and §6(d). §6(h) was checked against Art. I §1(kk)
  (see "Checked and consistent"). The other items list costs without a
  formula.
- §7 Canadian Residents: partially formalized. `CanadianResidents.lean`
  covers the §7(a)(4) Adjusted Gross Amount. The Gross Amount components and
  the currency conversion depend on plan amounts and exchange rates.
- §8 Projected Benefits: formalized (`computeProjectedAmount`,
  `computeProjectedAdditionalBenefitAmount`). The §8(b) minimum-salary rule is
  a copy of the prior Season's figure and is not modeled separately.
- §9 Benefit Exclusion Amount: partially formalized. `BenefitAccounting.lean`
  covers the scaled amounts of §9(b)(6), §9(b)(10), and §9(c), the Allocation
  Percentage of §9(b)(3), and the groups of §9(d)(1)-(2). The actuarial and
  premium-based components (§9(b)(1)-(2), (4)-(5), (7)-(9), (11)-(13)), the
  §9(d)(3) clawback, and the §9(e) cap need actuarial or insurer data.

Article V:

- §1 Salary: not formalized. The amount is left to negotiation.
- §2 Travel Expenses: formalized (`isTravelReimbursable`).
