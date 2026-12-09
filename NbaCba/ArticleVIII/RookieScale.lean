import NbaCba.Core
import NbaCba.ArticleII.MinimumSalary
import NbaCba.ArticleII.MaximumSalary

/-!
# Rookie Scale (Art. VIII, Exhibit B, Art. I §1(hhh)-(jjj))

This module models the Rookie Salary Scale, the 80%-120% band of Art. VIII
§1(c), the forfeiture adjustment of §1(b)(ii), the daily reduction of
§1(b)(i), and the later-signed First Round Pick rule of §2. It records where
the text conflicts or leaves gaps. See `docs/findings/rookie-scale.md`.

Conventions local to this module:

- A percentage of a Rookie Scale Amount rounds down to a whole dollar. The
  CBA states no rounding rule for these amounts (finding RS-7).
- The 80% floor and the 120% ceiling of §1(c)(i) are compared exactly,
  without rounding, by cross-multiplying with 100.
-/

namespace NbaCba.ArticleVIII.RookieScale

open NbaCba
open NbaCba.ArticleII.MinimumSalary
open NbaCba.ArticleII.MaximumSalary

/-! ## Exhibit B: Baseline Rookie Salary Scale -/

-- Exhibit B (PDF page B-1); Art. I §1(hhh)-(iii)
/-- The amounts and percentages that a Rookie Salary Scale lists for one pick. -/
structure ScaleRow where
  firstYearSalary : Dollars
  secondYearSalary : Dollars
  thirdYearOptionSalary : Dollars
  /-- "4th Year Option: Percentage Increase Over 3rd Year Salary", in tenths
  of a percent (26.1% is 261). -/
  fourthYearRaisePerMille : Nat
  /-- "Qualifying Offer: Percentage Increase Over 4th Year Salary", in tenths
  of a percent. -/
  qualifyingOfferRaisePerMille : Nat
  deriving DecidableEq, Repr

/-- Builds a row from the five printed numbers of Exhibit B. -/
def makeScaleRow (first second third fourthRaise qualifyingRaise : Nat) : ScaleRow :=
  ⟨⟨first⟩, ⟨second⟩, ⟨third⟩, fourthRaise, qualifyingRaise⟩

/-- A Rookie Salary Scale. Entry `i` belongs to selection number `i + 1`.

The length is not fixed at 30, because the forfeiture rule of §1(b)(ii)
produces shorter scales. -/
abbrev RookieSalaryScale := List ScaleRow

-- Exhibit B (PDF page B-1). The table is headed "($000'S)" but prints whole
-- dollars (finding RS-5). Every number was checked against the PDF.
/-- The Baseline Rookie Salary Scale, in whole dollars, for picks 1 to 30. -/
def baselineRookieScale : RookieSalaryScale :=
  [ makeScaleRow 9212600 9673400 10134000 261 400,
    makeScaleRow 8242700 8655000 9067200 262 405,
    makeScaleRow 7402200 7772100 8142400 264 412,
    makeScaleRow 6673700 7007500 7341300 265 419,
    makeScaleRow 6043500 6345400 6647700 267 426,
    makeScaleRow 5489000 5763400 6038100 268 434,
    makeScaleRow 5010800 5261500 5511800 270 441,
    makeScaleRow 4590500 4820100 5049600 272 448,
    makeScaleRow 4219600 4430800 4641700 274 455,
    makeScaleRow 4008600 4209000 4409300 275 462,
    makeScaleRow 3808200 3998700 4189200 327 469,
    makeScaleRow 3617900 3798900 3979800 378 476,
    makeScaleRow 3436900 3608900 3780700 429 483,
    makeScaleRow 3265300 3428500 3591900 481 491,
    makeScaleRow 3101700 3256800 3411900 533 498,
    makeScaleRow 2946800 3094100 3241600 534 505,
    makeScaleRow 2799300 2939300 3079300 536 512,
    makeScaleRow 2659500 2792300 2925400 538 519,
    makeScaleRow 2539700 2666600 2793900 540 526,
    makeScaleRow 2438000 2559900 2681600 542 533,
    makeScaleRow 2340500 2457600 2574700 593 541,
    makeScaleRow 2247000 2359300 2471600 645 548,
    makeScaleRow 2157200 2265200 2372700 697 555,
    makeScaleRow 2071000 2174500 2278100 749 562,
    makeScaleRow 1987900 2087200 2186900 801 569,
    makeScaleRow 1922100 2018100 2114200 803 576,
    makeScaleRow 1866600 1960000 2053500 804 583,
    makeScaleRow 1855000 1948100 2040700 805 590,
    makeScaleRow 1841700 1933700 2025900 805 600,
    makeScaleRow 1828300 1919600 2011300 805 600 ]

