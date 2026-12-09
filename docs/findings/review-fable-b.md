# Independent review B of four findings files

This file reviews every finding in the following files:

- `docs/findings/salary-determination.md`
- `docs/findings/rookie-scale.md`
- `docs/findings/restricted-free-agency.md`
- `docs/findings/cross-checks.md`

The review checked each quote against `docs/nba_cba.md`, searched the rest of
the CBA for a resolving clause, and read the cited Lean theorem. Quotes that a
typo claim depends on were also checked against `nba_cba.pdf`. The review did
not read `verification.md` or any other review file.

Line numbers refer to `docs/nba_cba.md`.

## Summary

| File | Findings | CONFIRMED | PLAUSIBLE | REFUTED |
| --- | --- | --- | --- | --- |
| `salary-determination.md` | 11 | 5 | 6 | 0 |
| `rookie-scale.md` | 8 | 5 | 3 | 0 |
| `restricted-free-agency.md` | 12 | 3 | 6 | 3 |
| `cross-checks.md` | 3 | 1 | 2 | 0 |
| Total | 34 | 14 | 17 | 3 |

Severity of the 31 findings that are not refuted:

| Severity | CONFIRMED | PLAUSIBLE |
| --- | --- | --- |
| substantive | 1 | 5 |
| editorial | 7 | 7 |
| theoretical | 6 | 5 |

General observations:

- Every quote and section number that the review checked matches the CBA
  text. No finding rests on a misquote.
- Many Lean theorems encode the claimed reading as a definition and then
  evaluate it with `decide`. Such a theorem shows that the reading has the
  stated consequence. It does not show that the CBA text has that reading.
  Examples: `canExtendAcceptance`, `findPhysicalRule`, `canReassert`,
  `limitsCitedIn5dii`, and `isRescissionProvisionLiteral`.
- No cited module contains `sorry`, `axiom`, or `native_decide`.

## salary-determination.md

### SAL-1. No signing bonus allocation when only post-ETO years are protected

- Verdict: CONFIRMED
- Severity: theoretical
- Justification: The proviso in Art. VII §3(b)(2) limits the proportional
  rule to pre-ETO years, but the fallback tests "none of the Base Compensation
  provided for by a Player Contract" (lines 7618-7635). The parallel rules in
  §3(b)(3)(ii)(A) and §3(b)(3)(iii) scope both halves alike (lines 7660-7671,
  7705-7716). The finding's example is not a lawful Contract: Art. XII §2(b)
  allows an ETO "no earlier than the end of the fourth Season" (line 12484).
  The gap survives with a five-Season Contract that protects only the fifth
  Season, which no Team would sign.

### SAL-2. "In equal parts" versus "in proportion" for Extension signing bonuses

- Verdict: CONFIRMED
- Severity: editorial
- Justification: §3(b)(3)(i) says both "in equal parts" and "in proportion
  to the percentage ... protected" (lines 7638-7643, confirmed on PDF page
  225). The two instructions disagree whenever protection differs between
  extended years, which is realistic. Every sibling rule (§3(b)(2),
  §3(b)(3)(ii)(A), §3(b)(3)(iii)) says only "in proportion", so the intended
  meaning is proportional and "in equal parts" is surplus. The third reading
  in the finding, which leaves part of the bonus unallocated, is strained.

### SAL-3. No rounding rule for signing bonus allocations

- Verdict: CONFIRMED
- Severity: editorial
- Justification: The CBA states rounding rules only for Two-Way days, meal
  allowances, games, Days Off, and discount bids (lines 2321, 2874, 4451,
  13705, 14328), and none for §3(b). The effect is a few dollars. The
  one-dollar loss in the Lean theorem comes from the model's own choice to
  round every share down; nothing in the CBA requires whole-dollar shares.

### SAL-4. The loan example does not repay in equal annual amounts

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: The arithmetic is right: $1.6 million over five protected
  years is $320,000 a year, and the first Season has $0 left (lines
  7819-7840). The reduction formula exists for exactly this case. It lowers
  the loan until the later years each bear the maximum annual amount
  ($400,000 times four). So "equal annual amounts" is loose wording for a
  mid-Season loan, not an impossible schedule. The claim that the wording
  "invites a forgiveness" is overstated.

### SAL-5. Team-performance bonuses after a trade

- Verdict: PLAUSIBLE
- Severity: substantive
- Justification: §3(d)(1) says "the Team's or player's performance" with no
  rule for a traded player (lines 7851-7857), and no other clause addresses
  the case. "The Team" most naturally means the Team that holds the Contract,
  so the former-Team reading is the weaker one. The silence about
  reclassification on a mid-year trade is real, and the classification
  changes Salary for trade matching.

