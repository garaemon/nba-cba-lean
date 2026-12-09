import NbaCba.Core
import NbaCba.ArticleVII.DesignatedShare

/-!
# Escrow withholding, Team Overage Balances, and reconciliation

Formalizes the cash side of Art. VII §12:

- The Actual Reduction Percentage and the Aggregate Reduction Amount
  (§12(a)(1), (9), (14)).
- The Carryover Amount and the Uncapped Reduction Amount (§12(a)(12),
  (19), (23)).
- Team Overage Balances (§12(d)) and the allocation of the Distribution
  Amount (§12(e)).
- Escrow refunds and recoveries (§12(c)(2)-(3)).
- Team reconciliation payments (§12(f)).

Money is in whole dollars and every percentage rounds down.

Findings are recorded in `docs/findings/designated-share-and-accounting.md`.
-/

namespace NbaCba.ArticleVII.Escrow

open NbaCba

/-! ## §12(a)(1), (9), (14): the Aggregate Reduction Amount -/

/-- Adjusted Total Salaries for a year in which some player is paid. -/
-- Art. VII §12(a)(4)
structure ReductionBase where
  adjustedTotalSalaries : Dollars
  positive : 0 < adjustedTotalSalaries.amount

/-- Returns the lesser of 10% and the Uncapped Reduction Amount over Adjusted Total Salaries. -/
-- Art. VII §12(a)(1)
def computeActualReductionPercentage (base : ReductionBase) (uncappedReduction : Dollars) :
    Ratio :=
  if uncappedReduction.amount * 10 ≤ base.adjustedTotalSalaries.amount then
    ⟨uncappedReduction.amount, base.adjustedTotalSalaries.amount, base.positive⟩
  else Ratio.percent 10

/-- Returns the sum of Contract Reduction Amounts after the Governing Audit Report. -/
-- Art. VII §12(a)(9), §12(a)(14)(ii)
def computeAggregateReductionAmount (base : ReductionBase) (uncappedReduction : Dollars)
    (adjustmentSalaries : List Dollars) : Dollars :=
  let percentage := computeActualReductionPercentage base uncappedReduction
  ⟨(adjustmentSalaries.map fun salary => (percentage.applyFloor salary).amount).sum⟩

/--
Total Salaries of $4.8 billion plus $30 million of veteran-minimum
reimbursements (Art. IV §6(h)) give Adjusted Total Salaries of $4.83 billion.
-/
def exampleBase : ReductionBase := ⟨⟨4_830_000_000⟩, by decide⟩

/--
If Adjustment Salary excludes the reimbursed part of a veteran minimum
salary (Art. VII §3(f)), the Adjustment Salaries sum to Total Salaries, not
to Adjusted Total Salaries. A $300 million Uncapped Reduction Amount, well
under the 10% cap, then collects only $298,136,645.
-/
theorem aggregateReductionFallsShortOfUncappedAmount :
    computeAggregateReductionAmount exampleBase ⟨300_000_000⟩ [⟨4_800_000_000⟩]
      = ⟨298_136_645⟩ := by
  decide

/-- If Adjustment Salary includes the reimbursed part, the same year collects the full $300 million. -/
theorem aggregateReductionMatchesWhenSalariesSumToBase :
    computeAggregateReductionAmount exampleBase ⟨300_000_000⟩ [⟨4_830_000_000⟩]
      = ⟨300_000_000⟩ := by
  decide

/-! ## §12(a)(12), (19), (23): Carryover and Uncapped Reduction -/

/-- Results of the preceding Salary Cap Year that the Carryover Amount reads. -/
-- Art. VII §12(a)(12)
structure PriorYearResult where
  uncappedReduction : Dollars
  aggregateReduction : Dollars
  shortfall : Dollars
  distributedToPlayers : Dollars

/-- Returns the uncollected reduction less the Shortfall not passed to players. -/
-- Art. VII §12(a)(12)(i)-(ii)
def computeCarryoverAmount (prior : PriorYearResult) : Dollars :=
  ⟨(prior.uncappedReduction.amount - prior.aggregateReduction.amount)
    - (prior.shortfall.amount - prior.distributedToPlayers.amount)⟩

