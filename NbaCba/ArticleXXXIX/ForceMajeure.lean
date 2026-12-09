import NbaCba.Core

/-!
# Force Majeure Compensation reduction

Formalizes Art. XXXIX §5(b): each missed game that is not replayed reduces a
player's Compensation by 1/92.6th of "the player's Compensation for the
Season(s) covering the Force Majeure Period".

When the Force Majeure Period spans two Seasons, the base of the 1/92.6th
share has two readings. The module models both.

See `docs/findings/term-expansion-and-g-league.md`.
-/

namespace NbaCba.ArticleXXXIX.ForceMajeure

open NbaCba

/-- The deemed games per Season in tenths: 5 Exhibition, 82 Regular Season, 5.6 playoff. -/
-- Art. XXXIX §5(b)
def deemedGamesPerSeasonInTenths : Nat := 5 * 10 + 82 * 10 + 56

/-- The deemed game count is the 92.6 of the "1/92.6th" share. -/
theorem deemedGames_match926 : deemedGamesPerSeasonInTenths = 926 := by
  decide

/-- One Season inside a Force Majeure Period, for one player. -/
structure AffectedSeason where
  compensation : Dollars
  /-- Games missed in this Season and not rescheduled and replayed. -/
  missedGames : Nat
  deriving Repr

/-- Two readings of the base of the 1/92.6th share. -/
inductive ReductionBaseReading where
  /-- Each missed game costs 1/92.6th of the Compensation for the Season of that game. -/
  | perSeason
  /-- Each missed game costs 1/92.6th of the Compensation for all the Seasons together. -/
  | allSeasonsCombined
  deriving DecidableEq, Repr

/-- Returns the total Compensation reduction, rounded down to a whole dollar. -/
-- Art. XXXIX §5(b)
def computeReduction (reading : ReductionBaseReading) (seasons : List AffectedSeason) :
    Dollars :=
  match reading with
  | .perSeason =>
    ⟨(seasons.map fun season => season.compensation.amount * season.missedGames * 10).sum
      / deemedGamesPerSeasonInTenths⟩
  | .allSeasonsCombined =>
    let combinedCompensation := (seasons.map fun season => season.compensation.amount).sum
    let totalMissedGames := (seasons.map fun season => season.missedGames).sum
    ⟨combinedCompensation * totalMissedGames * 10 / deemedGamesPerSeasonInTenths⟩

/-- A player paid $10 million in each Season who misses 10 games at the end of the first. -/
def twoSeasonPeriod : List AffectedSeason := [⟨⟨10_000_000⟩, 10⟩, ⟨⟨10_000_000⟩, 0⟩]

/--
With a Force Majeure Period spanning two Seasons, the combined reading
doubles the reduction: about $2.16 million instead of $1.08 million.
-/
theorem twoSeasonPeriod_readingsDiffer :
    computeReduction .perSeason twoSeasonPeriod = ⟨1_079_913⟩ ∧
    computeReduction .allSeasonsCombined twoSeasonPeriod = ⟨2_159_827⟩ := by
  decide

/-- Within one Season the two readings agree. -/
theorem singleSeason_readingsAgree (season : AffectedSeason) :
    computeReduction .perSeason [season] = computeReduction .allSeasonsCombined [season] := by
  simp [computeReduction]

end NbaCba.ArticleXXXIX.ForceMajeure
