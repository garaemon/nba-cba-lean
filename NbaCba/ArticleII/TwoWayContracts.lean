import NbaCba.Core
import NbaCba.ArticleII.MinimumSalary
import NbaCba.ArticleXLI.WorkAssignments

/-!
# Two-Way Contracts (Art. II §11)

This module models the Two-Way Player Salary, the Advance, the Active List
game limits, Compensation protection, the term and eligibility rules, and
the Standard NBA Contract Conversion Option.

Conventions local to this module:

- Regular Season days and the day count reuse
  `NbaCba.ArticleII.MinimumSalary`. §11(a)(ii) and §11(b)(ii) count the
  signing day, so this module always uses `.includeSigningDay`.
- The Active List limit reuses
  `NbaCba.ArticleXLI.WorkAssignments.computeTwoWayActiveListLimit`.
- Fractions of dollars round down. §11 states no rounding rule for money.

Findings are recorded in `docs/findings/special-contracts.md`.
-/

namespace NbaCba.ArticleII.TwoWayContracts

open NbaCba
open NbaCba.ArticleII.MinimumSalary
open NbaCba.ArticleXLI.WorkAssignments (computeTwoWayActiveListLimit)

/-! ## §11(a): Two-Way Player Salary and the Advance -/

/-- When a Contract is entered into, relative to the Regular Season it covers. -/
inductive SigningTime where
  | beforeRegularSeason
  | duringRegularSeason (day : RegularSeasonDay)
  deriving DecidableEq, Repr

/-- Returns the Regular Season day that a "days remaining" count starts from. -/
def SigningTime.toCountingDay : SigningTime → RegularSeasonDay
  | .beforeRegularSeason => ⟨1⟩
  | .duringRegularSeason day => day

-- Art. II §11(a)(ii)
/-- Returns the Two-Way Player Salary for the Season in which the Contract is signed.

`zeroYearMinimum` is the Minimum Annual Salary for a player with zero Years
of Service. -/
def computeTwoWayPlayerSalary (zeroYearMinimum : Dollars)
    (calendar : RegularSeasonCalendar) (signing : SigningTime) : Dollars :=
  ⟨zeroYearMinimum.amount
      * countDaysRemaining calendar .includeSigningDay signing.toCountingDay
      / (2 * calendar.totalDays)⟩

-- Art. II §11(a)(v): "fifty percent (50%) of the amount of the Two-Way
-- Player's Base Compensation for such Season that is protected".
/-- Returns the Two-Way Contract Advance Limit for a protected amount. -/
def computeAdvanceLimit (protectedAtSigning : Dollars) : Dollars :=
  ⟨protectedAtSigning.amount / 2⟩

/-- The 2023-24 Minimum Annual Salary for zero Years of Service. -/
def zeroYearMinimum2023 : Dollars := 1119563

/-- The 2023-24 Two-Way Player Salary of a Contract signed before the Regular Season. -/
theorem fullSeasonTwoWaySalary2023 :
    computeTwoWayPlayerSalary zeroYearMinimum2023 calendar174 .beforeRegularSeason
      = 559781 := by
  decide

/-- The items of Art. II §11(a). -/
inductive Section11aItem where
  | i | ii | iii | iv | v
  deriving DecidableEq, Repr

/-- What each item of Art. II §11(a) governs. -/
inductive Section11aContent where
  | definesTwoWayContract
  | setsTwoWayPlayerSalary
  | barsBonusesDeferralsAndLoans
  | requiresExhibit1BSentence
  | permitsAdvanceWithPaymentSchedule
  deriving DecidableEq, Repr

-- Art. II §11(a)(i)-(v), PDF pages 74-75
/-- Returns what an item of Art. II §11(a) governs. -/
def describeSection11aItem : Section11aItem → Section11aContent
  | .i => .definesTwoWayContract
  | .ii => .setsTwoWayPlayerSalary
  | .iii => .barsBonusesDeferralsAndLoans
  | .iv => .requiresExhibit1BSentence
  | .v => .permitsAdvanceWithPaymentSchedule

-- Art. II §3(d)(i) (PDF page 41): "the only such amendment [to the payment
-- schedule] that shall be permitted with respect to any Season in which the
-- player's Compensation is not greater than the Minimum Player Salary shall
-- be as described in Section 6(g) or Section 11(a)(ii) below".
/-- Finding TW-1: Art. II §3(d)(i) cites the salary formula, not the Advance
of §11(a)(v), which is the Two-Way twin of the §6(g) Advance. -/
theorem section3d_citesSalaryFormulaNotAdvance :
    describeSection11aItem .ii ≠ .permitsAdvanceWithPaymentSchedule
      ∧ describeSection11aItem .v = .permitsAdvanceWithPaymentSchedule := by
  decide

