import NbaCba.Core

/-!
# Games played requirement for league honors (Art. XXIX §6)

This module models the Award Eligibility Criteria of Art. XXIX §6(a), the
filing windows of the Award Eligibility Grievance (§6(b)(v)) and the
Extraordinary Circumstances Challenge (§6(c)(v)), the honors that can open an
Award Eligibility Grievance (§6(b)(iv)), and the numbering of §6(c).

Days are counted from an arbitrary origin, such as the first day of the
Regular Season. Clock times are minutes since 12:00 a.m. eastern time.

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXIX.LeagueHonors

open NbaCba

/-! ## Counting games played (§6(a)(i)(B)) -/

/-- The minutes a player logged in one Regular Season game. -/
structure GameMinutes where
  minutes : Nat
  deriving DecidableEq, Repr

-- Art. XXIX §6(a)(i)(B): at least 20 minutes counts; "in respect of no more
-- than two (2) Regular Season games per Season", 15 to 19 minutes also counts.
/-- Returns the number of games the player is "considered to have played". -/
def countGamesPlayed (games : List GameMinutes) : Nat :=
  let fullGames := (games.filter fun game => decide (20 ≤ game.minutes)).length
  let shortGames :=
    (games.filter fun game => decide (15 ≤ game.minutes ∧ game.minutes < 20)).length
  fullGames + Nat.min 2 shortGames

/-- Three short games still add only two games played. -/
theorem shortGames_capAtTwo :
    countGamesPlayed [⟨25⟩, ⟨16⟩, ⟨17⟩, ⟨18⟩, ⟨10⟩] = 3 := by
  decide

/-! ## Award Eligibility Criteria (§6(a)) -/

-- Art. XXIX §6(a)(2)(C): "played in at least eighty-five percent (85%) of the
-- Regular Season games played by his Team prior to the player suffering such
-- injury".
/-- Two readings of the Team games "played ... prior to" the injury. -/
inductive InjuryGameReading where
  /-- Only Team games completed before the injury game. -/
  | completedGamesOnly
  /-- The game in which the injury happened counts as well. -/
  | includesInjuryGame
  deriving DecidableEq, Repr

/-- Where in the Team's schedule a season-ending injury happened. -/
structure InjuryTiming where
  /-- Team games completed before the game in which the injury happened. -/
  teamGamesCompletedBefore : Nat
  /-- Whether the injury happened during a Team game (not, say, practice). -/
  duringTeamGame : Bool
  deriving DecidableEq, Repr

/-- Whether and when the player suffered a "season-ending injury". -/
inductive InjuryStatus where
  | noSeasonEndingInjury
  | seasonEndingInjury (timing : InjuryTiming)
  deriving DecidableEq, Repr

/-- A player's Regular Season record for the Award Eligibility Criteria. -/
structure AwardSeasonRecord where
  /-- Games played as counted by `countGamesPlayed`. -/
  gamesPlayed : Nat
  injury : InjuryStatus
  deriving Repr

/-- Returns the Team games "played by his Team prior to" the injury. -/
def countTeamGamesBeforeInjury (reading : InjuryGameReading) (timing : InjuryTiming) : Nat :=
  match reading with
  | .completedGamesOnly => timing.teamGamesCompletedBefore
  | .includesInjuryGame =>
    timing.teamGamesCompletedBefore + (if timing.duringTeamGame then 1 else 0)

-- Art. XXIX §6(a): criterion (1) is 65 games; criterion (2) is 62 games, a
-- season-ending injury, and 85% of Team games before the injury.
/-- Holds when the record meets the Award Eligibility Criteria. -/
def meetsAwardEligibilityCriteria (reading : InjuryGameReading)
    (record : AwardSeasonRecord) : Bool :=
  decide (65 ≤ record.gamesPlayed) ||
    match record.injury with
    | .noSeasonEndingInjury => false
    | .seasonEndingInjury timing =>
      decide (62 ≤ record.gamesPlayed) &&
        decide (85 * countTeamGamesBeforeInjury reading timing ≤ 100 * record.gamesPlayed)

/-- A player who played 62 of his Team's first 72 games and is hurt in the
73rd game is eligible only if the injury game is left out. -/
theorem injuryGame_decidesEligibility :
    meetsAwardEligibilityCriteria .completedGamesOnly ⟨62, .seasonEndingInjury ⟨72, true⟩⟩ = true ∧
    meetsAwardEligibilityCriteria .includesInjuryGame ⟨62, .seasonEndingInjury ⟨72, true⟩⟩ = false := by
  decide

/-! ## Filing windows (§6(b)(v), §6(c)(v)) -/

