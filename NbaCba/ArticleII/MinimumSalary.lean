import NbaCba.Core

/-!
# Minimum Player Salary (Art. II §6, Art. I §1(ii)-(kk), Exhibit C)

This module models the minimum salary rules literally and records where the
text is ambiguous or leaves gaps. See `docs/findings/salary-limits.md`.

Conventions local to this module:

- A Regular Season day is a 1-based index into the Regular Season. An index
  past `totalDays` means a date after the last Regular Season day.
- Fractions of a Minimum Annual Salary round down to a whole dollar. The CBA
  does not state a rounding rule for these fractions.
-/

namespace NbaCba.ArticleII.MinimumSalary

open NbaCba

-- Art. I §1(iiii)
/-- The number of Years of Service credited to a player. -/
structure YearsOfService where
  count : Nat
  deriving DecidableEq, Repr

-- Art. I §1(iiii)
/-- The facts about one Season that decide whether it earns a Year of Service.

The record omits the Restricted Free Agent and disapproved-contract
exclusions, because the findings here do not need them. -/
structure SeasonServiceRecord where
  daysOnActiveOrInactiveList : Nat
  daysServicesWithheldAfterSeasonBegins : Nat
  deriving Repr

-- Art. I §1(iiii)
/-- Returns whether a Season earns one Year of Service.

A player earns credit for one or more days on a list, unless he withholds
services for more than thirty days after the Season begins. -/
def isYearOfServiceCredited (record : SeasonServiceRecord) : Bool :=
  decide (1 ≤ record.daysOnActiveOrInactiveList)
    && decide (record.daysServicesWithheldAfterSeasonBegins ≤ 30)

-- Art. I §1(iiii)
/-- Counts the Years of Service credited over a list of completed Seasons. -/
def countYearsOfService (records : List SeasonServiceRecord) : YearsOfService :=
  ⟨(records.filter isYearOfServiceCredited).length⟩

/-! ## Exhibit C: Baseline Minimum Annual Salary Scale -/

-- Exhibit C (PDF page C-1). Row `k` lists Years of Service `k`; row 10 is
-- "10+". Column `j` of a row is "Year j+1". Numbers checked against the PDF.
/-- The rows of the Baseline Minimum Annual Salary Scale, in whole dollars. -/
def baselineMinimumScaleRows : List (List Nat) :=
  [ [1017781],
    [1637966, 1719864],
    [1836090, 1927896, 2019699],
    [1902133, 1997238, 2092344, 2187451],
    [1968175, 2066585, 2164993, 2263403, 2361812],
    [2133278, 2239943, 2346606, 2453270, 2559934],
    [2298385, 2413304, 2528221, 2643140, 2758060],
    [2463490, 2586665, 2709839, 2833013, 2956189],
    [2628597, 2760026, 2891458, 3022889, 3154319],
    [2641682, 2773765, 2905850, 3037934, 3170018],
    [2905851, 3051144, 3196438, 3341730, 3487023] ]

/-- The content of one cell of a Minimum Annual Salary Scale table. -/
inductive ScaleCell where
  /-- The table prints an amount in the cell. -/
  | amount (salary : Dollars)
  /-- The table prints nothing in the cell, or has no such column. -/
  | blank
  deriving DecidableEq, Repr

-- Exhibit C
/-- Returns the Exhibit C cell for a Years of Service row and a "Year" column.

`yearColumn` is 1-based ("Year 1" is 1). Years of Service of ten or more
share the "10+" row. -/
def lookupBaselineCell (yearsOfService : YearsOfService) (yearColumn : Nat) :
    ScaleCell :=
  let row := (baselineMinimumScaleRows.getD (Nat.min yearsOfService.count 10) [])
  match yearColumn with
  | 0 => .blank
  | column + 1 =>
    match row[column]? with
    | some salary => .amount ⟨salary⟩
    | none => .blank

/-- The two ways to choose the Exhibit C row for a later Season of a Contract.

Art. II §6(a) says the scale of the first Season applies "for each Season of
the Contract", but neither §6(a) nor Exhibit C says which Years of Service
select the row. -/
inductive ScaleRowReading where
  /-- The row is fixed by the Years of Service when the Contract is signed. -/
  | yearsOfServiceAtSigning
  /-- The row follows the Years of Service in the Season being paid. -/
  | yearsOfServiceInSeason
  deriving DecidableEq, Repr

