import NbaCba.Core

/-!
# Regular Season game count and the In-Season Tournament (Art. XX §3, §4)

Formalizes the 82-game ceiling of Art. XX §3 and the structure of the
In-Season Tournament (IST) in §4: the group stage, the eight-Team knockout
stage, the additional Regular Season games of §4(b)(vi), and the exclusion of
the IST Finals Game from §3 by §4(c)(v).

It also checks the IST prize example of Art. IV §6(d)(1), which counts the
knockout stage games of the IST champion.
-/

namespace NbaCba.ArticleXX.InSeasonTournament

open NbaCba

/-- The number of Teams in each Conference that §4(a)(i) assumes. -/
-- Art. XX §4(a)(i)
def teamsPerConference : Nat := 15

/-- The number of Group Stage Groups in each Conference. -/
-- Art. XX §4(a)(i)
def groupsPerConference : Nat := 3

/-- The number of Teams in each Group Stage Group. -/
-- Art. XX §4(a)(i)
def teamsPerGroup : Nat := 5

/-- The number of Teams in the knockout stage. -/
-- Art. XX §4(b)(i)
def knockoutTeamCount : Nat := 8

/-- The number of Teams that §4(b)(vi) says do not play in the knockout stage. -/
-- Art. XX §4(b)(vi)
def nonKnockoutTeamCount : Nat := 22

/-- Holds when a Conference of the given size splits into three groups of five Teams. -/
-- Art. XX §4(a)(i)-(ii)
def canFormGroupStage (conferenceSize : Nat) : Prop :=
  conferenceSize = groupsPerConference * teamsPerGroup

instance (conferenceSize : Nat) : Decidable (canFormGroupStage conferenceSize) :=
  inferInstanceAs (Decidable (_ = _))

/--
The 30-Team league fits the group stage, the five three-Team tiers, and the
knockout field: each Conference sends three group winners and one wildcard,
and the remaining 22 Teams match §4(b)(vi).
-/
-- Art. XX §4(a)(i)-(ii), §4(b)(i), §4(b)(vi)
theorem thirtyTeamLeague_fitsTournament :
    canFormGroupStage teamsPerConference ∧
    5 * 3 = teamsPerConference ∧
    2 * (groupsPerConference + 1) = knockoutTeamCount ∧
    2 * teamsPerConference - knockoutTeamCount = nonKnockoutTeamCount := by
  decide

/--
With 16 Teams in a Conference, as after an expansion to 32 Teams under
Art. XL §1, the Conference cannot be split as §4(a)(i) requires.
-/
-- Art. XX §4(a)(i); Art. XL §1
theorem expandedConference_cannotFormGroupStage : ¬ canFormGroupStage 16 := by decide

/-- How far a Team advanced in one In-Season Tournament. -/
-- Art. XX §4(b)
inductive TournamentOutcome where
  | groupStageOnly
  | lostQuarterfinal
  | lostSemifinal
  | lostFinal
  | wonFinal
  deriving DecidableEq, Repr

/-- Returns the number of knockout stage games the Team plays. -/
-- Art. XX §4(b)(ii)-(iv)
def countKnockoutGames : TournamentOutcome → Nat
  | .groupStageOnly => 0
  | .lostQuarterfinal => 1
  | .lostSemifinal => 2
  | .lostFinal => 3
  | .wonFinal => 3

/-- Returns the additional Regular Season games §4(b)(vi) assigns to the Team. -/
-- Art. XX §4(b)(vi)
def countAdditionalRegularSeasonGames : TournamentOutcome → Nat
  | .groupStageOnly => 2
  | .lostQuarterfinal => 1
  | _ => 0

/-- Returns the knockout games that count toward the 82-game ceiling; the IST Finals Game does not. -/
-- Art. XX §4(c)(v)
def countKnockoutGamesForSection3 (outcome : TournamentOutcome) : Nat :=
  match outcome with
  | .lostFinal | .wonFinal => countKnockoutGames outcome - 1
  | _ => countKnockoutGames outcome

/--
Every Team ends with two games from the knockout period for §3 purposes, so
a common base schedule yields equal §3 counts. This check passes.
-/
-- Art. XX §3, §4(b)(vi), §4(c)(v)
theorem knockoutPeriod_equalizesSection3Counts (outcome : TournamentOutcome) :
    countKnockoutGamesForSection3 outcome + countAdditionalRegularSeasonGames outcome = 2 := by
  cases outcome <;> decide

/-- Returns the Regular Season games a Team actually plays, given the games common to all Teams. -/
-- Art. XX §4(b)(vi), §4(c)
def countGamesPlayed (commonGames : Nat) (outcome : TournamentOutcome) : Nat :=
  commonGames + countKnockoutGames outcome + countAdditionalRegularSeasonGames outcome

/-- With an 80-game common schedule, the two IST finalists play 83 games and every other Team 82. -/
-- Art. XX §3, §4(c)
theorem finalists_playEightyThreeGames :
    countGamesPlayed 80 .wonFinal = 83 ∧ countGamesPlayed 80 .lostFinal = 83 ∧
    countGamesPlayed 80 .lostSemifinal = 82 ∧ countGamesPlayed 80 .groupStageOnly = 82 := by
  decide

/-- The number of knockout stage games that the Art. IV §6(d)(1) example gives the IST champion. -/
-- Art. IV §6(d)(1), example
def prizeExampleKnockoutGames : Nat := 4

