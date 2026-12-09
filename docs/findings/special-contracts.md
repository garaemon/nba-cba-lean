# Findings: special contracts, bonuses, and general contract rules

This file covers Art. II §8-§15:

- §8 Promotional Activities.
- §9 10-Day Contracts and §10 Rest-of-Season Contracts.
- §11 Two-Way Contracts.
- §12 Bonuses.
- §13 General, §14 Void Contracts, and §15 Moratorium Period.

The Lean modules are the following:

- `NbaCba/ArticleII/Promotional.lean`
- `NbaCba/ArticleII/TenDayContracts.lean`
- `NbaCba/ArticleII/TwoWayContracts.lean`
- `NbaCba/ArticleII/Bonuses.lean`
- `NbaCba/ArticleII/GeneralRules.lean`

`TwoWayContracts.lean` reuses the day count and Exhibit C lookup of
`NbaCba/ArticleII/MinimumSalary.lean` and the Active List limit of
`NbaCba/ArticleXLI/WorkAssignments.lean`.

Line numbers refer to `docs/nba_cba.md`. Page numbers refer to the PDF. Every
drafting error below was checked against the PDF.

## Drafting errors

### BON-1. §12(c)(ii) cites a nonexistent "subsection b(i)"

Kind: inconsistency. Confidence: high.

> A Uniform Player Contract that contains a bonus to be paid as a result of
> the player's attendance at and participation in an off-season summer
> league and/or an off-season skill and/or conditioning program in
> accordance with subsection b(i) above may also contain a provision [...]
> (Art. II §12(c)(ii), line 2562, PDF p. 83)

Lean: `NbaCba.ArticleII.Bonuses.section12c_citesMissingItem`

§12(b) is the signing bonus refund and has no numbered items. The
two-week program limit that the sentence needs is §12(c)(i), one line above.
§3(b)(i), the only other "b(i)" in Article II, is the signing bonus, which is
also wrong. The intended target is §12(c)(i), or possibly §3(b)(iii), which
authorizes off-season program bonuses.

Why it matters: §12(c)(ii) lets a Team pay a program bonus when it waives the
program, when the player trains with his national team, or when he is
injured. The cited condition is the gate to that permission. Read literally,
no bonus meets it.

### TW-1. Art. II §3(d)(i) cites §11(a)(ii) for the Two-Way Advance

Kind: inconsistency. Confidence: high.

> the only such amendment that shall be permitted with respect to any Season
> in which the player's Compensation is not greater than the Minimum Player
> Salary shall be as described in Section 6(g) or Section 11(a)(ii) below
> (Art. II §3(d)(i), line 1031, PDF p. 41)

Lean: `NbaCba.ArticleII.TwoWayContracts.section3d_citesSalaryFormulaNotAdvance`

§3(d) governs payment schedules that differ from Paragraph 3(a). §6(g) is the
Minimum Player Salary Advance, which changes the payment schedule. Its Two-Way
twin is the Advance of §11(a)(v), which comes with its own "Payment Schedule
(if different from Paragraph 3)" language. §11(a)(ii) is the Two-Way Player
Salary formula and says nothing about payment timing.

Why it matters: read literally, §3(d)(i) gives Two-Way Contracts no permitted
payment-schedule amendment, so it forbids the Advance that §11(a)(v)
authorizes. §11(a)(v) does not start with "notwithstanding", so the conflict
is not resolved in the text. The intent is clear, so the practical risk is
low.

Note: §3 belongs to another agent's area; this finding is recorded here
because the target is §11.

### SC-1. Art. VII §2(d)(1)(i)(F) cites §9(g) and §11(h) instead of §9(h) and §11(g)

Kind: inconsistency. Confidence: high.

> (1) a Standard NBA Contract between a Team and a Two-Way Player (either
> signed pursuant to Article II, Section 11(h), or the result of the exercise
> of a Standard NBA Contract Conversion Option) will be deemed to be a
> "Standard NBA Contract between a Team and a Free Agent" [...]; and (2) a
> Standard NBA Contract between a Team and a player under a 10-Day Contract
> (signed pursuant to Article II, Section 9(g)) will be deemed to be a
> Standard NBA Contract between a Team and a Free Agent [...]
> (Art. VII §2(d)(1)(i)(F), lines 6916-6942, PDF p. 205)

Lean:

