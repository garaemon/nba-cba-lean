# Verification of the CBA findings

This file records an independent, skeptical review of the findings in the
following files:

- `docs/findings/free-agency.md` (FA)
- `docs/findings/salary-limits.md` (SL)
- `docs/findings/cap-levels.md` (CL)
- `docs/findings/exceptions-and-trades.md` (ET)

Each finding was checked against `docs/nba_cba.md` and against the cited Lean
theorem. Line numbers refer to `docs/nba_cba.md`. The verdicts mean the
following:

- CONFIRMED: the text really has the stated defect.
- PLAUSIBLE: the defect is defensible, but it rests on a strained or contested
  reading, or its stated consequences are overstated.
- REFUTED: the claim is wrong, or another clause resolves it.

## Summary

| File  | Findings | CONFIRMED | PLAUSIBLE | REFUTED |
| ----- | -------- | --------- | --------- | ------- |
| FA    | 6        | 1         | 3         | 2       |
| SL    | 14       | 3         | 6         | 5       |
| CL    | 11       | 6         | 2         | 3       |
| ET    | 7        | 2         | 2         | 3       |
| Total | 38       | 12        | 13        | 13      |

The CL count treats the "Editorial notes" section as one finding.

Two cross-cutting observations:

- Art. XXXVIII (line 19505) has no general interpretation rule, such as
  "specific controls general" or "examples control text". Each verdict below
  rests on the clause-level text and ordinary construction canons.
- Several Lean models drop a qualifier from the text and then prove a defect
  in the simplified model. Examples: SL MAX-2 omits "pursuant to Article II,
  Sections 7(a)(ii) or 7(e)", and FA 4 treats a deeming rule as a co-equal
  constraint.

## Free agency (`free-agency.md`)

| # | Finding | Verdict | Justification |
| - | ------- | ------- | ------------- |
| 1 | Qualifying and Early Qualifying overlap | CONFIRMED | The quotes of §1(t) (599-606), §1(yy) (714-722), and §1(rr) (699-701) are accurate. A player who meets (yy) meets (t), because the last two Seasons have only trades. The stated consequences are overstated: a Qualifying player re-signs under §6(b)(1) (8730), so the §6(b)(3)(i) two-Season floor (8749) binds him only on a strained reading. |
| 2 | Waiver claims timed in (yy) but not in (t) | PLAUSIBLE | The asymmetry is real (604-606 vs 719-722). Calling it an inconsistency is a judgment: Art. XI §1(e)(iii)(A) (11634-11636) also accepts waiver assignments with no Season limit, so the drafting may be deliberate. The Lean model encodes the text faithfully. |
| 3 | Offseason moves happen during no Season | PLAUSIBLE | §1(ooo) (812-814) does exclude the offseason. A move in the offseason before the first Season changes no Team within the period. A move after the first Season falls outside the first Season on any reading. The Finals-versus-offseason "cliff" is the ordinary edge of a defined period. Only whether intra-period offseasons are "during such period" stays open. |
| 4 | A renounced Veteran Free Agent has no consistent status | REFUTED | §4(g)(1) (8371-8385) is a specific operative rule that withdraws the status and states the result: re-signing only with Room, the minimum, or a Two-Way Contract. The NQ status has only two effects: the §4(d)(3) cap hold, which ends on renunciation (8233-8236), and §6(b)(2), which §4(g)(1) expressly bars. So no operative conflict remains. The Lean theorem treats a deeming rule as a co-equal constraint. |
| 5 | The Prior Team definition is circular | REFUTED | The finding concedes that §1(rr) makes the three classes exhaustive. So the reference time in §1(ww) (709-711) is the moment the player becomes a Veteran Free Agent, and the definition is well-founded. The Lean example only shows that a different Prior Team gives a different result. That is not a defect. |
| 6 | Early Entry withdrawal makes a Non-Draft Rookie | PLAUSIBLE | §8(c) (11344-11348) calls the player "eligible" only before he withdraws. The structure suggests that a timely withdrawal removes eligibility for that Draft: compare the two-Draft limit in X §1(a) (10993-10995), the two-withdrawal limit in §8(c), and the deemed-withdrawal rule in §9(b)(i) (11376-11380). Otherwise a college player who withdraws would become a free agent under XI §1(a)(iv) (11493). No lawyer would adopt that reading, but the text does not say it expressly. |

## Salary limits (`salary-limits.md`)