-- Art. VIII §1(b)(i): "a First Round Pick's applicable Rookie Scale Amounts
-- are determined by the player's selection number in the NBA Draft"
/-- A selection number in the first round of an NBA Draft, counted from 1. -/
structure SelectionNumber where
  value : Nat
  positive : 0 < value := by decide
  deriving Repr

-- Art. VIII §1(b)(i)
/-- Returns the scale row for a selection number, or `none` if the scale has
no row for it. -/
def lookupScaleRow (scale : RookieSalaryScale) (selection : SelectionNumber) :
    Option ScaleRow :=
  scale[selection.value - 1]?

/-! ## Rookie Scale Amounts by Contract Season -/

-- Art. VIII §1(a)
/-- The four Seasons of a Rookie Scale Contract under §1(a). -/
inductive RookieContractSeason where
  | first
  | second
  /-- The third Season, the first Option Year. -/
  | firstOptionYear
  /-- The fourth Season, the second Option Year. -/
  | secondOptionYear
  deriving DecidableEq, Repr

-- Art. I §1(iii): Rookie Scale Amounts are "the Salary amounts set forth in"
-- the scale. Exhibit B sets forth Salary amounts for three Seasons only.
/-- Returns the Rookie Scale Amount that the scale literally lists for a
Season, or `none` when it lists only a percentage. -/
def lookupListedScaleAmount (row : ScaleRow) : RookieContractSeason → Option Dollars
  | .first => some row.firstYearSalary
  | .second => some row.secondYearSalary
  | .firstOptionYear => some row.thirdYearOptionSalary
  | .secondOptionYear => none

-- Art. VIII §1(c)(iii)
/-- Returns a salary raised by a percentage given in tenths of a percent. -/
def raiseByPerMille (salary : Dollars) (raisePerMille : Nat) : Dollars :=
  salary + (Ratio.perMille raisePerMille).applyFloor salary

-- Art. VIII §1(c)(i)(A): "eighty percent (80%) of the applicable Rookie
-- Scale Amount"
/-- Returns whether a Salary is at least 80% of a Rookie Scale Amount. -/
def meetsEightyPercentFloor (scaleAmount salary : Dollars) : Bool :=
  decide (80 * scaleAmount.amount ≤ 100 * salary.amount)

-- Art. VIII §1(c)(i)(1): "in no event may Salary plus Unlikely Bonuses ...
-- exceed one hundred twenty percent (120%) of the applicable Rookie Scale
-- Amount"
/-- Returns whether a Salary plus Unlikely Bonuses stays within 120% of a
Rookie Scale Amount. -/
def meetsHundredTwentyPercentCeiling (scaleAmount salaryPlusUnlikely : Dollars) : Bool :=
  decide (100 * salaryPlusUnlikely.amount ≤ 120 * scaleAmount.amount)

/-! ## RS-1: Later-signed contracts are Rookie Scale Contracts by definition -/

-- Art. VIII §2; Art. I §1(jjj)
/-- The routes by which a First Round Pick can sign with the Team holding his
draft rights. -/
inductive SigningRoute where
  /-- Art. VIII §1. -/
  | sectionOne
  /-- Art. VIII §2(a): "a Rookie Scale Contract in accordance with Section 1". -/
  | sectionTwoA
  /-- Art. VIII §2(b): a Contract of three or more Seasons above 120%. -/
  | sectionTwoB
  deriving DecidableEq, Repr

