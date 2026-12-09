import NbaCba.Core

/-!
# The Post-Career Income Plan

Formalizes the funding arithmetic of Art. IV §4:

- §4(d)(1)-(2): the Additional Benefit Amount (1% of BRI) and the Team Funding Pool.
- §4(a)(1): the Allocated Share of each Eligible Player.
- §4(a)(2), §4(b)(1): the costs that §4 charges to the next Season's
  Additional Benefit Amount.
- §4(d)(1) together with Art. VII §12(b)(1): which Additional Benefit Amount
  enters Total Benefits after a reduction.
-/

namespace NbaCba.ArticleIV.PostCareerIncome

open NbaCba

/-- Returns the Additional Benefit Amount: 1% of BRI, rounded down to a whole dollar. -/
-- Art. IV §4(d)(1)
def computeAdditionalBenefitAmount (basketballRelatedIncome : Dollars) : Dollars :=
  (Ratio.percent 1).applyFloor basketballRelatedIncome

/--
Returns an Eligible Player's Allocated Share: the Additional Benefit Amount
divided by the Eligible Players, Canadian Residents included.
-/
-- Art. IV §4(a)(1)(A)
def computeAllocatedShare (additionalBenefitAmount : Dollars) (eligiblePlayerCount : Nat) :
    Dollars :=
  ⟨additionalBenefitAmount.amount / eligiblePlayerCount⟩

/-- The uses to which Art. IV §4 puts a Season's Additional Benefit Amount. -/
-- Art. IV §4(a)(2), §4(b)(1), §4(c), §4(d)(1)
inductive AdditionalBenefitUse where
  /-- The Allocated Shares of that Season's Eligible Players (§4(a)(1), §4(d)(2)). -/
  | currentTeamFundingPool
  /-- The alternative arrangements of §4(b)(5) and §4(c). -/
  | alternativeArrangement
  /-- A prior year's Allocated Share found missing after annuities were bought (§4(a)(2)). -/
  | lateAllocatedShare
  /-- The Insurer's extra fees for a retroactive annuity purchase (§4(a)(2)). -/
  | retroactiveInsurerFee
  /-- A Team's lost tax benefit from a disallowed deduction (§4(b)(1)). -/
  | teamTaxBenefitReimbursement
  deriving DecidableEq, Repr

/--
Returns whether the exclusive-use sentence of §4(d)(1) permits the use:
"In no event shall the Additional Benefit Amount be used for any purpose other
than" funding the Team Funding Pool or the alternative arrangement.
-/
-- Art. IV §4(d)(1)
def isPermittedByExclusiveUseClause : AdditionalBenefitUse → Bool
  | .currentTeamFundingPool => true
  | .alternativeArrangement => true
  | .lateAllocatedShare => false
  | .retroactiveInsurerFee => false
  | .teamTaxBenefitReimbursement => false

/-- Returns whether another sentence of §4 directs the use to the next Season's amount. -/
-- Art. IV §4(a)(2), §4(b)(1)
def isDirectedToNextSeasonAmount : AdditionalBenefitUse → Bool
  | .lateAllocatedShare => true
  | .retroactiveInsurerFee => true
  | .teamTaxBenefitReimbursement => true
  | .currentTeamFundingPool => false
  | .alternativeArrangement => false

/--
Finding PCIP-1: §4(b)(1) pays a Team's lost tax benefit out of the next
Season's Additional Benefit Amount, a use that the exclusive-use sentence of
§4(d)(1) forbids.
-/
-- Art. IV §4(b)(1), §4(d)(1)
theorem taxReimbursementIsDirectedButForbidden :
    isDirectedToNextSeasonAmount .teamTaxBenefitReimbursement = true ∧
    isPermittedByExclusiveUseClause .teamTaxBenefitReimbursement = false := by
  decide

