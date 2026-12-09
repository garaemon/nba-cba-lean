import NbaCba.Core

/-!
# Salary Cap, Minimum Team Salary, Tax Level, and Apron Levels

Formalizes Art. VII §2(a): how the five league-wide levels are computed for
each Salary Cap Year, adjusted by §2(a)(5), and limited by §2(a)(6).

The CBA states no rounding rule for any of these amounts. Every computation
here rounds down to a whole dollar, and the findings compare that choice with
the worked examples in the text.
-/

namespace NbaCba.ArticleVII.CapLevels

open NbaCba

theorem dollarsLtIff (left right : Dollars) : left < right ↔ left.amount < right.amount :=
  Iff.rfl

theorem dollarsLeIff (left right : Dollars) : left ≤ right ↔ left.amount ≤ right.amount :=
  Iff.rfl

/-- The five league-wide amounts that Art. VII §2(a) fixes for a Salary Cap Year. -/
-- Art. VII §2(a)(1), §2(a)(4)
structure CapLevels where
  minimumTeamSalary : Dollars
  salaryCap : Dollars
  taxLevel : Dollars
  firstApronLevel : Dollars
  secondApronLevel : Dollars
  deriving DecidableEq, Repr

/-- Holds when Minimum Team Salary < Salary Cap < Tax Level < First Apron < Second Apron. -/
def CapLevels.IsStrictlyOrdered (levels : CapLevels) : Prop :=
  levels.minimumTeamSalary.amount < levels.salaryCap.amount ∧
  levels.salaryCap.amount < levels.taxLevel.amount ∧
  levels.taxLevel.amount < levels.firstApronLevel.amount ∧
  levels.firstApronLevel.amount < levels.secondApronLevel.amount

instance (levels : CapLevels) : Decidable levels.IsStrictlyOrdered :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

/-! ## §2(a)(1): the Salary Cap -/

/-- Inputs to the Salary Cap formula of Art. VII §2(a)(1). -/
-- Art. VII §2(a)(1)
structure SalaryCapInputs where
  projectedBri : Dollars
  projectedBenefits : Dollars
  /-- Teams scheduled to play, other than Expansion Teams in their first two years. -/
  countedTeams : Nat
  countedTeamsPositive : 0 < countedTeams

/-- Returns 44.74% of Projected BRI, less Projected Benefits, divided by the team count. -/
-- Art. VII §2(a)(1)
def computeSalaryCap (inputs : SalaryCapInputs) : Dollars :=
  ⟨(inputs.projectedBri.amount * 4474 / 10000 - inputs.projectedBenefits.amount)
    / inputs.countedTeams⟩

/-- Returns the alternative parse in which only Projected Benefits is divided by the team count. -/
-- Art. VII §2(a)(1), alternative grammatical reading
def computeSalaryCapNarrowDivision (inputs : SalaryCapInputs) : Dollars :=
  ⟨inputs.projectedBri.amount * 4474 / 10000
    - inputs.projectedBenefits.amount / inputs.countedTeams⟩

/-- The two parses of §2(a)(1) differ by more than an order of magnitude. -/
theorem salaryCapParsesDiffer :
    let inputs : SalaryCapInputs :=
      ⟨⟨10_000_000_000⟩, ⟨400_000_000⟩, 30, by decide⟩
    computeSalaryCap inputs ≠ computeSalaryCapNarrowDivision inputs := by
  decide

/-! ## §2(a)(4): levels derived from the Salary Cap -/

/-- Returns 90% of the Salary Cap. -/
-- Art. VII §2(a)(4)(i)
def computeMinimumTeamSalary (salaryCap : Dollars) : Dollars :=
  ⟨salaryCap.amount * 90 / 100⟩

/-- Returns 121.5% of the Salary Cap. -/
-- Art. VII §2(a)(4)(ii)
def computeTaxLevel (salaryCap : Dollars) : Dollars :=
  ⟨salaryCap.amount * 1215 / 1000⟩

