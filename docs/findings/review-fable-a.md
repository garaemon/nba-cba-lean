# Independent review A of the first findings

This file reviews every finding in the following files:

- `docs/findings/free-agency.md`
- `docs/findings/salary-limits.md`
- `docs/findings/cap-levels.md`
- `docs/findings/exceptions-and-trades.md`

The review did not read `docs/findings/verification.md` or any other review.
Line numbers refer to `docs/nba_cba.md`. Three quotes were also checked against
`nba_cba.pdf` (PDF pages 216-217, 252, and 254).

The verdicts mean the following:

- CONFIRMED: the text has the defect.
- PLAUSIBLE: the claim is defensible, but the reading is strained or contested,
  or the finding overstates the consequences.
- REFUTED: the claim is wrong, or the text is not defective.

The severities mean the following:

- substantive: changes money, eligibility, or permission in a realistic case.
- editorial: a typo, a wrong cross-reference, or wording with an obvious
  intended meaning.
- theoretical: needs unrealistic inputs.

## Summary

| File                        | CONFIRMED | PLAUSIBLE | REFUTED | Total |
| --------------------------- | --------- | --------- | ------- | ----- |
| `free-agency.md`            | 1         | 2         | 3       | 6     |
| `salary-limits.md`          | 4         | 6         | 4       | 14    |
| `cap-levels.md`             | 4         | 5         | 2       | 11    |
| `exceptions-and-trades.md`  | 2         | 2         | 3       | 7     |
| Total                       | 11        | 15        | 12      | 38    |

The `cap-levels.md` row counts the "Editorial notes" section as one entry.

Severity of the 26 CONFIRMED and PLAUSIBLE entries:

| Severity    | CONFIRMED | PLAUSIBLE |
| ----------- | --------- | --------- |
| substantive | 4         | 3         |
| editorial   | 6         | 8         |
| theoretical | 1         | 4         |

Three points apply across the files:

- The CBA has no general rounding rule. A search for "round" finds only local
  rules (lines 2321, 2874, 2886-2891, 4451, 4467, 13705).
- Article XXXVIII (lines 19505-19560) has no interpretation rule that resolves
  any finding.
- Several findings cite published cap figures. These figures are outside the
  CBA text, and this review marks them UNVERIFIABLE-FROM-TEXT.

## free-agency.md

### 1. Qualifying and Early Qualifying Veteran Free Agents overlap

- Verdict: CONFIRMED.
- Severity: editorial.
- Justification: §1(t) (lines 599-606) has no "other than a Qualifying Veteran
  Free Agent" carve-out, and every career that meets §1(yy) (lines 714-722)
  also meets §1(t). Art. VII §4(d) (lines 8233-8261) and §6(b) (lines
  8723-8775) list the classes as alternatives without a priority rule. The
  Lean model matches the text. No reader would apply the 130% amount or the
  two-Season floor to a Qualifying Veteran Free Agent, so the effect is nil.

### 2. Waiver claims are timed in §1(yy) but not in §1(t)

- Verdict: REFUTED.
- Severity: none.
- Justification: The quotes are correct, but the difference is a rule, not an
  inconsistency. The drafters repeated the "first of the ... Seasons" limit in
  §1(yy)(ii), §1(yy)(iii), and §1(t)(iii) and left it out of §1(t)(ii) alone
  (lines 604-606, 719-722), which shows a choice. The result (a waiver claim
  keeps Early Qualifying rights but restarts the three-Season clock) is
  coherent. The finding concedes there is no tenure inversion.
- Note: the usual explanation is a 2012 arbitration settlement on waiver
  claims. That fact is UNVERIFIABLE-FROM-TEXT.

### 3. Offseason moves happen during no Season

- Verdict: REFUTED.
- Severity: none.
- Justification: §1(ooo) (lines 812-814) does exclude the offseason, but the
  result is the intended bright line. A player who joins a Team after the
  first Season of the look-back period has only two Seasons with that Team,
  so he gets Early Qualifying status, exactly as for an in-Season move in the
  second Season. A move before the first Season leaves him "exclusively with
  his Prior Team" for all three Seasons. The "Finals versus a few days later"
  contrast is true of any cut-off date and shows no ambiguity.

### 4. A renounced Veteran Free Agent has no consistent status

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: Read as formal logic, Art. VII §4(g)(1) (lines 8376-8383)
  conflicts with the complement definition in §1(rr) (lines 699-701). A lawyer
  reads §4(g)(1) as the specific rule: the same sentence states the operative
  effect (the Team may re-sign the player only with Room, the Minimum Player
  Salary Exception, or a Two-Way Contract). "Contradiction" overstates a
  loosely worded sentence with a clear effect.

