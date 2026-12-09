import NbaCba.Core

/-!
# Financial triggers of the termination rights

Formalizes the tests that open a termination right or option:

- Art. XXXIX §4(b): the national media revenue test.
- Art. XXXIX §7(a): the 25% content expense test.
- Art. XXXIX §7(b): the 95% BRI test.
- Art. XXXIX §8(a)-(c): the Designated Share tests.

The §7(a) test counts content expenses "deducted from BRI for the Trigger
Salary Cap Year". Art. VII §1(a)(6)(vi) spreads part of those expenses over
three Salary Cap Years, so the module models two readings of that phrase.

See `docs/findings/term-expansion-and-g-league.md`.
-/

namespace NbaCba.ArticleXXXIX.FinancialTriggers

open NbaCba

/-! ## §4(b): national media revenues -/

/-- The inputs to the national media revenue test. -/
-- Art. XXXIX §4(a)-(b)
structure NationalMediaInputs where
  /-- Average annual National TV Revenues under the Successor Agreements. -/
  successorAverageNationalTv : Dollars
  /-- Other Media Income for the most recent Salary Cap Year. -/
  recentOtherMediaIncome : Dollars
  /-- Average annual National TV Revenues under the NBA/ABC and NBA/TBS Agreements. -/
  priorAverageNationalTv : Dollars
  /-- Other Media Income for the 2022-23 Salary Cap Year. -/
  otherMediaIncome2022 : Dollars
  deriving Repr

/--
Holds when the new sum is "at least thirty-five percent (35%) less than" the
old sum, that is, at most 65% of it. Exact arithmetic in tenths of a percent.
-/
-- Art. XXXIX §4(b)
def nationalTvTriggerHolds (inputs : NationalMediaInputs) : Prop :=
  (inputs.successorAverageNationalTv.amount * 1000 + inputs.recentOtherMediaIncome.amount * 1045)
    ≤ 650 * (inputs.priorAverageNationalTv.amount + inputs.otherMediaIncome2022.amount)

instance (inputs : NationalMediaInputs) : Decidable (nationalTvTriggerHolds inputs) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- A drop of exactly 35% opens the right: "at least" includes the boundary. -/
theorem nationalTvTrigger_includesBoundary :
    nationalTvTriggerHolds ⟨⟨650⟩, ⟨0⟩, ⟨1000⟩, ⟨0⟩⟩ := by
  decide

/-! ## §7(a): the 25% content expense test -/

/-- One Salary Cap Year of content revenues and expenses, in the terms of Art. VII §1(a)(6). -/
-- Art. VII §1(a)(6)(v)-(vi); Art. XXXIX §7(a)
structure ContentYear where
  /-- Team Content Revenues plus League Content Revenues. -/
  contentRevenues : Dollars
  /-- Team Content Expenses plus League Content Expenses, after the NBAE and ITV caps. -/
  contentExpenses : Dollars
  /-- The Rollover Ratio for the year. -/
  rolloverRatio : Ratio
  /-- Amortized amounts from the two prior years deducted this year, with interest. -/
  priorYearAmortization : Dollars
  deriving Repr

/-- Returns the rollover threshold: content revenues times the Rollover Ratio. -/
-- Art. VII §1(a)(6)(vi)
def computeRolloverThreshold (year : ContentYear) : Dollars :=
  year.rolloverRatio.applyFloor year.contentRevenues

/-- Returns the excess over the rollover threshold, which is amortized over three years. -/
-- Art. VII §1(a)(6)(vi)
def computeAmortizedExcess (year : ContentYear) : Dollars :=
  year.contentExpenses - computeRolloverThreshold year

/--
Returns the part of this year's content expenses that is deducted from this
year's BRI: the expenses up to the threshold plus one third of the excess.
The worked example of §1(a)(6)(vi) deducts $25 million of a $75 million
excess in the first year.
-/
-- Art. VII §1(a)(6)(vi)
def computeCurrentYearDeduction (year : ContentYear) : Dollars :=
  Dollars.min year.contentExpenses (computeRolloverThreshold year)
    + ⟨(computeAmortizedExcess year).amount / 3⟩

/-- Two readings of "deducted from BRI for the Trigger Salary Cap Year" in §7(a). -/
inductive ContentExpenseReading where
  /-- Items (i)-(ii) are the year's full content expenses; the phrase only names them. -/
  | grossExpenses
  /-- Items (i)-(ii) are only the part of the year's expenses deducted in the year. -/
  | deductedThisYear
  deriving DecidableEq, Repr

/-- Returns the §7(a) sum of items (i), (ii), and (iii) under a reading. -/
-- Art. XXXIX §7(a)
def computeContentExpenseSum (reading : ContentExpenseReading) (year : ContentYear) :
    Dollars :=
  match reading with
  | .grossExpenses => year.contentExpenses + year.priorYearAmortization
  | .deductedThisYear => computeCurrentYearDeduction year + year.priorYearAmortization

/-- Holds when the §7(a) sum exceeds 25% of content revenues. -/
-- Art. XXXIX §7(a)
def contentExpenseTriggerHolds (reading : ContentExpenseReading) (year : ContentYear) :
    Prop :=
  (computeContentExpenseSum reading year).amount * 100 > 25 * year.contentRevenues.amount

instance (reading : ContentExpenseReading) (year : ContentYear) :
    Decidable (contentExpenseTriggerHolds reading year) :=
  inferInstanceAs (Decidable (_ > _))

