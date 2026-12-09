import NbaCba.Core

/-!
# 10-Day and Rest-of-Season Contracts (Art. II §9-§10)

This module models the term, signing window, and roster limit of 10-Day
Contracts, and the start of the Rest-of-Season window.

Conventions local to this module:

- A Regular Season day is a 1-based index into the Regular Season.
- A Team's schedule is the list of Regular Season days on which it plays,
  in increasing order.
- The roster counts exclude Two-Way Players by construction, as the §9(c)
  table does.

The minimum salary of these Contracts lives in
`NbaCba.ArticleII.MinimumSalary`. Findings are recorded in
`docs/findings/special-contracts.md`.
-/

namespace NbaCba.ArticleII.TenDayContracts

open NbaCba

/-! ## §9(a), §9(d), §9(e): term and signing window -/

-- Art. II §9(a): "Beginning on January 5 of any NBA Season".
/-- The first calendar day (month, day) of the 10-Day signing window. -/
def tenDayWindowStart : Nat × Nat := (1, 5)

-- Art. II §9(a)
/-- Returns the third Team game on or after the signing day, if any. -/
def findThirdGameDay (signingDay : Nat) (teamGameDays : List Nat) : Option Nat :=
  (teamGameDays.filter (fun gameDay => signingDay ≤ gameDay))[2]?

-- Art. II §9(a): "the longer of (i) ten (10) days, or (ii) a period
-- encompassing three (3) games played by such Team". Both periods count
-- the signing day.
/-- Returns the length in days of a 10-Day Contract signed on the given day.

Returns `none` when fewer than three Team games remain, because the
three-game period is then undefined. -/
def computeTenDayTermDays (signingDay : Nat) (teamGameDays : List Nat) : Option Nat :=
  (findThirdGameDay signingDay teamGameDays).map
    (fun thirdGameDay => Nat.max 10 (thirdGameDay + 1 - signingDay))

-- Art. II §9(d)
/-- Holds when a term starting on `signingDay` ends before the Team's last game day. -/
def endsBeforeLastGame (signingDay termDays lastGameDay : Nat) : Bool :=
  signingDay + termDays - 1 < lastGameDay

-- Art. II §9(e)(ii): the hardship term is "the number of days remaining in
-- such Regular Season (including the day on which the 10-Day Contract is
-- signed)".
/-- Returns the term of a hardship 10-Day Contract in days. -/
def computeHardshipTermDays (signingDay termDays lastGameDay seasonDays : Nat) : Nat :=
  if endsBeforeLastGame signingDay termDays lastGameDay then termDays
  else seasonDays + 1 - signingDay

/-- A Team that plays every other day from day 1 gets a 10-day term, because
three games span only five days. -/
theorem denseSchedule_usesTenDays :
    computeTenDayTermDays 100 [100, 102, 104, 106] = some 10 := by
  decide

/-- A Team with a long break gets a term longer than ten days. -/
theorem sparseSchedule_extendsTerm :
    computeTenDayTermDays 100 [101, 105, 112] = some 13 := by
  decide

/-- A hardship term never runs past the last Regular Season day. -/
theorem hardshipTerm_staysInSeason (signingDay termDays lastGameDay seasonDays : Nat)
    (lastGameInSeason : lastGameDay ≤ seasonDays) (signedInSeason : signingDay ≤ seasonDays) :
    signingDay + computeHardshipTermDays signingDay termDays lastGameDay seasonDays - 1
      ≤ seasonDays := by
  unfold computeHardshipTermDays endsBeforeLastGame
  by_cases endsEarly : signingDay + termDays - 1 < lastGameDay
  · simp only [endsEarly, decide_true, ite_true]
    omega
  · simp only [endsEarly, decide_false]
    simp only [Bool.false_eq_true, ite_false]
    omega

/-! ## §9(c): limits on 10-Day Contracts -/

-- Art. II §9(c): "No Team may enter into a 10-Day Contract with the same
-- player more than twice during the course of any one Season."
/-- Holds when a Team may sign a player to another 10-Day Contract this Season. -/
def maySignSamePlayerAgain (priorTenDayContractsThisSeason : Nat) : Bool :=
  priorTenDayContractsThisSeason < 2

-- Art. II §9(c) table
/-- A Team's Active and Inactive List players, excluding Two-Way Players. -/
structure StandardRoster where
  playersNotOnTenDay : Nat
  playersOnTenDay : Nat
  deriving DecidableEq, Repr

/-- Returns the aggregate count that the first column of the §9(c) table uses. -/
def StandardRoster.aggregate (roster : StandardRoster) : Nat :=
  roster.playersNotOnTenDay + roster.playersOnTenDay

-- Art. II §9(c) table (PDF page 72): rows 12, 13, 14, 15 only.
/-- Returns the second column of the §9(c) table for an aggregate count, if the row exists. -/
def lookupTenDayTable : Nat → Option Nat
  | 12 => some 0
  | 13 => some 1
  | 14 => some 2
  | 15 => some 3
  | _ => none

/-- How to read the §9(c) table for an aggregate count above fifteen. -/
inductive TableReading where
  /-- Apply only the printed rows. -/
  | printedRowsOnly
  /-- Continue the pattern: the aggregate minus twelve. -/
  | extendPattern
  /-- Treat fifteen as the top row for any larger aggregate. -/
  | capAtFifteenRow
  deriving DecidableEq, Repr

/-- The outcome of checking a roster against the §9(c) limit. -/
inductive LimitVerdict where
  | permitted
  | exceeded
  /-- The table prints no row for the roster's aggregate count. -/
  | noTableRow
  deriving DecidableEq, Repr

