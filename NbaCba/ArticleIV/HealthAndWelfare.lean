import NbaCba.Core

/-!
# Player health and welfare benefits

Formalizes the Tuition Reimbursement Benefit of Art. IV §3(a)(6), the only part
of §3 with a formula. The rest of §3 names insurance policies, trust
administration, and termination procedures.
-/

namespace NbaCba.ArticleIV.HealthAndWelfare

open NbaCba

/-- The most Tuition Reimbursement Benefit that one Salary Cap Year earns. -/
-- Art. IV §3(a)(6)(i)(A)
def annualTuitionBenefitCap : Dollars := 41_667

/-- The lifetime cap on Tuition Reimbursement Benefits earned. -/
-- Art. IV §3(a)(6)(i)(B)
def lifetimeTuitionBenefitCap : Dollars := 125_000

/-- The one-time increase for a player with three or more Years of NBA Service. -/
-- Art. IV §3(a)(6)(i)
def oneTimeTuitionIncrease : Dollars := 24_000

/-- The most Educational Expenses reimbursed to one player in a calendar year. -/
-- Art. IV §3(a)(6)(ii)
def calendarYearReimbursementCap : Dollars := 62_500

/-- The most Educational Expenses reimbursed to all players in a Salary Cap Year. -/
-- Art. IV §3(a)(6)(ii)
def leagueWideReimbursementCap : Dollars := 4_276_185

/-- Returns the benefit one Salary Cap Year earns, given the benefits earned before it. -/
-- Art. IV §3(a)(6)(i)
def computeAnnualTuitionBenefit (previouslyEarned : Dollars) : Dollars :=
  Dollars.min annualTuitionBenefitCap (lifetimeTuitionBenefitCap - previouslyEarned)

/--
Whether the one-time $24,000 increase counts among the "Tuition Reimbursement
Benefits previously earned" that §3(a)(6)(i)(B) subtracts from $125,000.
-/
-- Art. IV §3(a)(6)(i)
inductive OneTimeIncreaseReading where
  | countsTowardLifetimeCap
  | sitsOutsideLifetimeCap
  deriving DecidableEq, Repr

/-- Returns the earned total that §3(a)(6)(i)(B) subtracts, under the reading. -/
-- Art. IV §3(a)(6)(i)
def computeEarnedTotalForCap (reading : OneTimeIncreaseReading) (earnedBeforeIncrease : Dollars) :
    Dollars :=
  match reading with
  | .countsTowardLifetimeCap => earnedBeforeIncrease + oneTimeTuitionIncrease
  | .sitsOutsideLifetimeCap => earnedBeforeIncrease

/--
Returns the total benefit a player holds after the increase and `years` more
Salary Cap Years, under the reading.
-/
-- Art. IV §3(a)(6)(i)
def computeTotalBenefitAfterYears (reading : OneTimeIncreaseReading)
    (earnedBeforeIncrease : Dollars) : Nat → Dollars
  | 0 => earnedBeforeIncrease + oneTimeTuitionIncrease
  | years + 1 =>
    let earnedForCap := computeEarnedTotalForCap reading
      (computeTotalBenefitAfterYears reading earnedBeforeIncrease years - oneTimeTuitionIncrease)
    computeTotalBenefitAfterYears reading earnedBeforeIncrease years
      + computeAnnualTuitionBenefit earnedForCap

/-- Three capped years earn $125,001, so the lifetime cap trims the third year by $1. -/
-- Art. IV §3(a)(6)(i)
theorem threeAnnualCapsExceedLifetimeCap :
    annualTuitionBenefitCap.amount * 3 = lifetimeTuitionBenefitCap.amount + 1 ∧
    computeAnnualTuitionBenefit ⟨83_334⟩ = 41_666 := by
  decide

/--
Finding HW-1: a veteran who had earned $101,000 before the 2023 Agreement holds
$125,000 for life if the one-time increase counts toward the $125,000 cap, and
$149,000 if it does not.
-/
-- Art. IV §3(a)(6)(i)
theorem oneTimeIncreaseReadingChangesLifetimeBenefit :
    computeTotalBenefitAfterYears .countsTowardLifetimeCap 101_000 3 = 125_000 ∧
    computeTotalBenefitAfterYears .sitsOutsideLifetimeCap 101_000 3 = 149_000 := by
  decide

end NbaCba.ArticleIV.HealthAndWelfare
