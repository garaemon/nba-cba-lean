# Findings: determination of Salary and Team Salary

This file covers the following areas:

- Art. VII §3: how a player's Salary for a Salary Cap Year is determined.
- Art. VII §4: how Team Salary is determined.
- Art. VII §2(e)(1), where Apron Team Salary adjusts the §4 components.

The Lean modules are the following:

- `NbaCba/ArticleVII/Salary.lean`
- `NbaCba/ArticleVII/TeamSalary.lean`

All dollar figures in the examples are hypothetical.

## SAL-1. No signing bonus allocation when only post-ETO years are protected

Kind: gap. Confidence: high.

> Any signing bonus contained in a Player Contract shall be allocated over the
> number of Salary Cap Years [...] covered by such Contract in proportion to
> the percentage of Base Compensation in each such Salary Cap Year that, at the
> time of allocation, is protected for lack of skill; provided, however, that
> if the Player Contract provides for an ETO, the foregoing allocation shall be
> performed only over Salary Cap Years that precede the Effective Season of
> such ETO. In the event that, at the time of allocation, none of the Base
> Compensation provided for by a Player Contract [...] is protected for lack
> of skill, then the entire amount of the signing bonus shall be allocated to
> the first Salary Cap Year of the Contract [...]. (Art. VII §3(b)(2))

The proportional rule runs over the years before the ETO's Effective Season.
The fallback tests the whole Contract. Take a three-year Contract with an ETO
effective in year 3, where years 1 and 2 are unprotected and year 3 is fully
protected:

- The proportional rule has only zero weights, so it allocates nothing.
- The fallback does not apply, because year 3 is protected.

Lean: `NbaCba.ArticleVII.Salary.signingBonusHasNoAllocationWhenOnlyPostEtoYearsAreProtected`

Why it matters: the signing bonus is part of Salary, so its allocation sets
Team Salary and the tax. §3(b)(3)(ii)(A) and §3(b)(3)(iii) scope their
fallbacks to the same years as their proportional rules; §3(b)(2) does not.

## SAL-2. "In equal parts" versus "in proportion" for Extension signing bonuses

Kind: ambiguity. Confidence: medium.

> [...] such signing bonus [...] shall be allocated, in equal parts, over the
> number of Salary Cap Years covered by the extended term in proportion to the
> percentage of Base Compensation in each such Salary Cap Year that, at the
> time of allocation, is protected for lack of skill. (Art. VII §3(b)(3)(i))

The sentence supports three readings when protection differs between years.
For a $3 million bonus over a fully protected and a half protected year:

- Equal parts: $1.5 million and $1.5 million.
- Proportional to protection: $2 million and $1 million.
- Equal parts scaled by protection: $1.5 million and $0.75 million. This
  reading leaves $0.75 million unallocated.

§3(b)(3)(ii) imports this rule for Teams below the Cap, so the ambiguity
spreads there too.

Lean: `NbaCba.ArticleVII.Salary.extensionBonusReadingsDiffer`

Why it matters: the readings move Salary between Salary Cap Years, which
changes Team Salary, Room, and tax in each year.

## SAL-3. No rounding rule for signing bonus allocations

Kind: gap. Confidence: low.

> [...] shall be allocated over the number of Salary Cap Years [...] in
> proportion to the percentage of Base Compensation [...]. (Art. VII §3(b)(2))

The CBA states no rounding rule. Whole-dollar shares of a $1,000,000 bonus
over three equally protected years sum to $999,999 when rounded down. The same
gap affects §3(a)(2)(iii) ("attributed in equal shares") and §4(a)(2)
(percentages of prior Salary).

Lean: `NbaCba.ArticleVII.Salary.proportionalSharesLoseRoundingRemainder`

Why it matters: the amounts are small, but §3(b)(3)(ii)(C) and
§3(b)(3)(iv)(B) tie installment payments to the allocated amounts, so the
installments may not sum to the bonus.

## SAL-4. The loan example does not repay in equal annual amounts

Kind: inconsistency. Confidence: medium.

> All loans must be repaid through deductions from the player's remaining
> Current Base Compensation over the years of the Contract that [...] provide
> for Base Compensation that is fully protected [...] in equal annual amounts
> [...]. (For example, if a Player has $2 million in Current Base Compensation
> (fully protected for lack of skill) in the first Season of a five-year
> Contract, and a loan is made during that Season at a time when the Player
> has already received his Current Base Compensation for that Season, the loan
> may not exceed $1.6 million.) (Art. VII §3(c)(2))

The reduction formula reproduces the $1.6 million. But a $1.6 million loan
repaid in equal amounts over the five protected years needs $320,000 from
the current Season, where $0 remains. The example works only if repayment
runs over the four later years, which the rule does not say.

Lean: `NbaCba.ArticleVII.Salary.loanExampleInstallmentIsNotDeductible`

Why it matters: the repayment schedule fixes the imputed interest in Salary
under §3(c)(1), and an impossible schedule invites a forgiveness, which
§3(c)(4) treats as a Renegotiation.

## SAL-5. Team-performance bonuses after a trade

Kind: ambiguity. Confidence: low.