/-- A day, counted from an arbitrary origin. -/
structure DayIndex where
  value : Nat
  deriving DecidableEq, Repr

/-- A moment: a day and the minutes since midnight eastern time on that day. -/
structure Moment where
  day : DayIndex
  minuteOfDay : Nat
  deriving DecidableEq, Repr

/-- Returns the minutes from the origin, for comparing moments. -/
def Moment.toMinutes (moment : Moment) : Nat := moment.day.value * 1440 + moment.minuteOfDay

/-- 11:59 p.m. eastern time on a day. -/
def computeEndOfDay (day : DayIndex) : Moment := ⟨day, 1439⟩

-- Art. XXIX §6(b)(v): "the date on which it becomes mathematically impossible
-- for the player to play sixty-five (65) Regular Season games".
/-- Holds when 65 games are out of reach. -/
def isSixtyFiveOutOfReach (gamesPlayed remainingTeamGames : Nat) : Bool :=
  decide (gamesPlayed + remainingTeamGames < 65)

-- Art. XXIX §6(b)(v): "within two (2) days of" that date, and "no later than
-- 11:59 p.m. eastern time on the day following the last day of the Regular
-- Season".
/-- Returns the last moment to bring an Award Eligibility Grievance. -/
def computeGrievanceDeadline (outOfReachDay lastRegularSeasonDay : DayIndex) : Moment :=
  computeEndOfDay ⟨Nat.min (outOfReachDay.value + 2) (lastRegularSeasonDay.value + 1)⟩

-- Art. XXIX §6(c)(v): "no earlier than 12:00 p.m. eastern time on the last day
-- of the Regular Season and no later than 11:59 p.m. eastern time on the day
-- following the last day of the Regular Season".
/-- Holds when an Extraordinary Circumstances Challenge may be brought. -/
def isWithinChallengeWindow (lastRegularSeasonDay : DayIndex) (filing : Moment) : Bool :=
  decide ((Moment.mk lastRegularSeasonDay 720).toMinutes ≤ filing.toMinutes) &&
    decide (filing.toMinutes ≤ (computeEndOfDay ⟨lastRegularSeasonDay.value + 1⟩).toMinutes)

/-- The Challenge window is open for 36 hours. -/
theorem challengeWindow_spans36Hours (last : DayIndex) :
    (computeEndOfDay ⟨last.value + 1⟩).toMinutes - (Moment.mk last 720).toMinutes
      = 36 * 60 - 1 := by
  simp [computeEndOfDay, Moment.toMinutes]
  omega

/-! ## Honors that can open a Grievance (§6(b)(iv)) -/

-- Art. XXIX §6(a)
/-- The Applicable Generally Recognized League Honors. -/
inductive LeagueHonor where
  | mostValuablePlayer
  | defensivePlayerOfTheYear
  | mostImprovedPlayer
  | allNbaTeam
  | allDefensiveTeam
  deriving DecidableEq, Repr

-- Art. II §7(a)(i)(A)-(B): the Higher Max Criteria name All-NBA, Defensive
-- Player of the Year, and MVP. Art. II §7(a)(ii) and §7(e) reuse them.
/-- Holds when an honor is one of the Higher Max Criteria. -/
def isHigherMaxHonor : LeagueHonor → Bool
  | .mostValuablePlayer => true
  | .defensivePlayerOfTheYear => true
  | .allNbaTeam => true
  | .mostImprovedPlayer => false
  | .allDefensiveTeam => false

/-- Most Improved Player and All-Defensive Team never open an Award
Eligibility Grievance by themselves, because §6(b)(iv) requires an effect on
the Higher Max Criteria. -/
theorem onlyThreeHonorsOpenGrievance :
    ((([.mostValuablePlayer, .defensivePlayerOfTheYear, .mostImprovedPlayer,
      .allNbaTeam, .allDefensiveTeam] : List LeagueHonor).filter isHigherMaxHonor).length)
      = 3 := by
  decide

/-! ## Numbering of §6(c) -/

-- Art. XXIX §6(c) (printed pages 437-438): the subparagraphs run (i), (ii), (iii),
-- (iv), (v), (vi), (vii), (viii), (x). §6(b) runs (i) through (ix).
/-- The subparagraph numbers of §6(c), as printed. -/
def section6cNumbers : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 10]

/-- The subparagraph numbers of §6(b), as printed. -/
def section6bNumbers : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9]

/-- §6(c) skips subparagraph (ix). -/
theorem section6c_skipsNine :
    (9 ∉ section6cNumbers) ∧ section6cNumbers ≠ List.range' 1 9 ∧
    section6bNumbers = List.range' 1 9 := by
  decide

end NbaCba.ArticleXXIX.LeagueHonors
