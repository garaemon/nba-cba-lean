import NbaCba.Core
import NbaCba.ArticleVII.CapLevels

/-!
# Designated Share, Overage, and Shortfall

Formalizes the revenue-split core of Art. VII §12:

- Forecasted BRI (§12(a)(17)) and the Designated Share with its 49%-51%
  collar (§12(a)(15)).
- Adjusted Total Salaries and Benefits (§12(a)(3)-(5)).
- Overage and Shortfall (§12(a)(20)-(21)).
- The Additional Benefit Amount reduction (§12(b)(1)).
- The trigger for renegotiating the Withholding Percentage (§12(a)(24)).

Money is in whole dollars. The CBA states no rounding rule for §12, so every
percentage rounds down; the worked examples use round billions, so rounding
never matters for them.

Findings are recorded in `docs/findings/designated-share-and-accounting.md`.
-/

namespace NbaCba.ArticleVII.DesignatedShare

open NbaCba

/-! ## §12(a)(17): Forecasted BRI -/

/-- Returns Forecasted BRI, or `none` for a year before the 2023-24 Salary Cap Year. -/
-- Art. VII §12(a)(17)(i)-(ii)
def computeForecastedBri (bri2022 : Dollars) (year : SalaryCapYear) : Option Dollars :=
  if year.startYear < 2023 then none
  else
    let compoundYears := year.startYear - 2023
    some ⟨Nat.repeat (fun amount => amount * 1045 / 1000) compoundYears
      (bri2022.amount * 9048 / 10000)⟩

/-- Forecasted BRI for 2024-25 is 104.5% of the 2023-24 forecast. -/
theorem forecastedBri2024CompoundsOnce :
    computeForecastedBri ⟨10_000_000_000⟩ ⟨2024⟩ = some ⟨9_455_160_000⟩ := by
  decide

/-! ## §12(a)(15): the Designated Share -/

/-- BRI and Forecasted BRI for one Salary Cap Year. -/
-- Art. VII §12(a)(15)
structure DesignatedShareInputs where
  bri : Dollars
  forecastedBri : Dollars
  deriving DecidableEq, Repr

/-- The three cases that §12(a)(15) distinguishes. -/
-- Art. VII §12(a)(15) lead-in, (i), (ii)
inductive ForecastComparison where
  | briExceedsForecast
  | forecastExceedsBri
  | briEqualsForecast
  deriving DecidableEq, Repr

/-- Classifies the year into exactly one case of §12(a)(15). -/
-- Art. VII §12(a)(15)
def compareToForecast (inputs : DesignatedShareInputs) : ForecastComparison :=
  if inputs.forecastedBri.amount < inputs.bri.amount then .briExceedsForecast
  else if inputs.bri.amount < inputs.forecastedBri.amount then .forecastExceedsBri
  else .briEqualsForecast

/--
Returns 1000 times the Designated Share before the collar, branch by branch.

The scaling keeps 50% and 60.5% exact; the result is floored once at the end.
-/
-- Art. VII §12(a)(15)(i)-(ii)
def computeScaledUncollaredShare (inputs : DesignatedShareInputs) : Nat :=
  let bri := inputs.bri.amount
  let forecast := inputs.forecastedBri.amount
  match compareToForecast inputs with
  | .briExceedsForecast => 500 * forecast + 605 * (bri - forecast)
  | .forecastExceedsBri => 500 * forecast - 605 * (forecast - bri)
  | .briEqualsForecast => 500 * bri

/-- Returns the Designated Share: the branch formula, held between 49% and 51% of BRI. -/
-- Art. VII §12(a)(15), including the "Notwithstanding" collar
def computeDesignatedShare (inputs : DesignatedShareInputs) : Dollars :=
  let uncollared := computeScaledUncollaredShare inputs / 1000
  let floorAmount := inputs.bri.amount * 49 / 100
  let ceilingAmount := inputs.bri.amount * 51 / 100
  ⟨Nat.min ceilingAmount (Nat.max floorAmount uncollared)⟩

/--
All three branches of §12(a)(15) are one formula: 60.5% of BRI less 10.5% of
Forecasted BRI. So the branches agree at the boundary and leave no gap.
-/
theorem branchesShareOneFormula (inputs : DesignatedShareInputs)
    (noTruncation : 605 * (inputs.forecastedBri.amount - inputs.bri.amount)
      ≤ 500 * inputs.forecastedBri.amount) :
    computeScaledUncollaredShare inputs + 105 * inputs.forecastedBri.amount
      = 605 * inputs.bri.amount := by
  simp only [computeScaledUncollaredShare, compareToForecast]
  split <;> rename_i comparison heq <;> split at heq <;> (try split at heq) <;>
    simp_all <;> omega

