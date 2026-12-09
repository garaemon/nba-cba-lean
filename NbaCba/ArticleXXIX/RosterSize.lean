import NbaCba.Core

/-!
# Active List and roster size (Art. XXIX §1-§5)

This module models the Regular Season roster-size rules of Art. XXIX §2,
the Two-Way adjustment of §2(c), the League-Wide Roster Increase of §5(a),
the duty-day measurement of §5(c), and the postseason waiver deadline of §4.
It also records the cross-references of §3(b) to Art. II §11.

Simplifications:

- A day is described only by the end-of-day roster counts that §2 uses.
- The §1 Active List rule (12 to 15 players, 11 for a limited time) is
  modeled as a classification only; its bench minimum is not modeled.

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXIX.RosterSize

open NbaCba

/-! ## Active List (§1) -/

-- Art. XXIX §1
/-- How a Regular Season Active List size stands under §1. -/
inductive ActiveListStatus where
  | regular
  /-- Eleven players: allowed for two consecutive weeks, 28 days in total. -/
  | shortHanded
  | prohibited
  deriving DecidableEq, Repr

-- Art. XXIX §1: "at least twelve (12) and no more than fifteen (15) players
-- on its Active List ... a Team may have eleven (11) players".
/-- Classifies a Regular Season Active List size under §1. -/
def classifyActiveList (activeCount : Nat) : ActiveListStatus :=
  if 12 ≤ activeCount ∧ activeCount ≤ 15 then .regular
  else if activeCount = 11 then .shortHanded
  else .prohibited

/-! ## Roster size (§2, §5(a)) -/

-- Art. XXIX §2(a), §5(a)
/-- Which version of the §2 rules is in force. -/
inductive RosterRegime where
  /-- The rules of §2 as written. -/
  | base
  /-- The rules after the League-Wide Roster Increase of §5(a). -/
  | leagueWideRosterIncrease
  deriving DecidableEq, Repr

/-- The end-of-day roster counts that §2 uses during the Regular Season. -/
structure RosterDay where
  /-- Players other than Two-Way Players on the Active or Inactive List. -/
  standardPlayers : Nat
  /-- Two-Way Players placed on the Active or Inactive List (§2(c)). -/
  twoWayPlayersOnLists : Nat
  deriving DecidableEq, Repr

/-- Returns the players "in aggregate, on its Active List and Inactive List". -/
def RosterDay.aggregate (day : RosterDay) : Nat :=
  day.standardPlayers + day.twoWayPlayersOnLists

-- Art. XXIX §2(a); §5(a)(i) raises the minimum to fifteen.
/-- Returns the unadjusted full-roster minimum. -/
def computeBaseMinimum : RosterRegime → Nat
  | .base => 14
  | .leagueWideRosterIncrease => 15

-- Art. XXIX §2(b)(i); §5(a)(ii) shifts the range to thirteen or fourteen.
/-- Returns the unadjusted lower end of the short-handed range. -/
def computeBaseShortHandedFloor : RosterRegime → Nat
  | .base => 12
  | .leagueWideRosterIncrease => 13

/-- The upper limit of §2(a), before the §2(b)(ii) hardship exceptions. -/
def baseMaximum : Nat := 15

/-- How one Regular Season day stands under §2. -/
inductive RosterDayStatus where
  | full
  /-- Allowed for two consecutive weeks and 28 days in total (§2(b)(i)). -/
  | shortHanded
  | prohibited
  deriving DecidableEq, Repr

-- Art. XXIX §2(c): "the minimum and maximum roster size limits set forth in
-- Sections 2(a) and 2(b) above shall be increased by one (1) player".
/-- Classifies a day under §2(a), §2(b)(i), and the §2(c) adjustment. -/
def classifyRosterDay (regime : RosterRegime) (day : RosterDay) : RosterDayStatus :=
  let bump := day.twoWayPlayersOnLists
  let minimum := computeBaseMinimum regime + bump
  let maximum := baseMaximum + bump
  let floor := computeBaseShortHandedFloor regime + bump
  if minimum ≤ day.aggregate ∧ day.aggregate ≤ maximum then .full
  else if floor ≤ day.aggregate ∧ day.aggregate < minimum then .shortHanded
  else .prohibited

-- Art. XXIX §2(b): "A day shall count toward the limits set forth in
-- Section 2(b)(i) above if the Team had fewer than fourteen (14) players, in
-- aggregate, on its Active List and Inactive List at the end of such day."
/-- Holds when a day counts toward the two-week and 28-day limits (literal). -/
def countsTowardShortHandedLimits (day : RosterDay) : Bool :=
  decide (day.aggregate < 14)

/-- The two-week and 28-day limits of §2(b)(i). -/
def maxConsecutiveShortHandedDays : Nat := 14

/-- The total-day limit of §2(b)(i). -/
def maxTotalShortHandedDays : Nat := 28