-- Art. I §1(jjj): "the initial Uniform Player Contract entered into, in
-- accordance with Article VIII, Section 1 or 2, between a First Round Pick
-- and the Team that holds his draft rights"
/-- Returns whether the initial Contract signed by a route is a Rookie Scale
Contract under the definition. -/
def isRookieScaleContractByDefinition : SigningRoute → Bool
  | .sectionOne => true
  | .sectionTwoA => true
  | .sectionTwoB => true

/-- The terms of an initial Contract that Art. VIII §1 and §2 constrain.

Base Compensation is a component of Salary (Art. I §1(g), §1(lll)), so the
first-Season Base Compensation never exceeds the first-Season Salary plus
Unlikely Bonuses. -/
structure InitialContractTerms where
  /-- Seasons covered, not counting Option Years. -/
  seasonsExcludingOptionYears : Nat
  teamOptionYears : Nat
  firstSeasonBaseCompensation : Dollars
  firstSeasonSalaryPlusUnlikelyBonuses : Dollars
  baseCompensationWithinSalary :
    firstSeasonBaseCompensation ≤ firstSeasonSalaryPlusUnlikelyBonuses

-- Art. VIII §1(a): "Each Rookie Scale Contract ... shall cover a period of
-- two (2) Seasons, but shall have an Option in favor of the Team for the
-- player's third Season and a second Option ... for the player's fourth Season"
/-- Holds when the Contract has the two-plus-two shape of §1(a). -/
def HasSectionOneShape (terms : InitialContractTerms) : Prop :=
  terms.seasonsExcludingOptionYears = 2 ∧ terms.teamOptionYears = 2

-- Art. VIII §1(c)(i)(1)
/-- Holds when the first Season respects the 120% ceiling of §1(c)(i)(1). -/
def RespectsSectionOneCeiling (firstYearScaleAmount : Dollars)
    (terms : InitialContractTerms) : Prop :=
  100 * terms.firstSeasonSalaryPlusUnlikelyBonuses.amount
    ≤ 120 * firstYearScaleAmount.amount

-- Art. VIII §2(b): "a Contract covering no fewer than three (3) Seasons (not
-- including any Option Year) that provides for Base Compensation in the first
-- Season greater than one hundred twenty percent (120%) of the applicable
-- first-year Rookie Scale Amount"
/-- Holds when the Contract meets the term and amount of §2(b). -/
def SatisfiesSectionTwoB (firstYearScaleAmount : Dollars)
    (terms : InitialContractTerms) : Prop :=
  3 ≤ terms.seasonsExcludingOptionYears
    ∧ 120 * firstYearScaleAmount.amount < 100 * terms.firstSeasonBaseCompensation.amount

/-- Finding RS-1: a §2(b) Contract is a Rookie Scale Contract by Art. I
§1(jjj), yet every §2(b) Contract breaks both the term of §1(a) and the 120%
ceiling of §1(c)(i)(1), which apply to "each" Rookie Scale Contract. -/
theorem sectionTwoBContract_violatesSectionOne
    (firstYearScaleAmount : Dollars) (terms : InitialContractTerms)
    (twoB : SatisfiesSectionTwoB firstYearScaleAmount terms) :
    isRookieScaleContractByDefinition .sectionTwoB = true
      ∧ ¬ HasSectionOneShape terms
      ∧ ¬ RespectsSectionOneCeiling firstYearScaleAmount terms := by
  have withinSalary := (Dollars.le_iff_amount _ _).mp terms.baseCompensationWithinSalary
  unfold SatisfiesSectionTwoB at twoB
  unfold HasSectionOneShape RespectsSectionOneCeiling
  refine ⟨rfl, ?_, ?_⟩ <;> omega

/-! ## RS-2 and RS-3: Forfeited first round picks -/