/--
Returns the 2023-24 First Apron Level: the Tax Level plus $6.716 million times
the average of the 2022-23 and 2023-24 Salary Caps over the 2022-23 Salary Cap.
-/
-- Art. VII §2(a)(4)(iii)(A), first sentence
def computeFirstApron2023 (taxLevel2023 cap2022 cap2023 : Dollars) : Dollars :=
  ⟨taxLevel2023.amount
    + 6_716_000 * (cap2022.amount + cap2023.amount) / (2 * cap2022.amount)⟩

/-- Returns the 2023-24 Second Apron Level: the Tax Level plus $17.5 million. -/
-- Art. VII §2(a)(4)(iii)(B), first sentence
def computeSecondApron2023 (taxLevel2023 : Dollars) : Dollars :=
  ⟨taxLevel2023.amount + 17_500_000⟩

/-- Returns a 2023-24 apron level scaled by the ratio of a later Salary Cap to the 2023-24 one. -/
-- Art. VII §2(a)(4)(iii)(A)-(B), second sentences
def scaleApronFrom2023 (apron2023 cap2023 capOfYear : Dollars) : Dollars :=
  ⟨apron2023.amount * capOfYear.amount / cap2023.amount⟩

/-! ## §2(a)(5): Shortfall and Overage adjustments -/

/-- The single adjustment that §2(a)(5) applies equally to all five levels. -/
-- Art. VII §2(a)(5)(i)-(ii)
inductive SmoothingAdjustment where
  | unchanged
  | increase (perLevelAmount : Dollars)
  | reduce (perLevelAmount : Dollars)
  deriving DecidableEq, Repr

/-- Applies a §2(a)(5) adjustment to one level. -/
-- Art. VII §2(a)(5)
def applyAdjustment (adjustment : SmoothingAdjustment) (level : Dollars) : Dollars :=
  match adjustment with
  | .unchanged => level
  | .increase amount => ⟨level.amount + amount.amount⟩
  | .reduce amount => ⟨level.amount - amount.amount⟩

/-- Inputs of the Overage reduction in Art. VII §2(a)(5)(ii). -/
-- Art. VII §2(a)(5)(ii)
structure OverageInputs where
  overageAmount : Dollars
  totalSalariesAndBenefits : Dollars
  briOfYear : Dollars
  projectedBriOfNextYear : Dollars
  teamsInNextYear : Nat

/-- Holds when Step 2 of §2(a)(5)(ii) ends the computation. -/
-- Art. VII §2(a)(5)(ii) STEP 2, first paragraph
def endsAtStepTwo (inputs : OverageInputs) : Prop :=
  inputs.projectedBriOfNextYear.amount - inputs.briOfYear.amount
      ≤ inputs.briOfYear.amount * 8 / 100 ∨
    inputs.overageAmount.amount * 100 > inputs.totalSalariesAndBenefits.amount * 9

/-- Holds when Step 2 of §2(a)(5)(ii) sends the computation to Step 3. -/
-- Art. VII §2(a)(5)(ii) STEP 2, second paragraph
def proceedsToStepThree (inputs : OverageInputs) : Prop :=
  inputs.projectedBriOfNextYear.amount * 100 > inputs.briOfYear.amount * 108 ∧
    inputs.overageAmount.amount * 100 ≤ inputs.totalSalariesAndBenefits.amount * 9

/-- Returns the per-level reduction of §2(a)(5)(ii), rounding each division down. -/
-- Art. VII §2(a)(5)(ii) STEPS 1-6
def computeOverageReduction (inputs : OverageInputs) : SmoothingAdjustment :=
  let stepOne := inputs.overageAmount.amount - inputs.totalSalariesAndBenefits.amount * 6 / 100
  let exceedsSixPercent :=
    inputs.overageAmount.amount * 100 > inputs.totalSalariesAndBenefits.amount * 6
  let exceedsNinePercent :=
    inputs.overageAmount.amount * 100 > inputs.totalSalariesAndBenefits.amount * 9
  let briGrowthAboveEightPercent :=
    inputs.projectedBriOfNextYear.amount * 100 > inputs.briOfYear.amount * 108
  if !exceedsSixPercent then .unchanged
  else if !briGrowthAboveEightPercent || exceedsNinePercent then
    .reduce ⟨stepOne / inputs.teamsInNextYear⟩
  else
    let stepThree := inputs.projectedBriOfNextYear.amount - inputs.briOfYear.amount * 108 / 100
    let stepFour := stepThree / 2
    if stepOne < stepFour then .unchanged
    else .reduce ⟨(stepOne - stepFour) / inputs.teamsInNextYear⟩

