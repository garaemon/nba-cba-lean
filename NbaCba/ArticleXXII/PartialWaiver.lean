import NbaCba.Core

/-!
# Partial Waiver Procedure

Formalizes Art. XXII §11(i): the bounds on a Partial Waiver Claim (§11(i)(ii)),
the room test (§11(i)(iii)), the split of Base Compensation between the
Claiming Team and the waiving Team (§11(i)(vi)(A)), and the adjustment after a
Subsequent Waiver (§11(i)(vii)(B)).

The CBA states a rounding rule only for the claim itself ("rounded to the
nearest dollar"). Every division here rounds down to a whole dollar.
-/

namespace NbaCba.ArticleXXII.PartialWaiver

open NbaCba

-- Art. XXII §11(i)(ii)
/--
A Remaining Protected Year: a remaining year whose Base Compensation has some
protection that does not depend on an event after the request for waivers.
-/
structure RemainingProtectedYear where
  baseCompensation : Dollars
  protectedBaseCompensation : Dollars
  minimumPlayerSalary : Dollars
  someProtection : 0 < protectedBaseCompensation.amount
  protectionAtMostBase : protectedBaseCompensation.amount ≤ baseCompensation.amount

/-- Returns the Base Compensation of the year that is not protected. -/
def RemainingProtectedYear.unprotectedBaseCompensation (year : RemainingProtectedYear) : Nat :=
  year.baseCompensation.amount - year.protectedBaseCompensation.amount

/-- Returns the total Base Compensation over the Remaining Protected Years. -/
def sumBaseCompensation : List RemainingProtectedYear → Nat
  | [] => 0
  | year :: rest => year.baseCompensation.amount + sumBaseCompensation rest

/-- Returns the total protected Base Compensation over the Remaining Protected Years. -/
def sumProtected : List RemainingProtectedYear → Nat
  | [] => 0
  | year :: rest => year.protectedBaseCompensation.amount + sumProtected rest

/-- Returns the total unprotected Base Compensation over the Remaining Protected Years. -/
def sumUnprotected : List RemainingProtectedYear → Nat
  | [] => 0
  | year :: rest => year.unprotectedBaseCompensation + sumUnprotected rest

/-- Returns the total applicable Minimum Player Salary over the Remaining Protected Years. -/
def sumMinimumSalary : List RemainingProtectedYear → Nat
  | [] => 0
  | year :: rest => year.minimumPlayerSalary.amount + sumMinimumSalary rest

-- Art. XXII §11(i)(ii)
/--
Returns whether a Partial Waiver Claim lies in the allowed range: at least the
total Minimum Player Salary and the total unprotected Base Compensation, and
less than the total Base Compensation of the Remaining Protected Years.
-/
def isValidPartialWaiverClaim (years : List RemainingProtectedYear) (claim : Dollars) : Bool :=
  decide (sumMinimumSalary years ≤ claim.amount)
    && decide (claim.amount < sumBaseCompensation years)
    && decide (sumUnprotected years ≤ claim.amount)

-- Art. XXII §11(i)(vi)(A)
/-- Returns the Claiming Team Base Compensation Obligation for each Remaining Protected Year. -/
def allocateClaimingObligation (years : List RemainingProtectedYear) (claim : Dollars) :
    List Dollars :=
  let total := sumBaseCompensation years
  years.map fun year => ⟨claim.amount * year.baseCompensation.amount / total⟩

-- Art. XXII §11(i)(vi)(A)
/-- Returns the Waiving Team Base Compensation Obligation for each Remaining Protected Year. -/
def allocateWaivingObligation (years : List RemainingProtectedYear) (claim : Dollars) :
    List Dollars :=
  List.zipWith (fun year (share : Dollars) => ⟨year.baseCompensation.amount - share.amount⟩)
    years (allocateClaimingObligation years claim)

-- Art. XXII §11(i)(iii)
/-- Returns the room a claimant needs: its first-year obligation plus that year's Likely Bonuses. -/
def computeRequiredRoom (years : List RemainingProtectedYear) (claim : Dollars)
    (firstYearLikelyBonuses : Dollars) : Dollars :=
  match allocateClaimingObligation years claim with
  | [] => firstYearLikelyBonuses
  | firstShare :: _ => firstShare + firstYearLikelyBonuses

/-- Returns a sample Remaining Protected Year; the minimum salary is a placeholder. -/
def makeYear (base protectedAmount : Nat) (positive : 0 < protectedAmount := by decide)
    (atMost : protectedAmount ≤ base := by decide) : RemainingProtectedYear :=
  ⟨⟨base⟩, ⟨protectedAmount⟩, ⟨1_119_563⟩, positive, atMost⟩

/-- The §11(i)(vi)(A) example: $10M fully protected, then $11M 50% protected. -/
def exampleYears : List RemainingProtectedYear :=
  [makeYear 10_000_000 10_000_000, makeYear 11_000_000 5_500_000]

/--
The §11(i)(vi)(A) example agrees with the rule: the $6M claim is in range, and
the shares round to the printed $2.86M and $3.14M.
-/
-- Art. XXII §11(i)(ii), §11(i)(vi)(A)
theorem workedExample_matchesRule :
    isValidPartialWaiverClaim exampleYears ⟨6_000_000⟩ = true
    ∧ allocateClaimingObligation exampleYears ⟨6_000_000⟩ = [⟨2_857_142⟩, ⟨3_142_857⟩]
    ∧ (2_857_142 + 5_000) / 10_000 = 286 ∧ (3_142_857 + 5_000) / 10_000 = 314 := by
  decide

/-- Splits the total Base Compensation into its protected and unprotected parts. -/
theorem sumBaseCompensation_split (years : List RemainingProtectedYear) :
    sumBaseCompensation years = sumProtected years + sumUnprotected years := by
  induction years with
  | nil => rfl
  | cons year rest ih =>
    have atMost := year.protectionAtMostBase
    simp only [sumBaseCompensation, sumProtected, sumUnprotected,
      RemainingProtectedYear.unprotectedBaseCompensation]
    omega

/--
The unprotected-amount floor keeps the waiving Team's total at or below what it
would owe after an ordinary waiver: the protected Base Compensation.
-/
-- Art. XXII §11(i)(ii), §11(i)(vi)(A)
theorem waivingTeamTotal_atMostProtected (years : List RemainingProtectedYear) (claim : Dollars)
    (valid : isValidPartialWaiverClaim years claim = true) :
    sumBaseCompensation years - claim.amount ≤ sumProtected years := by
  simp only [isValidPartialWaiverClaim, Bool.and_eq_true, decide_eq_true_eq] at valid
  have split := sumBaseCompensation_split years
  omega

/-- A Contract paid the minimum every year has a minimum-salary total equal to its Base Compensation total. -/
theorem sumMinimumSalary_eq_of_minimumContract (years : List RemainingProtectedYear)
    (atMinimum : ∀ year ∈ years, year.baseCompensation = year.minimumPlayerSalary) :
    sumMinimumSalary years = sumBaseCompensation years := by
  induction years with
  | nil => rfl
  | cons year rest ih =>
    have head := atMinimum year (List.mem_cons_self ..)
    have tail := ih fun other member => atMinimum other (List.mem_cons_of_mem _ member)
    simp only [sumMinimumSalary, sumBaseCompensation, head, tail]

/--
A Contract at the Minimum Player Salary in every Remaining Protected Year admits
no Partial Waiver Claim: the floor equals the strict ceiling.
-/
-- Art. XXII §11(i)(ii)
theorem minimumContract_hasNoValidClaim (years : List RemainingProtectedYear) (claim : Dollars)
    (atMinimum : ∀ year ∈ years, year.baseCompensation = year.minimumPlayerSalary) :
    isValidPartialWaiverClaim years claim = false := by
  have equal := sumMinimumSalary_eq_of_minimumContract years atMinimum
  simp only [isValidPartialWaiverClaim, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

-- Art. XXII §11(i)(vii)(B)(1)-(2)
/--
Returns a team's obligation for a partially protected year after a Subsequent
Waiver: the obligation less its share of the unprotected amount still unpaid.
-/
def reduceForSubsequentWaiver (obligation yearTotal unprotectedRemaining : Dollars) : Dollars :=
  ⟨obligation.amount - obligation.amount * unprotectedRemaining.amount / yearTotal.amount⟩

/--
In the example's second year, the two adjusted obligations add to $1 more than
the protected $5.5M, because neither §11(i)(vii)(B) formula has a rounding rule.
-/
-- Art. XXII §11(i)(vii)(B)
theorem subsequentWaiverExample_overshootsByOneDollar :
    (reduceForSubsequentWaiver ⟨3_142_857⟩ ⟨11_000_000⟩ ⟨5_500_000⟩).amount
      + (reduceForSubsequentWaiver ⟨7_857_143⟩ ⟨11_000_000⟩ ⟨5_500_000⟩).amount
      = 5_500_001 := by
  decide

end NbaCba.ArticleXXII.PartialWaiver