/-- Returns the Overage Amount plus the Carryover Amount plus the Interest Amount. -/
-- Art. VII §12(a)(19), §12(a)(23)
def computeUncappedReductionAmount (overage carryover : Dollars) (interestRate : Ratio) :
    Dollars :=
  ⟨overage.amount + carryover.amount + (interestRate.applyFloor carryover).amount⟩

/--
The Carryover Amount tracks what the Teams are still owed.

Assume the Carryover Amount equals the Aggregate Team Overage Balance of
earlier years (`priorBalance`), and that both earn the same interest. After
one Distribution Year, the next Carryover Amount again equals the remaining
Aggregate Team Overage Balance. So the two ledgers of §12 stay in step, and
clause (ii) of §12(a)(12) nets the Shortfall correctly. The identity holds
even without assuming that an Overage and a Shortfall exclude each other.
-/
theorem carryoverEqualsRemainingTeamBalance
    (priorBalance interest overage shortfall reductionCap : Nat) :
    let uncapped := overage + priorBalance + interest
    let aggregateReduction := Nat.min reductionCap uncapped
    let distribution := aggregateReduction + shortfall
    let owedToTeams := priorBalance + interest + overage
    let toTeams := Nat.min distribution owedToTeams
    let toPlayers := distribution - toTeams
    (uncapped - aggregateReduction) - (shortfall - toPlayers) = owedToTeams - toTeams := by
  simp only [Nat.min_def]
  split <;> split <;> omega

/-! ## §12(d): Team Overage Balances -/

/-- The league-wide amounts that §12(d) reads for one Salary Cap Year. -/
-- Art. VII §12(d)
structure OverageBase where
  overage : Dollars
  base : ReductionBase

/-- Returns a Team's opening Team Overage Balance. -/
-- Art. VII §12(d)(1)-(3)
def computeTeamOverageBalance (overageBase : OverageBase) (adjustedTeamSalary : Dollars) :
    Dollars :=
  let overage := overageBase.overage.amount
  let adjustedTotalSalaries := overageBase.base.adjustedTotalSalaries.amount
  let tenPercent := adjustedTotalSalaries * 10 / 100
  if overage = 0 then 0
  else if overage ≤ tenPercent then ⟨overage / 30⟩
  else ⟨tenPercent / 30
    + (overage - tenPercent) * adjustedTeamSalary.amount / adjustedTotalSalaries⟩

/-- Returns the sum of the Team Overage Balances of the listed Teams. -/
-- Art. VII §12(a)(10)
def computeAggregateTeamOverageBalance (overageBase : OverageBase)
    (adjustedTeamSalaries : List Dollars) : Dollars :=
  ⟨(adjustedTeamSalaries.map fun salary =>
    (computeTeamOverageBalance overageBase salary).amount).sum⟩

/-- A $300 million Overage, under 10% of $4.8 billion of Adjusted Total Salaries. -/
def exampleOverage : OverageBase := ⟨⟨300_000_000⟩, ⟨⟨4_800_000_000⟩, by decide⟩⟩

/-- With 30 Teams, the Team Overage Balances add up to the Overage. -/
theorem thirtyTeamsShareTheOverageExactly :
    computeAggregateTeamOverageBalance exampleOverage (List.replicate 30 ⟨160_000_000⟩)
      = ⟨300_000_000⟩ := by
  decide

/--
With 32 Teams, each Team still gets one-thirtieth of the Overage, so the
Team Overage Balances add up to $320 million against a $300 million Overage.
-/
theorem thirtyTwoTeamsOverstateTheOverage :
    computeAggregateTeamOverageBalance exampleOverage (List.replicate 32 ⟨150_000_000⟩)
      = ⟨320_000_000⟩ := by
  decide

/-- An Overage above 10%: the first 10% splits evenly, the rest by Adjusted Team Salary. -/
def exampleLargeOverage : OverageBase := ⟨⟨600_000_000⟩, ⟨⟨4_800_000_000⟩, by decide⟩⟩

/-- With 30 Teams whose Adjusted Team Salaries add up to Adjusted Total Salaries, the shares add up. -/
theorem largeOverageSharesAddUp :
    computeAggregateTeamOverageBalance exampleLargeOverage
        (List.replicate 15 ⟨140_000_000⟩ ++ List.replicate 15 ⟨180_000_000⟩)
      = ⟨600_000_000⟩ := by
  decide

