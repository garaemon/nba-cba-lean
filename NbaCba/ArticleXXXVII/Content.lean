import NbaCba.Core

/-!
# Additional content opportunities (Art. XXXVII §2)

This module models Content Participants (§2(b)), their extra content
activities (§2(b)(i)), the game-footage limits (§2(c)(iii)(2)), and the time
at which content counts as "Player-Produced Content" (§2(a)).

Art. I §1(ooo) defines a "Season" as the period from the first day of NBA
training camp through the last game of the NBA Finals.

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXVII.Content

open NbaCba

-- Art. XXXVII §2(b)(i)
/-- The number of extra content activities a Content Participant owes each Season. -/
def contentActivitiesPerSeason : Nat := 3

-- Art. XXXVII §2(b)(i)
/-- The longest any one extra content activity may last, in minutes. -/
def maximumActivityMinutes : Nat := 30

-- Art. XXXVII §2(b)(i)
/-- Returns the most time, in minutes, the extra activities can take in a Season. -/
def maximumActivityMinutesPerSeason : Nat :=
  contentActivitiesPerSeason * maximumActivityMinutes

/-- The extra activities take at most ninety minutes a Season. -/
theorem activities_take_at_most_ninety_minutes : maximumActivityMinutesPerSeason = 90 := by
  decide

/-- A piece of Player-Produced Content and the game footage it contains, in seconds. -/
structure ContentPiece where
  gameFootageSeconds : Nat
  deriving DecidableEq, Repr

-- Art. XXXVII §2(c)(iii)(2): "a maximum of five (5) minutes of game footage
-- [...] each Salary Cap Year" and "no single piece [...] more than one (1)
-- minute of game footage".
/-- Returns whether a Salary Cap Year's pieces respect both game-footage limits. -/
def isWithinFootageLimits (pieces : List ContentPiece) : Bool :=
  pieces.all (·.gameFootageSeconds ≤ 60) &&
    (pieces.map (·.gameFootageSeconds)).foldl (· + ·) 0 ≤ 300

/-- Five one-minute pieces exhaust the yearly limit, and a sixth breaks it. -/
theorem six_full_minute_pieces_exceed_limit :
    isWithinFootageLimits (List.replicate 5 ⟨60⟩) = true ∧
      isWithinFootageLimits (List.replicate 6 ⟨60⟩) = false := by decide

-- Art. XXXVII §2(a), §2(b)
/-- When, relative to a Season, a player produces content or receives footage. -/
inductive SeasonPeriod where
  | duringSeason
  | offseasonAfterSeason
  deriving DecidableEq, Repr

-- Art. XXXVII §2(b): a Content Participant receives footage "for the purpose
-- of incorporating such footage and photos into Player-Produced Content [...]
-- during such Season and the immediately following offseason".
/-- Returns whether a Content Participant receives footage in the period. -/
def receivesFootageForIncorporation : SeasonPeriod → Bool
  | .duringSeason => true
  | .offseasonAfterSeason => true

-- Art. XXXVII §2(a): "content produced by or on behalf of such player during
-- such Season (\"Player-Produced Content\")".
/-- Returns whether content produced in the period is Player-Produced Content. -/
def isPlayerProducedContent : SeasonPeriod → Bool
  | .duringSeason => true
  | .offseasonAfterSeason => false

/-- In the offseason a Content Participant receives footage to put into
Player-Produced Content, but nothing produced then is Player-Produced Content. -/
theorem offseason_footage_cannot_reach_player_produced_content :
    receivesFootageForIncorporation .offseasonAfterSeason = true ∧
      isPlayerProducedContent .offseasonAfterSeason = false := by decide

end NbaCba.ArticleXXXVII.Content
