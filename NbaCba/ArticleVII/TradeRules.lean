import NbaCba.Core
import NbaCba.ArticleVII.Aprons

/-!
# Traded Player Exceptions and trade cash (Art. VII §6(j), §8(a))

This module models the salary-matching limits of the Traded Player Exceptions,
the §6(j)(3) removal of the $250,000 cushion above the First Apron, and the
cash rule of §8(a).

Simplification: a trade changes the acquiring Team's Apron Team Salary by the
incoming Salary only. `baseline` is the Apron Team Salary after the outgoing
Salaries leave.
-/

namespace NbaCba.ArticleVII.TradeRules

open NbaCba.ArticleVII.Aprons

/-- The salary-matching rules of §6(j)(1). -/
-- Art. VII §6(j)(1)(i)-(v)
inductive TradedPlayerException where
  /-- (i): one Traded Player, simultaneous or not. -/
  | standard
  /-- (ii): two or more Traded Players, simultaneous. -/
  | aggregatedStandard
  /-- (iii): 2023-24 only, 110% of outgoing Salary. -/
  | transition
  /-- (iv): the greater-of-lesser formula with a cap-scaled fixed amount. -/
  | expanded
  /-- (v): a Team under the Salary Cap uses its room. -/
  | roomUnderCap (room : Dollars)
  deriving Repr

/-- The $250,000 allowance added to every matching limit. -/
-- Art. VII §6(j)(1)(i)-(v)
def standardCushion : Nat := 250000

/-- Returns the allowance after §6(j)(3).

The allowance drops to zero when the post-assignment Apron Team Salary exceeds
the First Apron Level.
-/
-- Art. VII §6(j)(3)
def computeCushion (levels : ApronLevels) (apronAfter : Dollars) : Nat :=
  if apronAfter.amount ≤ levels.firstApron.amount then standardCushion else 0

/-- Returns the largest incoming Salary that the exception allows.

`expandedFixedAmount` is $7.5 million scaled by the Salary Cap, which another
module computes. Percentages round down.
-/
-- Art. VII §6(j)(1)(i)-(v)
def computeMatchingLimit (exception : TradedPlayerException)
    (outgoing : Nat) (expandedFixedAmount : Nat) (cushion : Nat) : Nat :=
  match exception with
  | .standard => outgoing + cushion
  | .aggregatedStandard => outgoing + cushion
  | .transition => outgoing * 110 / 100 + cushion
  | .expanded =>
    max (min (outgoing * 2 + cushion) (outgoing + expandedFixedAmount))
      (outgoing * 125 / 100 + cushion)
  | .roomUnderCap room => room.amount + cushion

/-- Returns whether the incoming Salary fits the exception's matching limit. -/
-- Art. VII §6(j)(1), §6(j)(3)
def permitsMatching (levels : ApronLevels) (exception : TradedPlayerException)
    (outgoing expandedFixedAmount baseline incoming : Nat) : Bool :=
  let apronAfter : Dollars := ⟨baseline + incoming⟩
  decide (incoming ≤ computeMatchingLimit exception outgoing
    expandedFixedAmount (computeCushion levels apronAfter))

/-! ## Findings -/

/-- §6(j)(3) never reduces the cushion of the Expanded Traded Player Exception.

Row E of the table bars any Expanded use that ends above the First Apron, and
§2(e)(5) never relieves row E. So every permitted Expanded trade keeps the
full $250,000.
-/
theorem expandedTpe_cushionReductionNeverApplies
    (reading : TransitionReliefReading) (levels : ApronLevels)
    (year : SalaryCapYear) (apronAfter : Dollars)
    (permitted : passesOwnCurrentYearTest reading levels year
      .acquireWithExpandedTpe apronAfter = true) :
    computeCushion levels apronAfter = standardCushion := by
  cases reading <;>
  · simp only [passesOwnCurrentYearTest, isRelievedIn, isRowFThroughJ,
      Bool.and_false, fitsUnder, getApplicableApronTier, ApronLevels.levelOf,
      decide_eq_true_eq, Dollars.le_iff_amount] at permitted
    simp [computeCushion, permitted]

/-- Under the literal reading of §2(e)(5), the same holds for the Transition
Traded Player Exception.

Row G's immediate test keeps the Team at or under the First Apron, so the
§6(j)(3) reduction for §6(j)(1)(iii) would be dead text.
-/
theorem transitionTpe_cushionReductionDeadUnderLiteralReading
    (levels : ApronLevels) (year : SalaryCapYear) (apronAfter : Dollars)
    (permitted : passesOwnCurrentYearTest .liftsOngoingLimitOnly levels year
      .acquireWithTransitionTpe apronAfter = true) :
    computeCushion levels apronAfter = standardCushion := by
  simp only [passesOwnCurrentYearTest, fitsUnder, getApplicableApronTier,
    ApronLevels.levelOf, decide_eq_true_eq, Dollars.le_iff_amount] at permitted
  simp [computeCushion, permitted]

