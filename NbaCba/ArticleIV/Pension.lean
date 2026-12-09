import NbaCba.Core

/-!
# Player pension benefits

Formalizes the decidable parts of Art. IV §1:

- §1(a)(1)-(2): the Monthly Benefit, the retirement ages, and the New Monthly
  Benefit formula.
- §1(b): when a Two-Way Player counts as on a Roster. Art. IV §3(a)(7) uses the
  same test for a Year of NBA Service, so this module serves both.
- §1(d)(1)-(2): the two Code-based caps on accrued and payable benefits.

Pension amounts carry cents ($1,001.47), so this module counts cents rather
than the whole-dollar `Dollars` of Core.
-/

namespace NbaCba.ArticleIV.Pension

open NbaCba

/-- An amount of money in US cents. -/
structure Cents where
  amount : Nat
  deriving DecidableEq, Repr

instance : OfNat Cents n := ⟨⟨n⟩⟩

/-- The Monthly Benefit per Year of Credited Service on the effective date. -/
-- Art. IV §1(a)(1)
def monthlyBenefitAtEffectiveDate : Cents := 100_147

/-- The birthday after which the Normal Retirement Date falls, from February 2, 2024. -/
-- Art. IV §1(a)(2)(i)(A)
def normalRetirementAge : Nat := 62

/-- The birthday after which the Early Retirement Date may fall, from February 2, 2024. -/
-- Art. IV §1(a)(2)(i)(B)
def earlyRetirementAge : Nat := 45

/--
Returns the New Monthly Benefit per Year of Credited Service: the annual Code
limit divided by 120, rounded down to a cent. The CBA states no rounding.
-/
-- Art. IV §1(a)(2)(ii)
def computeNewMonthlyBenefit (annualCodeLimit : Cents) : Cents :=
  ⟨annualCodeLimit.amount / 120⟩

/-- Returns the annual Normal Retirement Pension before the §1(d) caps. -/
-- Art. IV §1(a)(2)(ii)
def computeAnnualNormalPension (monthlyBenefit : Cents) (yearsOfCreditedService : Nat) :
    Cents :=
  ⟨monthlyBenefit.amount * yearsOfCreditedService * 12⟩

/--
Ten Years of Credited Service at the New Monthly Benefit reach the annual
Code limit to within rounding, because 120 months is ten years of twelve months.
-/
-- Art. IV §1(a)(2)(ii)
theorem tenYearsReachCodeLimit (annualCodeLimit : Nat) :
    (computeAnnualNormalPension (computeNewMonthlyBenefit ⟨annualCodeLimit⟩) 10).amount
        ≤ annualCodeLimit ∧
      annualCodeLimit < (computeAnnualNormalPension
        (computeNewMonthlyBenefit ⟨annualCodeLimit⟩) 10).amount + 120 := by
  unfold computeAnnualNormalPension computeNewMonthlyBenefit
  simp only
  omega

/--
Eleven Years of Credited Service exceed the annual Code limit, so the §1(d)
caps bind for every player with more than ten years.
-/
-- Art. IV §1(a)(2)(ii), §1(d)(1)
theorem elevenYearsExceedCodeLimit (annualCodeLimit : Nat) (hLimit : 1_320 ≤ annualCodeLimit) :
    annualCodeLimit < (computeAnnualNormalPension
      (computeNewMonthlyBenefit ⟨annualCodeLimit⟩) 11).amount := by
  unfold computeAnnualNormalPension computeNewMonthlyBenefit
  simp only
  omega

/--
The two annual limits that §1(d) applies: the Code as in effect for the Plan
Year, and the Code as in effect on the effective date with only cost-of-living
adjustments.
-/
-- Art. IV §1(d)(1)-(2)
structure CodeLimits where
  limitUnderCurrentCode : Cents
  limitUnderFrozenCode : Cents

/-- Returns the largest annual benefit that both §1(d)(1) and §1(d)(2) allow. -/
-- Art. IV §1(d)(1)-(2)
def computeCappedAnnualPension (limits : CodeLimits) (uncapped : Cents) : Cents :=
  ⟨Nat.min uncapped.amount
    (Nat.min limits.limitUnderCurrentCode.amount limits.limitUnderFrozenCode.amount)⟩

/-! ## §1(b): Two-Way Players on a Roster -/

/-- The facts about one Regular Season that §1(b) uses for a Two-Way Player. -/
-- Art. IV §1(b); Art. IV §3(a)(7)
structure TwoWaySeasonRecord where
  /-- On an Active List, Inactive List, or Two-Way List of any Team on February 2. -/
  onListOnFebruary2 : Bool
  gamesOnActiveList : Nat
  teamRegularSeasonGames : Nat

/-- Returns whether the Two-Way Player counts as on a Roster for the Regular Season. -/
-- Art. IV §1(b)(1)-(2); Art. IV §3(a)(7)(i)-(ii)
def isTwoWayPlayerCreditedForSeason (record : TwoWaySeasonRecord) : Bool :=
  record.onListOnFebruary2 || decide (record.teamRegularSeasonGames ≤ 2 * record.gamesOnActiveList)

/-- Forty-one Active List games out of 82 meet the 50% test even off every list on February 2. -/
-- Art. IV §1(b)(2)
example : isTwoWayPlayerCreditedForSeason ⟨false, 41, 82⟩ = true := by decide

end NbaCba.ArticleIV.Pension
