import NbaCba.Core

/-!
# Determination of Salary

Formalizes parts of Art. VII §3: the Over 38 rule (§3(a)(2)), signing bonus
allocation (§3(b)), loans to players (§3(c)), and Incentive Compensation
(§3(d)).

The CBA states no rounding rule for signing bonus allocation. Every division
here rounds down to a whole dollar, and a finding shows the effect.
-/

namespace NbaCba.ArticleVII.Salary

open NbaCba

/-! ## §3(a)(2): the Over 38 rule -/

/--
Returns the one-based contract year at which §3(a)(2)(i) starts attributing
Salary to prior years: the later of the fourth year and the first year that
covers a Season following the player's 38th birthday.
-/
-- Art. VII §3(a)(2)(i)
def computeFirstReattributedYear (firstYearAfter38thBirthday : Nat) : Nat :=
  Nat.max 4 firstYearAfter38thBirthday

/--
The First Zero Year is at least the fourth year under §3(a)(2)(i) and the fifth
under §3(a)(2)(ii), so "the second Salary Cap Year prior to the First Zero Year"
in §3(a)(2)(iii) always names a year of the Contract.
-/
-- Art. VII §3(a)(2)(i)-(iii), (vi)
theorem secondYearBeforeFirstZeroYearExists (firstYearAfter38thBirthday : Nat) :
    1 ≤ computeFirstReattributedYear firstYearAfter38thBirthday - 2 := by
  unfold computeFirstReattributedYear
  simp only [Nat.max_def]
  split <;> omega

/-! ## §3(b): signing bonuses -/

/-- The share of one year's Base Compensation protected for lack of skill, in whole percent. -/
-- Art. II §4; Art. VII §3(b)(2)
structure ProtectionPercent where
  value : Nat
  atMostHundred : value ≤ 100 := by decide
  deriving Repr

/-- One Salary Cap Year of a Player Contract, as the signing bonus allocation sees it. -/
-- Art. VII §3(b)(2)
structure ContractYear where
  baseCompensation : Dollars
  protection : ProtectionPercent

/-- Whether a Player Contract contains an Early Termination Option. -/
-- Art. I §1(u), §1(v); Art. VII §3(b)(2)
inductive EarlyTermination where
  | absent
  /-- The Effective Season falls in the Salary Cap Year with this zero-based index. -/
  | effectiveFrom (yearIndex : Nat)

/-- The outcome of allocating a signing bonus under §3(b)(2). -/
-- Art. VII §3(b)(2)
inductive BonusAllocation where
  /-- One share per Salary Cap Year over which the bonus is allocated. -/
  | proportional (shares : List Dollars)
  | allToFirstYear (amount : Dollars)
  /-- Neither sentence of §3(b)(2) yields an allocation. -/
  | noApplicableRule
  deriving DecidableEq, Repr

/-- Returns the sum of the protection percentages of the given years. -/
def sumProtection (years : List ContractYear) : Nat :=
  (years.map (·.protection.value)).foldl (· + ·) 0

/-- Returns the Salary Cap Years that precede the ETO's Effective Season, or all years. -/
-- Art. VII §3(b)(2), proviso
def listAllocationYears (years : List ContractYear) (eto : EarlyTermination) :
    List ContractYear :=
  match eto with
  | .absent => years
  | .effectiveFrom yearIndex => years.take yearIndex

/--
Returns one share per weight, proportional to the weights and rounded down.
The caller must pass weights with a positive sum.
-/
def allocateProportionally (bonus : Dollars) (weights : List Nat) : List Dollars :=
  let totalWeight := weights.foldl (· + ·) 0
  weights.map fun weight => ⟨bonus.amount * weight / totalWeight⟩

/--
Returns the §3(b)(2) allocation of a signing bonus earned on signing.