-- Art. VIII §1(b)(ii)(A): "if more than three picks are forfeited, additional
-- Rookie Scale Amounts shall be removed ... in accordance with the foregoing
-- procedure"
/-- Two continuations of the removal pattern 15, 16, 14 past three picks. -/
inductive RemovalOrderReading where
  /-- Keep alternating: 17, then 13, then 18, then 12, ... -/
  | followingFirst
  /-- Grow symmetrically from the preceding side: 13, then 17, ... -/
  | precedingFirst
  deriving DecidableEq, Repr

-- Art. VIII §1(b)(ii)(A)
/-- Returns the pick whose amounts the `removalIndex`-th forfeiture removes,
counting from 0. The first three are fixed by the text. -/
def computeRemovedPick (reading : RemovalOrderReading) (removalIndex : Nat) : Nat :=
  match removalIndex with
  | 0 => 15
  | 1 => 16
  | 2 => 14
  | index + 3 =>
    let distance := (index + 4) / 2
    let isOddIndex := (index + 3) % 2 == 1
    match reading, isOddIndex with
    | .followingFirst, true => 15 + distance
    | .followingFirst, false => 15 - distance
    | .precedingFirst, true => 15 - distance
    | .precedingFirst, false => 15 + distance

/-- Lists the picks whose amounts are removed when `forfeitedCount` first
round picks are forfeited. -/
def listRemovedPicks (reading : RemovalOrderReading) (forfeitedCount : Nat) : List Nat :=
  (List.range forfeitedCount).map (computeRemovedPick reading)

/-- Drops the rows of the given picks; `nextPick` is the pick of the head row. -/
def dropPickRows (removedPicks : List Nat) (nextPick : Nat) :
    RookieSalaryScale → RookieSalaryScale
  | [] => []
  | row :: rest =>
    if removedPicks.contains nextPick then dropPickRows removedPicks (nextPick + 1) rest
    else row :: dropPickRows removedPicks (nextPick + 1) rest

-- Art. VIII §1(b)(ii)(A)-(B)
/-- Returns the scale adjusted for forfeited picks, renumbered from pick 1. -/
def removeForfeitedAmounts (reading : RemovalOrderReading) (forfeitedCount : Nat)
    (scale : RookieSalaryScale) : RookieSalaryScale :=
  dropPickRows (listRemovedPicks reading forfeitedCount) 1 scale

/-- Checked property: both readings match the text for one to three
forfeitures, and the §1(b)(ii)(B) example holds: with one forfeiture, the
first 14 picks are unchanged and picks 15 to 29 take the old picks 16 to 30. -/
theorem forfeitureRule_matchesText (reading : RemovalOrderReading) :
    listRemovedPicks reading 1 = [15]
      ∧ listRemovedPicks reading 2 = [15, 16]
      ∧ listRemovedPicks reading 3 = [15, 16, 14]
      ∧ (removeForfeitedAmounts reading 1 baselineRookieScale).take 14
        = baselineRookieScale.take 14
      ∧ (removeForfeitedAmounts reading 1 baselineRookieScale).drop 14
        = baselineRookieScale.drop 15 := by
  cases reading <;> decide

/-- Finding RS-3: the two continuations of the removal pattern disagree on
the fourth forfeited pick. -/
theorem fourthForfeitureRemoval_ambiguous :
    listRemovedPicks .followingFirst 4 = [15, 16, 14, 17]
      ∧ listRemovedPicks .precedingFirst 4 = [15, 16, 14, 13] := by
  decide

-- Art. I §1(iii)(ii): "the Salary amounts set forth in the preceding Salary
-- Cap Year's Rookie Salary Scale adjusted by applying the percentage increase
-- in the Salary Cap". The percentages carry over unchanged.
/-- Returns the next Salary Cap Year's scale, chained from the preceding one. -/
def adjustScaleForNextYear (previousCap currentCap : Dollars)
    (scale : RookieSalaryScale) : RookieSalaryScale :=
  let adjust := fun (amount : Dollars) =>
    adjustScaleAmount .floorExactRatio amount previousCap currentCap
  scale.map fun row =>
    { row with
      firstYearSalary := adjust row.firstYearSalary
      secondYearSalary := adjust row.secondYearSalary
      thirdYearOptionSalary := adjust row.thirdYearOptionSalary }