### 5. The Prior Team definition is circular

- Verdict: REFUTED.
- Severity: none.
- Justification: §1(ww) (lines 709-711) refers to the moment the player
  becomes any of the three classes. §1(rr) makes the classes exhaustive, so
  that moment is the moment he becomes a Veteran Free Agent, whichever class
  applies. The definition is therefore well-founded, as the finding itself
  concedes. The Lean theorem only shows that a different input Team changes
  the output, which is not an ambiguity in the text.

### 6. An Early Entry withdrawal makes a player a Non-Draft Rookie

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: §1(fff)(ii) (lines 762-763) and Art. X §8(c) (lines
  11344-11348) do not say that a withdrawal cancels eligibility. The contrary
  reading is strained. Art. X §1(a) (lines 10993-10995) caps eligibility at
  two Drafts while §8(c) allows two withdrawals, which only works if a
  withdrawn player was not "eligible for selection" in that Draft. The Lean
  model hard-codes the strained reading by listing a withdrawal as an eligible
  Draft.

## salary-limits.md

### MIN-1: Exhibit C does not say which Years of Service select the row

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: Art. II §6(a) (lines 1639-1649) and Exhibit C (lines
  21586-21601) do not state the lookup rule. The triangular shape of the table
  admits only the in-Season reading, because row k has exactly k+1 columns.
  Art. VII §6(k)(2)(ii) (lines 9259-9260) confirms it: a 0-year draftee gets
  "the player's applicable Minimum Player Salary for the second Season", which
  the at-signing reading cannot supply.

### MIN-2: A blank Exhibit C cell is reachable

- Verdict: CONFIRMED.
- Severity: theoretical.
- Justification: §1(iiii) (lines 923-926) denies a Year of Service to a player
  who withholds services for more than 30 days, so one Year of Service in
  "Year 3" is reachable, and that cell is blank (line 21592). The case needs a
  minimum-salary player who holds out mid-Contract. The "Year 6" variant is
  weaker, because the scale applies to a Contract by its first Season and
  five Seasons is the usual maximum term.

### MIN-3: The yearly scale adjustment has no rounding rule

- Verdict: CONFIRMED.
- Severity: substantive (small amounts).
- Justification: §1(jj) (lines 656-665) says only "adjusted by applying the
  percentage increase", and no general rounding rule exists. The Lean
  arithmetic is correct ($1,102,928 against $1,102,969). The difference is
  tens of dollars per player per year and compounds under §1(jj)(ii).

### MIN-4: "Days remaining" may or may not count the signing day

- Verdict: CONFIRMED.
- Severity: substantive (one day of pay).
- Justification: §1(kk)(ii) (lines 668-674) lacks the parenthetical "including
  the day on which the Contract is entered into" that Art. II §9(e) (lines
  2214-2215), §11(a)(ii) (lines 2256-2258), and §11(b)(ii) (lines 2317-2319)
  all include. The contrast makes the omission a real ambiguity. The
  difference is 1/174 of the Minimum Annual Salary.

### MIN-5: A Rest-of-Season Contract signed after the Regular Season has a zero minimum

- Verdict: REFUTED.
- Severity: none.
- Justification: Art. VII §5(c)(2) (lines 8678-8682) bars any new Player
  Contract "from the commencement of the Team's last game of the Regular
  Season through the following June 30", "notwithstanding any other provision
  in this Agreement" (lines 8673-8674). The Lean theorem uses day 175 of a
  174-day season, which is unreachable. A zero minimum on the last day arises
  only under the exclusive count of MIN-4 and belongs to that finding.

### MIN-6: A Rest-of-Season Contract after a 10-Day Contract counts days twice

- Verdict: PLAUSIBLE.
- Severity: substantive (small amounts).
- Justification: The literal text does produce the result: §1(kk)(ii) counts
  from the date the Contract "is entered into" (line 673), and Art. II §9(h)
  (lines 2225-2229) lets the parties enter into it before it takes effect. The
  result is a slightly higher floor, not a conflict between clauses, so
  "inconsistency" overstates it. A purposive reading that counts from the
  effective date is available.

### MIN-7: The prorated minimums refer to §6(a), which exempts those Contracts