/-! ## §11(b)(ii): Active List games -/

/-- A Two-Way Player's Active List games in one Regular Season. -/
structure ActiveListRecord where
  /-- Games on any Active List earlier in the Season, under other Contracts. -/
  gamesBeforeThisContract : Nat
  gamesUnderThisContract : Nat
  deriving DecidableEq, Repr

/-- Three ways to combine the 50-game cap with the prorated limit of §11(b)(ii). -/
inductive GameCountReading where
  /-- Only games under the current Two-Way Contract count against its limit. -/
  | perContract
  /-- All of the player's games this Season count against the prorated limit. -/
  | seasonTotalAgainstProratedLimit
  /-- All games count against 50, and games under this Contract against the prorated limit. -/
  | seasonTotalAgainstFifty
  deriving DecidableEq, Repr

-- Art. II §11(b)(ii)
/-- Returns how many more games the player may spend on the Active List. -/
def computeRemainingActiveGames (reading : GameCountReading) (contractLimit : Nat)
    (record : ActiveListRecord) : Nat :=
  let seasonTotal := record.gamesBeforeThisContract + record.gamesUnderThisContract
  match reading with
  | .perContract => contractLimit - record.gamesUnderThisContract
  | .seasonTotalAgainstProratedLimit => contractLimit - seasonTotal
  | .seasonTotalAgainstFifty =>
    Nat.min (contractLimit - record.gamesUnderThisContract) (50 - seasonTotal)

/-- A player active for 30 games on his first Two-Way Contract, then waived. -/
def waivedAfterThirtyGames : ActiveListRecord := ⟨30, 0⟩

/-- Finding TW-2: a player waived after 30 games who signs a new Two-Way
Contract with 87 of 174 days left gets a limit of 25. The three readings
then allow 25, 0, or 20 more games. -/
theorem activeListReadings_disagree :
    computeTwoWayActiveListLimit 87 174 = 25
      ∧ computeRemainingActiveGames .perContract 25 waivedAfterThirtyGames = 25
      ∧ computeRemainingActiveGames .seasonTotalAgainstProratedLimit 25
          waivedAfterThirtyGames = 0
      ∧ computeRemainingActiveGames .seasonTotalAgainstFifty 25
          waivedAfterThirtyGames = 20 := by
  decide

/-! ## §11(c): Compensation protection -/

-- Art. II §11(c)(ii)
/-- Returns the Maximum Two-Way Protection Amount for a Season.

Returns $75,000 when the 2023-24 Salary Cap is zero, which no real Season has. -/
def computeMaximumTwoWayProtectionAmount (salaryCap salaryCap2023 : Dollars) : Dollars :=
  if salaryCap2023.amount = 0 then 75000
  else ⟨75000 * salaryCap.amount / salaryCap2023.amount⟩

/-- Two readings of "the Regular Season" in the proviso of §11(c)(i). -/
inductive ProvisoReading where
  /-- The Regular Season under way when the Contract is signed, for every Season. -/
  | signingSeasonForAllSeasons
  /-- The Regular Season of the Season whose protection is measured. -/
  | measuredSeasonOnly
  deriving DecidableEq, Repr

-- Art. II §11(c)(i): "provided that if such Contract is signed after the
-- first day of the Regular Season, the maximum amount of aggregate Base
-- Compensation protection for such Season is fifty percent (50%) of the
-- Base Compensation". The "In addition" clause is not modeled.
/-- Returns the maximum protection for one Season of a Two-Way Contract.

`seasonIndex` is 0 for the first Season of the Contract. -/
def computeMaximumProtection (reading : ProvisoReading) (signing : SigningTime)
    (seasonIndex : Nat) (baseCompensation maximumTwoWayProtection : Dollars) : Dollars :=
  let signedAfterFirstDay :=
    match signing with
    | .beforeRegularSeason => false
    | .duringRegularSeason day => 1 < day.index
  let provisoApplies :=
    match reading with
    | .signingSeasonForAllSeasons => signedAfterFirstDay
    | .measuredSeasonOnly => signedAfterFirstDay && seasonIndex == 0
  if provisoApplies then ⟨baseCompensation.amount / 2⟩ else maximumTwoWayProtection

/-- The 2024-25 Two-Way Player Salary: half the $1,157,153 zero-year minimum. -/
def fullTwoWaySalary2024 : Dollars := 578576