- `NbaCba.ArticleII.TenDayContracts.artVII_citesTerminationBar`
- `NbaCba.ArticleII.TwoWayContracts.artVII_citesExhibit10Conversion`

In Art. II:

- §9(g) forbids a Team that terminated a 10-Day Contract to sign the player
  again before the stated term ends. It permits no Contract.
- §9(h) lets the parties to a 10-Day Contract sign a Rest-of-Season Contract.
- §11(g)(ii) lets the parties to a Two-Way Contract sign a Standard NBA
  Contract.
- §11(h) converts an Exhibit 10 Contract into a Two-Way Contract, the
  opposite direction.

Both citations are one letter off. The §11 error repeats the one in Art.
XXIX §3(b) (finding 1 of `miscellaneous-and-grievances.md`); this is a
second, independent location with a money consequence.

Why it matters: clause (F) adds to Tax Team Salary the gap between a
two-year minimum and the actual minimum of a zero- or one-year Free Agent.
The deeming sentence extends that charge to Contracts that follow a 10-Day or
Two-Way Contract. Read literally, it reaches no §9(h) Rest-of-Season Contract
and no §11(g) signing, so those Contracts escape the charge. The tax is
multiplied by 1.5 to 4.75 or more, so the omitted amount is material for a
taxpaying Team.

## Two-Way Contracts

### TW-2. Which games count toward the Two-Way Active List limit

Kind: ambiguity. Confidence: medium.

> No player under a Two-Way Contract may be on the Active List for more than
> fifty (50) games during a Regular Season. If a player is signed to a
> Two-Way Contract after the start of a Regular Season, the maximum number of
> games for which such player may be on the Active List during that Regular
> Season shall be fifty (50) multiplied by a fraction [...] (Art. II
> §11(b)(ii), lines 2311-2323)

Lean: `NbaCba.ArticleII.TwoWayContracts.activeListReadings_disagree`

Both sentences measure games "during a Regular Season", not under a Contract.
They do not say whether the count includes Active List games earlier in the
same Season under a different Contract. Examples are a prior Two-Way
Contract with another Team, or a Standard or 10-Day Contract. The prorated
sentence also does not say how it combines with the 50-game cap.

Realistic case: a Two-Way Player is active for 30 games, is waived, and signs
a new Two-Way Contract with 87 of 174 days left. His prorated limit is 25.
Three readings fit the words:

| Reading | More games allowed |
| --- | --- |
| Only games under the new Contract count | 25 |
| All Season games count against the prorated limit | 0 |
| All Season games count against 50, new games against 25 | 20 |

No other provision settles it. Art. XLI and Art. XXIX do not define the
count, and the Under-Fifteen rule of §11(b)(iii) counts per Team.

Why it matters: waived Two-Way Players often sign elsewhere mid-season. The
limit decides whether the new Team can use the player at all, or must convert
him and pay a prorated minimum salary.

### TW-3. A converted Two-Way Contract may owe the full-season minimum

Kind: ambiguity. Confidence: medium.

> "Minimum Player Salary" means: [...] (ii) with respect to a Contract that
> covers less than the entire Regular Season (other than a Two-Way Contract
> or 10-Day Contract), the Minimum Annual Salary [...] multiplied by a
> fraction, the numerator of which is the number of days remaining in the
> NBA Regular Season as of the date such Contract is entered into [...]
> (Art. I §1(kk)(ii), lines 668-674)

> Every Two-Way Contract shall provide the Team with an option to convert the
> Two-Way Contract during its term to a Contract that is not a Two-Way
> Contract ("Standard NBA Contract") that provides for a Salary for each
> Salary Cap Year equal to the player's applicable Minimum Player Salary and
> a term equal to the remainder of the original term of the Two-Way Contract
> beginning on the date such option is exercised [...] Upon conversion, such
> Contract shall become a Standard NBA Contract (Art. II §11(f),
> lines 2398-2414)

Lean: `NbaCba.ArticleII.TwoWayContracts.convertedMinimum_dependsOnEntryDate`

A converted Contract covers less than the entire Regular Season, so clause
(ii) applies. Clause (ii) counts days "as of the date such Contract is
entered into". §11(f) and Art. I §1(yyy) treat the converted Contract as the
same Contract ("such Contract shall become"), which was entered into when the
Two-Way Contract was signed. Only one rule moves the signing date to the
conversion date, and it is limited to the trade restriction: "For the
purposes of this rule, a Two-Way Contract that is converted [...] will be
deemed to be a Standard NBA Contract signed by a Free Agent on the date of
the conversion" (Art. VII §8(d)(ii), lines 9805-9810).

