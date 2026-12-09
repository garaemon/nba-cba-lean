import NbaCba.Core

/-!
# Content expense amortization and the Rollover Ratio

Formalizes Art. VII §1(a)(6)(vi): content expenses above the Rollover Ratio
times content revenues are spread over three Salary Cap Years, with imputed
interest. From 2026-27 the Rollover Ratio ratchets up to "the highest actual
ratio" of content expenses to content revenues in any earlier year.

`NbaCba.ArticleXXXIX.FinancialTriggers` models one year of the same rule for
the Art. XXXIX §7(a) test. This module models several years, because the
ratchet links them.

See `docs/findings/basketball-related-income.md`.
-/

namespace NbaCba.ArticleVII.BriContentAmortization

open NbaCba

/-- One Salary Cap Year of combined Team and League content figures. -/
-- Art. VII §1(a)(6)(vi)
structure ContentYear where
  /-- Team Content Revenues plus League Content Revenues. -/
  revenues : Dollars
  /-- Team Content Expenses plus League Content Expenses, after the NBAE and ITV caps. -/
  expenses : Dollars
  revenuesPositive : 0 < revenues.amount
  deriving Repr

/-- The first-year rollover threshold: 18.5% of content revenues, rounded down. -/
-- Art. VII §1(a)(6)(vi): "eighteen and one-half percent (18.5%)"
def baseRolloverRatio : Ratio := Ratio.perMille 185

/-- Returns the rollover threshold for a year: revenues times the Rollover Ratio. -/
-- Art. VII §1(a)(6)(vi)
def computeThreshold (ratio : Ratio) (year : ContentYear) : Dollars :=
  ratio.applyFloor year.revenues

/-- Returns the excess over the threshold, which is amortized over three years. -/
-- Art. VII §1(a)(6)(vi)
def computeExcess (ratio : Ratio) (year : ContentYear) : Dollars :=
  year.expenses - computeThreshold ratio year

/-- Returns the share of the excess deducted in each of the three years. -/
-- Art. VII §1(a)(6)(vi), worked example: $25 million of a $75 million excess
def computeSlice (ratio : Ratio) (year : ContentYear) : Dollars :=
  ⟨(computeExcess ratio year).amount / 3⟩

/--
Returns the part of the year's own content expenses that BRI deducts in that
year: the expenses up to the threshold plus the first slice of the excess.
-/
-- Art. VII §1(a)(6)(vi)
def computeOwnYearDeduction (ratio : Ratio) (year : ContentYear) : Dollars :=
  Dollars.min year.expenses (computeThreshold ratio year) + computeSlice ratio year

/--
Returns a slice grown by the imputed interest for the given number of years.
The rate is in basis points per year, such as 400 for 4%.
-/
-- Art. VII §1(a)(6)(vi): "grown at four percent (4%) interest per Salary Cap Year"
def growSlice (slice : Dollars) (rateBasisPoints : Nat) (yearsLater : Nat) : Dollars :=
  ⟨slice.amount * (10000 + rateBasisPoints) ^ yearsLater / 10000 ^ yearsLater⟩

/-- The worked example: $5 billion of revenues, $1 billion of expenses, 4% interest. -/
-- Art. VII §1(a)(6)(vi), example for the 2025-26 Salary Cap Year
def workedExampleYear : ContentYear := ⟨⟨5_000_000_000⟩, ⟨1_000_000_000⟩, by decide⟩

/--
The model reproduces all three deductions of the worked example: $25 million,
$26 million, and $27.04 million. Interest makes the three deductions sum to
$78.04 million for a $75 million excess.
-/
theorem workedExample_threeYearSchedule :
    computeExcess baseRolloverRatio workedExampleYear = ⟨75_000_000⟩ ∧
    growSlice (computeSlice baseRolloverRatio workedExampleYear) 400 0 = ⟨25_000_000⟩ ∧
    growSlice (computeSlice baseRolloverRatio workedExampleYear) 400 1 = ⟨26_000_000⟩ ∧
    growSlice (computeSlice baseRolloverRatio workedExampleYear) 400 2 = ⟨27_040_000⟩ := by
  decide