/--
If Adjusted Team Salary leaves out the $30 million that the League-wide fund
pays (Art. IV §6(h)), the shares of the excess over 10% add up to less than
one, and $726,720 of a $600 million Overage reaches no Team.
-/
theorem largeOverageLosesFundShare :
    computeAggregateTeamOverageBalance
        ⟨⟨600_000_000⟩, ⟨⟨4_830_000_000⟩, by decide⟩⟩
        (List.replicate 30 ⟨160_000_000⟩)
      = ⟨599_273_280⟩ := by
  decide

/-! ## §12(e): allocation of the Distribution Amount -/

/-- The Aggregate Team Overage Balance owed for one Salary Cap Year. -/
-- Art. VII §12(a)(10), §12(e)
structure YearBalance where
  year : SalaryCapYear
  aggregateBalance : Dollars
  deriving DecidableEq, Repr

/-- The balances after allocation and the part of the Distribution Amount left over. -/
-- Art. VII §12(e)(1)-(2)
structure AllocationResult where
  balancesAfter : List YearBalance
  unallocated : Dollars
  deriving DecidableEq, Repr

/--
Adds interest to earlier years' balances and pays them oldest first.

The list must be in chronological order, as §12(e)(2) requires.
-/
-- Art. VII §12(e)(1)(i)-(ii), §12(e)(2)
def allocateDistribution (distributionYear : SalaryCapYear) (interestRate : Ratio)
    (available : Dollars) : List YearBalance → AllocationResult
  | [] => ⟨[], available⟩
  | balance :: laterBalances =>
    let withInterest :=
      if balance.year.startYear < distributionYear.startYear then
        balance.aggregateBalance.amount
          + (interestRate.applyFloor balance.aggregateBalance).amount
      else balance.aggregateBalance.amount
    let allocated := Nat.min available.amount withInterest
    let rest := allocateDistribution distributionYear interestRate
      ⟨available.amount - allocated⟩ laterBalances
    ⟨⟨balance.year, ⟨withInterest - allocated⟩⟩ :: rest.balancesAfter, rest.unallocated⟩

/-- The §12(e) worked example: $500 million against $200 million (2023-24) and $400 million (2024-25). -/
theorem allocationExampleMatches :
    allocateDistribution ⟨2024⟩ (Ratio.percent 5) ⟨500_000_000⟩
        [⟨⟨2023⟩, ⟨200_000_000⟩⟩, ⟨⟨2024⟩, ⟨400_000_000⟩⟩]
      = ⟨[⟨⟨2023⟩, 0⟩, ⟨⟨2024⟩, ⟨110_000_000⟩⟩], 0⟩ := by
  decide

/-- Returns the shares of the unallocated amount for the listed players, by Adjustment Salary. -/
-- Art. VII §12(e)(3), first sentence
def allocateToPlayers (base : ReductionBase) (unallocated : Dollars)
    (adjustmentSalaries : List Dollars) : List Dollars :=
  adjustmentSalaries.map fun salary =>
    ⟨unallocated.amount * salary.amount / base.adjustedTotalSalaries.amount⟩

/--
With Adjustment Salaries that add up to Total Salaries only, $100 million
for players under §12(e)(3) pays out $99,378,881; $621,119 reaches no one.
-/
theorem playerAllocationLeavesRemainder :
    ((allocateToPlayers exampleBase ⟨100_000_000⟩ [⟨4_800_000_000⟩]).map
      Dollars.amount).sum = 99_378_881 := by
  decide

/-! ## §12(c)(2)-(3): escrow refunds and recoveries -/

/-- How a player's escrow settles once the Governing Audit Report fixes his reduction. -/
-- Art. VII §12(c)(2)-(3)
inductive EscrowSettlement where
  /-- §12(c)(2): the Team pays back the excess withheld. -/
  | refundToPlayer (amount : Dollars) (positive : 0 < amount.amount)
  /-- §12(c)(3): the Team recovers the shortfall from the player. -/
  | recoverFromPlayer (amount : Dollars) (positive : 0 < amount.amount)
  | settled