/-- One Season of a Contract, seen from the Exhibit C lookup. -/
structure ContractSeasonPosition where
  yearsOfServiceAtSigning : YearsOfService
  yearsOfServiceInSeason : YearsOfService
  /-- 1-based Season number within the Contract ("Year 1" is 1). -/
  contractSeasonNumber : Nat
  deriving Repr

-- Art. II §6(a); Exhibit C
/-- Returns the Exhibit C cell that applies to a Contract Season under a reading. -/
def lookupCellForSeason (reading : ScaleRowReading)
    (position : ContractSeasonPosition) : ScaleCell :=
  match reading with
  | .yearsOfServiceAtSigning =>
    lookupBaselineCell position.yearsOfServiceAtSigning position.contractSeasonNumber
  | .yearsOfServiceInSeason =>
    lookupBaselineCell position.yearsOfServiceInSeason position.contractSeasonNumber

/-- A player with 0 Years of Service in the second Season of a two-Season
minimum Contract, who earned credit for the first Season. -/
def secondSeasonOfRookieMinimum : ContractSeasonPosition :=
  { yearsOfServiceAtSigning := ⟨0⟩
    yearsOfServiceInSeason := ⟨1⟩
    contractSeasonNumber := 2 }

/-- Finding MIN-1: the two row readings disagree, and one of them hits a
blank cell for an ordinary two-Season Contract. -/
theorem scaleRowReadings_disagree :
    lookupCellForSeason .yearsOfServiceAtSigning secondSeasonOfRookieMinimum
        = .blank
      ∧ lookupCellForSeason .yearsOfServiceInSeason secondSeasonOfRookieMinimum
        = .amount ⟨1719864⟩ := by
  decide

/-- Three Seasons of a player who withholds services for 31 days in the
second Season, so that Season earns no Year of Service. -/
def withheldSecondSeasonHistory : List SeasonServiceRecord :=
  [ ⟨170, 0⟩, ⟨140, 31⟩ ]

/-- Finding MIN-2: even under the in-Season reading, a player can reach the
third Season of a Contract with one Year of Service, and Exhibit C has no
amount for that cell. -/
theorem exhibitC_blankCell_reachable :
    countYearsOfService withheldSecondSeasonHistory = ⟨1⟩
      ∧ lookupCellForSeason .yearsOfServiceInSeason
          { yearsOfServiceAtSigning := ⟨0⟩
            yearsOfServiceInSeason := countYearsOfService withheldSecondSeasonHistory
            contractSeasonNumber := 3 }
        = .blank := by
  decide

/-! ## Art. I §1(jj): yearly adjustment of the scale -/

/-- Rounding conventions that "applying the percentage increase" could mean. -/
inductive ScaleAdjustmentRounding where
  /-- Multiply by the exact ratio of the two Salary Caps, then round down. -/
  | floorExactRatio
  /-- Round the increase to a hundredth of a percent first, then round down. -/
  | roundPercentToHundredths
  deriving DecidableEq, Repr

-- Art. I §1(jj)
/-- Returns a scale amount adjusted by the Salary Cap increase.

The CBA forbids a Salary Cap decrease (Art. VII §2(a)(6)), so the increase is
never negative. `previousCap` must be positive for a meaningful result. -/
def adjustScaleAmount (rounding : ScaleAdjustmentRounding) (scaleAmount : Dollars)
    (previousCap currentCap : Dollars) : Dollars :=
  match rounding with
  | .floorExactRatio =>
    ⟨scaleAmount.amount * currentCap.amount / previousCap.amount⟩
  | .roundPercentToHundredths =>
    let increaseInBasisPoints :=
      ((currentCap.amount - previousCap.amount) * 20000 + previousCap.amount)
        / (2 * previousCap.amount)
    ⟨scaleAmount.amount + scaleAmount.amount * increaseInBasisPoints / 10000⟩

-- Art. VII §2(a)(4) example: "the 2022-23 Salary Cap of $123.655 million" and
-- an assumed 2023-24 Salary Cap of $134 million.
/-- The 2022-23 Salary Cap that the CBA quotes in an example. -/
def salaryCap2022 : Dollars := 123655000

/-- The 2023-24 Salary Cap assumed in the same Art. VII §2(a)(4) example. -/
def exampleSalaryCap2023 : Dollars := 134000000