/-- Returns the maximum number of 10-Day Contracts under a reading, if defined. -/
def computeTenDayMaximum (reading : TableReading) (aggregate : Nat) : Option Nat :=
  match reading with
  | .printedRowsOnly => lookupTenDayTable aggregate
  | .extendPattern => if aggregate < 12 then none else some (aggregate - 12)
  | .capAtFifteenRow =>
    if aggregate > 15 then lookupTenDayTable 15 else lookupTenDayTable aggregate

-- Art. II §9(c): "No Team may be a party at any one time to more 10-Day
-- Contracts than the following".
/-- Checks a roster against the §9(c) limit under a reading of the table. -/
def checkTenDayLimit (reading : TableReading) (roster : StandardRoster) : LimitVerdict :=
  match computeTenDayMaximum reading roster.aggregate with
  | none => .noTableRow
  | some maximum => if roster.playersOnTenDay ≤ maximum then .permitted else .exceeded

/-- The three examples printed under the §9(c) table give the stated maxima.

The second example has thirteen Active List players including one Two-Way
Player, so twelve count. -/
theorem printedExamples_match :
    computeTenDayMaximum .printedRowsOnly (StandardRoster.aggregate ⟨12, 1⟩) = some 1
      ∧ computeTenDayMaximum .printedRowsOnly (12 + 2) = some 2
      ∧ computeTenDayMaximum .printedRowsOnly (12 + 3) = some 3 := by
  decide

/-- The pattern reading agrees with every printed row. -/
theorem extendPattern_agreesOnPrintedRows (aggregate : Nat)
    (inTable : 12 ≤ aggregate ∧ aggregate ≤ 15) :
    computeTenDayMaximum .extendPattern aggregate
      = computeTenDayMaximum .printedRowsOnly aggregate := by
  obtain ⟨low, high⟩ := inTable
  have cases : aggregate = 12 ∨ aggregate = 13 ∨ aggregate = 14 ∨ aggregate = 15 := by omega
  rcases cases with h | h | h | h <;> subst h <;> decide

-- Art. II §9(e)(i) makes every hardship Contract a 10-Day Contract, and
-- Art. XXIX §2(b)(ii)(A) lets a hardship signing take the aggregate past
-- fifteen. §9(e) overrides §9(a) and §9(d) only, not §9(c).
/-- A full Team of fifteen with no 10-Day players, after one hardship signing. -/
def afterOneHardshipSigning : StandardRoster := ⟨15, 1⟩

/-- A Team of twelve plus three 10-Day players, after two hardship signings. -/
def afterTwoHardshipSignings : StandardRoster := ⟨12, 5⟩

/-- Finding TD-1: every hardship signing by a full Team leaves the §9(c)
table, and the readings that fill the gap disagree once the Team already
carries 10-Day players. -/
theorem hardshipSigning_leavesTable :
    checkTenDayLimit .printedRowsOnly afterOneHardshipSigning = .noTableRow
      ∧ checkTenDayLimit .printedRowsOnly afterTwoHardshipSignings = .noTableRow
      ∧ checkTenDayLimit .extendPattern afterTwoHardshipSignings = .permitted
      ∧ checkTenDayLimit .capAtFifteenRow afterTwoHardshipSignings = .exceeded := by
  decide

/-! ## §9(g), §9(h): after a 10-Day Contract ends -/

-- Art. II §9(g)
/-- Holds when a Team may sign a player whose 10-Day Contract it terminated early. -/
def mayReSignAfterTermination (day statedLastDay : Nat) : Bool :=
  statedLastDay < day

-- Art. II §9(h)
/-- Returns the first day of a Rest-of-Season Contract that follows a 10-Day Contract. -/
def computeFollowOnStartDay (tenDayFirstDay termDays : Nat) : Nat :=
  tenDayFirstDay + termDays

/-! ## §10: Rest-of-Season Contracts -/

-- Art. II §10(a): "At any time after the first day of an NBA Regular Season".
/-- Holds when a Rest-of-Season Contract may be entered into on the given day. -/
def mayEnterRestOfSeason (regularSeasonDay : Nat) : Bool :=
  1 < regularSeasonDay

/-! ## Cross-references into §9 -/

/-- What each subsection of Art. II §9 governs. -/
inductive Section9Content where
  | definesTenDayContract
  | setsMinimumSalary
  | limitsCount
  | barsLateSigning
  | governsHardshipSigning
  | governsTermination
  | barsNewContractAfterTermination
  | permitsFollowOnRestOfSeasonContract
  deriving DecidableEq, Repr

-- Art. II §9(a)-(h), PDF pages 72-73
/-- Returns what a subsection of Art. II §9 governs, if it exists. -/
def describeSection9 : Char → Option Section9Content
  | 'a' => some .definesTenDayContract
  | 'b' => some .setsMinimumSalary
  | 'c' => some .limitsCount
  | 'd' => some .barsLateSigning
  | 'e' => some .governsHardshipSigning
  | 'f' => some .governsTermination
  | 'g' => some .barsNewContractAfterTermination
  | 'h' => some .permitsFollowOnRestOfSeasonContract
  | _ => none

-- Art. VII §2(d)(1)(i)(F)(2) (PDF page 205): "a Standard NBA Contract
-- between a Team and a player under a 10-Day Contract (signed pursuant to
-- Article II, Section 9(g))".
/-- Finding SC-1 (first half): the Tax Team Salary rule cites §9(g), which
forbids a new Contract, instead of §9(h), which permits the follow-on
Rest-of-Season Contract. -/
theorem artVII_citesTerminationBar :
    describeSection9 'g' = some .barsNewContractAfterTermination
      ∧ describeSection9 'h' = some .permitsFollowOnRestOfSeasonContract := by
  decide

end NbaCba.ArticleII.TenDayContracts