| # | Finding | Verdict | Justification |
| - | ------- | ------- | ------------- |
| MIN-1 | Exhibit C does not say which Years of Service select the row | PLAUSIBLE | §6(a) (1639-1648) and Exhibit C (21586-21601) are silent. The triangular shape of the table resolves the question: cell (row s, Year k) is filled exactly when k <= s+1. Only the in-Season reading reaches filled cells, so the claim that "only practice" picks it is wrong. |
| MIN-2 | A blank Exhibit C cell is reachable | PLAUSIBLE | Under the in-Season reading, a lost Year of Service under §1(iiii) (919-926) can reach a blank cell. This part holds but is rare. The "Year 6" part is largely blocked: Art. IX §1 (10957-10975) caps a new Contract at five Seasons. |
| MIN-3 | The scale adjustment has no rounding rule | CONFIRMED | §1(jj) (656-665) has no rounding rule, unlike Art. III §2 (2874, 2886). Both figures were recomputed: $1,102,928.7 and $1,102,969. The caps come from the hypothetical example in §2(a)(4) (6598-6610), not from a minimum-salary example. |
| MIN-4 | "Days remaining" may or may not count the signing day | CONFIRMED | §1(kk)(ii) (666-675) says "as of the date". §9(e) (2207-2216) and §11(a)(ii) say "including the day". That contrast makes the omission meaningful. The figures $862,069 and $850,575 were recomputed. |
| MIN-5 | A Rest-of-Season Contract after the Regular Season has a zero minimum | REFUTED | §5(c)(2) (8678-8683) bars any Player Contract from the start of the Team's last Regular Season game through June 30. So a post-season Rest-of-Season Contract cannot exist. A residual $0 case exists only on the last day under the exclusive count of MIN-4. |
| MIN-6 | A Rest-of-Season Contract after a 10-Day Contract counts days twice | CONFIRMED | §9(h) (2225-2229) makes the contract take effect after the 10-Day term. §1(kk)(ii) counts days "as of the date such Contract is entered into". The overlap is real but small, and it only raises a floor. |
| MIN-7 | Prorated minimums refer to §6(a), which exempts those Contracts | REFUTED | §6(a) (1639-1648) both identifies the scale ("the applicable scale amount contained in the Minimum Annual Salary Scale") and sets a floor. The exemption removes only the floor. "The Minimum Annual Salary called for under Article II, Section 6(a)" naturally means the scale amount. A 10-Day Contract covers one Season, so the column is Year 1. |
| MIN-8 | §6(a) requires a full-season amount from a mid-season Standard Contract | PLAUSIBLE | §10(a) (2233-2235) defines a Rest-of-Season Contract as any Contract signed after the first day of the Regular Season that "may provide Compensation ... for the remainder of that Season". It does not say "only". On that natural reading, a multi-Season mid-season Contract is exempt from §6(a). The conflict survives only if the reader limits §10(a) to one-Season contracts. |
| MAX-1 | Exactly 30% fits the Extension but not the Contract | PLAUSIBLE | The bounds differ as quoted: §1(q) "above thirty percent" (579-584), and §1(r) (588-595) and §7(e) (1948-1955) include 30%. The harm is illusory. At 30%, a 7-9 year player needs no designation (§7(a)(ii)(x)). Art. IX §1(a) (10963-10965) already allows a Prior Team Qualifying Veteran Free Agent five Seasons. The §7(f)(ii) non-designated limit (1983-1990) is at least 30%. |
| MAX-2 | Designated Veteran definitions are circular | REFUTED | §1(p) (575-578) anchors the status "pursuant to Article II, Sections 7(a)(ii) or 7(e) and Article VII, Section 7(a)", which supply the eligibility test. Whether a qualifying Contract is designated is the parties' election, so non-uniqueness is intended. The Lean model drops the anchoring clause. |
| MAX-3 | The 105% clause and the Designated Veteran proviso | REFUTED | The §7(a)(ii) proviso (1744-1765) grants an additional eligibility ("shall be eligible to enter into"). It does not restrict clause (y). The finding concedes that the player can sign for $50.4M under (y). It identifies no consequence of the label, and Art. IX §1(a) gives the same five-Season term. The arithmetic is correct. |
| MAX-4 | The §7(f)(ii) Designated Veteran trade bonus limit has two readings | PLAUSIBLE | The grammar of "the greater of (x) ..., or (y) ..., or in the case of ... [__]%" (1983-1999) is genuinely loose. The replacement reading gives a designated player a lower limit ($44.8M) than a non-designated one ($49.35M). That absurd result would make a tribunal adopt the additive reading. |
| MAX-5 | The trade bonus limit can be below Salary without any bonus | PLAUSIBLE | The scenario is reachable and the arithmetic is correct: $52.92M against a $51.45M limit. However, §7(f) (1962-2001) applies only when a trade "would, by reason of a trade bonus", cause the excess, and it amends only the bonus. The natural result is a bonus of $0 with Salary untouched. |
| MAX-6 | The Higher Max Criteria use two time windows | REFUTED | Art. VII §7(b)(1) (9546-9554) lets a Rookie Scale Extension be signed only before the fourth Season. The example player had All-NBA in Seasons 2 and 3, so he "has already met" the criteria at signing. §7(d)(i) (1887-1897) governs him, and §7(d)(ii) does not. The §7(d)(iii) list (1914-1932) is expressly "for example", so its omissions are not a defect. |