/-- Returns the number of counted days in a run of Regular Season days. -/
def countCountedDays (days : List RosterDay) : Nat :=
  (days.filter countsTowardShortHandedLimits).length

/-- The current and longest runs of counted days seen so far. -/
structure CountedRunState where
  currentRun : Nat
  longestRun : Nat
  deriving DecidableEq, Repr

/-- Extends the run state by one day. -/
def advanceRunState (state : CountedRunState) (day : RosterDay) : CountedRunState :=
  let current := if countsTowardShortHandedLimits day then state.currentRun + 1 else 0
  ⟨current, Nat.max state.longestRun current⟩

/-- Returns the longest run of consecutive counted days. -/
def computeLongestCountedRun (days : List RosterDay) : Nat :=
  (days.foldl advanceRunState ⟨0, 0⟩).longestRun

/-- Holds when a run of days respects the §2(b)(i) time limits as counted. -/
def respectsShortHandedLimits (days : List RosterDay) : Bool :=
  decide (countCountedDays days ≤ maxTotalShortHandedDays) &&
    decide (computeLongestCountedRun days ≤ maxConsecutiveShortHandedDays)

/-- A Regular Season of `length` days with fourteen players and no Two-Way
Player. -/
def buildFourteenPlayerSeason (length : Nat) : List RosterDay :=
  List.replicate length ⟨14, 0⟩

/-- No day of an all-fourteen Regular Season counts toward §2(b)(i). -/
theorem countCountedDays_fourteenSeason (length : Nat) :
    countCountedDays (buildFourteenPlayerSeason length) = 0 := by
  induction length with
  | zero => rfl
  | succ previous ih =>
    simp_all [countCountedDays, buildFourteenPlayerSeason, List.replicate_succ,
      countsTowardShortHandedLimits, RosterDay.aggregate]

/-- An all-fourteen Regular Season has no run of counted days. -/
theorem longestCountedRun_fourteenSeason (length : Nat) :
    computeLongestCountedRun (buildFourteenPlayerSeason length) = 0 := by
  suffices h : ∀ count,
      (List.replicate count (⟨14, 0⟩ : RosterDay)).foldl advanceRunState ⟨0, 0⟩ = ⟨0, 0⟩ by
    simp [computeLongestCountedRun, buildFourteenPlayerSeason, h]
  intro count
  induction count with
  | zero => rfl
  | succ previous ih =>
    rw [List.replicate_succ, List.foldl_cons]
    exact ih

/-- After the League-Wide Roster Increase, fourteen players is a short-handed
day, yet such a day never counts toward the §2(b)(i) limits. A team can stay
at fourteen for a Regular Season of any length. -/
theorem leagueWideIncrease_fourteenNeverCounts (length : Nat) :
    classifyRosterDay .leagueWideRosterIncrease ⟨14, 0⟩ = .shortHanded ∧
    respectsShortHandedLimits (buildFourteenPlayerSeason length) = true := by
  refine ⟨by decide, ?_⟩
  simp [respectsShortHandedLimits, countCountedDays_fourteenSeason,
    longestCountedRun_fourteenSeason, maxTotalShortHandedDays,
    maxConsecutiveShortHandedDays]

/-- With a Two-Way Player on the Active List and thirteen other players, the
§2(c) minimum is fifteen, so the day is short-handed; the day-count sentence
still sees fourteen players and does not count it. -/
theorem twoWayAdjustment_fourteenNeverCounts :
    classifyRosterDay .base ⟨13, 1⟩ = .shortHanded ∧
    countsTowardShortHandedLimits ⟨13, 1⟩ = false := by
  decide

/-- Under the base rules the counting threshold matches the minimum exactly. -/
theorem baseRules_countMatchesShortHanded (standard : Nat) :
    (classifyRosterDay .base ⟨standard, 0⟩ = .shortHanded) ↔
      (countsTowardShortHandedLimits ⟨standard, 0⟩ = true ∧ 12 ≤ standard) := by
  unfold classifyRosterDay countsTowardShortHandedLimits RosterDay.aggregate
    computeBaseMinimum computeBaseShortHandedFloor baseMaximum
  simp only [Nat.add_zero]
  split
  · simp only [reduceCtorEq, false_iff, decide_eq_true_eq]
    omega
  · split
    · simp only [decide_eq_true_eq, true_iff]
      omega
    · simp only [reduceCtorEq, false_iff, decide_eq_true_eq]
      omega

/-! ## League-wide roster measurement (§5(c)) -/

-- Art. XXIX §5(c), Steps 1-3
/-- The inputs of the §5(c) measurement for one Regular Season. -/
structure SeasonRosterMeasure where
  /-- Step 2: total Duty Days of Standard NBA Contract players. -/
  totalDutyDays : Nat
  teamsThatPlayed : Nat
  regularSeasonDays : Nat
  deriving DecidableEq, Repr