/-- The 2024-25 Maximum Two-Way Protection Amount, from Salary Caps of
$140,588,000 and $136,021,000. -/
theorem maximumProtection2024 :
    computeMaximumTwoWayProtectionAmount 140588000 136021000 = 77518 := by
  decide

/-- Finding TW-3: the second Season of a two-Season Contract signed on day 2
of the first Regular Season may protect $289,288 or only $77,518. -/
theorem secondSeasonProtection_dependsOnReading :
    computeMaximumProtection .signingSeasonForAllSeasons (.duringRegularSeason ⟨2⟩) 1
        fullTwoWaySalary2024 77518 = 289288
      ∧ computeMaximumProtection .measuredSeasonOnly (.duringRegularSeason ⟨2⟩) 1
        fullTwoWaySalary2024 77518 = 77518 := by
  decide

/-! ## §11(a)(ii) and §6(a): which scale a later Season uses -/

/-- Two ways to find the zero-year amount for a later Season of a Two-Way Contract. -/
inductive ScaleYearReading where
  /-- §6(a): the scale of the first Season, read in the column of the Contract year. -/
  | firstSeasonScaleByContractYear
  /-- The scale of the Season being paid, read in the "Year 1" column. -/
  | paidSeasonScaleYearOne
  deriving DecidableEq, Repr

-- Art. II §11(a)(ii): "for a player with zero (0) Years of Service
-- (irrespective of how many Years of Service the player has accrued prior
-- to the Contract or accrues during the term of the Contract)".
/-- Returns the Exhibit C cell behind the Two-Way Player Salary for a Contract Season.

`contractSeasonNumber` is 1-based. The row is always zero Years of Service.
The cell shape is the same in every year's adjusted scale. -/
def lookupTwoWayScaleCell (reading : ScaleYearReading) (contractSeasonNumber : Nat) :
    ScaleCell :=
  match reading with
  | .firstSeasonScaleByContractYear => lookupBaselineCell ⟨0⟩ contractSeasonNumber
  | .paidSeasonScaleYearOne => lookupBaselineCell ⟨0⟩ 1

/-- Finding TW-4: under the §6(a) reading, the second Season of a two-Season
Two-Way Contract points to a blank cell, because §11(a)(ii) pins the row at
zero Years of Service. -/
theorem secondSeasonScaleCell_isBlank :
    lookupTwoWayScaleCell .firstSeasonScaleByContractYear 2 = .blank
      ∧ lookupTwoWayScaleCell .paidSeasonScaleYearOne 2 = .amount ⟨1017781⟩ := by
  decide

/-! ## §11(d)-(e): term and eligibility -/

-- Art. II §11(d): at most two Seasons, with no Option Year or Early
-- Termination Option. The type has no way to express either.
/-- The term of a Two-Way Contract. -/
inductive TwoWayTerm where
  | oneSeason
  | twoSeasons
  deriving DecidableEq, Repr

/-- Returns the number of Seasons in a term. -/
def TwoWayTerm.countSeasons : TwoWayTerm → Nat
  | .oneSeason => 1
  | .twoSeasons => 2

-- Art. II §11(e)(i): "No Team may sign a player to a Two-Way Contract after
-- March 4 of any Season." Months 7-12 precede March in a Season.
/-- Holds when a signing date is on or before March 4 of its Season. -/
def isOnOrBeforeSigningDeadline (date : Date) : Bool :=
  date.month ≥ 7 || date.month ≤ 2 || (date.month == 3 && date.day ≤ 4)

-- Art. II §11(e)(ii). A Year of Service is credited at the end of the Salary
-- Cap Year (Art. I §1(iiii)), so a Contract of n Seasons can reach the
-- current count plus n - 1 while it runs.
/-- Holds when the Years of Service rule of §11(e)(ii) lets a player sign.

`idleRosterSeasonCredited` holds when a credited Season had no game played
but a full Regular Season on a roster. -/
def isServiceEligible (yearsOfService : YearsOfService) (term : TwoWayTerm)
    (idleRosterSeasonCredited : Bool) : Bool :=
  yearsOfService.count + term.countSeasons - 1 < 4
    || (yearsOfService.count == 4 && term == .oneSeason && idleRosterSeasonCredited)

/-- The §11(e)(ii) example: three Years of Service bar a two-Season term only. -/
theorem threeYearExample_matches :
    isServiceEligible ⟨3⟩ .twoSeasons false = false
      ∧ isServiceEligible ⟨3⟩ .oneSeason false = true := by
  decide

-- Art. II §11(e)(iii)
/-- Holds when a new Two-Way term keeps the player within three Salary Cap
Years under Two-Way Contracts with the Team. -/
def isWithinThreeCapYears (priorCapYearsWithTeam : List Nat) (newCapYears : List Nat) :
    Bool :=
  ((priorCapYearsWithTeam ++ newCapYears).eraseDups).length ≤ 3