### TS-1. When is "the Minimum Player Salary applicable to such player"?

- Verdict: PLAUSIBLE
- Severity: substantive
- Justification: §4(d)(4) gives the threshold no date (lines 8268-8273). The
  same sentence says "was equal to or less than" for the threshold and
  "then-current" for the resulting amount. That contrast points to the
  minimum that applied to the prior Salary. The current-minimum reading is
  possible but weak. The example, a player paid slightly above the minimum,
  is realistic, so the choice would move a cap hold by a large amount.

### TS-2. Free Agent Amount after a Season unsigned

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: §4(d) keeps the hold until signing or renunciation, and
  §4(d)(8) does not say which Season is "the prior Season" in a later Salary
  Cap Year (lines 8239-8242, 8291-8295). Multi-year holds are realistic. The
  zero-Salary reading is strained, because §4(d)(8) ties the amount to "the
  Player Contract in effect when the player finished the prior Season", which
  presupposes the last Season under Contract. The wording is loose; the
  intended meaning is clear.

### TS-3. Disclosed agreements and Free Agent Amounts overlap

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: §4(a)(1)(iv) does not say that the Free Agent Amount leaves
  Team Salary when a larger agreed Salary enters (lines 8183-8190). The
  exception itself compares the two figures, which shows that they are
  alternatives and that the intended rule is the greater of the two. No
  lawyer would add both. The new-Team reading fails for the same reason: "a
  player's Free Agent Amount" is a figure of the Prior Team's Team Salary
  (line 8241).

### TS-4. Apron Team Salary may count a Qualifying Offer twice

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: §2(e)(1)(iv) subtracts "any Free Agent Amounts as described
  in Section 4(a)(2)" (lines 7117-7118). §4(a)(2)(ii) includes the greater of
  three figures, and only one of them is the defined Free Agent Amount (lines
  8195-8207). The wording mismatch is real. The phrase "as described in
  Section 4(a)(2)" and the design of §2(e)(1)(iv)-(v) (remove the hold, then
  add the offer) support the reading that subtracts whatever §4(a)(2)
  included. The double-count reading is weak.

### TS-5. A First Round Pick's hold can return before it leaves

- Verdict: CONFIRMED
- Severity: theoretical
- Justification: §4(e)(2) starts the exclusion on the later of the signing
  date and the first day of the Regular Season, and ends it on the earlier of
  the following July 1 and the date the non-NBA contract ends (lines
  8299-8308). A contract that is signed and ended before the Regular Season
  gives an end before the start, and the text states no result. The case
  needs an unusual sequence. The sensible result is no exclusion.

### TS-6. Rescission cross-references "this Section 6(g)"

- Verdict: CONFIRMED
- Severity: editorial
- Justification: Art. VII §4(g)(1) says "pursuant to this Section 6(g)"
  (lines 8384-8385, confirmed in the PDF). Section 6(g) is the Mid-Level
  Salary Exception for Room Teams (line 8985). The word "this" and the
  subject matter show that Section 4(g) is meant. No arbitrator would deny
  rescission to Veteran Free Agents, so the literal consequence in the
  finding is overstated.

## rookie-scale.md

### RS-1. A §2(b) Contract is a Rookie Scale Contract, but it breaks §1

- Verdict: CONFIRMED
- Severity: editorial
- Justification: Art. I §1(jjj) covers a Contract entered into "in
  accordance with Article VIII, Section 1 or 2" (lines 787-789, confirmed on
  PDF page 33). A §2(b) Contract has at least three Seasons and more than
  120% of scale (lines 10924-10935), which §1(a) and §1(c)(i) forbid for
  "each Rookie Scale Contract" (lines 10792-10794, 10877-10879). §2 itself
  contrasts "(a) a Rookie Scale Contract" with "(b) ... a Contract", and its
  heading says "Rookie Contracts". So the definition is over-inclusive, and
  the intended meaning is that a §2(b) Contract is not a Rookie Scale
  Contract. "Contradiction" overstates the problem, but the definition is
  wrong as written. §2(b) signings are realistic.