Realistic case: a zero-year player signs a Two-Way Contract in the
off-season and is converted on day 120 of a 174-day 2023-24 season.

- Original-date reading: 174 days remain, so the minimum is $1,119,563.
- Exercise-date reading: 55 days remain, so the minimum is $353,884.

§11(f) also calls the result "the new Standard NBA Contract", and the
mandatory Exhibit 1B language pays the minimum "for a term [...] beginning
on the date such option is exercised". Those words support the exercise-date
reading, which matches practice. The defined term, read literally, supports
the other.

Why it matters: about $766,000 of Salary per conversion, which also counts
in Team Salary and, for a taxpayer, in Tax Team Salary.

### TW-4. Which Regular Season the 50% protection proviso refers to

Kind: ambiguity. Confidence: low-medium.

> The maximum amount of aggregate Base Compensation protection for a Season
> in a Two-Way Contract is the "Maximum Two-Way Protection Amount" [...] for
> such Season, provided that if such Contract is signed after the first day
> of the Regular Season, the maximum amount of aggregate Base Compensation
> protection for such Season is fifty percent (50%) of the Base Compensation
> provided for by such Contract for such Season. In addition, a Two-Way
> Contract may also provide for Base Compensation protection for a Season to
> increase to up to fifty percent (50%) [...] if the Team does not request
> waivers on the player by a certain date that is on or after the first day
> of the Regular Season encompassed by such Season. (Art. II §11(c)(i),
> lines 2339-2353)

Lean: `NbaCba.ArticleII.TwoWayContracts.secondSeasonProtection_dependsOnReading`

A Two-Way Contract may cover two Seasons (§11(d)). For the second Season,
"the Regular Season" in the proviso can mean the Regular Season in progress
at signing, or the Regular Season of "such Season". The next sentence says
"the Regular Season encompassed by such Season", which shows the drafters
wrote that phrase where they meant it.

Realistic case: a two-Season Two-Way Contract signed on day 2 of the
2023-24 Regular Season. The 2024-25 Base Compensation is $578,576.

- Signing-season reading: the 2024-25 maximum is 50%, $289,288,
  unconditionally.
- Measured-season reading: the 2024-25 maximum is the Maximum Two-Way
  Protection Amount, $77,518, unless the waiver-date increase applies.

Why it matters: the readings differ by about $212,000 of guaranteed money in
the second Season. The difference also decides whether §11(c)(iii) bars the
player from the Team's NBAGL affiliate after a waiver.

### TW-5. The Two-Way Player Salary of a second Season points to a blank Exhibit C cell

Kind: ambiguity. Confidence: low-medium.

> The Salary provided for in a Two-Way Contract [...] for a Season shall
> equal fifty percent (50%) of the Minimum Annual Salary called for under
> Article II, Section 6(a) for a player with zero (0) Years of Service
> (irrespective of how many Years of Service the player has accrued prior to
> the Contract or accrues during the term of the Contract) [...] (Art. II
> §11(a)(ii), lines 2249-2259)

> The Minimum Annual Salary Scale applicable to a player's Contract is
> determined by the Salary Cap Year encompassing the first Season covered by
> the Contract. [...] the Minimum Annual Salary Scale for the 2023-24 Salary
> Cap Year shall apply for each Season of the Contract. (Art. II §6(a),
> lines 1643-1649)

Lean: `NbaCba.ArticleII.TwoWayContracts.secondSeasonScaleCell_isBlank`

§6(a) applies the first Season's scale to every Season, and Exhibit C is
read by Contract year. MIN-1 in `salary-limits.md` resolves the row by the
Years of Service in the Season being paid. §11(a)(ii) forbids that here: the
row stays at zero "irrespective of how many Years of Service the player [...]
accrues during the term". Row zero has only a "Year 1" amount, so the second
Season of a two-Season Two-Way Contract lands on a blank cell.

Two readings fill the gap:

- The second Season uses the first Season's "Year 1" amount, so the salary is
  flat.
- The second Season uses that Season's own scale, as if §11(a)(ii) described
  a one-Season Contract. Art. XI §1(e)(iii)(B) speaks of "the Two-Way Player
  Salary for the next Salary Cap Year", which fits this reading, and practice
  follows it.