/-- The §11(e)(iii) example: a completed two-year Contract bars another two-year one. -/
theorem threeCapYearExample_matches :
    isWithinThreeCapYears [2023, 2024] [2025, 2026] = false
      ∧ isWithinThreeCapYears [2023, 2024] [2025] = true := by
  decide

/-! ## §11(f): Standard NBA Contract Conversion Option -/

/-- A moment in a Salary Cap Year covered by the Two-Way Contract. -/
inductive ConversionMoment where
  | offSeasonFromJuly1
  | regularSeasonBeforeLastGame
  | fromStartOfLastGame
  deriving DecidableEq, Repr

-- Art. II §11(f): "beginning on July 1 and ending just prior to the start of
-- the Team's last Regular Season game in each Salary Cap Year".
/-- Holds when the Team may exercise the Standard NBA Contract Conversion Option. -/
def mayExerciseConversion : ConversionMoment → Bool
  | .offSeasonFromJuly1 => true
  | .regularSeasonBeforeLastGame => true
  | .fromStartOfLastGame => false

/-- Two readings of when a converted Contract is "entered into" for Art. I §1(kk)(ii). -/
inductive ConversionEntryReading where
  /-- The converted Contract is the original Two-Way Contract. -/
  | originalSigningDate
  /-- The converted Contract is a new Contract from the exercise date. -/
  | exerciseDate
  deriving DecidableEq, Repr

-- Art. II §11(f) and Art. I §1(kk)(ii). The converted term starts on the
-- exercise date, so it covers less than the entire Regular Season.
/-- Returns the first-Season Minimum Player Salary of a converted Contract. -/
def computeConvertedMinimum (reading : ConversionEntryReading) (annual : Dollars)
    (calendar : RegularSeasonCalendar) (originalSigning : SigningTime)
    (exerciseDay : RegularSeasonDay) : Dollars :=
  let entryDay :=
    match reading with
    | .originalSigningDate => originalSigning.toCountingDay
    | .exerciseDate => exerciseDay
  computeMinimumPlayerSalary annual calendar .includeSigningDay (.partialSeason entryDay)

/-- Finding TW-5: converting on day 120 of 174 a zero-year Two-Way Contract
signed in the off-season yields the full $1,119,563 or a prorated $353,884. -/
theorem convertedMinimum_dependsOnEntryDate :
    computeConvertedMinimum .originalSigningDate zeroYearMinimum2023 calendar174
        .beforeRegularSeason ⟨120⟩ = 1119563
      ∧ computeConvertedMinimum .exerciseDate zeroYearMinimum2023 calendar174
        .beforeRegularSeason ⟨120⟩ = 353884 := by
  decide

/-! ## Cross-references into §11 -/

/-- What each subsection of Art. II §11 governs. -/
inductive Section11Content where
  | setsSalary
  | limitsRoster
  | limitsProtection
  | limitsTerm
  | setsEligibility
  | convertsTwoWayToStandard
  | grantsExclusiveRightsToSignStandard
  | convertsExhibit10ToTwoWay
  deriving DecidableEq, Repr

-- Art. II §11(a)-(h), PDF pages 74-81
/-- Returns what a subsection of Art. II §11 governs, if it exists. -/
def describeSection11 : Char → Option Section11Content
  | 'a' => some .setsSalary
  | 'b' => some .limitsRoster
  | 'c' => some .limitsProtection
  | 'd' => some .limitsTerm
  | 'e' => some .setsEligibility
  | 'f' => some .convertsTwoWayToStandard
  | 'g' => some .grantsExclusiveRightsToSignStandard
  | 'h' => some .convertsExhibit10ToTwoWay
  | _ => none

-- Art. VII §2(d)(1)(i)(F)(1) (PDF page 205): "a Standard NBA Contract
-- between a Team and a Two-Way Player (either signed pursuant to Article II,
-- Section 11(h), or the result of the exercise of a Standard NBA Contract
-- Conversion Option)".
/-- Finding SC-1 (second half): the Tax Team Salary rule cites §11(h), which
produces a Two-Way Contract, for the signing of a Standard NBA Contract,
which §11(g) governs. -/
theorem artVII_citesExhibit10Conversion :
    describeSection11 'h' = some .convertsExhibit10ToTwoWay
      ∧ describeSection11 'g' = some .grantsExclusiveRightsToSignStandard := by
  decide

end NbaCba.ArticleII.TwoWayContracts