> [...] any Performance Bonus [...] shall be included in Salary only if such
> Performance Bonus would be earned if the Team's or player's performance were
> identical to the performance in the immediately preceding Salary Cap Year.
> (Art. VII §3(d)(1))

For a player traded in the prior Salary Cap Year, "the Team's performance" can
mean the record of the Team that now holds the Contract or the record of the
Team he played for. A 50-win bonus is Likely under a 55-win acquiring Team and
Unlikely under a 30-win former Team. The text also does not say whether a
bonus reclassifies when the Contract is traded within a Salary Cap Year.

Lean: `NbaCba.ArticleVII.Salary.tradedPlayerBonusClassificationDependsOnReading`

Why it matters: Likely Bonuses count in Salary and Unlikely Bonuses do not,
and trade salary matching and the aprons depend on Salary.

## TS-1. When is "the Minimum Player Salary applicable to such player"?

Kind: ambiguity. Confidence: medium.

> Notwithstanding Sections 4(d)(1)-(3) above, if the player's prior Salary
> was equal to or less than the Minimum Player Salary applicable to such
> player, he will be included at the portion of the then-current Minimum
> Annual Salary [...]. (Art. VII §4(d)(4))

The threshold has no time. The prior Season's minimum and the then-current
minimum differ, because the minimum grows with Years of Service and the Salary
Cap. A Qualifying Veteran Free Agent paid $2.0 million is above a $1.9 million
prior minimum but below a $2.1 million current minimum:

- Prior-minimum reading: 190% of prior Salary, $3.8 million.
- Current-minimum reading: the minimum, $2.1 million.

Lean: `NbaCba.ArticleVII.TeamSalary.minimumThresholdTimingChangesFreeAgentAmount`

Why it matters: the hold almost doubles, which decides whether a Team has Room.

## TS-2. Free Agent Amount after a Season unsigned

Kind: gap. Confidence: medium.

> [...] until a Team's Veteran Free Agent re-signs with his Team, signs with
> another NBA Team, or is renounced, he will be included in his Prior Team's
> Team Salary at one of the following amounts [...]. (Art. VII §4(d))

> For purposes of this Section 4(d) only, a player's "prior Salary" means his
> Regular Salary for the prior Season plus any signing bonus allocation and the
> amount of any Incentive Compensation actually earned for such Season under
> the Player Contract in effect when the player finished the prior Season.
> (Art. VII §4(d)(8))

The hold lasts until signing or renunciation, possibly for several Salary Cap
Years. A player who stays unsigned for a whole Season has no Regular Salary
for "the prior Season" and no Contract "in effect". Read literally, his prior
Salary is zero, so §4(d)(4) cuts a $45 million hold for a $30 million player
to the minimum. The other reading keeps the last Season under Contract, but the
text does not say so.

Lean: `NbaCba.ArticleVII.TeamSalary.unsignedSeasonCollapsesFreeAgentAmount`

Why it matters: a Team could keep Bird rights at a minimum hold by waiting a
Season instead of renouncing.

## TS-3. Disclosed agreements and Free Agent Amounts overlap

Kind: ambiguity. Confidence: medium.

> Salaries anticipated to be included in Team Salary based upon any agreement
> disclosed to the NBA pursuant to Article II, Section 13(a)(i) [...], except
> to the extent that any such Salary is less than a player's Free Agent Amount
> (as defined in Section 4(d) below). (Art. VII §4(a)(1)(iv))

The clause says nothing about removing the Free Agent Amount, and §4(d) keeps
that amount until the player "re-signs". An agreement is not a signing. Two
problems follow:

- Prior Team: a $20 million agreed re-signing over a $15 million hold counts
  $35 million.
- New Team: an agreed $5 million Salary for a player whose Prior Team hold is
  $10 million is "less than a player's Free Agent Amount", so the new Team
  includes nothing. The Free Agent Amount is the Prior Team's figure and has
  no clear role in the new Team's Team Salary.

The model reads "except to the extent" as excluding the whole Salary. A
partial reading changes the amounts but not the overlap.

Lean:

- `NbaCba.ArticleVII.TeamSalary.agreedReSigningIsCountedTwice`
- `NbaCba.ArticleVII.TeamSalary.cheapAgreementWithNewTeamIsExcluded`

Why it matters: Team Salary between agreement and signing decides Room and
apron status for transactions made in the Moratorium Period.

## TS-4. Apron Team Salary may count a Qualifying Offer twice

Kind: ambiguity. Confidence: medium.

> With respect to each Veteran Free Agent who last played for a Team who is a
> Restricted Free Agent, the greater of (A) the Free Agent Amount [...], (B)
> the Salary called for in any outstanding Qualifying Offer [...], or (C) the
> Salary called for in any First Refusal Exercise Notice [...].
> (Art. VII §4(a)(2)(ii))

> (iv) minus any Free Agent Amounts as described in Section 4(a)(2) below;
> (v) plus, with respect to any Restricted Free Agent, the greater of (A) the
> Salary plus Unlikely Bonuses called for in any outstanding Qualifying Offer
> [...], or (B) the Salary plus Unlikely Bonuses called for in any First
> Refusal Exercise Notice [...]. (Art. VII §2(e)(1))