/-- The scale of a Salary Cap Year after one first round pick is forfeited. -/
def scaleAfterOneForfeiture : RookieSalaryScale :=
  removeForfeitedAmounts .followingFirst 1 baselineRookieScale

/-- The following year's scale, chained literally from `scaleAfterOneForfeiture`. -/
def scaleYearAfterForfeiture : RookieSalaryScale :=
  adjustScaleForNextYear salaryCap2022 exampleSalaryCap2023 scaleAfterOneForfeiture

/-- Finding RS-2: because each year's amounts derive from the preceding
year's adjusted scale, a forfeiture removes the 15th pick's amounts for good.
The next year's scale has 29 rows and no amount for the 30th pick. -/
theorem forfeitureRemoval_carriesIntoLaterYears :
    scaleYearAfterForfeiture.length = 29
      ∧ lookupScaleRow scaleYearAfterForfeiture ⟨30, by decide⟩ = none
      ∧ (lookupScaleRow scaleYearAfterForfeiture ⟨15, by decide⟩).map
          (·.firstYearSalary)
        = some (adjustScaleAmount .floorExactRatio ⟨2946800⟩ salaryCap2022
          exampleSalaryCap2023) := by
  decide

/-! ## RS-4: No Rookie Scale Amount for the second Option Year -/

/-- Two readings of "the Rookie Scale Amount applicable to the ninth player"
for the Fourth Year Salary of Art. XI §1(e)(ii)(A)-(B). -/
inductive FourthYearAmountReading where
  /-- The third-year amount raised by the 4th Year Option percentage. -/
  | derivedFromRaise
  /-- The last amount the scale lists, the 3rd Year Option Salary. -/
  | lastListedAmount
  deriving DecidableEq, Repr

-- Art. XI §1(e)(ii)(A)-(B)
/-- Returns the fourth-year Rookie Scale Amount under a reading. -/
def computeFourthYearScaleAmount (reading : FourthYearAmountReading) (row : ScaleRow) :
    Dollars :=
  match reading with
  | .derivedFromRaise => raiseByPerMille row.thirdYearOptionSalary row.fourthYearRaisePerMille
  | .lastListedAmount => row.thirdYearOptionSalary

-- Art. XI §1(e)(ii)(A): "the Fourth Year Salary of the ninth player shall be
-- deemed to equal one hundred twenty percent (120%) of the Rookie Scale
-- Amount applicable to the ninth player"
/-- Returns the Qualifying Offer that a Starter Criteria player receives, from
the ninth pick's row. -/
def computeStarterQualifyingOffer (reading : FourthYearAmountReading)
    (ninthRow : ScaleRow) : Dollars :=
  let deemedFourthYearSalary :=
    (Ratio.percent 120).applyFloor (computeFourthYearScaleAmount reading ninthRow)
  raiseByPerMille deemedFourthYearSalary ninthRow.qualifyingOfferRaisePerMille

-- Art. VIII §1(c)(iii); Art. XI §1(e)(ii)
/-- Returns a player's own Qualifying Offer when his third-year Salary is at
the 120% ceiling. -/
def computeCeilingQualifyingOffer (row : ScaleRow) : Dollars :=
  let thirdYearSalary := (Ratio.percent 120).applyFloor row.thirdYearOptionSalary
  let fourthYearSalary := raiseByPerMille thirdYearSalary row.fourthYearRaisePerMille
  raiseByPerMille fourthYearSalary row.qualifyingOfferRaisePerMille

/-- The ninth pick's baseline row. -/
def ninthPickRow : ScaleRow := makeScaleRow 4219600 4430800 4641700 274 455

/-- The tenth pick's baseline row. -/
def tenthPickRow : ScaleRow := makeScaleRow 4008600 4209000 4409300 275 462