/-- Step 2's two branches are exact complements, so every input reaches exactly one branch. -/
theorem stepTwoBranchesAreComplementary (inputs : OverageInputs) :
    endsAtStepTwo inputs ↔ ¬ proceedsToStepThree inputs := by
  simp only [endsAtStepTwo, proceedsToStepThree]
  omega

/-- The first worked example of §2(a)(5)(ii) gives $2,333,333 when rounding down. -/
theorem overageFirstExampleMatches :
    computeOverageReduction
        ⟨⟨400_000_000⟩, ⟨5_500_000_000⟩, ⟨10_000_000_000⟩, ⟨10_500_000_000⟩, 30⟩
      = .reduce ⟨2_333_333⟩ := by
  decide

/-- The second worked example states $666,667, but rounding down gives $666,666. -/
theorem overageSecondExampleNeedsRoundingRule :
    computeOverageReduction
        ⟨⟨400_000_000⟩, ⟨5_500_000_000⟩, ⟨10_000_000_000⟩, ⟨10_900_000_000⟩, 30⟩
      = .reduce ⟨666_666⟩ := by
  decide

/-! ## §2(a)(6): no decrease and at most 10% growth -/

/-- Limits a level to between last year's amount and 110% of it. -/
-- Art. VII §2(a)(6)
def limitToPriorYear (priorYear computed : Dollars) : Dollars :=
  ⟨Nat.min (priorYear.amount * 110 / 100) (Nat.max priorYear.amount computed.amount)⟩

/-- The §2(a)(6) limit preserves strict order between two levels. -/
theorem limitToPriorYearPreservesOrder (lowerPrior upperPrior lowerComputed upperComputed : Dollars)
    (priorOrdered : lowerPrior.amount < upperPrior.amount)
    (computedOrdered : lowerComputed.amount < upperComputed.amount) :
    (limitToPriorYear lowerPrior lowerComputed).amount
      < (limitToPriorYear upperPrior upperComputed).amount := by
  simp only [limitToPriorYear, Nat.min_def, Nat.max_def]
  split <;> split <;> split <;> split <;> omega

/-- The §2(a)(6) limit can reverse two levels whose computed amounts are out of order. -/
theorem limitToPriorYearKeepsComputedInversion :
    (limitToPriorYear ⟨100⟩ ⟨108⟩).amount > (limitToPriorYear ⟨105⟩ ⟨106⟩).amount := by
  decide

/-- §2(a)(6) discards a §2(a)(3) or §2(a)(5) increase once the 110% limit binds. -/
theorem limitDiscardsIncrease :
    limitToPriorYear ⟨100_000_000⟩
        (applyAdjustment (.increase ⟨3_000_000⟩) ⟨110_000_000⟩)
      = limitToPriorYear ⟨100_000_000⟩ ⟨110_000_000⟩ := by
  decide

/-- §2(a)(6) discards a §2(a)(5)(ii) reduction once the no-decrease floor binds. -/
theorem limitDiscardsReduction :
    limitToPriorYear ⟨140_000_000⟩
        (applyAdjustment (.reduce ⟨2_333_333⟩) ⟨141_000_000⟩)
      = ⟨140_000_000⟩ := by
  decide

/-! ## Ordering of the formula values -/

