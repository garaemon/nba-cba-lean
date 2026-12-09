import NbaCba.Core

/-!
# Limitation on Deferred Compensation (Art. XXV)

Formalizes the 25% limit of Art. XXV §1. Art. I §1(k) defines Compensation
as what "is or could be earned", so the denominator of the limit can include
bonuses that are never earned. `CompensationMeasure` names the two readings.
-/

namespace NbaCba.ArticleXXV.DeferredCompensation

open NbaCba

/-- The largest share of a Season's Compensation that may be deferred, in percent. -/
-- Art. XXV §1
def maximumDeferredPercent : Nat := 25

/-- The Compensation a Contract provides for one Season. -/
-- Art. I §1(k), §1(o); Art. XXV §1
structure SeasonCompensation where
  /-- Base Compensation payable by the May 1 after the Season. -/
  currentBase : Dollars
  /-- Base Compensation payable after that May 1. -/
  deferredBase : Dollars
  /-- Incentive Compensation the player could earn, paid currently. -/
  possibleIncentives : Dollars
  /-- The part of `possibleIncentives` the player actually earns. -/
  earnedIncentives : Dollars
  deriving DecidableEq, Repr

/-- Which amounts make up "the player's Compensation for such Season". -/
-- Art. I §1(k); Art. XXV §1
inductive CompensationMeasure where
  /-- Everything that "could be earned", tested when the Contract is signed. -/
  | couldBeEarned
  /-- Only what is actually earned, tested after the Season. -/
  | actuallyEarned
  deriving DecidableEq, Repr

/-- Returns the Season's Compensation under a measure. -/
-- Art. I §1(k)
def computeSeasonCompensation (measure : CompensationMeasure) (season : SeasonCompensation) :
    Dollars :=
  let incentives := match measure with
    | .couldBeEarned => season.possibleIncentives
    | .actuallyEarned => season.earnedIncentives
  season.currentBase + season.deferredBase + incentives

/-- Holds when the deferred amount is at most 25% of the Season's Compensation. -/
-- Art. XXV §1
def isDeferralWithinLimit (measure : CompensationMeasure) (season : SeasonCompensation) : Prop :=
  season.deferredBase.amount * 100 ≤
    (computeSeasonCompensation measure season).amount * maximumDeferredPercent

instance (measure : CompensationMeasure) (season : SeasonCompensation) :
    Decidable (isDeferralWithinLimit measure season) :=
  inferInstanceAs (Decidable (_ ≤ _))

/--
A $10 million Base Compensation Season with $2.75 million deferred and a $2
million incentive the player does not earn. The incentive is 20% of Regular
Salary, the most Art. II §12(a)(i) allows.
-/
def deferralWithUnearnedIncentive : SeasonCompensation :=
  ⟨7250000, 2750000, 2000000, 0⟩

/--
The Season passes the limit when unearned bonuses count and fails it when
they do not: 27.5% of the Base Compensation is deferred.
-/
-- Art. XXV §1; Art. I §1(k); Art. II §12(a)(i)
theorem deferralLimit_dependsOnMeasure :
    isDeferralWithinLimit .couldBeEarned deferralWithUnearnedIncentive ∧
    ¬ isDeferralWithinLimit .actuallyEarned deferralWithUnearnedIncentive := by
  decide

end NbaCba.ArticleXXV.DeferredCompensation