/-- Compares the amount withheld with the final Contract Reduction Amount. -/
-- Art. VII §12(c)(2)-(3)
def settleEscrow (withheld finalReduction : Dollars) : EscrowSettlement :=
  if excess : finalReduction.amount < withheld.amount then
    .refundToPlayer ⟨withheld.amount - finalReduction.amount⟩
      (by show 0 < withheld.amount - finalReduction.amount; omega)
  else if deficit : withheld.amount < finalReduction.amount then
    .recoverFromPlayer ⟨finalReduction.amount - withheld.amount⟩
      (by show 0 < finalReduction.amount - withheld.amount; omega)
  else .settled

/-- Returns the refund, zero when there is none. -/
def EscrowSettlement.refund : EscrowSettlement → Nat
  | .refundToPlayer amount _ => amount.amount
  | _ => 0

/-- Returns the recovery, zero when there is none. -/
def EscrowSettlement.recovery : EscrowSettlement → Nat
  | .recoverFromPlayer amount _ => amount.amount
  | _ => 0

/-- A refund never exceeds what was withheld, and the net reduction equals the final one. -/
theorem settlementReachesFinalReduction (withheld finalReduction : Dollars) :
    (settleEscrow withheld finalReduction).refund ≤ withheld.amount ∧
      withheld.amount - (settleEscrow withheld finalReduction).refund
          + (settleEscrow withheld finalReduction).recovery
        = finalReduction.amount := by
  simp only [settleEscrow]
  split
  · simp only [EscrowSettlement.refund, EscrowSettlement.recovery]
    omega
  · split
    · simp only [EscrowSettlement.refund, EscrowSettlement.recovery]
      omega
    · simp only [EscrowSettlement.refund, EscrowSettlement.recovery]
      omega

/-! ## §12(f): Team reconciliation payments -/

/-- League-wide totals of the §12(f) payments for one Salary Cap Year. -/
-- Art. VII §12(f)(1)-(2)
structure ReconciliationTotals where
  /-- §12(f)(1): allocations to Teams plus allocations to their players. -/
  distributionAllocated : Nat
  /-- §12(f)(2)(i): Compensation reductions actually made or scheduled. -/
  compensationReductions : Nat
  /-- §12(f)(2)(ii): the Shortfall Amount, summed over all Teams. -/
  shortfall : Nat

/-- Returns what the league pays out less what Teams pay in; zero means the payments balance. -/
-- Art. VII §12(f)
def computeReconciliationGap (totals : ReconciliationTotals) : Int :=
  (totals.distributionAllocated : Int)
    - (totals.compensationReductions + totals.shortfall : Nat)

/--
When every player's withholding equals his final Contract Reduction Amount
and the whole Distribution Amount is allocated, the §12(f) payments balance.
-/
theorem reconciliationBalancesWhenEscrowSettled (aggregateReduction shortfall : Nat) :
    computeReconciliationGap
      ⟨aggregateReduction + shortfall, aggregateReduction, shortfall⟩ = 0 := by
  simp only [computeReconciliationGap]
  omega

/--
A player who still owes $300,000 under §12(c)(3) is in the Aggregate
Reduction Amount but not in his Team's reductions. The §12(f) payments, due
within 60 days, then pay out $300,000 more than Teams pay in.
-/
theorem reconciliationIsUnfundedWhilePlayerOwes :
    computeReconciliationGap ⟨400_000_000, 399_700_000, 0⟩ = 300_000 := by
  decide

/-- Days from a June 30 Governing Audit Report to the next November 1, the first payment date. -/
-- Art. VII §12(c)(3); Art. II §13(e); Uniform Player Contract ¶3
def daysToNextFirstPaymentDate : Nat := 31 + 31 + 30 + 31 + 1

/-- Days after the Governing Audit Report within which §12(f) payments are due. -/
-- Art. VII §12(f)
def reconciliationDeadlineDays : Nat := 60

/-- The §12(f) payments fall due before the §12(c)(3) cut-off for player debts. -/
theorem reconciliationPrecedesRecoveryCutoff :
    reconciliationDeadlineDays < daysToNextFirstPaymentDate := by
  decide

end NbaCba.ArticleVII.Escrow
