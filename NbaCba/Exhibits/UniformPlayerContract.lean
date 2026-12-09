import NbaCba.Core

/-!
# Uniform Player Contract: payment and termination (Exhibit A)

Formalizes the money paragraphs of the Uniform Player Contract (UPC) and the
Art. II rules that amend them:

- ¶3(a): the default schedule of twenty-four semi-monthly installments from
  November 1.
- ¶3(b): training camp pay and its recovery from the first two installments.
- Art. II §6(g): the Minimum Player Salary Advance and its recovery.
- ¶16(a)-(e): what a Team owes when it terminates a Contract.
- Art. II §4(a)-(e): the UPC paragraphs that Compensation protection
  overrides.

Findings are recorded in `docs/findings/exhibits.md`.
-/

namespace NbaCba.Exhibits.UniformPlayerContract

open NbaCba

/-! ## ¶3(a): the default payment schedule -/

-- UPC ¶3(a): "twenty-four (24) equal semi-monthly payments beginning with
-- the first of said payments on November 1st".
/-- The number of installments in the default schedule. -/
def defaultInstallmentCount : Nat := 24

/-- Returns one default installment, rounded down to a whole dollar. -/
-- UPC ¶3(a)
def computeDefaultInstallment (annualCompensation : Dollars) : Dollars :=
  ⟨annualCompensation.amount / defaultInstallmentCount⟩

/-- A pay date of ¶3(a), counted in months from November of the contract year. -/
-- UPC ¶3(a): "on the first and fifteenth of each month"
structure PayDate where
  monthsAfterNovember : Nat
  isFifteenth : Bool
  deriving DecidableEq, Repr

/-- Returns the pay date of the installment with the given zero-based index. -/
-- UPC ¶3(a)
def locateInstallment (index : Nat) : PayDate :=
  ⟨index / 2, index % 2 == 1⟩

/-- The last default installment falls on October 15 of the next calendar
year, eleven months after November: after the June 30 end of the Salary Cap
Year and after the Regular Season. -/
theorem lastDefaultInstallment_isOctober15 :
    locateInstallment (defaultInstallmentCount - 1) = ⟨11, true⟩ := by
  decide

/-- Returns the number of installments paid on or before a pay date. -/
-- UPC ¶3(a)
def countInstallmentsPaidBy (date : PayDate) : Nat :=
  Nat.min defaultInstallmentCount
    (2 * date.monthsAfterNovember + (if date.isFifteenth then 2 else 1))

/-- By April 15, near the end of a Regular Season, the player has received
only half of his default installments. -/
theorem installmentsPaidByApril15_isHalf :
    countInstallmentsPaidBy ⟨5, true⟩ = defaultInstallmentCount / 2 := by
  decide

/-! ## ¶3(b) and Art. II §6(g): advances recovered from the first installments -/

/-- The weekly training camp pay of ¶3(b). -/
-- UPC ¶3(b): "$4,500 per week, pro rata"
def weeklyCampPay : Dollars := 4500

/-- The two classes of player for which ¶3(b) caps the paid weeks. -/
-- UPC ¶3(b)
inductive CampPayClass where
  | veteran
  | firstYearPlayer
  deriving DecidableEq, Repr

/-- Returns the most weeks of camp pay for the class. -/
-- UPC ¶3(b): "up to a maximum of four (4) weeks for Veterans and up to a
-- maximum of five (5) weeks for First-Year Players"
def selectMaxCampWeeks : CampPayClass → Nat
  | .veteran => 4
  | .firstYearPlayer => 5

/-- The facts that decide which of the two caps names a player. -/
-- Art. I §1(gggg); Art. XX §1(c)
structure PlayerStatus where
  hasSignedPlayerContract : Bool
  yearsOfService : Nat
  isUnderContract : Bool
  deriving DecidableEq, Repr

/-- Holds for a "Veteran": a person who has signed a Player Contract. -/
-- Art. I §1(gggg)
def isVeteran (status : PlayerStatus) : Bool := status.hasSignedPlayerContract

/-- Holds for a "First-Year Player": zero Years of Service, under Contract. -/
-- Art. XX §1(c), last sentence
def isFirstYearPlayer (status : PlayerStatus) : Bool :=
  status.yearsOfService == 0 && status.isUnderContract