/--
For any later year, the §2(a)(4) formulas give MTS < Cap < Tax, and First Apron
≤ Second Apron when the 2023-24 anchors are ordered.
-/
theorem formulaLevelsOrderedForLaterYear (cap2022 cap2023 capOfYear : Dollars)
    (capOfYearLarge : 1000 ≤ capOfYear.amount)
    (apronAnchorsOrdered :
      (computeFirstApron2023 (computeTaxLevel cap2023) cap2022 cap2023).amount
        < (computeSecondApron2023 (computeTaxLevel cap2023)).amount) :
    let firstApron2023 := computeFirstApron2023 (computeTaxLevel cap2023) cap2022 cap2023
    let secondApron2023 := computeSecondApron2023 (computeTaxLevel cap2023)
    computeMinimumTeamSalary capOfYear < capOfYear ∧
      capOfYear < computeTaxLevel capOfYear ∧
      (scaleApronFrom2023 firstApron2023 cap2023 capOfYear).amount
        ≤ (scaleApronFrom2023 secondApron2023 cap2023 capOfYear).amount := by
  simp only [dollarsLtIff, computeMinimumTeamSalary, computeTaxLevel, scaleApronFrom2023]
  refine ⟨by omega, by omega, ?_⟩
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ (Nat.le_of_lt apronAnchorsOrdered))

/--
The 2023-24 First Apron formula exceeds the Second Apron formula once the
2023-24 Salary Cap (before §2(a)(6)) is about 4.21 times the 2022-23 one.
-/
theorem firstApron2023ExceedsSecondUnderLargeGrowth :
    let cap2022 : Dollars := ⟨100_000_000⟩
    let cap2023 : Dollars := ⟨425_000_000⟩
    computeFirstApron2023 (computeTaxLevel cap2023) cap2022 cap2023
      > computeSecondApron2023 (computeTaxLevel cap2023) := by
  decide

/-! ## Which stage of a 2023-24 level anchors later years -/

/--
The stage at which the 2023-24 Tax Level and Apron Levels feed later formulas.
The clarifying sentence after §2(a)(4)(iii) fixes the stage of the Salary Cap
only, so the stage of the other levels is open.
-/
-- Art. VII §2(a)(4)(iii), "For clarity" sentence
inductive AnchorReading where
  /-- Use the amounts produced by §2(a)(4) before §2(a)(5)-(6). -/
  | formulaAmounts
  /-- Use the amounts in force for 2023-24, after §2(a)(5)-(6). -/
  | amountsInForce
  deriving DecidableEq, Repr

/-- The 2022-23 levels under the 2017 CBA, which had a single apron. -/
structure LegacyLevels2022 where
  minimumTeamSalary : Dollars
  salaryCap : Dollars
  taxLevel : Dollars
  apronLevel : Dollars

/-- Publicly reported 2022-23 levels; these figures are not part of the CBA text. -/
def reportedLevels2022 : LegacyLevels2022 :=
  ⟨⟨111_290_000⟩, ⟨123_655_000⟩, ⟨150_267_000⟩, ⟨156_983_000⟩⟩

/--
Returns the 2023-24 levels in force, with no §2(a)(5) adjustment.
The 2023-24 Second Apron Level has no 2022-23 counterpart, so §2(a)(6) cannot
apply to it and it is left unlimited here.
-/
-- Art. VII §2(a)(1)-(6)
def computeLevels2023 (reading : AnchorReading) (legacy : LegacyLevels2022)
    (formulaCap2023 : Dollars) : CapLevels :=
  let formulaTax := computeTaxLevel formulaCap2023
  let taxInForce := limitToPriorYear legacy.taxLevel formulaTax
  let taxForAprons := match reading with
    | .formulaAmounts => formulaTax
    | .amountsInForce => taxInForce
  let formulaFirstApron := computeFirstApron2023 taxForAprons legacy.salaryCap formulaCap2023
  { minimumTeamSalary :=
      limitToPriorYear legacy.minimumTeamSalary (computeMinimumTeamSalary formulaCap2023)
    salaryCap := limitToPriorYear legacy.salaryCap formulaCap2023
    taxLevel := taxInForce
    firstApronLevel := limitToPriorYear legacy.apronLevel formulaFirstApron
    secondApronLevel := computeSecondApron2023 taxForAprons }

/-- Returns the 2023-24 First and Second Apron formula amounts that anchor later years. -/
-- Art. VII §2(a)(4)(iii)(A)-(B)
def computeApronAnchors (reading : AnchorReading) (legacy : LegacyLevels2022)
    (formulaCap2023 : Dollars) : Dollars × Dollars :=
  let levels2023 := computeLevels2023 reading legacy formulaCap2023
  match reading with
  | .formulaAmounts =>
    let formulaTax := computeTaxLevel formulaCap2023
    (computeFirstApron2023 formulaTax legacy.salaryCap formulaCap2023,
      computeSecondApron2023 formulaTax)
  | .amountsInForce => (levels2023.firstApronLevel, levels2023.secondApronLevel)