/-- Finding MIN-3: two plausible roundings of §1(jj) give different 2023-24
minimums for a player with 0 Years of Service. -/
theorem scaleAdjustmentRounding_matters :
    adjustScaleAmount .floorExactRatio 1017781 salaryCap2022 exampleSalaryCap2023
        = 1102928
      ∧ adjustScaleAmount .roundPercentToHundredths 1017781 salaryCap2022
          exampleSalaryCap2023 = 1102969 := by
  decide

/-! ## Art. I §1(kk): Minimum Player Salary for partial Seasons -/

/-- The length of one NBA Regular Season in days. -/
structure RegularSeasonCalendar where
  totalDays : Nat
  totalDaysPositive : 0 < totalDays

/-- A date counted as a 1-based day of the Regular Season. -/
structure RegularSeasonDay where
  index : Nat
  deriving DecidableEq, Repr

/-- Two ways to count "the number of days remaining ... as of the date". -/
inductive DayCountConvention where
  /-- Count the signing day, as Art. II §9(e) does for hardship contracts. -/
  | includeSigningDay
  /-- Count only the days after the signing day. -/
  | excludeSigningDay
  deriving DecidableEq, Repr

-- Art. I §1(kk)(ii)
/-- Counts the Regular Season days remaining on a date; zero after the season. -/
def countDaysRemaining (calendar : RegularSeasonCalendar)
    (convention : DayCountConvention) (day : RegularSeasonDay) : Nat :=
  match convention with
  | .includeSigningDay => calendar.totalDays + 1 - day.index
  | .excludeSigningDay => calendar.totalDays - day.index

-- Art. I §1(kk). Two-Way Contracts fall outside every clause of (kk).
/-- The coverage of a non-Two-Way Contract, which selects a clause of §1(kk). -/
inductive ContractCoverage where
  /-- §1(kk)(i): the Contract covers the entire Regular Season. -/
  | entireRegularSeason
  /-- §1(kk)(ii): the Contract is entered into during the Regular Season. -/
  | partialSeason (enteredOn : RegularSeasonDay)
  /-- §1(kk)(iii): a 10-Day Contract covering the given number of days. -/
  | tenDay (daysCovered : Nat)
  deriving DecidableEq, Repr

-- Art. I §1(kk)
/-- Returns the Minimum Player Salary for a Contract, in whole dollars. -/
def computeMinimumPlayerSalary (minimumAnnualSalary : Dollars)
    (calendar : RegularSeasonCalendar) (convention : DayCountConvention) :
    ContractCoverage → Dollars
  | .entireRegularSeason => minimumAnnualSalary
  | .partialSeason enteredOn =>
    ⟨minimumAnnualSalary.amount * countDaysRemaining calendar convention enteredOn
      / calendar.totalDays⟩
  | .tenDay daysCovered =>
    ⟨minimumAnnualSalary.amount * daysCovered / calendar.totalDays⟩

/-- A 174-day Regular Season, the length of the 2023-24 Regular Season. -/
def calendar174 : RegularSeasonCalendar := ⟨174, by decide⟩

/-- Finding MIN-4: the day-count convention changes the prorated minimum. -/
theorem dayCountConvention_matters :
    computeMinimumPlayerSalary 2000000 calendar174 .includeSigningDay
        (.partialSeason ⟨100⟩) = 862068
      ∧ computeMinimumPlayerSalary 2000000 calendar174 .excludeSigningDay
          (.partialSeason ⟨100⟩) = 850574 := by
  decide

/-- Finding MIN-5: a Rest-of-Season Contract entered into on or after the last
Regular Season day has a Minimum Player Salary of zero. -/
theorem restOfSeasonMinimum_zero_afterLastDay
    (minimumAnnualSalary : Dollars) (convention : DayCountConvention) :
    computeMinimumPlayerSalary minimumAnnualSalary calendar174 convention
      (.partialSeason ⟨175⟩) = 0 := by
  cases convention <;> simp [computeMinimumPlayerSalary, countDaysRemaining, calendar174] <;> rfl

