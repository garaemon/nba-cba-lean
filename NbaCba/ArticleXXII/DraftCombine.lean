import NbaCba.Core

/-!
# NBA Draft Combine

Formalizes Art. XXII §14: the Top-10 Formula (§14(g)(i)-(v)), the tiers of
Teams that may see a player's Combine medical information (§14(g)), the
make-up deadline (§14(b), (c), (e)), and the confidentiality fine (§14(j)(iii)).

A Combine Player Ranking is a median, which can be a half-integer when the
number of rankings is even. The model stores twice the median, so every value
is a natural number.
-/

namespace NbaCba.ArticleXXII.DraftCombine

open NbaCba

-- Art. XXII §14(g)(iii)
/-- Returns a source's rank for a player, with any rank outside the top fifteen counted as 16. -/
def capRank (rank : Nat) : Nat := Nat.min rank 16

/-- Inserts a value into an ascending list. -/
def insertAscending (value : Nat) : List Nat → List Nat
  | [] => [value]
  | head :: tail => if value ≤ head then value :: head :: tail else head :: insertAscending value tail

/-- Returns the values in ascending order. -/
def sortAscending : List Nat → List Nat
  | [] => []
  | head :: tail => insertAscending head (sortAscending tail)

-- Art. XXII §14(g)(iv)
/-- Readings of "the median" of an even number of rankings; §14(g) states none. -/
inductive MedianReading where
  | averageOfMiddleTwo
  | lowerMiddle
  | upperMiddle
  deriving DecidableEq, Repr

-- Art. XXII §14(g)(iii)-(iv)
/-- Returns twice the Combine Player Ranking of one player, given each source's rank. -/
def computeDoubledRanking (reading : MedianReading) (sourceRanks : List Nat) : Nat :=
  let sorted := sortAscending (sourceRanks.map capRank)
  let count := sorted.length
  let upper := sorted.getD (count / 2) 0
  let lower := sorted.getD (count / 2 - 1) 0
  if count % 2 == 1 then 2 * upper
  else
    match reading with
    | .averageOfMiddleTwo => lower + upper
    | .lowerMiddle => 2 * lower
    | .upperMiddle => 2 * upper

/-- Two publications rank the player first, and two Combine Player Rankers leave him out. -/
def polarizingProspectRanks : List Nat := [1, 1, 20, 25]

/-- All four sources rank the player eighth. -/
def consensusProspectRanks : List Nat := [8, 8, 8, 8]

/--
Finding COMB-1: with the minimum panel of four sources, the order of two
prospects flips with the reading of "median".
-/
-- Art. XXII §14(g)(i), §14(g)(iv)
theorem medianReading_flipsOrder :
    computeDoubledRanking .averageOfMiddleTwo consensusProspectRanks
      < computeDoubledRanking .averageOfMiddleTwo polarizingProspectRanks
    ∧ computeDoubledRanking .lowerMiddle polarizingProspectRanks
      < computeDoubledRanking .lowerMiddle consensusProspectRanks := by
  decide

-- Art. XXII §14(g)(v)
/-- Readings of "equals one of the ten (10) lowest numbers". -/
inductive TopTenReading where
  /-- The ten lowest distinct ranking values; ties can admit more than ten players. -/
  | tenLowestDistinctValues
  /-- The first ten positions after the tie-breakers. -/
  | firstTenPositions
  deriving DecidableEq, Repr

/-- Returns the values without repeats, keeping the first occurrence. -/
def removeDuplicates : List Nat → List Nat
  | [] => []
  | head :: tail => head :: (removeDuplicates tail).filter (· != head)

-- Art. XXII §14(g)(v)
/-- Returns how many players count as top-10 players, given every player's ranking. -/
def countTopTenPlayers (reading : TopTenReading) (rankings : List Nat) : Nat :=
  match reading with
  | .firstTenPositions => Nat.min 10 rankings.length
  | .tenLowestDistinctValues =>
      let qualifying := (removeDuplicates (sortAscending rankings)).take 10
      (rankings.filter (qualifying.contains ·)).length

/-- Twenty players whose doubled rankings pair up: 2, 2, 4, 4, ..., 20, 20. -/
def pairedRankings : List Nat := (List.range 10).flatMap fun index => [2 * index + 2, 2 * index + 2]

/--
Finding COMB-3: read literally, the first sentence of §14(g)(v) makes twenty
players "top-10 players" when every ranking is shared by two players.
-/
-- Art. XXII §14(g)(v)
theorem tiedRankings_admitTwentyPlayers :
    countTopTenPlayers .tenLowestDistinctValues pairedRankings = 20
    ∧ countTopTenPlayers .firstTenPositions pairedRankings = 10 := by
  decide

/-! ## Access to Combine medical information -/

-- Art. XXII §14(g)
/-- A player's place in the Top-10 Formula, as the access rules use it. -/
inductive AccessTier where
  | rankedFirst
  | rankedSecondThroughSixth
  | rankedSeventhThroughTenth
  | otherInvitedPlayer
  deriving DecidableEq, Repr

-- Art. XXII §14(g)
/-- Returns the last selection position whose Team may see the information, or `none` for all Teams. -/
def lastSelectionWithAccess : AccessTier → Option Nat
  | .rankedFirst => some 10
  | .rankedSecondThroughSixth => some 15
  | .rankedSeventhThroughTenth => some 25
  | .otherInvitedPlayer => none

-- Art. XXII §14(g)
/-- Returns whether a Team whose best selection is `selection` sees the player's information. -/
def hasCombineMedicalAccess (tier : AccessTier) (selection : Nat) : Bool :=
  match lastSelectionWithAccess tier with
  | none => true
  | some lastSelection => decide (1 ≤ selection ∧ selection ≤ lastSelection)

/-- A Team selecting 11th sees the information on players ranked 2-6 but not on player 1. -/
-- Art. XXII §14(g)
theorem eleventhSelection_seesSecondButNotFirst :
    hasCombineMedicalAccess .rankedSecondThroughSixth 11 = true
    ∧ hasCombineMedicalAccess .rankedFirst 11 = false := by
  decide

-- Art. XXII §14(b)(iii), §14(c), §14(e)
/-- Returns the last day for make-up Combine Components: the eleventh day before the Draft. -/
def computeMakeUpDeadline (draftDay : Nat) : Nat := draftDay - 11

-- Art. XXII §14(j)(iii)
/-- The largest fine the System Arbitrator may impose for a material confidentiality violation. -/
def maxConfidentialityFine : Dollars := 1_000_000

-- Art. XXII §14(j)(iii)
/-- Returns whether the System Arbitrator may impose the fine. -/
def isAuthorizedConfidentialityFine (materialViolationFound : Bool) (fine : Dollars) : Bool :=
  materialViolationFound && decide (fine ≤ maxConfidentialityFine)

end NbaCba.ArticleXXII.DraftCombine
