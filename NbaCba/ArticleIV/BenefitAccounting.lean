import NbaCba.Core

/-!
# Projected Benefits and the Benefit Exclusion Amount

Formalizes the parts of Art. IV that decide which amounts count as Benefits:

- §8: Projected Benefits for the Salary Cap formula of Art. VII §2(a)(1).
- §9(b)(3), (6), (10), §9(c): the scaled exclusion amounts and the Allocation
  Percentage.
- §9(d): the Current Retiree Group and the Current Player Group.
-/

namespace NbaCba.ArticleIV.BenefitAccounting

open NbaCba

/-! ## §8: Projected Benefits -/

/-- How the NBA projects one benefit for the upcoming Salary Cap Year. -/
-- Art. IV §8(a)
inductive BenefitProjection where
  | estimatedInGoodFaith (amount : Dollars)
  /-- The amount is not reasonably calculable; the prior year's amount is given. -/
  | notReasonablyCalculable (priorYearAmount : Dollars)
  deriving DecidableEq, Repr

/-- Returns the projected amount, using 104.5% of the prior year when not calculable. -/
-- Art. IV §8(a)
def computeProjectedAmount : BenefitProjection → Dollars
  | .estimatedInGoodFaith amount => amount
  | .notReasonablyCalculable priorYearAmount => (Ratio.perMille 1045).applyFloor priorYearAmount

/-- Returns the Additional Benefit Amount that enters Projected Benefits: 1% of Projected BRI. -/
-- Art. IV §8(c); Art. VII §12(b)(2)
def computeProjectedAdditionalBenefitAmount (projectedBri : Dollars) : Dollars :=
  (Ratio.percent 1).applyFloor projectedBri

/-! ## §9(b)-(c): scaled exclusion amounts -/

/-- Whether the Players Association exercised the PA Third Two-Way Option before the year. -/
-- Art. IV §9(b)(6), (10), §9(c); Art. XXIX §5(b)
inductive ThirdTwoWayStatus where
  | thirdTwoWaySlotRemains
  | afterPaThirdTwoWayOption
  deriving DecidableEq, Repr

/--
Returns a 2023-24 amount scaled by Salary Cap growth, and cut by one third
after the PA Third Two-Way Option, rounded down to a whole dollar.
-/
-- Art. IV §9(b)(6), (10), §9(c)
def scaleTwoWayAmount (amount2023 salaryCap2023 salaryCap : Dollars)
    (status : ThirdTwoWayStatus) : Dollars :=
  let scaled := amount2023.amount * salaryCap.amount
  match status with
  | .thirdTwoWaySlotRemains => ⟨scaled / salaryCap2023.amount⟩
  | .afterPaThirdTwoWayOption => ⟨scaled * 2 / (salaryCap2023.amount * 3)⟩

/-- The 2023-24 exclusion for Two-Way Player 401(k) benefits. -/
-- Art. IV §9(b)(6)
def twoWay401kExclusion2023 : Dollars := 40_000

/-- The 2023-24 exclusion for the employer's payroll taxes on Two-Way Players. -/
-- Art. IV §9(b)(10)
def twoWayPayrollTaxExclusion2023 : Dollars := 201_000

/-- The 2023-24 Two-Way Salary Exclusion Amount. -/
-- Art. IV §9(c)
def twoWaySalaryExclusion2023 : Dollars := 5_250_000

/-- After the option, a 10% higher Salary Cap leaves $3,850,000 of the $5,250,000. -/
-- Art. IV §9(c)
example :
    scaleTwoWayAmount twoWaySalaryExclusion2023 100 110 .afterPaThirdTwoWayOption
      = 3_850_000 := by
  decide

/-- Enrollment in the Retiree Medical Plan on the day 60 days before the year ends. -/
-- Art. IV §9(b)(3)
structure RetireeMedicalEnrollment where
  currentRetireeGroupEnrolled : Nat
  totalEnrolled : Nat

/-- Returns the Current Retiree Group's share of Administrative Costs, rounded down. -/
-- Art. IV §9(b)(3)
def computeRetireeAdministrativeCostShare (administrativeCosts : Dollars)
    (enrollment : RetireeMedicalEnrollment) : Dollars :=
  ⟨administrativeCosts.amount * enrollment.currentRetireeGroupEnrolled / enrollment.totalEnrolled⟩

/-- Returns the §9(b)(3) exclusion: 50% of the Current Retiree Group's share. -/
-- Art. IV §9(b)(3)
def computeRetireeAdministrativeExclusion (administrativeCosts : Dollars)
    (enrollment : RetireeMedicalEnrollment) : Dollars :=
  (Ratio.percent 50).applyFloor (computeRetireeAdministrativeCostShare administrativeCosts enrollment)

/-! ## §9(d): the two groups of players -/

/-- A player's last day on an NBA Active List or Inactive List during a Regular Season. -/
-- Art. IV §9(d)
inductive LastListDay where
  | inSeason (season : Season)
  | neverOnActiveOrInactiveList
  deriving DecidableEq, Repr

/-- The groups that §9(d) defines. -/
-- Art. IV §9(d)(1)-(2)
inductive BenefitGroup where
  | currentRetireeGroup
  | currentPlayerGroup
  | inNeitherGroup
  deriving DecidableEq, Repr

/-- Returns the group of the player under §9(d)(1)-(2). -/
-- Art. IV §9(d)(1)-(2)
def classifyBenefitGroup : LastListDay → BenefitGroup
  | .inSeason season => if season.startYear < 2016 then .currentRetireeGroup else .currentPlayerGroup
  | .neverOnActiveOrInactiveList => .inNeitherGroup

end NbaCba.ArticleIV.BenefitAccounting
