import NbaCba.Core

/-!
# Player expenses

Formalizes the decidable parts of Art. III:

- §1(a)-(c): the automobile, hotel, and housing limits on moving expenses.
- §2(a): the daily meal expense allowance and its cost-of-living adjustment.
- §2(b): the partial-day meal allowance and its per-meal rounding.

The CBA says "rounded off to the nearest whole dollar" without a rule for a
half dollar, so every rounding here takes the tie rule as a parameter.
-/

namespace NbaCba.ArticleIII.PlayerExpenses

open NbaCba

/-! ## §1: moving expenses -/

/-- Whether the player is married, which §1(a) uses to set the automobile limit. -/
-- Art. III §1(a)
inductive MaritalStatus where
  | single
  | married
  deriving DecidableEq, Repr

/-- Returns the most automobiles whose move counts as a "reasonable" moving expense. -/
-- Art. III §1(a)
def computeMaxReimbursableAutomobiles : MaritalStatus → Nat
  | .single => 1
  | .married => 2

/-- The most days after the assignment for which the assignee Team pays a hotel room. -/
-- Art. III §1(b)
def maxHotelDays : Nat := 46

/-- The monthly cap on the housing costs reimbursement. -/
-- Art. III §1(c)(ii)
def maxMonthlyHousingReimbursement : Dollars := 6_000

/-- The number of months after the assignment that the housing reimbursement covers. -/
-- Art. III §1(c)
def housingReimbursementMonths : Nat := 3

/--
One month of the housing reimbursement period: the days of the month that the
period covers, and the player's legal obligation for that month.
-/
-- Art. III §1(c)
structure HousingMonth where
  coveredDays : Nat
  daysInMonth : Nat
  daysInMonthPositive : 0 < daysInMonth
  legallyObligatedCost : Dollars

/--
Returns the reimbursement for one month: the legal obligation, capped at
$6,000, prorated by the covered days and rounded down to a whole dollar.
-/
-- Art. III §1(c)(i)-(ii)
def computeMonthlyHousingReimbursement (month : HousingMonth) : Dollars :=
  let cappedCost := Dollars.min month.legallyObligatedCost maxMonthlyHousingReimbursement
  ⟨cappedCost.amount * Nat.min month.coveredDays month.daysInMonth / month.daysInMonth⟩

/-- No month of the housing reimbursement exceeds the $6,000 cap. -/
-- Art. III §1(c)(ii)
theorem monthlyHousingReimbursementIsCapped (month : HousingMonth) :
    computeMonthlyHousingReimbursement month ≤ maxMonthlyHousingReimbursement := by
  rw [Dollars.le_iff_amount]
  unfold computeMonthlyHousingReimbursement Dollars.min maxMonthlyHousingReimbursement
  simp only
  have hMin : Nat.min month.coveredDays month.daysInMonth ≤ month.daysInMonth :=
    Nat.min_le_right _ _
  have hCap : Nat.min month.legallyObligatedCost.amount 6_000 ≤ 6_000 := Nat.min_le_right _ _
  have hDiv := Nat.div_le_of_le_mul (k := month.daysInMonth)
    (m := Nat.min month.legallyObligatedCost.amount 6_000
      * Nat.min month.coveredDays month.daysInMonth)
    (n := 6_000)
    (Nat.le_trans (Nat.mul_le_mul hCap hMin) (Nat.le_of_eq (Nat.mul_comm _ _)))
  exact hDiv

/-! ## Rounding to the nearest whole dollar -/

/-- How a rounding to the nearest whole dollar treats an exact half dollar. -/
-- Art. III §2(a)(ii), §2(b): "rounded off to the nearest whole dollar"
inductive HalfDollarRule where
  | roundHalfUp
  | roundHalfDown
  deriving DecidableEq, Repr

/-- Returns `numerator / denominator` rounded to the nearest whole number. -/
def roundToNearest (rule : HalfDollarRule) (numerator denominator : Nat) : Nat :=
  let quotient := numerator / denominator
  let doubledRemainder := 2 * (numerator % denominator)
  if doubledRemainder > denominator then quotient + 1
  else if doubledRemainder < denominator then quotient
  else match rule with
    | .roundHalfUp => quotient + 1
    | .roundHalfDown => quotient

/-! ## §2(a): the daily meal expense allowance -/

/-- The daily meal expense allowance for the 2023-24 Season. -/
-- Art. III §2(a)(i)
def initialDailyMealAllowance : Dollars := 156

/--
The CPI-U level at the start and the end of the June 1 through May 31 period
before a Season.
-/
-- Art. III §2(a)(ii)
structure CpiChange where
  startIndex : Nat
  endIndex : Nat
  startIndexPositive : 0 < startIndex

/-- Returns the next Season's daily allowance: the CPI-U change applied and rounded. -/
-- Art. III §2(a)(ii)
def adjustDailyMealAllowance (rule : HalfDollarRule) (previous : Dollars)
    (change : CpiChange) : Dollars :=
  ⟨roundToNearest rule (previous.amount * change.endIndex) change.startIndex⟩

/-! ## §2(b): the partial-day meal allowance -/

/-- The three meals that §2(b) prices separately. -/
-- Art. III §2(b)
inductive Meal where
  | breakfast
  | lunch
  | dinner
  deriving DecidableEq, Repr

/-- Returns the share of the daily allowance deemed to pay for the meal, in percent. -/
-- Art. III §2(b)
def computeMealPercent : Meal → Nat
  | .breakfast => 18
  | .lunch => 28
  | .dinner => 54