- Verdict: REFUTED.
- Severity: none.
- Justification: "Minimum Annual Salary" is a defined term (§1(ii), lines
  653-655): the amount a full-season Contract must include under §6(a).
  §1(kk)(ii)-(iii) use that amount as the base of a fraction. The §6(a)
  exemption concerns which Contracts the full floor binds, not whether the
  amount exists. A 10-Day Contract covers one Season, so the column is
  "Year 1". The Lean theorem only restates the exemption list.

### MIN-8: §6(a) requires a full-season amount from a mid-season Standard Contract

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: The bare first sentence of §6(a) (lines 1639-1643) has the
  claimed gap. §1(ii) (lines 653-655) limits the Minimum Annual Salary to a
  Contract "that covers the entire Regular Season", §1(kk)(ii) covers any
  "Contract that covers less than the entire Regular Season", and §6(d) (lines
  1662-1668) tests against the Minimum Player Salary. Read together, the
  clauses give the prorated floor. The §10(a) definition (lines 2233-2235) can
  also be read to include any Contract signed during the Regular Season.

### MAX-1: Exactly 30% fits a Designated Veteran Extension but not a Designated Veteran Contract

- Verdict: REFUTED.
- Severity: none.
- Justification: The wording differs as quoted (lines 579-596, 1948-1954), but
  the difference has a function. A free agent in the 7-9 year tier can sign
  at 30% as an ordinary Qualifying Veteran Free Agent under §7(a)(ii) and
  Art. VII §6(b)(1), so the designation matters only above 30%. An ordinary
  Extension is capped at 140% of the prior Regular Salary (Art. VII
  §7(a)(3)(i), lines 9431-9441), so a Designated Veteran Player Extension at
  exactly 30% under §7(a)(3)(ii) (lines 9456-9461) has real use. A 30% Contract
  that is not "Designated" is the correct outcome, not a defect.

### MAX-2: "Designated Veteran Player" and its Contract define each other

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: §1(p) and §1(q) (lines 575-587) do refer to each other.
  §1(p) also anchors the status to a Contract entered into "pursuant to
  Article II, Sections 7(a)(ii) or 7(e) and Article VII, Section 7(a)", which
  carries the eligibility tests. The Lean model drops that anchor, so its
  two-solution result overstates the indeterminacy.

### MAX-3: The 105% clause and the Designated Veteran proviso

- Verdict: PLAUSIBLE.
- Severity: theoretical.
- Justification: The proviso (lines 1749-1761) is silent on the 105% clause,
  and §1(q) caps the Designated Veteran Player Contract at 35%. The player can
  sign under the ordinary clause with the same five-Season term and 8% raises,
  so only the label changes. The case also needs a prior Salary above one
  third of the current Salary Cap for a player with 8 or 9 Years of Service.

### MAX-4: The §7(f)(ii) Designated Veteran trade bonus limit has two readings

- Verdict: CONFIRMED.
- Severity: substantive (narrow).
- Justification: The sentence "the greater of (x) ..., or (y) ..., or in the
  case of a Designated Veteran Player ... [__]%" (lines 1983-1997) parses both
  ways, and §7(f)(i) has the same shape. The readings give different limits
  when the Salary Cap grows by less than 5% and the Contract's raise is below
  5%. The finding's own numbers are less apt: a player with a $47 million
  prior Salary probably exceeds both limits before any bonus.

### MAX-5: The trade bonus limit can be below the Salary without any bonus

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: The arithmetic is correct, and the case is common for
  maximum-salary players when the Salary Cap grows by less than 8%. The
  closing words of §7(f) (lines 2004-2007) amend the bonus only "to the extent
  necessary", and the only available reading is that the bonus drops to zero
  and the Salary stands. The wording is imprecise, but the result is not open.

### MAX-6: The Higher Max Criteria use two different time windows

- Verdict: REFUTED.
- Severity: none.
- Justification: The example player (All-NBA in his second and third Seasons)
  has "already met" the criteria when the Extension is executed, because two
  of the three Seasons that precede the July 1 after his fourth Season are
  already fixed (lines 1735-1743). He falls under §7(d)(i) (lines 1887-1897),
  not §7(d)(ii), which covers only a player who "had not yet met" the criteria
  (lines 1898-1901). For that player, the criteria can become met only
  through fourth-Season events. The Lean function `earnsHonorDuringSeason`
  models "meets the criteria during the fourth Season" as "wins an honor in
  the fourth Season", which the text does not say. The §7(d)(iii) table is
  introduced by "for example" (line 1921).

## cap-levels.md

### 1. Which stage of the 2023-24 levels anchors later aprons