-- Art. XXIX §5(a), §5(b)
/-- The two §5 thresholds: 14.25 and 14.5 players per Team. -/
inductive MeasureThreshold where
  /-- 14.25 = 57/4, for the League-Wide Roster Increase. -/
  | rosterIncrease
  /-- 14.5 = 29/2, for the PA Third Two-Way Option. -/
  | thirdTwoWayOption
  deriving DecidableEq, Repr

-- Art. XXIX §5(c), Steps 3-4, compared exactly by clearing the denominator.
/-- Holds when Step 2 is less than Step 3 for one Regular Season. -/
def isBelowThreshold (threshold : MeasureThreshold) (season : SeasonRosterMeasure) :
    Bool :=
  let slots := season.teamsThatPlayed * season.regularSeasonDays
  match threshold with
  | .rosterIncrease => decide (season.totalDutyDays * 4 < slots * 57)
  | .thirdTwoWayOption => decide (season.totalDutyDays * 2 < slots * 29)

-- Art. XXIX §5(c), Step 4: "for two consecutive Regular Seasons".
/-- Holds when two consecutive Regular Seasons trigger the threshold. -/
def isTriggered (threshold : MeasureThreshold)
    (earlier later : SeasonRosterMeasure) : Bool :=
  isBelowThreshold threshold earlier && isBelowThreshold threshold later

/-- An average of exactly 14.25 players does not trigger the increase,
because §5(a) and Step 4 both say "less than". -/
theorem exactAverage_doesNotTrigger :
    isTriggered .rosterIncrease ⟨30 * 170 * 57 / 4, 30, 170⟩
      ⟨30 * 170 * 57 / 4 + 1, 30, 170⟩ = false := by
  decide

/-! ## Postseason waiver deadline (§4) -/

-- Art. XXIX §4: "after 11:59 p.m. eastern time on March 1". A minute-level
-- clock has no moment on March 1 after 11:59 p.m., so the calendar day decides.
/-- When, relative to the March 1 deadline, a waiver request was made. -/
inductive WaiverRequestTiming where
  | onOrBeforeMarchFirst
  | afterMarchFirst
  deriving DecidableEq, Repr

-- Art. XXIX §4: "unless the player has been acquired by a Team whose Active
-- List is reduced to eight (8) players due to injury or illness".
/-- Holds when a waived player may play in postseason games. -/
def isPostseasonEligibleAfterWaiver (timing : WaiverRequestTiming)
    (acquiringActiveListAfterInjuries : Nat) : Bool :=
  match timing with
  | .onOrBeforeMarchFirst => true
  | .afterMarchFirst => decide (acquiringActiveListAfterInjuries ≤ 8)

/-! ## Cross-references of §3(b) to Art. II §11 -/

-- Art. II §11(a)-(h), by heading.
/-- The lettered subsections of Art. II §11 (Two-Way Contracts). -/
inductive TwoWaySubsection where
  | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- The subject matter of a subsection of Art. II §11. -/
inductive TwoWayTopic where
  | twoWayPlayerSalary
  | rosterLimitations
  | compensationProtection
  | contractTerm
  | eligibility
  /-- §11(f): the Team's option to convert to a Standard NBA Contract. -/
  | standardContractConversionOption
  /-- §11(g): exclusive rights, including signing a Standard NBA Contract. -/
  | exclusiveRightsAndStandardSigning
  /-- §11(h): Exhibit 10 conversion of a Standard Contract to Two-Way. -/
  | exhibitTenConversion
  deriving DecidableEq, Repr

-- Art. II §11 headings: "(f) Standard NBA Contract Conversion Option",
-- "(g) Exclusive Rights", "(h) Exhibit 10".
/-- Returns the subject of each subsection of Art. II §11. -/
def describeTwoWaySubsection : TwoWaySubsection → TwoWayTopic
  | .a => .twoWayPlayerSalary
  | .b => .rosterLimitations
  | .c => .compensationProtection
  | .d => .contractTerm
  | .e => .eligibility
  | .f => .standardContractConversionOption
  | .g => .exclusiveRightsAndStandardSigning
  | .h => .exhibitTenConversion

-- Art. XXIX §3(b): "signs a Standard NBA Contract in accordance with
-- Article II, Section 11(h) or has his Two-Way Contract converted by the Team
-- to a Standard NBA Contract pursuant to Article II, Section 11(g)".
/-- The subsection §3(b) cites for signing a Standard NBA Contract. -/
def citedForStandardSigning : TwoWaySubsection := .h

/-- The subsection §3(b) cites for converting a Two-Way Contract. -/
def citedForConversion : TwoWaySubsection := .g

/-- Both §3(b) citations point one letter too far: the conversion option is
§11(f) and the Standard NBA Contract signing is §11(g). -/
theorem section3b_citesWrongSubsections :
    describeTwoWaySubsection citedForStandardSigning = .exhibitTenConversion ∧
    describeTwoWaySubsection citedForConversion = .exclusiveRightsAndStandardSigning ∧
    describeTwoWaySubsection .f = .standardContractConversionOption := by
  decide

end NbaCba.ArticleXXIX.RosterSize