The all-to-first-year fallback tests the whole Contract, but the proportional
rule runs only over years before the ETO's Effective Season, so the two
conditions can both fail.
-/
-- Art. VII §3(b)(2)
def allocateSigningBonus (bonus : Dollars) (years : List ContractYear)
    (eto : EarlyTermination) : BonusAllocation :=
  if sumProtection years = 0 then
    .allToFirstYear bonus
  else
    let allocationYears := listAllocationYears years eto
    if sumProtection allocationYears = 0 then
      .noApplicableRule
    else
      .proportional (allocateProportionally bonus
        (allocationYears.map (·.protection.value)))

/-- A three-year Contract that protects only the third year, with an ETO effective in the third year. -/
def contractProtectedOnlyAfterEto : List ContractYear :=
  [⟨⟨5_000_000⟩, ⟨0, by decide⟩⟩, ⟨⟨5_000_000⟩, ⟨0, by decide⟩⟩,
    ⟨⟨5_000_000⟩, ⟨100, by decide⟩⟩]

/-- Finding SAL-1: §3(b)(2) gives no allocation when protection exists only from the ETO onward. -/
theorem signingBonusHasNoAllocationWhenOnlyPostEtoYearsAreProtected :
    allocateSigningBonus ⟨3_000_000⟩ contractProtectedOnlyAfterEto (.effectiveFrom 2)
      = .noApplicableRule := by
  decide

/-- Returns the "in equal parts" reading of §3(b)(3)(i): the same share for every year. -/
-- Art. VII §3(b)(3)(i), reading A
def allocateInEqualParts (bonus : Dollars) (protectionPercents : List Nat) : List Dollars :=
  protectionPercents.map fun _ => ⟨bonus.amount / protectionPercents.length⟩

/-- Returns the "in proportion to the percentage protected" reading of §3(b)(3)(i). -/
-- Art. VII §3(b)(3)(i), reading B
def allocateInProportionToProtection (bonus : Dollars) (protectionPercents : List Nat) :
    List Dollars :=
  allocateProportionally bonus protectionPercents

/-- Returns the reading of §3(b)(3)(i) that scales each equal part by its protection percentage. -/
-- Art. VII §3(b)(3)(i), reading C
def allocateEqualPartsScaledByProtection (bonus : Dollars) (protectionPercents : List Nat) :
    List Dollars :=
  protectionPercents.map fun percent =>
    ⟨bonus.amount / protectionPercents.length * percent / 100⟩

/-- Returns the sum of a list of amounts. -/
def sumDollars (amounts : List Dollars) : Nat :=
  (amounts.map (·.amount)).foldl (· + ·) 0

/--
Finding SAL-2: with a fully protected and a half protected extended year, the
three readings of "in equal parts ... in proportion to" give three allocations,
and reading C does not allocate the whole bonus.
-/
theorem extensionBonusReadingsDiffer :
    allocateInEqualParts ⟨3_000_000⟩ [100, 50] = [⟨1_500_000⟩, ⟨1_500_000⟩] ∧
    allocateInProportionToProtection ⟨3_000_000⟩ [100, 50] = [⟨2_000_000⟩, ⟨1_000_000⟩] ∧
    allocateEqualPartsScaledByProtection ⟨3_000_000⟩ [100, 50]
      = [⟨1_500_000⟩, ⟨750_000⟩] ∧
    sumDollars (allocateEqualPartsScaledByProtection ⟨3_000_000⟩ [100, 50]) ≠ 3_000_000 := by
  decide

/-- Finding SAL-3: whole-dollar shares of a $1,000,000 bonus over three equal years lose a dollar. -/
theorem proportionalSharesLoseRoundingRemainder :
    sumDollars (allocateProportionally ⟨1_000_000⟩ [100, 100, 100]) = 999_999 := by
  decide

/-! ## §3(c): loans to players -/

