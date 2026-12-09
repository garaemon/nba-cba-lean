import NbaCba.ArticleXXXIII.Consequences

/-!
# Testing limits, reinstatement, and G League suspensions (Art. XXXIII §6, §13, §15, §21)

This module models:

- the random testing limits per Season and Off-Season (§6(a), §15(a)),
- the daily Off-Season fines for a missed test (§6(e)),
- the status of a reinstated Veteran Player after the previous Team's Tender
  (§13(g)(i)), and
- the NBA games left on a G League anti-drug suspension (§21).

Findings are recorded in `docs/findings/anti-drug-program.md`.
-/

namespace NbaCba.ArticleXXXIII.Reinstatement

open NbaCba
open NbaCba.ArticleXXXIII.Consequences

/-! ## Random testing limits -/

-- Art. XXXIII §1(n), §6(a), §15(a)
/-- The part of the year in which a random test falls, per player. -/
inductive TestingPeriod where
  | season
  | offSeason
  deriving DecidableEq, Repr

-- Art. XXXIII §6(a)
/-- Returns the most random urine tests of one player in one period. -/
def maxRandomUrineTests : TestingPeriod → Nat
  | .season => 4
  | .offSeason => 2

-- Art. XXXIII §15(a)
/-- Returns the most random HGH blood tests of one player in one period. -/
def maxRandomHghTests : TestingPeriod → Nat
  | .season => 2
  | .offSeason => 1

/-! ## Off-Season fines for a missed test -/

-- Art. XXXIII §6(e)(iii): "$1,000 for the first day, $2,000 for the second
-- day, [...] and $5,000 for the fifth and any additional days". Day 1 is the
-- first fining day, which §6(e)(ii) places on the third day of the failure.
/-- Returns the fine for one fining day, counted from 1. -/
def computeDailyMissedTestFine (finingDay : Nat) : Dollars :=
  ⟨1000 * Nat.min finingDay 5⟩

/-- Returns the total fine over the first `finingDays` fining days. -/
def computeTotalMissedTestFines : Nat → Dollars
  | 0 => 0
  | days + 1 => computeTotalMissedTestFines days + computeDailyMissedTestFine (days + 1)

example : computeTotalMissedTestFines 6 = ⟨20000⟩ := by decide

/-! ## Reinstated Veteran Players -/

-- Art. I §1(ddd): a Required Tender is "an offer of a Uniform Player Contract
-- to a Draft Rookie". Art. XXXIII §1(v) defines a plain "Tender" for this
-- Article.
/-- The player to whom a Team offers a Uniform Player Contract. -/
inductive OfferRecipient where
  | draftRookie
  | reinstatedVeteran
  deriving DecidableEq, Repr

/-- Returns whether an offer to the recipient can be a Required Tender. -/
def canBeRequiredTender : OfferRecipient → Bool
  | .draftRookie => true
  | .reinstatedVeteran => false

-- Art. XXXIII §13(g)(i)
/-- A status that §13(g)(i) gives a reinstated Veteran Player. -/
inductive ReinstatedVeteranStatus where
  /-- "it shall [...] be the only NBA Team with which the player may negotiate" -/
  | exclusiveToPreviousTeam
  /-- "If the previous Team fails to make a Required Tender, the player shall
  become an Unrestricted Free Agent." -/
  | unrestrictedFreeAgent
  deriving DecidableEq, Repr

/-- Returns every status that §13(g)(i) gives a reinstated Veteran Player,
given whether the previous Team made a Tender. -/
def listReinstatedVeteranStatuses (tenderMade : Bool) : List ReinstatedVeteranStatus :=
  let failsRequiredTender := !(tenderMade && canBeRequiredTender .reinstatedVeteran)
  (if tenderMade then [.exclusiveToPreviousTeam] else []) ++
    (if failsRequiredTender then [.unrestrictedFreeAgent] else [])

/-- Read literally, a Tender to a reinstated Veteran Player both binds him to
the previous Team and makes him an Unrestricted Free Agent. -/
theorem veteranTender_givesConflictingStatuses :
    listReinstatedVeteranStatuses true = [.exclusiveToPreviousTeam, .unrestrictedFreeAgent] := by
  decide

/-! ## G League suspensions -/

-- Art. XXXIII §21: "the lesser of: (i) the number of games remaining on the
-- suspension [...], or (ii) the difference between the maximum number of games
-- for which the player could have been suspended under the Program for the
-- same violation and the number of games of the suspension already served".
/-- Returns the NBA games left to serve, or `none` when the Program penalty is
not a number of games. Truncated subtraction gives 0 when the player already
served more than the Program maximum. -/
def computeNbaGamesToServe (remainingGames servedGames : Nat) (programMaximum : Option Nat) :
    Option Nat :=
  programMaximum.map fun maximum => Nat.min remainingGames (maximum - servedGames)

/-- The two readings of "the maximum number of games for which the player
could have been suspended under the Program for the same violation". -/
inductive ProgramMaximumReading where
  /-- The §9(b) penalty for this player's next violation. -/
  | thisViolationCount
  /-- The longest suspension anywhere on the §9(b) ladder. -/
  | wholeLadder
  deriving DecidableEq, Repr

/-- Returns the Program maximum for a SPED violation, or `none` when the
Program penalty is dismissal. -/
def determineSpedProgramMaximum (reading : ProgramMaximumReading) (priorViolations : Nat) :
    Option Nat :=
  match reading with
  | .wholeLadder => some 55
  | .thisViolationCount =>
    match determineSpedLadderPenalty priorViolations with
    | some (.suspension games) => some games
    | _ => none

/-- A player signs with 25 games left on an illustrative 30-game G League
suspension for a first SPED violation: he serves 20 NBA games under one
reading and 25 under the other. -/
theorem gLeagueSuspension_dependsOnReading :
    computeNbaGamesToServe 25 5 (determineSpedProgramMaximum .thisViolationCount 0) = some 20 ∧
    computeNbaGamesToServe 25 5 (determineSpedProgramMaximum .wholeLadder 0) = some 25 := by
  decide

/-- For a third SPED violation the Program penalty is dismissal, so the
count-specific reading gives no number of games. -/
theorem gLeagueSuspension_thirdViolationHasNoMaximum :
    computeNbaGamesToServe 25 5 (determineSpedProgramMaximum .thisViolationCount 2) = none := by
  decide

end NbaCba.ArticleXXXIII.Reinstatement