/-- Finding RS-4: Exhibit B lists no amount for the fourth Season, but the
120% ceiling, the §1(d) trade bonus limit, and Art. XI §1(e)(ii) all use one.
The two readings give different Starter Criteria Qualifying Offers, and under
the second one a tenth pick who meets the Starter Criteria receives less than
his own Qualifying Offer would be. -/
theorem fourthYearScaleAmount_missing :
    lookupScaleRow baselineRookieScale ⟨9, by decide⟩ = some ninthPickRow
      ∧ lookupScaleRow baselineRookieScale ⟨10, by decide⟩ = some tenthPickRow
      ∧ lookupListedScaleAmount ninthPickRow .secondOptionYear = none
      ∧ computeStarterQualifyingOffer .derivedFromRaise ninthPickRow = 10325014
      ∧ computeStarterQualifyingOffer .lastListedAmount ninthPickRow = 8104408
      ∧ computeCeilingQualifyingOffer tenthPickRow = 9862986 := by
  decide

/-! ## RS-5: The Exhibit B unit label -/

/-- Two units in which the printed Exhibit B numbers could be read. -/
inductive PrintedUnit where
  | wholeDollars
  /-- The heading "($000'S)". -/
  | thousandsOfDollars
  deriving DecidableEq, Repr

-- Exhibit B heading "BASELINE ROOKIE SALARY SCALE ($000'S)"
/-- Returns the dollar value of a printed Exhibit B number. -/
def interpretPrintedAmount (unit : PrintedUnit) (printed : Dollars) : Dollars :=
  match unit with
  | .wholeDollars => printed
  | .thousandsOfDollars => ⟨printed.amount * 1000⟩

/-- Finding RS-5: read in thousands as the heading says, even the 80% floor
for the 30th pick exceeds the Maximum Annual Salary for a player with fewer
than seven Years of Service under the 2022-23 Salary Cap. Read in whole
dollars, it does not. -/
theorem exhibitB_unitLabel_inconsistent :
    let maximum := computeBaseMaximum .underSeven salaryCap2022 0
    let printed : Dollars := ⟨1828300⟩
    maximum.amount * 100 < 80 * (interpretPrintedAmount .thousandsOfDollars printed).amount
      ∧ 80 * (interpretPrintedAmount .wholeDollars printed).amount ≤ maximum.amount * 100 := by
  decide

/-! ## RS-6: Selection numbers past 30 -/

/-- Finding RS-6: the scale has no amount for a 31st first round pick, which
an expansion under Art. XL §1 would create. -/
theorem baselineScale_noThirtyFirstPick :
    baselineRookieScale.length = 30
      ∧ lookupScaleRow baselineRookieScale ⟨31, by decide⟩ = none := by
  decide

/-! ## RS-7 and RS-8: The daily reduction of an unsigned pick's amount -/

/-- Two ways to count the days of reduction under §1(b)(i). -/
inductive ReductionDayCount where
  /-- January 10 itself is the first day of reduction. -/
  | includesJanuaryTenth
  /-- The first reduction takes effect on January 11. -/
  | startsAfterJanuaryTenth
  deriving DecidableEq, Repr

/-- Two ways to round the daily reduction. -/
inductive ReductionRounding where
  /-- Multiply by the number of days, then round down once. -/
  | roundTotal
  /-- Round each day's reduction down, then multiply. -/
  | roundEachDay
  deriving DecidableEq, Repr

/-- The date of signing, relative to January 10 of the Regular Season. -/
structure ReductionTiming where
  regularSeasonDays : Nat
  regularSeasonDaysPositive : 0 < regularSeasonDays := by decide
  /-- Days elapsed since January 10; 0 on January 10. -/
  daysSinceJanuaryTenth : Nat

-- Art. VIII §1(b)(i): "beginning on January 10 of each Season, an unsigned
-- First Round Pick's applicable Rookie Scale Amount for such Season shall be
-- reduced daily through the end of the Regular Season by an amount equal to
-- the applicable Rookie Scale Amount ... multiplied by a fraction, the
-- numerator of which is one (1) and the denominator of which is the total
-- number of days in such Regular Season"
/-- Returns the reduced Rookie Scale Amount on a signing date. -/
def computeReducedScaleAmount (dayCount : ReductionDayCount) (rounding : ReductionRounding)
    (timing : ReductionTiming) (scaleAmount : Dollars) : Dollars :=
  let reductionDays := match dayCount with
    | .includesJanuaryTenth => timing.daysSinceJanuaryTenth + 1
    | .startsAfterJanuaryTenth => timing.daysSinceJanuaryTenth
  let reduction := match rounding with
    | .roundTotal => scaleAmount.amount * reductionDays / timing.regularSeasonDays
    | .roundEachDay => reductionDays * (scaleAmount.amount / timing.regularSeasonDays)
  ⟨scaleAmount.amount - reduction⟩