/-- A drafted player in his first training camp, under his first UPC. -/
def rookieInFirstCamp : PlayerStatus := ⟨true, 0, true⟩

/-- A First-Year Player is also a Veteran under Art. I, so both ¶3(b) caps
name him, and they differ by one week ($4,500). -/
theorem firstYearPlayer_isAlsoVeteran :
    isFirstYearPlayer rookieInFirstCamp = true ∧
    isVeteran rookieInFirstCamp = true ∧
    selectMaxCampWeeks .veteran ≠ selectMaxCampWeeks .firstYearPlayer := by
  decide

/-- Every player who can claim ¶3(b) pay has signed the UPC that grants it,
so every such player is a Veteran under Art. I. -/
theorem everyClaimant_isVeteran (status : PlayerStatus)
    (hSigned : status.hasSignedPlayerContract = true) : isVeteran status = true :=
  hSigned

/-- Returns the Minimum Player Salary Advance Limit. -/
-- Art. II §6(g): "the lesser of (i) eighty percent (80%) of the amount of the
-- player's Compensation for such Season that is protected ... or (ii) seven
-- and one half percent (7.5%) of the player's Base Compensation"
def computeMinimumAdvanceLimit (baseCompensation protectedCompensation : Dollars) :
    Dollars :=
  Dollars.min (Ratio.percent 80 |>.applyFloor protectedCompensation)
    (Ratio.perMille 75 |>.applyFloor baseCompensation)

/-- Returns the part of the Advance that §6(g) takes from the November 1
installment: all of the installment before any of November 15. -/
-- Art. II §6(g): "deducted in full from the first installment ... and, if
-- necessary after reducing in full the first installment, the second"
def takeAdvanceFromNovember1 (installment advance : Dollars) : Dollars :=
  Dollars.min installment advance

/-- Holds when the November 1 installment can bear both the §6(g) deduction
and the 50% share of camp pay that ¶3(b) takes from it. -/
-- UPC ¶3(b): "each of the first two (2) scheduled payments of such
-- Compensation shall be reduced by fifty percent (50%) of the amount of such
-- advance"
def canBearBothDeductions (installment advance campPay : Dollars) : Bool :=
  decide ((takeAdvanceFromNovember1 installment advance).amount + campPay.amount / 2
    ≤ installment.amount)

/-- The Exhibit C baseline Minimum Annual Salary for zero Years of Service. -/
-- Exhibit C, row 0
def baselineRookieMinimum : Dollars := 1017781

/-- With full protection, the §6(g) limit is 7.5% of Base Compensation,
which exceeds one default installment (1/24, about 4.2%). -/
theorem maximumAdvance_exceedsOneInstallment :
    computeMinimumAdvanceLimit baselineRookieMinimum baselineRookieMinimum = 76333 ∧
    computeDefaultInstallment baselineRookieMinimum = 42407 := by
  decide

/-- A maximum Advance paid after the camp report date leaves no room in the
November 1 installment for even one week of ¶3(b) camp pay. -/
theorem maximumAdvance_leavesNoRoomForCampPay :
    canBearBothDeductions (computeDefaultInstallment baselineRookieMinimum)
      (computeMinimumAdvanceLimit baselineRookieMinimum baselineRookieMinimum)
      weeklyCampPay = false := by
  decide

/-- Whenever the Advance is at least one installment, any camp pay of $2 or
more makes the two deduction rules unsatisfiable. -/
theorem largeAdvance_excludesCampPay (installment advance campPay : Dollars)
    (hAdvance : installment.amount ≤ advance.amount) (hCamp : 2 ≤ campPay.amount) :
    canBearBothDeductions installment advance campPay = false := by
  have hTake : (takeAdvanceFromNovember1 installment advance).amount = installment.amount := by
    simp only [takeAdvanceFromNovember1, Dollars.min]
    exact Nat.min_eq_left hAdvance
  have hHalf : 1 ≤ campPay.amount / 2 := by omega
  simp only [canBearBothDeductions, hTake, decide_eq_false_iff_not]
  omega

end NbaCba.Exhibits.UniformPlayerContract