/-- Under the Example 5 reading, the reduction does apply to Example 5's trade.

The $175 million Apron Team Salary exceeds the $170 million First Apron, so the
Transition exception matches at 110% with no cushion.
-/
theorem transitionTpe_cushionReductionLiveUnderExampleReading :
    passesOwnCurrentYearTest .liftsImmediateTestToo exampleLevels2023 year2023
        .acquireWithTransitionTpe 175000000 = true ∧
      computeCushion exampleLevels2023 175000000 = 0 := by
  decide

/-- The two cash outflows that §8(a) counts against the trade cash limit. -/
-- Art. VII §8(a)
inductive TradeCashOutflow where
  /-- Cash paid to another Team in a trade. -/
  | cashToTeam
  /-- A signing bonus paid by the signing Team of a sign-and-trade. -/
  | signAndTradeSigningBonus
  deriving DecidableEq, Repr

/-- Two readings of row I for a sign-and-trade signing bonus. -/
-- Art. VII §2(e)(4) row I, §8(a)(i)
inductive CashRowReading where
  /-- Row I needs a payment "to another Team". -/
  | payeeMustBeTeam
  /-- Row I covers every amount that §8(a) treats as trade cash. -/
  | everySectionEightAAmount
  deriving DecidableEq, Repr

/-- Returns whether a cash outflow is a row I transaction. -/
-- Art. VII §2(e)(4) row I
def isRowICash : CashRowReading → TradeCashOutflow → Bool
  | _, .cashToTeam => true
  | .payeeMustBeTeam, .signAndTradeSigningBonus => false
  | .everySectionEightAAmount, .signAndTradeSigningBonus => true

/-- Whether a signing bonus hard-caps the signing Team depends on the reading.

§8(a)(i) treats the bonus as a reimbursement that is "subject to this Section
8(a)". Row I covers a Team that "pays cash to another Team ... in accordance
with Section 8(a)". The signing Team pays the bonus to the player.
-/
theorem signingBonus_rowIDependsOnReading :
    isRowICash .payeeMustBeTeam .signAndTradeSigningBonus = false ∧
      isRowICash .everySectionEightAAmount .signAndTradeSigningBonus = true := by
  decide

/-! ## Consistency checks that found no defect -/

/-- Every matching limit is downward closed in the incoming Salary.

The §6(j)(3) cliff at the First Apron never makes a smaller incoming Salary
fail where a larger one passes, so the permitted region has no holes.
-/
theorem matching_downwardClosed (levels : ApronLevels)
    (exception : TradedPlayerException)
    (outgoing expandedFixedAmount baseline incoming smaller : Nat)
    (isSmaller : smaller ≤ incoming)
    (permitted : permitsMatching levels exception outgoing expandedFixedAmount
      baseline incoming = true) :
    permitsMatching levels exception outgoing expandedFixedAmount baseline
      smaller = true := by
  have monotoneInCushion : computeMatchingLimit exception outgoing
      expandedFixedAmount 0 ≤ computeMatchingLimit exception outgoing
      expandedFixedAmount standardCushion := by
    cases exception <;> simp only [computeMatchingLimit, standardCushion] <;>
      omega
  simp only [permitsMatching, computeCushion] at permitted ⊢
  by_cases largeFits : baseline + incoming ≤ levels.firstApron.amount
  · have smallFits : baseline + smaller ≤ levels.firstApron.amount := by omega
    simp only [largeFits, smallFits, ite_true, decide_eq_true_eq] at permitted ⊢
    omega
  · simp only [largeFits, ite_false, decide_eq_true_eq] at permitted
    split <;> simp only [decide_eq_true_eq] <;> omega

/-- The Expanded limit is never below the Standard limit. -/
theorem expandedLimit_atLeastStandard (outgoing expandedFixedAmount cushion : Nat) :
    computeMatchingLimit .standard outgoing expandedFixedAmount cushion ≤
      computeMatchingLimit .expanded outgoing expandedFixedAmount cushion := by
  simp only [computeMatchingLimit]
  omega

/-- The Expanded limit grows with the outgoing Salary, so its three pieces
join without a gap.
-/
theorem expandedLimit_monotone (outgoing larger expandedFixedAmount cushion : Nat)
    (isLarger : outgoing ≤ larger) :
    computeMatchingLimit .expanded outgoing expandedFixedAmount cushion ≤
      computeMatchingLimit .expanded larger expandedFixedAmount cushion := by
  simp only [computeMatchingLimit]
  omega

end NbaCba.ArticleVII.TradeRules