/-- No Team can play four knockout stage games, so the Art. IV example is impossible. -/
-- Art. XX §4(b); Art. IV §6(d)(1)
theorem prizeExample_knockoutGamesUnreachable (outcome : TournamentOutcome) :
    countKnockoutGames outcome ≠ prizeExampleKnockoutGames := by
  cases outcome <;> decide

/--
Returns a Two-Way Player's prize share: each listed game counts one half, and
the denominator is the Team's knockout stage games.
-/
-- Art. IV §6(d)(1), proviso
def computeTwoWayPrize (prizeAmount : Dollars) (teamKnockoutGames : Nat) : Dollars :=
  ⟨prizeAmount.amount * teamKnockoutGames / (2 * teamKnockoutGames)⟩

/-- The miscount does not change the money: three or four games both give $250,000. -/
-- Art. IV §6(d)(1)(i)(A), example
theorem prizeExample_amountUnaffected :
    computeTwoWayPrize 500000 prizeExampleKnockoutGames = 250000 ∧
    computeTwoWayPrize 500000 (countKnockoutGames .wonFinal) = 250000 := by
  decide

/-- The win count of each of the five Teams in a Group Stage Group, from a list of (winner, loser) games. -/
-- Art. XX §4(a)(i)
def countGroupWins (games : List (Fin 5 × Fin 5)) (team : Fin 5) : Nat :=
  (games.filter (fun game => game.1 == team)).length

/-- Holds when every pair of distinct Teams in the group meets exactly once. -/
-- Art. XX §4(a)(i)
def isRoundRobin (games : List (Fin 5 × Fin 5)) : Bool :=
  games.length == 10 &&
    (List.finRange 5).all fun first => (List.finRange 5).all fun second =>
      first == second ||
        (games.filter fun game =>
          (game.1 == first && game.2 == second) || (game.1 == second && game.2 == first)).length == 1

/-- A group in which Teams 0 and 1 both finish 3-1. -/
def tiedGroupGames : List (Fin 5 × Fin 5) :=
  [(0, 1), (0, 2), (0, 3), (4, 0), (1, 2), (1, 3), (1, 4), (2, 3), (2, 4), (3, 4)]

/--
Ties at the top of a group are reachable, so "the Team with the best winning
percentage in group stage games" can name two Teams. The CBA gives no
tiebreaker.
-/
-- Art. XX §4(b)(i)(1)
theorem groupStage_bestRecordNotUnique :
    isRoundRobin tiedGroupGames = true ∧
    countGroupWins tiedGroupGames 0 = 3 ∧ countGroupWins tiedGroupGames 1 = 3 ∧
    (List.finRange 5).all (fun team => countGroupWins tiedGroupGames team ≤ 3) = true := by
  decide

/-- A knockout Team of one Conference. -/
-- Art. XX §4(b)(i)
inductive Quarterfinalist where
  | groupWinner (groupIndex : Fin 3)
  | wildcard
  deriving DecidableEq, Repr

/-- The four knockout Teams of a Conference, ordered by group stage winning percentage. -/
-- Art. XX §4(b)(iii)
structure ConferenceRanking where
  first : Quarterfinalist
  second : Quarterfinalist
  third : Quarterfinalist
  fourth : Quarterfinalist
  deriving DecidableEq, Repr

/-- One IST Quarterfinal: the host and the visitor. -/
-- Art. XX §4(b)(iii)
structure Quarterfinal where
  host : Quarterfinalist
  visitor : Quarterfinalist
  deriving DecidableEq, Repr

/-- Returns the two Quarterfinals that §4(b)(iii)(A)-(B) literally prescribe. -/
-- Art. XX §4(b)(iii)
def pairQuarterfinalsLiterally (ranking : ConferenceRanking) : List Quarterfinal :=
  [⟨ranking.first, .wildcard⟩, ⟨ranking.second, ranking.third⟩]

/-- Holds when the Quarterfinals use each of the four Teams exactly once. -/
def isValidPairing (ranking : ConferenceRanking) (games : List Quarterfinal) : Bool :=
  let teams := games.flatMap fun game => [game.host, game.visitor]
  [ranking.first, ranking.second, ranking.third, ranking.fourth].all fun team =>
    teams.count team == 1

/--
A wildcard that ties a 3-1 group winner and wins the tiebreak ranks second.
§4(b)(iii)(B) then makes the wildcard host a game while (A) makes it visit
another, and one group winner plays no one.
-/
-- Art. XX §4(b)(iii)
theorem wildcardRankedSecond_breaksPairing :
    let ranking : ConferenceRanking := ⟨.groupWinner 0, .wildcard, .groupWinner 1, .groupWinner 2⟩
    isValidPairing ranking (pairQuarterfinalsLiterally ranking) = false := by
  decide

/-- When the wildcard ranks fourth, the literal pairing is valid. -/
-- Art. XX §4(b)(iii)
theorem wildcardRankedFourth_pairingValid :
    let ranking : ConferenceRanking := ⟨.groupWinner 0, .groupWinner 1, .groupWinner 2, .wildcard⟩
    isValidPairing ranking (pairQuarterfinalsLiterally ranking) = true := by
  decide

end NbaCba.ArticleXX.InSeasonTournament