/-- The collar always holds the Designated Share between 49% and 51% of BRI. -/
theorem designatedShareWithinCollar (inputs : DesignatedShareInputs) :
    inputs.bri.amount * 49 / 100 ≤ (computeDesignatedShare inputs).amount ∧
      (computeDesignatedShare inputs).amount ≤ inputs.bri.amount * 51 / 100 := by
  simp only [computeDesignatedShare, Nat.min_def, Nat.max_def]
  constructor <;> split <;> split <;> omega

/-- Example (X): BRI $10 billion, forecast $9.5 billion, share $5.0525 billion. -/
theorem exampleXMatches :
    computeDesignatedShare ⟨⟨10_000_000_000⟩, ⟨9_500_000_000⟩⟩ = ⟨5_052_500_000⟩ := by
  decide

/-- Example (Y): BRI $9.5 billion, forecast $10 billion, share $4.6975 billion. -/
theorem exampleYMatches :
    computeDesignatedShare ⟨⟨9_500_000_000⟩, ⟨10_000_000_000⟩⟩ = ⟨4_697_500_000⟩ := by
  decide

/-- Example (Y) states 49.4474% of BRI; the share is 49.44736...% of BRI. -/
theorem exampleYPercentMatches :
    4_697_500_000 * 10_000_000 / 9_500_000_000 = 4_944_736 := by
  decide

/-- Example (Z): the 51% ceiling cuts $5.105 billion to $5.1 billion. -/
theorem exampleZMatches :
    computeDesignatedShare ⟨⟨10_000_000_000⟩, ⟨9_000_000_000⟩⟩ = ⟨5_100_000_000⟩ := by
  decide

/-- The 49% floor binds when BRI falls about 9% below forecast. -/
theorem floorBindsWhenBriFallsNinePercentShort :
    computeDesignatedShare ⟨⟨9_000_000_000⟩, ⟨10_000_000_000⟩⟩ = ⟨4_410_000_000⟩ := by
  decide

/-! ## §12(a)(3)-(5): adjusted totals -/

/--
Audited totals for one Salary Cap Year.

`fundReimbursements` is the amount paid out of the League-wide fund of
Art. IV §6(h). That amount is itself a Benefit (Art. IV §6(h)), so it cannot
exceed Total Benefits.
-/
-- Art. VII §12(a)(3)-(4); Art. IV §6(h); Art. I §1(i), §1(vvv)
structure AuditedTotals where
  totalSalaries : Dollars
  totalBenefits : Dollars
  fundReimbursements : Dollars
  reimbursementsAreBenefits : fundReimbursements.amount ≤ totalBenefits.amount

/-- Returns Total Salaries plus the League-wide fund reimbursements. -/
-- Art. VII §12(a)(4)
def computeAdjustedTotalSalaries (totals : AuditedTotals) : Dollars :=
  ⟨totals.totalSalaries.amount + totals.fundReimbursements.amount⟩

/-- Returns Total Benefits less the League-wide fund reimbursements. -/
-- Art. VII §12(a)(3)
def computeAdjustedTotalBenefits (totals : AuditedTotals) : Dollars :=
  ⟨totals.totalBenefits.amount - totals.fundReimbursements.amount⟩

/-- Returns Adjusted Total Salaries plus Adjusted Total Benefits. -/
-- Art. VII §12(a)(5)
def computeAdjustedTotalSalariesAndBenefits (totals : AuditedTotals) : Dollars :=
  ⟨(computeAdjustedTotalSalaries totals).amount
    + (computeAdjustedTotalBenefits totals).amount⟩

/-- The adjustment only moves the reimbursements from Benefits to Salaries. -/
theorem adjustmentPreservesTotalSalariesAndBenefits (totals : AuditedTotals) :
    (computeAdjustedTotalSalariesAndBenefits totals).amount
      = totals.totalSalaries.amount + totals.totalBenefits.amount := by
  have bounded := totals.reimbursementsAreBenefits
  simp only [computeAdjustedTotalSalariesAndBenefits, computeAdjustedTotalSalaries,
    computeAdjustedTotalBenefits]
  omega