/-- The worked example of Art. VII §1(a)(6)(vi): $5 billion revenues, $1 billion expenses. -/
def workedExampleYear : ContentYear :=
  ⟨⟨5_000_000_000⟩, ⟨1_000_000_000⟩, Ratio.perMille 185, ⟨0⟩⟩

/-- The model reproduces the worked example: a $75 million excess, $25 million deducted now. -/
theorem workedExample_reproduced :
    computeAmortizedExcess workedExampleYear = ⟨75_000_000⟩ ∧
    computeCurrentYearDeduction workedExampleYear = ⟨950_000_000⟩ := by
  decide

/-- A spike year: content expenses reach $1.3 billion (26% of revenues), no prior amortization. -/
def spikeYear : ContentYear :=
  ⟨⟨5_000_000_000⟩, ⟨1_300_000_000⟩, Ratio.perMille 185, ⟨0⟩⟩

/--
In the spike year the gross reading opens the §7 option (26% > 25%), but the
deducted-this-year reading counts only $1.05 billion (21%) and does not.
-/
theorem spikeYear_readingsDisagree :
    contentExpenseTriggerHolds .grossExpenses spikeYear ∧
    ¬ contentExpenseTriggerHolds .deductedThisYear spikeYear := by
  decide

/--
Under the deducted-this-year reading, a first-year spike must push the
actual expense ratio past about 38% before the test fires: $1.9 billion of
expenses on $5 billion of revenues still does not trigger it.
-/
theorem deductedReading_needsLargeSpike :
    ¬ contentExpenseTriggerHolds .deductedThisYear
      ⟨⟨5_000_000_000⟩, ⟨1_900_000_000⟩, Ratio.perMille 185, ⟨0⟩⟩ := by
  decide

/-! ## §7(b): the 95% BRI test -/

/-- BRI as set forth in the Governing Audit Report for one Salary Cap Year. -/
structure AuditedBri where
  year : SalaryCapYear
  bri : Dollars
  deriving Repr

/-- Returns the highest BRI among the years before the trigger year, or none if there is none. -/
-- Art. XXXIX §7(b): "the highest BRI amount for any prior Salary Cap Year"
def findHighestPriorBri (history : List AuditedBri) (trigger : SalaryCapYear) :
    Option Dollars :=
  history.foldl
    (fun best entry =>
      if entry.year.startYear < trigger.startYear then
        match best with
        | none => some entry.bri
        | some current => some (Dollars.max current entry.bri)
      else best)
    none

/-- Holds when trigger-year BRI is less than 95% of the highest prior BRI. -/
-- Art. XXXIX §7(b)
def briDeclineTriggerHolds (history : List AuditedBri) (trigger : SalaryCapYear)
    (triggerBri : Dollars) : Prop :=
  match findHighestPriorBri history trigger with
  | none => False
  | some highest => triggerBri.amount * 100 < 95 * highest.amount

instance (history : List AuditedBri) (trigger : SalaryCapYear) (triggerBri : Dollars) :
    Decidable (briDeclineTriggerHolds history trigger triggerBri) := by
  unfold briDeclineTriggerHolds
  split <;> infer_instance

/-- The 95% test compares with the peak, not with the previous year. -/
theorem briDeclineTrigger_comparesWithPeak :
    briDeclineTriggerHolds
      [⟨⟨2024⟩, ⟨12_000_000_000⟩⟩, ⟨⟨2025⟩, ⟨11_500_000_000⟩⟩]
      ⟨2026⟩ ⟨11_300_000_000⟩ := by
  decide

/-! ## §8: Designated Share tests -/

/-- The Designated Share figures for one Salary Cap Year. -/
-- Art. VII §12(a)(4), (10), (21); Art. XXXIX §8
structure DesignatedShareYear where
  /-- Aggregate Team Overage Balance after the §12(e)(1)-(2) processes. -/
  aggregateTeamOverageBalance : Dollars
  shortfallAmount : Dollars
  adjustedTotalSalaries : Dollars
  deriving Repr

/-- Holds when the Shortfall Amount is greater than the given percent of Adjusted Total Salaries. -/
def shortfallExceedsPercent (year : DesignatedShareYear) (percent : Nat) : Prop :=
  year.shortfallAmount.amount * 100 > percent * year.adjustedTotalSalaries.amount

instance (year : DesignatedShareYear) (percent : Nat) :
    Decidable (shortfallExceedsPercent year percent) :=
  inferInstanceAs (Decidable (_ > _))

/--
Holds when any §8 condition holds. `outstandingOverage` stands for clause
(a) over the trigger year and every earlier year.
-/
-- Art. XXXIX §8(a)-(c)
def designatedShareTriggerHolds (outstandingOverage : Dollars)
    (trigger previous : DesignatedShareYear) : Prop :=
  outstandingOverage.amount > 0
    ∨ shortfallExceedsPercent trigger 25
    ∨ (shortfallExceedsPercent trigger 10 ∧ shortfallExceedsPercent previous 10)

instance (outstandingOverage : Dollars) (trigger previous : DesignatedShareYear) :
    Decidable (designatedShareTriggerHolds outstandingOverage trigger previous) :=
  inferInstanceAs (Decidable (_ ∨ _ ∨ _))

end NbaCba.ArticleXXXIX.FinancialTriggers