- Verdict: PLAUSIBLE.
- Severity: theoretical.
- Justification: The "For clarity" sentence (lines 6594-6597) names only the
  Salary Cap, so the stage of the 2023-24 Tax Level and apron anchors is not
  stated. §2(a)(5) treats all five levels "as calculated in accordance with
  Sections 2(a)(1)-(4)" as one formula stage (lines 6646-6647, 6658-6659),
  which supports the formula-amount reading. The order inversion needs a 17%
  jump in the 2023-24 formula Salary Cap, a year whose inputs were known at
  signing.
- Note: the published 2023-24 figures are UNVERIFIABLE-FROM-TEXT. If the 110%
  limit did bind in 2023-24, the two readings differ in every later year, and
  the severity rises to substantive.

### 2. No prior-year amount for the 2023-24 apron levels

- Verdict: PLAUSIBLE.
- Severity: theoretical.
- Justification: §2(a)(6) (lines 6724-6730) does not say what the "immediately
  preceding" amount is for the two 2023-24 aprons. The natural readings (no
  prior amount, so no limit; or the old Apron Level for the First Apron only)
  give the formula result for realistic inputs. The collapse needs the old
  Apron Level as the prior amount of the Second Apron Level, which nobody
  would adopt.
- Note: the $156.983 million and $182.794 million figures are
  UNVERIFIABLE-FROM-TEXT.

### 3. No rounding rule for any level, the tax, or the adjustments

- Verdict: CONFIRMED.
- Severity: substantive (amounts under $1,000).
- Justification: Art. VII §2 has no rounding rule, and the examples round
  silently (lines 6605, 6615, 6719). The Lean arithmetic is correct. "They do
  not round the same way" is overstated: every example rounds to the nearest
  unit, in thousands for the levels and in dollars for the adjustment. The gap
  is the unit, not the direction.
- Note: the claim that the published 2023-24 Salary Cap and Tax Level exceed
  the 110% limit by rounding is UNVERIFIABLE-FROM-TEXT.

### 4. The 10% limit silently discards audit corrections and adjustments

- Verdict: REFUTED.
- Severity: none.
- Justification: §2(a)(6) opens with "Notwithstanding anything to the contrary
  in Sections 2(a)(1)-(5) above, in no event shall" (lines 6724-6725). The
  clause states its priority over §2(a)(3) and §2(a)(5) expressly, so the
  outcome is the stated operation of the text, not a gap. Silence on a
  carry-forward means there is none.

### 5. The formulas guarantee First Apron < Second Apron only for bounded cap growth

- Verdict: PLAUSIBLE.
- Severity: theoretical.
- Justification: The algebra is correct (lines 6569-6593): the order fails
  when the 2023-24 formula Salary Cap exceeds about 4.21 times the 2022-23
  Salary Cap. That input is impossible in fact, because the 2023-24 inputs
  were known at signing. A formula that misbehaves only for such inputs is
  not a drafting defect.

### 6. Which Salary Cap the Tax Bracket Amount uses

- Verdict: PLAUSIBLE.
- Severity: substantive (small amounts).
- Justification: §2(d)(1)(ii) (lines 6945-6950) uses the defined term "Salary
  Cap" with no qualifier, and its plain meaning is the Salary Cap in force.
  The doubt comes only from the contrast with the "For clarity" sentence,
  which is limited to "the foregoing calculations" (line 6594). The same
  question applies to every other clause that scales by the 2023-24 Salary
  Cap, such as lines 8946-8952 and 9084-9087.

### 7. Two-of-four taxpayers fit neither tax rate table

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: Clause (A) (lines 6963-6967) parses most naturally as the
  negation of clause (B): the Team "did not [exceed the Tax Level in three or
  more of the four years]". That parse covers two-of-four taxpayers and short
  histories. The Lean function `qualifiesForStandardRatesLiterally` encodes
  only the other parse, which leaves an obvious gap that no reader would
  accept. "Confidence: high" is too strong. The point about years under the
  2017 CBA is a fair minor note.

### 8. Extensions measure Regular Salary raises against the wrong base year

- Verdict: CONFIRMED.
- Severity: editorial.
- Justification: §5(a)(3)(i)(B) and §5(a)(4)(i)(B) end with "covered by the
  Contract" (lines 8608-8611, 8628-8631; PDF page 252), while clause (A) and
  subsection (ii) say "extended term". "Extension" is an amendment to the
  Contract (lines 623-624), so the literal base is the original first year.
  The intent is obvious. If applied literally, the effect would be
  substantive.

### 9. §5(c)(4)(ii) refers to a nonexistent §5(e)(4)(ii)