Why it matters: the readings differ by the year's Salary Cap growth, about
$18,800 per player in 2024-25 (half of $1,157,153 against half of
$1,119,563).

## 10-Day Contracts

### TD-1. The 10-Day limit table has no row for a hardship roster above fifteen

Kind: gap. Confidence: medium.

> No Team may be a party at any one time to more 10-Day Contracts than the
> following: [table with rows 12, 13, 14, 15 giving 0, 1, 2, 3] (Art. II
> §9(c), lines 2184-2190, PDF p. 72)

> Notwithstanding anything to the contrary in Section 9(a) or 9(d) above, in
> the event the NBA authorizes a Team to sign a Player Contract pursuant to
> the NBA's hardship rules, then (i) such Contract shall be a 10-Day Contract
> [...] (Art. II §9(e), lines 2207-2210)

> More than fifteen (15) players, in aggregate, on its Active and Inactive
> List as a result of: (A) The NBA authorizing the Team to sign a Player
> Contract pursuant to the NBA's hardship rules [...] (Art. XXIX §2(b)(ii),
> lines 15611-15614)

Lean: `NbaCba.ArticleII.TenDayContracts.hardshipSigning_leavesTable`, and
for contrast `printedExamples_match` and `extendPattern_agreesOnPrintedRows`

The NBA grants hardship signings to Teams whose roster is full. Every
hardship Contract is a 10-Day Contract, and Art. XXIX lets it take the
aggregate to 16 or more. §9(e) overrides §9(a) and §9(d) only, so §9(c) still
applies, but its table stops at 15. Two readings fill the gap, and they
disagree:

- Continue the pattern (aggregate minus twelve): 16 allows 4, 17 allows 5.
- Treat 15 as the top row: never more than 3.

Realistic case: a Team with twelve players and three 10-Day players makes two
hardship signings. It then has 17 players and five 10-Day Contracts. The
pattern reading permits this; the top-row reading forbids it.

The NBA's hardship rules are outside the CBA, so the CBA text cannot confirm
that they settle the count.

Why it matters: the limit decides whether an injury-depleted Team can sign
replacement players, and it binds the NBA's hardship authorization to a table
that does not cover hardship rosters.

## Notes (checked, no finding recorded)

- §12(b) refund. The numerator counts every Regular Season game suspended,
  but the denominator excludes any Option Year. A holdout through an
  exercised Option Year can push the fraction above one, so the Team could
  recover more than the bonus (`refund_canExceedBonus`). The case needs a
  holdout longer than the whole non-option term, so it is left as a note.
- §14(b)-(c). §14(b) counts six business days from the Team's "issuance of
  notice"; §14(c)(i) bars acceptance for two business days after the
  player's "receipt of notice". If receipt lags issuance by four business
  days and the original deadline has passed, no acceptance day remains
  (`lateReceipt_closesWindow`). With same-day notice the player keeps four
  business days (`failedPhysical_leavesAcceptanceWindow`). Notice is normally
  same day, so this is left as a note.
- §11(b)(ii) rounds "to the nearest whole number" with no tie rule. With a
  174-day Regular Season no tie can occur: 50 × d / 174 = k + 1/2 needs
  100d = 174(2k + 1), whose sides have different parity.
- Finding 4 of `miscellaneous-and-grievances.md` cites the 10-Day table as
  "Art. II §10(c)". The table is §9(c).

## Checked without a finding

- §9(c) examples: all three printed examples match the table
  (`printedExamples_match`).
- §9(e)(ii): a hardship term never runs past the last Regular Season day
  (`hardshipTerm_staysInSeason`).
- §9(a): the "longer of" rule picks ten days on a dense schedule and the
  three-game span on a sparse one (`denseSchedule_usesTenDays`,
  `sparseSchedule_extendsTerm`).
- §11(a)(ii): the full-season 2023-24 Two-Way Player Salary is $559,781 with
  rounding down (`fullSeasonTwoWaySalary2023`).
- §11(e)(ii): the three-year example is consistent once a Year of Service is
  credited at the end of the Salary Cap Year (Art. I §1(iiii)). A one-Season
  term does not reach four Years "during the Contract", and the four-year
  exception is not redundant (`threeYearExample_matches`).
- §11(e)(iii): the example matches the three-Salary-Cap-Year count
  (`threeCapYearExample_matches`).