### RS-2. A forfeiture removes the 15th pick's amounts from every later scale

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: The literal chain exists: §1(b)(ii)(A) adjusts "the Rookie
  Salary Scale" of one Salary Cap Year, and Art. I §1(iii)(ii) derives the
  next year from "the preceding Salary Cap Year's Rookie Salary Scale" (lines
  10834-10839, 777-781). The reading is strained. §1(b)(ii)(B) applies the
  adjusted scale only to "players selected in such Draft" (lines 10857-10860),
  and (A) itself keeps referring to the amounts "absent any forfeiture". Both
  show that the unadjusted amounts survive.

### RS-3. The removal order past three forfeited picks is undefined

- Verdict: CONFIRMED
- Severity: theoretical
- Justification: "In accordance with the foregoing procedure" (lines
  10853-10856) extends a three-step pattern (15, then 16, then 14) that
  supports both 17 and 13 as the fourth removal. Alternation that starts on
  the following side (17) is the more natural continuation. Four forfeited
  first round picks in one Draft is unrealistic.

### RS-4. Exhibit B has no Rookie Scale Amount for the fourth Season

- Verdict: CONFIRMED
- Severity: editorial
- Justification: Exhibit B lists dollar amounts for three years and a
  percentage for the fourth (line 21542 onward). Art. VIII §1(d) and Art. XI
  §1(e)(ii)(A)-(B) and §1(e)(iv) nevertheless use a "Rookie Scale Amount"
  for the fourth year (lines 10915-10920, 11591-11594). The derived amount
  (third year raised by the fourth-year percentage) is the only reading that
  fits "Fourth Year Salary ... deemed to equal 120% of the Rookie Scale
  Amount". The lower Qualifying Offer in the finding needs the third-year
  reading, which is not credible.

### RS-5. The Exhibit B heading says thousands, but the table prints dollars

- Verdict: CONFIRMED
- Severity: editorial
- Justification: The heading "($000'S)" and whole-dollar figures such as
  "9,212,600" appear in both the Markdown (line 21542) and PDF page B-1.
  Only the whole-dollar reading is sane.

### RS-6. Exhibit B has no amounts past the 30th pick

- Verdict: CONFIRMED
- Severity: theoretical
- Justification: Art. X §3(a) gives each round "the same number of
  selections as there will be Teams" (lines 11074-11076), and Art. XL §1
  allows expansion during the term (lines 19830-19838). Exhibit B stops at
  pick 30. The gap needs an expansion, which would come with its own
  bargained terms.

### RS-7. The daily reduction has no day count or rounding rule

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: No rounding rule exists for §1(b)(i), which is true and
  worth about $30 in the example. The day-count claim is weaker: "beginning
  on January 10 ... shall be reduced daily" (lines 10821-10829) makes
  January 10 a day of reduction. What the text leaves open is whether the
  signing day itself counts. "Confidence: high" is too strong for an issue
  of one day's amount in a rare signing. The 174-day Regular Season is
  UNVERIFIABLE-FROM-TEXT.

### RS-8. A late signing can leave no Salary that meets both the ceiling and §6(a)

- Verdict: PLAUSIBLE
- Severity: theoretical
- Justification: The arithmetic holds against the Exhibit C amount of
  $1,017,781 (line 21590). The conflict needs two things: a First Round Pick
  who signs on the last days of a Regular Season, and the literal reading of
  Art. II §6(a) (lines 1639-1643) that ignores the proration in Art. I
  §1(kk)(ii) (lines 669-674). That reading of §6(a) would also bar every
  prorated mid-Season multi-Season minimum Contract. The finding states this
  dependency itself.

## restricted-free-agency.md

### 1. A three-part amount is compared with a single amount

- Verdict: CONFIRMED
- Severity: substantive
- Justification: Art. XI §1(e)(iv) defines the "Prior Salary Qualifying
  Offer Amount" as three components taken "respectively" and then asks
  whether one dollar figure "is greater than" it (lines 11684-11702).
  §1(e)(ii)(B) takes "the lesser of" three components and one figure (lines
  11599-11612). No clause says how to compare. The sum of the three is the
  most natural measure, but the text does not say so. The result changes
  only for a near-minimum Contract that carries bonuses, which is narrow but
  realistic. The $1,637,966 minimum is the Exhibit C baseline (line 21591).

### 2. The "Rookie Scale Amount" of the ninth player is undefined, and the Starter Criteria can lower an offer

- Verdict: PLAUSIBLE
- Severity: editorial
- Justification: The undefined reference is the same gap as RS-4 and is
  real (lines 11591-11594). The headline consequence is not. The sentence
  deems the "Fourth Year Salary" of the ninth player, so the first-year and
  third-year readings are not credible. Under the derived fourth-year
  reading, the ninth player's offer ($10,325,014) exceeds the tenth pick's
  highest own offer ($9,862,986). Both figures reproduce from Exhibit B.