- Verdict: CONFIRMED.
- Severity: editorial.
- Justification: Line 8700 reads "this Section 5(e)(4)(ii)", and PDF page 254
  has the same text, so the error is not from the Markdown conversion.
  Art. VII §5 ends at subsection (c).

### 10. The Salary Cap formula has two grammatical parses

- Verdict: REFUTED.
- Severity: none.
- Justification: The alternative parse of §2(a)(1) (lines 6525-6532) yields a
  league-wide amount of several billion dollars as each Team's Salary Cap. No
  reader adopts that. The commas mark sequential operations, and §2(a)(2)
  (lines 6533-6543) repeats the same structure.

### Editorial notes

- Verdict: CONFIRMED (first two notes).
- Severity: editorial.
- Justification: Line 6637 omits "million" after "$147.735". Example 2 says
  "Team A" where it means Team B (line 7339; PDF page 217). The third note
  (the wording of §1(q) against §5(a)(2)) describes no defect.

## exceptions-and-trades.md

### 1. The 2023-24 relief in §2(e)(5) is narrower in text than in Example 5

- Verdict: PLAUSIBLE.
- Severity: editorial.
- Justification: §2(e)(5) (lines 7296-7302) speaks of "having" an Apron Team
  Salary above the level, and Example 5 (lines 7426-7432) applies it to
  §2(e)(2)(i)(A). Part (A) (lines 7141-7146) bars a transaction because the
  Team would have that Apron Team Salary right after it, so the relief
  language reaches part (A) without strain. The example settles the reading.
  "Opposite results" is overstated, and the rule applied only in 2023-24.

### 2. Row G never limits the current year under the Example 5 reading

- Verdict: REFUTED.
- Severity: none.
- Justification: The observation is accurate, but it describes the designed
  phase-in. Row G keeps an operative effect through §2(e)(2)(ii) (lines
  7153-7176), as Example 5 shows at lines 7437-7443. The same holds for every
  row F-J transaction in 2023-24. A row whose only effect is the
  Subsequent Salary Cap Year test is not an inconsistency.

### 3. The §6(j)(3) cushion reduction is dead text for the Expanded exception

- Verdict: CONFIRMED.
- Severity: editorial.
- Justification: Row E (lines 7247-7251) bars any Expanded trade that ends
  above the First Apron Level, and §2(e)(5) does not relieve row E. So the
  reference to §6(j)(1)(iv) inside "each of Sections 6(j)(1)(i)-(v)" (lines
  9106-9110) can never apply. The reference is a harmless blanket
  cross-reference. It does not mislead a reader who also reads §2(e).

### 4. A deemed Taxpayer Mid-Level use violates the Taxpayer Mid-Level proviso

- Verdict: REFUTED.
- Severity: none.
- Justification: §6(f)(5) (lines 8965-8984) is a specific deeming rule that
  says the Team "shall be permitted to engage in such transaction". A deeming
  clause creates a status without regard to the factual proviso of §6(f)(1)
  (lines 8935-8941). The reading under which §6(f)(5) can never operate makes
  the whole clause surplusage, so no lawyer adopts it. The deeming also takes
  effect when the Team goes above the First Apron Level, which is the state
  the proviso requires. The Lean theorem proves only that the row B test and
  the proviso are complements.

### 5. Three listed sources of "Room" can never absorb a sign-and-trade

- Verdict: REFUTED.
- Severity: none.
- Justification: The observations look accurate, but they show no defect.
  §1(kkk) (lines 790-796) is a general definition, and §8(e)(1)(vii) (lines
  9855-9856) uses it as a general test. Each exception's own limits apply.
  A general term that is wider than one of its uses is not an inconsistency,
  and the finding itself rates it low.

### 6. Row I and a signing bonus in a sign-and-trade

- Verdict: PLAUSIBLE.
- Severity: substantive.
- Justification: §8(a) (lines 9752-9756) treats the bonus as a reimbursement
  "For purposes of this Section 8(a)", and row I (lines 7279-7280) covers a
  Team that "pays cash to another Team ... in accordance with Section 8(a)".
  The text does not say whether the deeming carries into §2(e). The broader
  reading is the more likely one, because §8(a) is itself "Subject to the
  rules in Section 2(e)" (line 9745). The outcome decides whether the signing
  Team takes a Second Apron hard cap.

### 7. Editorial: Example 2 names the wrong Team

- Verdict: CONFIRMED.
- Severity: editorial.
- Justification: Line 7339 says "because Team A had not previously signed" in
  an example about Team B. PDF page 217 has the same text.