/-! ## §12(a)(20)-(21): Overage and Shortfall -/

/-- The result of comparing player costs with the Designated Share. -/
-- Art. VII §12(a)(20)-(21)
inductive SplitOutcome where
  | overage (amount : Dollars) (positive : 0 < amount.amount)
  | shortfall (amount : Dollars) (positive : 0 < amount.amount)
  | balanced

/-- Classifies a Salary Cap Year as an Overage, a Shortfall, or neither. -/
-- Art. VII §12(a)(20)-(21)
def classifySplit (adjustedTotalSalariesAndBenefits designatedShare : Dollars) :
    SplitOutcome :=
  let costs := adjustedTotalSalariesAndBenefits.amount
  let share := designatedShare.amount
  if overagePositive : share < costs then
    .overage ⟨costs - share⟩ (by show 0 < costs - share; omega)
  else if shortfallPositive : costs < share then
    .shortfall ⟨share - costs⟩ (by show 0 < share - costs; omega)
  else .balanced

/-- Returns the Overage Amount, zero when there is none. -/
-- Art. VII §12(a)(20): "the amount, if any"
def SplitOutcome.overageAmount : SplitOutcome → Dollars
  | .overage amount _ => amount
  | .shortfall _ _ => 0
  | .balanced => 0

/-- Returns the Shortfall Amount, zero when there is none. -/
-- Art. VII §12(a)(21): "the amount, if any"
def SplitOutcome.shortfallAmount : SplitOutcome → Dollars
  | .overage _ _ => 0
  | .shortfall amount _ => amount
  | .balanced => 0

/-- Overage and Shortfall are the two truncated differences of the same pair. -/
theorem splitMatchesDefinitions (costs share : Dollars) :
    (classifySplit costs share).overageAmount.amount = costs.amount - share.amount ∧
      (classifySplit costs share).shortfallAmount.amount = share.amount - costs.amount := by
  simp only [classifySplit]
  split
  · simp only [SplitOutcome.overageAmount, SplitOutcome.shortfallAmount]
    constructor
    · trivial
    · show 0 = share.amount - costs.amount
      omega
  · split
    · simp only [SplitOutcome.overageAmount, SplitOutcome.shortfallAmount]
      constructor
      · show 0 = costs.amount - share.amount
        omega
      · trivial
    · simp only [SplitOutcome.overageAmount, SplitOutcome.shortfallAmount]
      constructor <;> (show 0 = _; omega)

/-- At most one of the Overage and the Shortfall is positive. -/
theorem overageOrShortfallIsZero (costs share : Dollars) :
    (classifySplit costs share).overageAmount.amount = 0 ∨
      (classifySplit costs share).shortfallAmount.amount = 0 := by
  have ⟨overageEq, shortfallEq⟩ := splitMatchesDefinitions costs share
  omega

/-- Designated Share plus Overage equals player costs plus Shortfall, in every case. -/
theorem splitReconciles (costs share : Dollars) :
    share.amount + (classifySplit costs share).overageAmount.amount
      = costs.amount + (classifySplit costs share).shortfallAmount.amount := by
  have ⟨overageEq, shortfallEq⟩ := splitMatchesDefinitions costs share
  omega

/-! ## §12(b)(1): reduction of the Additional Benefit Amount -/

/--
Returns the Uncapped Reduction Amount less any Shortfall Amount.

`carryoverAndInterest` is the Carryover Amount plus the Interest Amount.
-/
-- Art. VII §12(a)(23), §12(b)(1)
def computeNetReduction (costs share : Dollars) (carryoverAndInterest : Nat) : Nat :=
  let split := classifySplit costs share
  split.overageAmount.amount + carryoverAndInterest - split.shortfallAmount.amount

/-- Inputs of the §12(b)(1) benefit adjustment, before any reduction. -/
-- Art. VII §12(b)(1)
structure BenefitAdjustmentInputs where
  adjustedTotalSalaries : Dollars
  adjustedTotalSalariesAndBenefits : Dollars
  designatedShare : Dollars
  carryoverAndInterest : Nat
  additionalBenefitAmount : Dollars
  benefitWithinCosts :
    additionalBenefitAmount.amount ≤ adjustedTotalSalariesAndBenefits.amount