/--
Finding PCIP-1: when the Eligible Players divide the Additional Benefit Amount
evenly, their Allocated Shares use all of it, so any cost that §4(a)(2) or
§4(b)(1) charges to the same amount overspends it.
-/
-- Art. IV §4(a)(1)-(2), §4(b)(1), §4(d)(2)
theorem allocatedSharesLeaveNothingForCarriedCosts (additionalBenefitAmount carriedCost : Nat)
    (eligiblePlayerCount : Nat) (hPlayers : 0 < eligiblePlayerCount)
    (hEven : additionalBenefitAmount % eligiblePlayerCount = 0) (hCost : 0 < carriedCost) :
    additionalBenefitAmount <
      eligiblePlayerCount * (computeAllocatedShare ⟨additionalBenefitAmount⟩ eligiblePlayerCount).amount
        + carriedCost := by
  unfold computeAllocatedShare
  simp only
  have hExact := Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero hEven)
  have hPositive := hPlayers
  rw [Nat.mul_comm] at hExact
  omega

/-! ## Which Additional Benefit Amount enters Total Benefits -/

/-- The audited figures that Art. VII §12 needs to apply the §12(b)(1) reduction. -/
-- Art. VII §12(a)(3)-(4), (20), (23); Art. VII §12(b)(1)
structure DesignatedShareFigures where
  adjustedTotalSalaries : Dollars
  /-- Adjusted Total Benefits with the full Additional Benefit Amount. -/
  adjustedTotalBenefitsWithFullAmount : Dollars
  designatedShare : Dollars
  carryoverAndInterest : Dollars
  additionalBenefitAmount : Dollars

/-- Returns the Overage Amount for the given Adjusted Total Benefits. -/
-- Art. VII §12(a)(20)
def computeOverage (figures : DesignatedShareFigures) (adjustedTotalBenefits : Dollars) : Dollars :=
  figures.adjustedTotalSalaries + adjustedTotalBenefits - figures.designatedShare

/--
Returns the §12(b)(1) reduction: the excess of the Uncapped Reduction Amount
over 10% of Adjusted Total Salaries, at most the whole Additional Benefit
Amount. The Shortfall Amount is zero whenever there is an Overage.
-/
-- Art. VII §12(a)(23), §12(b)(1)
def computeBenefitReduction (figures : DesignatedShareFigures) : Dollars :=
  let uncappedReduction :=
    computeOverage figures figures.adjustedTotalBenefitsWithFullAmount + figures.carryoverAndInterest
  Dollars.min figures.additionalBenefitAmount
    (uncappedReduction - (Ratio.percent 10).applyFloor figures.adjustedTotalSalaries)

/-- The two readings of the amount that enters Total Benefits after a reduction. -/
-- Art. IV §4(d)(1); Art. VII §12(b)(1)
inductive ReducedAmountReading where
  /-- Art. IV §4(d)(1): "the full Additional Benefit Amount ... and not the reduced" one. -/
  | fullAmountPerArticleIV
  /-- Art. VII §12(b)(1): the reduction "shall be deducted from Total Benefits". -/
  | reducedAmountPerArticleVII
  deriving DecidableEq, Repr

/-- Returns the final Overage Amount for the Salary Cap Year under the reading. -/
-- Art. IV §4(d)(1); Art. VII §12(b)(1)
def computeFinalOverage (reading : ReducedAmountReading) (figures : DesignatedShareFigures) :
    Dollars :=
  match reading with
  | .fullAmountPerArticleIV => computeOverage figures figures.adjustedTotalBenefitsWithFullAmount
  | .reducedAmountPerArticleVII =>
    computeOverage figures
      (figures.adjustedTotalBenefitsWithFullAmount - computeBenefitReduction figures)

/--
A hypothetical year in millions of dollars: BRI of $10,000, salaries of
$4,600, benefits of $500 (with the full $100 Additional Benefit Amount), a
Designated Share of $4,600, and a $10 carryover.
-/
def exampleFigures : DesignatedShareFigures :=
  ⟨4_600, 500, 4_600, 10, computeAdditionalBenefitAmount 10_000⟩

/--
Finding PCIP-2: in the example the reduction is $50, and the final Overage is
$500 under Art. IV §4(d)(1) but $450 under Art. VII §12(b)(1).
-/
-- Art. IV §4(d)(1); Art. VII §12(b)(1)
theorem reducedAmountReadingsGiveDifferentOverage :
    computeBenefitReduction exampleFigures = 50 ∧
    computeFinalOverage .fullAmountPerArticleIV exampleFigures = 500 ∧
    computeFinalOverage .reducedAmountPerArticleVII exampleFigures = 450 := by
  decide

end NbaCba.ArticleIV.PostCareerIncome