/-- Returns the meal's allowance: its share of the daily allowance, rounded. -/
-- Art. III §2(b)
def computeMealAllowance (rule : HalfDollarRule) (daily : Dollars) (meal : Meal) : Dollars :=
  ⟨roundToNearest rule (daily.amount * computeMealPercent meal) 100⟩

/-- A time of day in minutes after midnight. -/
structure TimeOfDay where
  minutes : Nat
  deriving DecidableEq, Repr

/-- Returns the time `hour:minute`. -/
def TimeOfDay.at (hour minute : Nat) : TimeOfDay := ⟨hour * 60 + minute⟩

/-- A day on which the Team is "on the road" for less than a full day. -/
-- Art. III §2(b)
inductive PartialRoadDay where
  | departureDay (departure : TimeOfDay)
  | arrivalDay (arrival : TimeOfDay)
  | departureAndArrivalDay (departure arrival : TimeOfDay)
  deriving DecidableEq, Repr

/-- Returns whether a departure at this time drops the meal under §2(b)(i)-(iii). -/
-- Art. III §2(b)(i)-(iii)
def isMealDroppedByDeparture (departure : TimeOfDay) : Meal → Bool
  | .breakfast => departure.minutes > (TimeOfDay.at 9 0).minutes
  | .lunch => departure.minutes > (TimeOfDay.at 13 0).minutes
  | .dinner => departure.minutes > (TimeOfDay.at 19 0).minutes

/-- Returns whether an arrival at this time drops the meal under §2(b)(i)-(iii). -/
-- Art. III §2(b)(i)-(iii)
def isMealDroppedByArrival (arrival : TimeOfDay) : Meal → Bool
  | .breakfast => arrival.minutes < (TimeOfDay.at 7 0).minutes
  | .lunch => arrival.minutes < (TimeOfDay.at 11 30).minutes
  | .dinner => arrival.minutes < (TimeOfDay.at 17 30).minutes

/-- Returns whether §2(b) pays an allowance for the meal on the partial day. -/
-- Art. III §2(b)
def isMealPaid (day : PartialRoadDay) (meal : Meal) : Bool :=
  match day with
  | .departureDay departure => !isMealDroppedByDeparture departure meal
  | .arrivalDay arrival => !isMealDroppedByArrival arrival meal
  | .departureAndArrivalDay departure arrival =>
    !isMealDroppedByDeparture departure meal && !isMealDroppedByArrival arrival meal

/-- The meals in the order §2(b) lists them. -/
def allMeals : List Meal := [.breakfast, .lunch, .dinner]

/-- Returns the sum of a list of amounts. -/
def sumDollars (amounts : List Dollars) : Dollars :=
  ⟨(amounts.map (·.amount)).foldl (· + ·) 0⟩

/--
Returns the partial-day allowance under reading A: the sum of the rounded
allowances of the meals that §2(b) does not drop.
-/
-- Art. III §2(b), reading A
def computePartialDayAllowanceBySum (rule : HalfDollarRule) (daily : Dollars)
    (day : PartialRoadDay) : Dollars :=
  sumDollars ((allMeals.filter (isMealPaid day)).map (computeMealAllowance rule daily))

/--
Returns the partial-day allowance under reading B: the daily allowance less
the rounded allowances of the meals that §2(b) drops.
-/
-- Art. III §2(b), reading B
def computePartialDayAllowanceByDeduction (rule : HalfDollarRule) (daily : Dollars)
    (day : PartialRoadDay) : Dollars :=
  daily - sumDollars ((allMeals.filter (fun meal => !isMealPaid day meal)).map
    (computeMealAllowance rule daily))

/-- The 2023-24 rounded meal allowances add up to the $156 daily allowance. -/
-- Art. III §2(a)(i), §2(b)
theorem initialMealAllowancesAddUpToDaily (rule : HalfDollarRule) :
    sumDollars (allMeals.map (computeMealAllowance rule initialDailyMealAllowance))
      = initialDailyMealAllowance := by
  cases rule <;> decide

/-- A Team that lands at 11:00 p.m. after a road game. -/
def lateArrivalDay : PartialRoadDay := .arrivalDay (TimeOfDay.at 23 0)

/--
Finding EXP-1: with a $159 daily allowance, a late-arrival day pays $160 under
reading A, which is more than a full day on the road. With $158 it pays $157.
-/
-- Art. III §2(a)(ii), §2(b)
theorem partialDayCanPayMoreThanFullDay :
    isMealPaid lateArrivalDay .breakfast = true ∧
    isMealPaid lateArrivalDay .lunch = true ∧
    isMealPaid lateArrivalDay .dinner = true ∧
    computePartialDayAllowanceBySum .roundHalfUp 159 lateArrivalDay = 160 ∧
    computePartialDayAllowanceByDeduction .roundHalfUp 159 lateArrivalDay = 159 ∧
    computePartialDayAllowanceBySum .roundHalfUp 158 lateArrivalDay = 157 := by
  decide

/--
Finding EXP-1: with a $175 daily allowance, 18% and 54% fall on exact half
dollars ($31.50 and $94.50), so the breakfast and dinner allowances depend on
an unstated tie rule.
-/
-- Art. III §2(b)
theorem mealAllowanceAt175DependsOnTieRule :
    computeMealAllowance .roundHalfUp 175 .breakfast = 32 ∧
    computeMealAllowance .roundHalfDown 175 .breakfast = 31 ∧
    computeMealAllowance .roundHalfUp 175 .dinner = 95 ∧
    computeMealAllowance .roundHalfDown 175 .dinner = 94 := by
  decide

end NbaCba.ArticleIII.PlayerExpenses