/-- Returns the cut to the Additional Benefit Amount: the excess over 10%, at most in full. -/
-- Art. VII §12(b)(1)
def computeBenefitReduction (inputs : BenefitAdjustmentInputs) : Nat :=
  let netReduction := computeNetReduction inputs.adjustedTotalSalariesAndBenefits
    inputs.designatedShare inputs.carryoverAndInterest
  let excess := netReduction - inputs.adjustedTotalSalaries.amount * 10 / 100
  Nat.min excess inputs.additionalBenefitAmount.amount

/--
After an uncapped §12(b)(1) reduction, the net reduction falls exactly to 10%
of Adjusted Total Salaries, even when the cut turns an Overage into a
Shortfall. So the parenthetical "decreasing the Overage Amount and/or
increasing the Shortfall Amount" is arithmetically sound.
-/
theorem benefitReductionBringsNetReductionToCap (inputs : BenefitAdjustmentInputs)
    (exceedsCap : inputs.adjustedTotalSalaries.amount * 10 / 100
      < computeNetReduction inputs.adjustedTotalSalariesAndBenefits
          inputs.designatedShare inputs.carryoverAndInterest)
    (reductionNotLimited : computeNetReduction inputs.adjustedTotalSalariesAndBenefits
        inputs.designatedShare inputs.carryoverAndInterest
      - inputs.adjustedTotalSalaries.amount * 10 / 100
      ≤ inputs.additionalBenefitAmount.amount) :
    computeNetReduction
        ⟨inputs.adjustedTotalSalariesAndBenefits.amount - computeBenefitReduction inputs⟩
        inputs.designatedShare inputs.carryoverAndInterest
      = inputs.adjustedTotalSalaries.amount * 10 / 100 := by
  have withinCosts := inputs.benefitWithinCosts
  revert exceedsCap reductionNotLimited
  simp only [computeBenefitReduction, computeNetReduction, Nat.min_def]
  have ⟨overageBefore, shortfallBefore⟩ := splitMatchesDefinitions
    inputs.adjustedTotalSalariesAndBenefits inputs.designatedShare
  generalize classifySplit inputs.adjustedTotalSalariesAndBenefits inputs.designatedShare
    = splitBefore at overageBefore shortfallBefore ⊢
  intro exceedsCap reductionNotLimited
  split
  · rename_i _
    have ⟨overageAfter, shortfallAfter⟩ := splitMatchesDefinitions
      ⟨inputs.adjustedTotalSalariesAndBenefits.amount
        - (splitBefore.overageAmount.amount + inputs.carryoverAndInterest
          - splitBefore.shortfallAmount.amount
          - inputs.adjustedTotalSalaries.amount * 10 / 100)⟩
      inputs.designatedShare
    simp only at overageAfter shortfallAfter
    omega
  · omega

/-! ## §12(a)(24): when the Withholding Percentage is renegotiated -/

/-- How the §2(a)(6) limit treats a Salary Cap after §2(a)(1)-(5). -/
-- Art. VII §2(a)(6)
inductive CapLimitOutcome where
  | withinLimits
  | heldAtTenPercentCeiling
  | heldAtPriorYearFloor
  deriving DecidableEq, Repr

/-- Classifies a Salary Cap against the §2(a)(6) floor and 110% ceiling. -/
-- Art. VII §2(a)(6)(a)-(b)
def classifyCapLimit (priorCap adjustedCap : Dollars) : CapLimitOutcome :=
  if priorCap.amount * 110 / 100 < adjustedCap.amount then .heldAtTenPercentCeiling
  else if adjustedCap.amount < priorCap.amount then .heldAtPriorYearFloor
  else .withinLimits

/--
§12(a)(24) asks for a Salary Cap "limited to [110%] [...] pursuant to
Section 2(a)(5)". In this example §2(a)(5) makes no adjustment at all, and
§2(a)(6)(b) alone holds the cap at 110%. §2(a)(5) only adds or subtracts a
per-Team Shortfall or Overage amount; it never limits anything to 110%.
-/
theorem tenPercentLimitComesFromSectionTwoASix :
    let priorCap : Dollars := 140_000_000
    let adjustedCap := CapLevels.applyAdjustment .unchanged ⟨168_000_000⟩
    classifyCapLimit priorCap adjustedCap = .heldAtTenPercentCeiling ∧
      CapLevels.limitToPriorYear priorCap adjustedCap = ⟨154_000_000⟩ := by
  decide

end NbaCba.ArticleVII.DesignatedShare