/-- The facts §3(c)(2) uses to bound a loan made during a Season. -/
-- Art. VII §3(c)(2)
structure LoanContext where
  /-- Current Base Compensation for the relevant Season that is fully protected. -/
  fullyProtectedCurrentBase : Dollars
  /-- Contract years, including the current one, with fully protected Base Compensation. -/
  fullyProtectedYearCount : Nat
  fullyProtectedYearCountPositive : 0 < fullyProtectedYearCount
  /-- Fully protected Current Base Compensation not yet paid for the relevant Season. -/
  remainingCurrentBase : Dollars

/-- Returns the annual allocable repayment amount of a loan: equal parts over the protected years. -/
-- Art. VII §3(c)(2), second sentence
def computeAnnualAllocableRepayment (context : LoanContext) (loan : Dollars) : Dollars :=
  ⟨loan.amount / context.fullyProtectedYearCount⟩

/-- Returns the maximum loan: the protected base less the shortfall of the remaining base. -/
-- Art. VII §3(c)(2), third sentence
def computeMaximumLoan (context : LoanContext) : Dollars :=
  let maximumAnnualRepayment :=
    computeAnnualAllocableRepayment context context.fullyProtectedCurrentBase
  ⟨context.fullyProtectedCurrentBase.amount
    - (maximumAnnualRepayment.amount - context.remainingCurrentBase.amount)⟩

/-- Holds when the current Season's equal installment can be deducted from the remaining base. -/
-- Art. VII §3(c)(2), second sentence
def isCurrentInstallmentDeductible (context : LoanContext) (loan : Dollars) : Prop :=
  (computeAnnualAllocableRepayment context loan).amount ≤ context.remainingCurrentBase.amount

instance (context : LoanContext) (loan : Dollars) :
    Decidable (isCurrentInstallmentDeductible context loan) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- The CBA's example: $2 million fully protected, five years, nothing left to pay this Season. -/
def loanExample : LoanContext := ⟨⟨2_000_000⟩, 5, by decide, ⟨0⟩⟩

/--
Finding SAL-4: the formula reproduces the CBA's $1.6 million, but that loan's
equal installment over five years ($320,000) cannot come out of the $0 left
this Season.
-/
theorem loanExampleInstallmentIsNotDeductible :
    computeMaximumLoan loanExample = ⟨1_600_000⟩ ∧
    computeAnnualAllocableRepayment loanExample (computeMaximumLoan loanExample)
      = ⟨320_000⟩ ∧
    ¬ isCurrentInstallmentDeductible loanExample (computeMaximumLoan loanExample) := by
  decide

/-! ## §3(d): Incentive Compensation -/

/-- The prior-year team record that §3(d)(1) compares a team-performance bonus against. -/
-- Art. VII §3(d)(1)
inductive PriorTeamRecordReading where
  /-- The record of the Team that now holds the Contract. -/
  | currentTeam
  /-- The record of the Team the player played for in the prior year. -/
  | playersTeam

/-- A player traded during the prior Salary Cap Year, with the regular-season wins of each Team. -/
structure TradedPlayerPriorYear where
  currentTeamWins : Nat
  formerTeamWins : Nat

/-- Holds when a bonus for at least `threshold` Team wins counts as a Likely Bonus. -/
-- Art. VII §3(d)(1); Art. I §1(ff)
def isTeamWinsBonusLikely (reading : PriorTeamRecordReading) (prior : TradedPlayerPriorYear)
    (threshold : Nat) : Bool :=
  match reading with
  | .currentTeam => decide (threshold ≤ prior.currentTeamWins)
  | .playersTeam => decide (threshold ≤ prior.formerTeamWins)

/--
Finding SAL-5: after a trade, a 50-win bonus is Likely when measured by the
acquiring Team's 55 wins and Unlikely when measured by the former Team's 30.
-/
theorem tradedPlayerBonusClassificationDependsOnReading :
    isTeamWinsBonusLikely .currentTeam ⟨55, 30⟩ 50 = true ∧
    isTeamWinsBonusLikely .playersTeam ⟨55, 30⟩ 50 = false := by
  decide

end NbaCba.ArticleVII.Salary