## Cap levels, tax, and contract structure (`cap-levels.md`)

| # | Finding | Verdict | Justification |
| - | ------- | ------- | ------------- |
| 1 | Which stage of the 2023-24 levels anchors later aprons | CONFIRMED | The "For clarity" sentence (6594-6597) fixes only the stage of the Salary Cap. The defined terms "Tax Level" and "First Apron Level for the 2023-24 Salary Cap Year" point to the amounts in force after §2(a)(6) (6724-6729). The Lean computation was checked by hand: it applies §2(a)(6) to both years and gives $178.55M < $181.82M. The scenario needs more than 10% formula cap growth. The published 2023-24 figures are UNVERIFIABLE-FROM-TEXT. |
| 2 | No prior-year amount for the 2023-24 apron levels | CONFIRMED | §2(a)(6) (6724-6729) refers to "its amount for the immediately preceding Salary Cap Year". The CBA has no transition rule for the new apron levels. The only other 2022-23 reference is the Bi-annual rule (8886). The $156.983M legacy apron and the published $182.794M are UNVERIFIABLE-FROM-TEXT. |
| 3 | No rounding rule for any level, the tax, or the adjustments | CONFIRMED | No rounding rule appears in §2 (6521-6740, 6945-7068). The claim that the examples "do not round the same way" is overstated. Each example is consistent with rounding to the nearest unit at its displayed precision: $169,806,931 to $169.807M, $170,950,500 to $170.951M, and $666,666.67 to $666,667. The claim that the published 2023-24 figures breach 110% is UNVERIFIABLE-FROM-TEXT. |
| 4 | The 10% limit discards audit corrections and adjustments | REFUTED | §2(a)(6) begins "Notwithstanding anything to the contrary in Sections 2(a)(1)-(5)" (6724). The priority, and the loss of any excess, is the stated result, not a silence. The §2(a)(3) "debit or credit" (6544-6561) adjusts a cap level, not a sum owed to anyone, so nothing "vanishes" from a party. |
| 5 | First Apron < Second Apron only for bounded cap growth | PLAUSIBLE | The math is right: 6.716 x (1+r)/2 < 17.5 requires r < 4.21. The inversion needs the 2023-24 formula Salary Cap to exceed about 4.2 times the 2022-23 Salary Cap, which is a 321% jump in one year. The defect is formally true but practically vacuous. |
| 6 | Which Salary Cap the Tax Bracket Amount uses | REFUTED | §1(mmm) (807-809) defines "Salary Cap" as the maximum allowable Team Salary, which is the amount in force. The "For clarity" override is expressly limited to "the foregoing calculations" of §2(a)(4) (6594). So §2(d)(1)(ii) (6945-6949) uses the in-force cap by default. |
| 7 | Two-of-four taxpayers fit neither tax table | PLAUSIBLE | The text of §2(d)(2) (6961-6970) is quoted accurately, and the negation scope is ambiguous. "Did not [exceed ... in three or more]" makes (A) the exact complement of (B). That is the natural reading in a two-branch schedule, and the finding admits it is intended. The question about 2017-CBA prior years is a genuine gap: no transition text was found. |
| 8 | Extensions measure Regular Salary raises against the wrong base year | CONFIRMED | §5(a)(3)(i)(B) and §5(a)(4)(i)(B) (8607-8611, 8627-8631) say "first Salary Cap Year covered by the Contract". Clause (A) and clause (ii) say "extended term". This is a real drafting slip with an absurd literal result. |
| 9 | §5(c)(4)(ii) refers to a nonexistent §5(e)(4)(ii) | CONFIRMED | Line 8700 says "this Section 5(e)(4)(ii)". Art. VII §5 ends at subsection (c) (8673), and §6 starts at 8713. |
| 10 | The Salary Cap formula has two parses | REFUTED | The alternative parse of §2(a)(1) (6525-6532) yields a league-wide figure of billions of dollars for a per-Team "Salary Cap" (807). §2(a)(2) (6533-6543) uses the same structure unambiguously. No reasonable reader adopts the alternative. |
| Ed. | Editorial notes ("$147.735" without "million"; "Team A" in Example 2; "Salary and Unlikely Bonuses" in §1(q)) | CONFIRMED | Line 6637 omits "million". Line 7339 says "Team A" in Team B's example. The §1(q) wording (585-587) differs from §5(a)(2) but has no effect. All three are typos or style issues with no legal effect. |