/-- A signing 30 days after January 10 in a 174-day Regular Season. -/
def februaryNinthSigning : ReductionTiming :=
  { regularSeasonDays := 174, daysSinceJanuaryTenth := 30 }

/-- Finding RS-7: the day count and the rounding of the daily reduction change
the first pick's first-year amount. -/
theorem dailyReduction_conventionsDiffer :
    computeReducedScaleAmount .includesJanuaryTenth .roundTotal februaryNinthSigning 9212600
        = 7571275
      ∧ computeReducedScaleAmount .includesJanuaryTenth .roundEachDay februaryNinthSigning
          9212600 = 7571305
      ∧ computeReducedScaleAmount .startsAfterJanuaryTenth .roundTotal februaryNinthSigning
          9212600 = 7624221 := by
  decide

/-- A signing on the last day of the 2023-24 Regular Season: January 10 to
April 14, 2024 is 96 days counting both ends. -/
def lastDaySigning : ReductionTiming :=
  { regularSeasonDays := 174, daysSinceJanuaryTenth := 95 }

/-- Finding RS-8: for the 30th pick signing on the last Regular Season day,
120% of the reduced amount is below the full Exhibit C minimum for 0 Years
of Service under every convention. If Art. II §6(a) demands the full scale
amount of a multi-Season Contract (finding MIN-8), no first-Season Salary
satisfies both rules. -/
theorem lateSigning_noValidSalary (dayCount : ReductionDayCount)
    (rounding : ReductionRounding) (salary : Dollars) :
    lookupBaselineCell ⟨0⟩ 1 = .amount ⟨1017781⟩
      ∧ ¬ (satisfiesScaleFloor ⟨1017781⟩ salary = true
        ∧ meetsHundredTwentyPercentCeiling
          (computeReducedScaleAmount dayCount rounding lastDaySigning 1828300) salary
          = true) := by
  refine ⟨by decide, ?_⟩
  intro ⟨floorMet, ceilingMet⟩
  simp only [satisfiesScaleFloor, meetsHundredTwentyPercentCeiling, decide_eq_true_eq,
    Dollars.le_iff_amount] at floorMet ceilingMet
  have reducedBound :
      (computeReducedScaleAmount dayCount rounding lastDaySigning 1828300).amount ≤ 848150 := by
    cases dayCount <;> cases rounding <;> decide
  show False
  have floorAmount : 1017781 ≤ salary.amount := floorMet
  omega

/-! ## Checked properties -/

/-- Returns whether every row is strictly above the next one in a column. -/
def isStrictlyDecreasing : List Nat → Bool
  | first :: second :: rest => decide (second < first) && isStrictlyDecreasing (second :: rest)
  | _ => true

/-- Returns whether a column never decreases from one row to the next. -/
def isNonDecreasing : List Nat → Bool
  | first :: second :: rest => decide (first ≤ second) && isNonDecreasing (second :: rest)
  | _ => true

/-- Checked property: every salary column, including the fourth-year amount
derived from the raise, falls strictly with the pick number, and both
percentage columns never fall. -/
theorem baselineScale_ordered :
    isStrictlyDecreasing (baselineRookieScale.map (·.firstYearSalary.amount)) = true
      ∧ isStrictlyDecreasing (baselineRookieScale.map (·.secondYearSalary.amount)) = true
      ∧ isStrictlyDecreasing (baselineRookieScale.map (·.thirdYearOptionSalary.amount)) = true
      ∧ isStrictlyDecreasing (baselineRookieScale.map
          (computeFourthYearScaleAmount .derivedFromRaise · |>.amount)) = true
      ∧ isNonDecreasing (baselineRookieScale.map (·.fourthYearRaisePerMille)) = true
      ∧ isNonDecreasing (baselineRookieScale.map (·.qualifyingOfferRaisePerMille)) = true := by
  decide