/-- Returns the 2024-25 levels in force, with no §2(a)(5) adjustment. -/
-- Art. VII §2(a)(1)-(6)
def computeLevels2024 (reading : AnchorReading) (legacy : LegacyLevels2022)
    (formulaCap2023 formulaCap2024 : Dollars) : CapLevels :=
  let prior := computeLevels2023 reading legacy formulaCap2023
  let anchors := computeApronAnchors reading legacy formulaCap2023
  { minimumTeamSalary :=
      limitToPriorYear prior.minimumTeamSalary (computeMinimumTeamSalary formulaCap2024)
    salaryCap := limitToPriorYear prior.salaryCap formulaCap2024
    taxLevel := limitToPriorYear prior.taxLevel (computeTaxLevel formulaCap2024)
    firstApronLevel := limitToPriorYear prior.firstApronLevel
      (scaleApronFrom2023 anchors.1 formulaCap2023 formulaCap2024)
    secondApronLevel := limitToPriorYear prior.secondApronLevel
      (scaleApronFrom2023 anchors.2 formulaCap2023 formulaCap2024) }

/--
With a 17% jump in the 2023-24 formula Salary Cap, reading the anchors as the
amounts in force puts the 2024-25 First Apron Level below the 2024-25 Tax Level.
-/
theorem amountsInForceReadingBreaksOrder :
    let levels := computeLevels2024 .amountsInForce reportedLevels2022
      ⟨145_000_000⟩ ⟨150_000_000⟩
    levels.firstApronLevel < levels.taxLevel := by
  decide

/-- The same inputs keep all five levels ordered under the formula-amount reading. -/
theorem formulaAmountsReadingKeepsOrder :
    (computeLevels2024 .formulaAmounts reportedLevels2022
      ⟨145_000_000⟩ ⟨150_000_000⟩).IsStrictlyOrdered := by
  decide

/-! ## The 2023-24 Second Apron Level has no prior-year amount -/

/--
Reading the 2017 CBA "Apron Level" as the 2022-23 Second Apron Level caps the
2023-24 Second Apron Level at 110% of $156.983 million, which leaves less than
$1 million between the two aprons instead of the roughly $10.5 million that the
$6.716 million and $17.5 million add-ons imply.
-/
theorem legacyApronAsSecondApronPriorCollapsesGap :
    let levels := computeLevels2023 .amountsInForce reportedLevels2022 ⟨140_000_000⟩
    let limitedSecondApron := limitToPriorYear reportedLevels2022.apronLevel levels.secondApronLevel
    limitedSecondApron.amount - levels.firstApronLevel.amount < 1_000_000 := by
  decide

/-! ## Rounding -/

/--
The §2(a)(4) example states a First Apron Level of $169.807 million; exact
arithmetic is not a whole $1,000.
-/
theorem firstApronExampleIsRounded :
    computeFirstApron2023 ⟨162_810_000⟩ ⟨123_655_000⟩ ⟨134_000_000⟩ = ⟨169_806_930⟩ := by
  decide

/--
The §2(a)(4) example states a 2024-25 Tax Level of $170.951 million, which
rounds up $170,950,500.
-/
theorem taxLevelExampleRoundsUp :
    computeTaxLevel ⟨140_700_000⟩ = ⟨170_950_500⟩ := by
  decide

/--
The publicly reported 2023-24 Salary Cap ($136.021 million) and Tax Level
($165.294 million) each exceed 110% of the 2022-23 amounts, breaching
§2(a)(6)(b), because the amounts were rounded up to the next $1,000.
-/
theorem reportedLevels2023ExceedTenPercentLimit :
    (136_021_000 : Nat) * 100 > reportedLevels2022.salaryCap.amount * 110 ∧
      (165_294_000 : Nat) * 100 > reportedLevels2022.taxLevel.amount * 110 := by
  decide

end NbaCba.ArticleVII.CapLevels