### 3. The §4(b) exclusion of First Round Picks has no time limit

- Verdict: PLAUSIBLE
- Severity: substantive
- Justification: The parenthetical in §4(b) has no temporal limit (lines
  11821-11824), and "First Round Pick" is a permanent status (line 625). The
  literal text therefore excludes such a player after a later Contract too,
  and the case (a declined third-year Option, then a one-Season Contract) is
  realistic. The text is arguably clear, not ambiguous. Whether the permanent
  exclusion is a defect depends on intent, which the text does not reveal.
  The parenthetical may only have been meant to coordinate with the last
  sentence of §4(a)(i) (lines 11782-11787).

### 4. A reasserted Qualifying Offer keeps amounts that the amount rules recompute

- Verdict: PLAUSIBLE
- Severity: theoretical
- Justification: §5(a) is the specific rule and says "the same terms,
  including the amount" (lines 11906-11909), so it governs over the general
  amount rules of §1(e). No contradiction results. A residual clash with the
  minimum salary rules is real for a reasserted offer at the old minimum.
  It needs a player who sits out a whole Season on a minimum-level Qualifying
  Offer.

### 5. Extensions of the acceptance date must all happen before October 1

- Verdict: REFUTED
- Severity: not applicable
- Justification: "Prior to October 1" conditions the bar on accepting after
  October 1 (lines 11846-11849). One extension made before October 1 lifts
  that bar. Nothing conditions a later extension, and the text adds that
  "there shall be no limit on the number of times" and caps the date at
  March 1 (lines 11855-11860). The finding's reading makes the March 1 cap
  and the "no limit" sentence nearly pointless. The Lean function
  `canExtendAcceptance` hard-codes the contested reading.

### 6. §5(l)(ii) withdraws and relinquishes outside the rules it cites

- Verdict: REFUTED
- Severity: not applicable
- Justification: §5(l)(ii) says "deemed withdrawn pursuant to Section
  4(c)(i)" and "deemed relinquished pursuant to Section 5(o)" (lines
  12262-12268). A deeming clause exists to apply a rule's consequences when
  the rule's own conditions are not met. No "notwithstanding" is needed.
  The open question in the finding is also answered: §5(o) deems the player
  renounced whenever the right is relinquished (lines 12296-12299).

### 7. The tender window misbehaves when the NBA Finals end after June 29

- Verdict: PLAUSIBLE
- Severity: theoretical
- Justification: The literal effect follows from §4(a)(i), §4(b), and Art. I
  §1(ooo) (lines 11773-11776, 11826-11828, 812-814). Finals that end after
  June 29 break the whole Salary Cap Year calendar, not only this window, and
  need bargained changes in any case. The statement about the 2019-20 Season
  is UNVERIFIABLE-FROM-TEXT.

### 8. At 12:00 p.m. on July 6, §5(i) shortens the matching period

- Verdict: CONFIRMED
- Severity: theoretical
- Justification: The Moratorium Period runs "through 12:00 p.m." on July 6
  (lines 682-685), and §5(g)(ii) starts "on or after 12:00 p.m." (lines
  12054-12057). At that single minute §5(i) gives July 7 and §5(g)(ii) gives
  July 8 (lines 12075-12079). The overlap is exact and trivial. The side
  remark about Art. II §15 is fair: §15 lists no exception for a First
  Refusal Exercise Notice (lines 2767-2805), but §5(i) removes any need to
  exercise during the Moratorium Period.

### 9. Offer Sheets to players with zero or three Years of Service can be unmatchable

- Verdict: PLAUSIBLE
- Severity: substantive
- Justification: §5(d) covers only "one (1) or two (2) Years of Service"
  (lines 11957-11958), and §4(b) reaches players with three or fewer (lines
  11821-11824). A three-year Early Qualifying Veteran Free Agent can receive
  an Offer Sheet above the Early Qualifying exception (lines 8750-8768). This
  result is a limit of the rule's scope, not a drafting error: most
  three-year players are Qualifying Veteran Free Agents. The zero-year
  Two-Way case is possible under Art. I §1(iiii) (lines 919-923) but needs a
  maximum offer to a Two-Way player. All dollar amounts are illustrative and
  UNVERIFIABLE-FROM-TEXT.

### 10. The §5(d)(ii) salary jump conflicts with the raise rules it invokes