## Exceptions, trades, and aprons (`exceptions-and-trades.md`)

| # | Finding | Verdict | Justification |
| - | ------- | ------- | ------------- |
| 1 | §2(e)(5) relief is narrower in text than in Example 5 | PLAUSIBLE | §2(e)(5) (7296-7302) literally relieves "having" a higher salary. However, it opens "Notwithstanding anything to the contrary in Section 2(e)(2)", which covers part (A) too. Part (A) (7142-7146) is functionally a bar on ending a transaction above the level. Example 5 (7425-7431), which is part of the agreement, adopts the broad reading. So the narrow reading is defensible but weak. |
| 2 | Row G never limits the current year under the Example 5 reading | REFUTED | The result is the intended transitional effect of §2(e)(5), not an inconsistency. Row G keeps its effect through the §2(e)(2)(ii) post-season test (7153-7178), which Example 5 applies explicitly (7432-7443). Example 3 also shows how row G matters for 2(e)(2)(ii)(B) (7365-7385). |
| 3 | The §6(j)(3) cushion reduction is dead text for the Expanded exception | CONFIRMED | Row E (7247-7250) bars any Expanded trade that ends above the First Apron, and §2(e)(5) never relieves row E. So §6(j)(3) (9106-9109) can never change the result of a permitted Expanded trade. The redundancy is harmless and is not a conflict. |
| 4 | A deemed Taxpayer Mid-Level use violates the proviso | REFUTED | §6(f)(5) (8965-8987) says that "the Team shall be permitted to engage in such transaction" and only then deems the use. The reading in which the deeming does not waive the §6(f)(1) proviso (8935-8941) would leave §6(f)(5) with no effect. The canon against surplusage rejects that reading. The consequence (row K at the Second Apron) is therefore clear. |
| 5 | Three listed sources of "Room" can never absorb a sign-and-trade | REFUTED | The facts are accurate: §6(c)(1)(iii), §6(d)(1)-(2) (8865-8877), §6(f)(1), and §6(g)(2) (9005-9008) limit these exceptions. However, §1(kkk) (790-796) is a general definition used across the CBA. §8(e)(1)(vii) (9855-9858) requires "Room" for the actual Contract, and nothing in it implies that every listed source must work for a sign-and-trade. No defect exists. |
| 6 | Row I and a signing bonus in a sign-and-trade | PLAUSIBLE | §8(a) (9745-9757) covers cash paid "directly or indirectly". It deems the signing Team's bonus payment "a reimbursement of a Compensation obligation of the assignee Team" that is "subject to this Section 8(a)". That strongly points to row I (7279-7281) applying. The contrary reading, which requires a payment made to a Team, is possible but weak. |
| 7 | Editorial: Example 2 names the wrong Team | CONFIRMED | Line 7339 says "Team A" in an example about Team B. Example 1 at line 7319 uses "Team A" correctly. |

## Claims that the CBA text cannot verify

The following claims rely on facts outside the CBA text. They are marked
UNVERIFIABLE-FROM-TEXT and are not judged:

- CL 1, 2, 3: the published 2022-23 and 2023-24 levels, which are not in the
  CBA. They include the $136.021M Salary Cap, the $165.294M Tax Level, the
  $182.794M Second Apron, the $150.267M 2022-23 Tax Level, and the $156.983M
  2017-CBA Apron Level. The $123.655M 2022-23 Salary Cap appears in the CBA only
  as an assumption of an example (6609-6610). The claims that "the league did
  not apply the limit this way" and that the published figures breach 110%
  through rounding also rest on these outside figures.
- CL 2: the claim that the 2017 CBA had a single "Apron Level". The 2023 text
  defines the 2017 CBA (532) but does not describe its terms.
- CL "Kind" statements about league practice, and SL MIN-1's statement that
  practice picks the in-Season reading. These are practice claims, not text
  claims.
- `NbaCba.ArticleVII.CapLevels.reportedLevels2022` and
  `reportedLevels2023ExceedTenPercentLimit` encode these outside figures. The
  theorems are correct about the numbers, but the numbers themselves are not
  verifiable from the CBA.