/-- A 10-Day Contract followed by a Rest-of-Season Contract (Art. II §9(h)). -/
structure TenDayThenRestOfSeason where
  tenDayFirstDay : RegularSeasonDay
  tenDayLength : Nat
  /-- The day the Rest-of-Season Contract is entered into; it takes effect
  the day after the 10-Day Contract ends. -/
  restOfSeasonEnteredOn : RegularSeasonDay
  deriving Repr

/-- Returns the first day on which the Rest-of-Season Contract takes effect. -/
def computeRestOfSeasonEffectiveDay (pair : TenDayThenRestOfSeason) :
    RegularSeasonDay :=
  ⟨pair.tenDayFirstDay.index + pair.tenDayLength⟩

/-- A 10-Day Contract on days 100-109 and a Rest-of-Season Contract signed on
day 105, effective on day 110. -/
def overlappingSigning : TenDayThenRestOfSeason :=
  { tenDayFirstDay := ⟨100⟩, tenDayLength := 10, restOfSeasonEnteredOn := ⟨105⟩ }

/-- Finding MIN-6: §1(kk)(ii) measures from the signing date, so the
Rest-of-Season minimum also counts days 105-109 that the 10-Day Contract
already pays for. The combined minimum exceeds the minimum for the days
actually covered (days 100-174). -/
theorem restOfSeasonMinimum_doubleCountsTenDayDays :
    let annual : Dollars := 2000000
    let tenDayMinimum := computeMinimumPlayerSalary annual calendar174
      .includeSigningDay (.tenDay overlappingSigning.tenDayLength)
    let restOfSeasonMinimum := computeMinimumPlayerSalary annual calendar174
      .includeSigningDay (.partialSeason overlappingSigning.restOfSeasonEnteredOn)
    let coveredDaysMinimum := computeMinimumPlayerSalary annual calendar174
      .includeSigningDay (.partialSeason overlappingSigning.tenDayFirstDay)
    computeRestOfSeasonEffectiveDay overlappingSigning = ⟨110⟩
      ∧ coveredDaysMinimum < tenDayMinimum + restOfSeasonMinimum := by
  decide

/-! ## Art. II §6(a) versus Art. I §1(kk) -/

/-- Whether Art. II §6(a) requires a Contract to meet the scale amount. -/
inductive ScaleRequirement where
  | mustMeetScaleAmount
  | exempt
  deriving DecidableEq, Repr

-- Art. II §6(a): "Except with respect to 10-Day Contracts ...,
-- Rest-of-Season Contracts ..., and Two-Way Contracts ..."
/-- Returns whether Art. II §6(a) applies the scale to a kind of Contract. -/
def requireScaleAmount : ContractKind → ScaleRequirement
  | .standard => .mustMeetScaleAmount
  | .rookieScale => .mustMeetScaleAmount
  | .tenDay => .exempt
  | .restOfSeason => .exempt
  | .twoWay => .exempt

/-- Finding MIN-7: §1(kk)(ii) and (iii) take "the Minimum Annual Salary called
for under Article II, Section 6(a)" for exactly the kinds that §6(a) exempts. -/
theorem minimumPlayerSalary_refersTo_exemptKinds :
    requireScaleAmount .tenDay = .exempt
      ∧ requireScaleAmount .restOfSeason = .exempt := by
  decide

-- Art. II §6(a)
/-- Returns whether a first-Season Salary meets the literal §6(a) floor. -/
def satisfiesScaleFloor (scaleAmount salary : Dollars) : Bool :=
  decide (scaleAmount ≤ salary)

-- Art. II §6(c)-(d)
/-- Returns whether a first-Season Salary meets the Minimum Player Salary. -/
def satisfiesMinimumPlayerSalary (minimumAnnualSalary : Dollars)
    (coverage : ContractCoverage) (salary : Dollars) : Bool :=
  decide (computeMinimumPlayerSalary minimumAnnualSalary calendar174
    .includeSigningDay coverage ≤ salary)

/-- Finding MIN-8: a multi-Season Standard Contract signed on day 100 can meet
the prorated Minimum Player Salary of §1(kk)(ii) and §6(d) while it fails the
full scale amount that §6(a) literally requires of every non-exempt Contract. -/
theorem standardMidSeasonContract_scaleConflict :
    satisfiesMinimumPlayerSalary 2000000 (.partialSeason ⟨100⟩) 900000 = true
      ∧ satisfiesScaleFloor 2000000 900000 = false := by
  decide

end NbaCba.ArticleII.MinimumSalary