- Verdict: CONFIRMED
- Severity: editorial
- Justification: Two cross-references are wrong, and the claimed
  contradictions are not real:
  - CONFIRMED: §5(d)(ii) cites "Article VII, Section 5(b)(1)" (lines
    11971-11972, confirmed on PDF page 347). That provision caps Unlikely
    Bonuses (lines 8648-8662). The raise rule is §5(a)(1) (lines 8555-8569).
  - CONFIRMED: Art. VII §6(e)(5) overrides "Section 6(e)(3)", the Room
    Mid-Level bar, although the raise rule that needs an override is §6(e)(4)
    (lines 8914-8927, confirmed on PDF page 261).
  - REFUTED: §5(d)(ii) is the specific exception to the raise sentence of
    §5(d)(i). It opens with "If an Offer Sheet provides ... pursuant to
    Section 5(d)(i)", so no "notwithstanding" is needed.
  - REFUTED: The grant in §6(e)(5) to "match the Offer Sheet" under "Article
    XI, Section 5(d)" covers §5(d)(ii) sheets, so matching is not blocked.
  - REFUTED: The 4.5% rate is a deliberate specific limit, not a defect.
  - The dollar schedule is illustrative and UNVERIFIABLE-FROM-TEXT.

### 11. A failed Offer Sheet blocks reassertion but leaves the player restricted

- Verdict: PLAUSIBLE
- Severity: theoretical
- Justification: §5(a) allows reassertion only if the player "does not sign
  an Offer Sheet with any Team by March 1" (lines 11902-11909). §5(n),
  §5(k)(ii)(1), and §5(l)(i) can leave a signer restricted and unsigned
  (lines 12283-12290, 12108-12113, 12251-12261). The literal gap exists. Each
  of those rules gives a reason to treat the sheet as never signed: "deemed
  invalid", "renewed Right of First Refusal", and "continue to possess such
  rights". The player must also stay unsigned through the Season.

### 12. §5(k) states no result for a player who passes the physical

- Verdict: REFUTED
- Severity: not applicable
- Justification: §5(k)(i) lets the Team make its notice conditional on a
  passed physical (lines 12087-12091), and §5(g) forms the Contract "subject
  to Section 5(k)" (lines 12057-12060). A satisfied condition leaves §5(g) to
  operate. That is the ordinary effect of a condition, not a gap. The Lean
  theorem only records that the model's own lookup table has no third row.

## cross-checks.md

### X-1. A First Apron below the Tax Level gives non-taxpayers taxpayer treatment

- Verdict: PLAUSIBLE
- Severity: theoretical
- Justification: The operative citations are correct: §6(f)(1) tests the
  First Apron Level (lines 8935-8941), row B applies the First Apron Level
  (lines 7226-7229), and §6(j)(3) removes the $250,000 allowance above it
  (lines 9105-9109). The exception names have no operative force, and they
  already diverge from tax status with ordered levels: a taxpayer under the
  First Apron may use the "Non-Taxpayer" exception. The inversion needs one
  contested reading of §2(a)(4)(iii) and a 17% jump in the 2023-24 formula
  Salary Cap, a year whose levels are already fixed. The dollar levels are
  hypothetical and UNVERIFIABLE-FROM-TEXT.

### X-2. Inverted aprons make the Taxpayer Mid-Level Exception unusable

- Verdict: CONFIRMED
- Severity: theoretical
- Justification: The logic is sound. §6(f)(1) needs Apron Team Salary above
  the First Apron Level (lines 8939-8941), and row K caps the same Team at
  the Second Apron Level (lines 7289-7293). §2(a)(4)(iii) sets the two 2023-24
  add-ons at $6.716 million times a cap ratio and $17.5 million (lines
  6568-6590), so the order fails only if the 2023-24 Salary Cap is about 4.21
  times the 2022-23 Salary Cap. The finding states this itself.

### X-3. Which Salary Cap an Expansion Team's cap-share amounts use

- Verdict: PLAUSIBLE
- Severity: substantive
- Justification: §2(g) says an Expansion Team "shall have a Salary Cap" of
  66-2/3% or 80% (lines 7509-7524), and no clause says which figure drives
  Art. II §7(a) (lines 1718-1726) or the §6 exception amounts. The league-cap
  reading is the stronger one: §2(g) gives the reduced figure its own name
  ("First Year Expansion Team Salary Cap") and describes the other figure as
  "the Salary Cap calculated pursuant to Section 2(a)". The text still does
  not close the question, and the answer would change real offers if the
  league expands. The $140 million Salary Cap is illustrative.