"Free Agent Amount" is a defined term in §4(d). If §2(e)(1)(iv) subtracts that
defined amount, a Restricted Free Agent with a $5 million hold and an
$8 million Qualifying Offer counts $8M - $5M + $8M = $11 million. If it
subtracts whatever §4(a)(2) included, he counts $8 million.

Lean: `NbaCba.ArticleVII.TeamSalary.apronCountsQualifyingOfferTwiceUnderDefinedTermReading`

Why it matters: the apron hard caps and Transaction Restrictions Table turn
on Apron Team Salary, so $3 million of phantom salary can block a trade.

## TS-5. A First Round Pick's hold can return before it leaves

Kind: gap. Confidence: medium.

> [...] the player's applicable Rookie Scale Cap Hold Amount shall be excluded
> from the Team Salary [...] beginning on the date he signs such non-NBA
> contract or the first day of the Regular Season, whichever is later, and
> shall be included again [...] on the following July 1 or the date the
> player's contract ends [...], whichever is earlier [...].
> (Art. VII §4(e)(2))

A non-NBA contract that is signed and ends before the Regular Season gives a
return date before the exclusion date. The text does not say whether the hold
is then excluded from the first day of the Regular Season with no later
return, or never excluded.

Lean: `NbaCba.ArticleVII.TeamSalary.capHoldReturnsBeforeItIsExcluded`

Why it matters: under the literal order of events, the hold leaves Team Salary
when the Regular Season starts and nothing brings it back until July 1.

## TS-6. Rescission cross-references "this Section 6(g)"

Kind: inconsistency. Confidence: high.

> Notwithstanding the foregoing, in the event a Team renounces one or more
> players pursuant to this Section 6(g) (or, with respect to a First Round
> Pick, pursuant to Article X, Section 4(g)) in order to create Room for an
> Offer Sheet [...]. (Art. VII §4(g)(1))

The sentence sits in Section 4(g), which governs renunciation. Section 6(g)
is the Mid-Level Salary Exception for Room Teams, which has no renunciation
procedure. Read literally, no Veteran Free Agent renounced under §4(g) can be
"unrenounced"; only First Round Picks can. The intended reference is almost
certainly Section 4(g).

Lean: `NbaCba.ArticleVII.TeamSalary.section4gRenunciationIsNotRescindableLiterally`

Why it matters: the rescission right protects a Team whose Offer Sheet is
matched. A literal reading removes it for Veteran Free Agents.

## Checked without a finding

- Art. VII §3(a)(2)(i)-(iii), (vi): the First Zero Year is at least the fourth
  Contract year, so "the second Salary Cap Year prior to the First Zero Year"
  always exists (`secondYearBeforeFirstZeroYearExists`). §3(a)(2)(i) defers to
  (ii)-(iii), and (iv) overrides (i), so the age 35-36 rules do not conflict.
- Art. VII §3(b)(3)(i)-(ii): Teams at or over the Cap and Teams below it
  partition all Teams, and bonuses paid before or on or after the extended
  term's first day partition the timing. The two §3(b)(3)(ii)(C) installments
  sum to the allocation of §3(b)(3)(ii)(A), apart from rounding (SAL-3).
- Art. VII §3(f): the lesser of the Minimum Player Salary and its
  non-reimbursed portion is always the non-reimbursed portion, which matches
  §4(d)(4)-(5).
- Art. VII §4(d)(1): "equal to or greater than" and "less than" the Estimated
  Average Player Salary partition every prior Salary
  (`averageTestIsAPartition`).
- Art. VII §4(d)(1)(ii) and §4(d)(6) do not overlap: one applies after the
  fourth Season of a Rookie Scale Contract, the other after the second or
  third. Apart from the Qualifying and Early Qualifying overlap already in
  `free-agency.md`, every Veteran Free Agent gets exactly one of §4(d)(1)-(3),
  and §4(d)(7) overrides them for a Two-Way Player.
- Art. VII §4(f): the incomplete roster charge is defined for every roster
  size and is zero exactly at twelve or more counted players
  (`incompleteRosterChargeIsZeroIffTwelveOrMore`). Two-Way Players (§4(j)),
  Summer Contracts (§4(i)), and waived players are not counted, which matches
  their treatment in Team Salary.
- Art. VII §4(g)(1): the two bars on rescission cover a Team at, below, or
  above the Cap, and an unrenouncing that keeps Team Salary unchanged is never
  barred (`rescissionAtSameLevelIsNotBarred`).
- Art. VII §4(a)(1)(i): a waived player who re-signs with the same Team counts
  twice, once for the waived Contract and once for the new one. This is
  intended, because the Team pays both.
- Art. VII §4(c): the assignee includes the whole current-year Salary, and
  the assignor no longer counts the player, so a trade neither drops nor
  duplicates Salary.
- "Apron Team Salary" is defined only in §2(e)(1), as Team Salary plus and
  minus listed amounts. §3 and §4 use "Team Salary" throughout, apart from TS-4.