- §11(h) and Art. II §3(s)(ii): the Conversion Protection Amount is capped by
  the Maximum Exhibit 10 Bonus Amount, which uses the same $75,000 base and
  Salary Cap ratio as the Maximum Two-Way Protection Amount. An Exhibit 10
  conversion therefore never exceeds the §11(c) cap.
- §12(a)(ii): a signing bonus is not Incentive Compensation (Art. I §1(ee)
  lists only §3(b)(ii)-(iii) and §3(c) bonuses), so the 15% base includes
  the bonus itself (`signingBonusBase_includesBonus`). This matches the
  usual "15% of total value" reading.
- §15(b)(iv): the two-Season limit matches the §11(d) Two-Way term limit
  (`moratoriumWindow_fitsTwoWayTerm`). An Exhibit 10 Bonus waits until the
  Moratorium Period ends. Art. VII §4(i)(1), §6(l), Art. X §4(h), and Art. XI
  §1(a) all defer to §15 consistently.
- §8(a)(i): twelve sponsor appearances pay $46,000
  (`twelveSponsorAppearances_pay`). The maximum NBA Properties and content
  session assignments still fit the twelve (`obligation_satisfiableWithSubLimits`).
  UPC ¶13(d) pays "$3,500 subject to Article II, Section 8", which absorbs
  the $4,500 rate.
- Cross-references that exist and say what is claimed:
  - §8(a)(iii)(A) to Art. XXXVII §1(b) (NBA Player Day).
  - §11(h)(i)(b) to Art. X §4(d) (exclusive Two-Way rights after a waived
    Second Round Pick's Required Tender).
  - §13(a)(iii) to Art. XIII; §13(h)(iii) to Art. X §4 and Art. XI §4.
  - §13(j)-(k) to §3(b)(ii) (Performance Bonuses) and §4(l)(ii)
    (performance benchmarks for protection).
  - §14 to Art. VII §6(b) and §8(e)(3) (a sign-and-trade conditioned on a
    physical).
  - §15(a)(ii) to Art. XI §5(b) (Offer Sheet); §15(a)(iii) to Art. XI
    §4(a)(ii) (Maximum Qualifying Offer); §15(a)(iv) to §11(f); §15(b)(v) to
    §11(h).
  - Art. I §1(rrr), Art. XI §1(e)(iii)(C), and Art. XXIX §5(b) cite §11(f),
    §11(e), and §11(b)(i) correctly.

## Coverage

| Section | Status | Notes |
| --- | --- | --- |
| §8 Promotional Activities | Partially formalized | Appearance counts, sub-limits, sponsor fees, notice, microphone and interview limits (`Promotional.lean`). The qualitative conditions of §8(a)(ii)(B)-(D), (F)-(G) and the audio rules of §8(b)(i)-(vi), (viii)-(ix) are not decidable rules. |
| §9 10-Day Contracts | Formalized | Term, signing window, hardship term, both count limits, re-signing bar, follow-on start (`TenDayContracts.lean`). §9(f) termination procedure is not modeled. The minimum salary is in `MinimumSalary.lean`. |
| §10 Rest-of-Season Contracts | Partially formalized | Start of the signing window (`mayEnterRestOfSeason`). The salary floor is in `MinimumSalary.lean`. |
| §11 Two-Way Contracts | Partially formalized | Salary, Advance limit, Active List games, protection caps, term, eligibility, conversion window, conversion minimum, cross-references (`TwoWayContracts.lean`). Not modeled: the roster cap of three (§11(b)(i), in `ArticleXXIX/RosterSize.lean`), the Under-Fifteen count (in `WorkAssignments.lean`), §11(c)(iii) affiliate bar, §11(g) exclusive rights, and the mandatory Exhibit language. |
| §12 Bonuses | Formalized | §12(a) limits, §12(b) refund, §12(c)(i) limit, the §12(c)(ii) cross-reference (`Bonuses.lean`). §12(c)(iii), §12(d), and §12(e) are qualitative bans and are not modeled. |
| §13 General | Partially formalized | §13(e) floor and §13(h) deadlines (`GeneralRules.lean`). §13(a)-(d), (f)-(g), (i)-(k) are procedural or qualitative; §13(j)-(k) cross-references were checked. |
| §14 Void Contracts | Partially formalized | The revived acceptance window of §14(b)-(c) (`GeneralRules.lean`). §14(a) preserves rights and has no decidable content. |
| §15 Moratorium Period | Formalized | Permitted actions by part of the period (`isPermittedDuringMoratorium`). |