/-- Two readings of "the highest actual ratio of ... Expenses to ... Revenues". -/
-- Art. VII §1(a)(6)(vi), clause (B)
inductive ActualRatioReading where
  /-- The year's full content expenses over its content revenues. -/
  | grossExpenses
  /-- Only the part of the year's own expenses that BRI deducted in that year. -/
  | deductedExpenses
  deriving DecidableEq, Repr

/-- Returns the actual ratio of a past year under a reading. -/
-- Art. VII §1(a)(6)(vi), clause (B)
def computeActualRatio (reading : ActualRatioReading) (ratioInForce : Ratio)
    (year : ContentYear) : Ratio :=
  match reading with
  | .grossExpenses => ⟨year.expenses.amount, year.revenues.amount, year.revenuesPositive⟩
  | .deductedExpenses =>
    ⟨(computeOwnYearDeduction ratioInForce year).amount, year.revenues.amount,
      year.revenuesPositive⟩

/-- Returns the higher of two ratios. -/
def selectHigherRatio (left right : Ratio) : Ratio :=
  if left < right then right else left

/-- Returns the 2026-27 Rollover Ratio after a single earlier year under the CBA. -/
-- Art. VII §1(a)(6)(vi): "the higher of (A) 18.5% or (B) the highest actual ratio"
def computeRatchetedRatio (reading : ActualRatioReading) (earlierYear : ContentYear) : Ratio :=
  selectHigherRatio baseRolloverRatio
    (computeActualRatio reading baseRolloverRatio earlierYear)

/--
Returns the content deduction from BRI in the second year: the second year's
own deduction plus the slice carried from the first year. Interest is left
out, so the comparison isolates the ratchet.
-/
-- Art. VII §1(a)(6)(vi)
def computeSecondYearDeduction (reading : ActualRatioReading)
    (firstYear secondYear : ContentYear) : Dollars :=
  computeOwnYearDeduction (computeRatchetedRatio reading firstYear) secondYear
    + computeSlice baseRolloverRatio firstYear

/-- A spike that repeats: $1.3 billion of expenses (26%) on $5 billion of revenues. -/
def spikeYear : ContentYear := ⟨⟨5_000_000_000⟩, ⟨1_300_000_000⟩, by decide⟩

/--
After a 2025-26 spike, the two readings set the 2026-27 Rollover Ratio at 26%
and at 21%.
-/
theorem spike_ratchetReadingsDiffer :
    (computeActualRatio .grossExpenses baseRolloverRatio spikeYear).numerator
        = 1_300_000_000 ∧
    (computeActualRatio .deductedExpenses baseRolloverRatio spikeYear).numerator
        = 1_050_000_000 := by
  decide

/--
If the spike repeats in 2026-27, the gross reading deducts $1.425 billion of
content expenses from 2026-27 BRI and the deducted reading deducts
$1.258 billion. The gap is $166.7 million of BRI in one Salary Cap Year.
-/
theorem repeatedSpike_briGap :
    computeSecondYearDeduction .grossExpenses spikeYear spikeYear = ⟨1_425_000_000⟩ ∧
    computeSecondYearDeduction .deductedExpenses spikeYear spikeYear = ⟨1_258_333_333⟩ := by
  decide

/--
Under the gross reading, a spike year leaves no excess in a later year with
the same ratio, so the three-year spreading works at most once per level of
spending.
-/
theorem grossReading_repeatedSpikeHasNoExcess :
    computeExcess (computeRatchetedRatio .grossExpenses spikeYear) spikeYear = ⟨0⟩ := by
  decide

end NbaCba.ArticleVII.BriContentAmortization