/-- Returns the in-Season Exhibit C amount for the `seasonNumber`-th Season of
a Rookie Scale Contract: `seasonNumber - 1` Years of Service, "Year
`seasonNumber`". Returns 0 for a blank cell. -/
def lookupInSeasonMinimum (seasonNumber : Nat) : Nat :=
  match lookupBaselineCell ⟨seasonNumber - 1⟩ seasonNumber with
  | .amount salary => salary.amount
  | .blank => 0

/-- Returns the listed amounts for the first three Seasons of a row. -/
def listListedAmounts (row : ScaleRow) : List Nat :=
  [row.firstYearSalary.amount, row.secondYearSalary.amount, row.thirdYearOptionSalary.amount]

/-- Checked property: for every pick and each of the first three Seasons,
120% of the baseline amount is at least the in-Season Exhibit C minimum, so
the floor and the ceiling of §1(c)(i) never cross. The in-Season cells are
non-blank. -/
theorem ceiling_coversMinimum :
    [1, 2, 3].all (fun season => decide (0 < lookupInSeasonMinimum season)) = true
      ∧ baselineRookieScale.all (fun row =>
        ((listListedAmounts row).zip [1, 2, 3]).all fun (amount, season) =>
          decide (100 * lookupInSeasonMinimum season ≤ 120 * amount)) = true := by
  decide

/-- Lists the picks whose 80% floor for a Season falls below the in-Season
Exhibit C minimum. -/
def listPicksBelowMinimum (season : RookieContractSeason) (seasonNumber : Nat) : List Nat :=
  ((baselineRookieScale.zip (List.range 30)).filter fun (row, _) =>
    match lookupListedScaleAmount row season with
    | some amount => decide (80 * amount.amount < 100 * lookupInSeasonMinimum seasonNumber)
    | none => false).map fun (_, index) => index + 1

/-- Checked property: the Minimum Player Salary, not the 80% floor, binds for
picks 25 to 30 in the second Season and picks 22 to 30 in the third. The
30th pick's 3rd Year Option Salary is itself below the in-Season minimum.
The "greater of" in §1(c)(i) absorbs both. -/
theorem minimumBinds_forLatePicks :
    listPicksBelowMinimum .first 1 = []
      ∧ listPicksBelowMinimum .second 2 = [25, 26, 27, 28, 29, 30]
      ∧ listPicksBelowMinimum .firstOptionYear 3 = [22, 23, 24, 25, 26, 27, 28, 29, 30]
      ∧ 2011300 < lookupInSeasonMinimum 3 := by
  decide

/-- Checked property: a fourth-year Salary raised from the 80% floor of the
third year is above every Exhibit C amount for 3 Years of Service. -/
theorem fourthYearFloor_coversMinimum :
    baselineRookieScale.all (fun row =>
      let floorThirdYear := (Ratio.percent 80).applyFloor row.thirdYearOptionSalary
      decide (2187451 ≤ (raiseByPerMille floorThirdYear row.fourthYearRaisePerMille).amount))
      = true := by
  decide

/-- Checked property: 120% of every baseline amount, including the derived
fourth-year amount, stays below 25% of the 2022-23 Salary Cap, the lowest
Maximum Annual Salary. Exhibits B and C and the Salary Cap grow by the same
percentage (Art. I §1(iii)), so the margin carries over to later years up to
rounding. -/
theorem ceiling_belowMaximum :
    baselineRookieScale.all (fun row =>
      (computeFourthYearScaleAmount .derivedFromRaise row).amount :: listListedAmounts row
        |>.all fun amount =>
          decide (120 * amount
            ≤ 100 * (computeBaseMaximum .underSeven salaryCap2022 0).amount)) = true := by
  decide

end NbaCba.ArticleVIII.RookieScale
