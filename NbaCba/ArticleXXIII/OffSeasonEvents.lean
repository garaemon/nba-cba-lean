import NbaCba.Core

/-!
# Exhibition games and off-season events (Art. XXIII)

Formalizes the cross-reference of Art. XXIII §1(c) and §2 to Paragraph 2 of
the Uniform Player Contract, the playoff condition of the inter-squad
scrimmage in §2, the date window for off-season Basketball Events in
§3(a)(i)(1) and §4(d), and the four-Veteran summer league limit of §4(a).
-/

namespace NbaCba.ArticleXXIII.OffSeasonEvents

open NbaCba

/-- A provision that the Exhibition game rules refer to. -/
-- Art. XX §2(a); Art. XXIII §1(c), §2; Exhibit A ¶2
inductive ExhibitionProvision where
  | articleXXSection2a
  | upcParagraph2
  deriving DecidableEq, Repr

/--
Returns the preseason Exhibition game limit that a provision states, if any.
UPC ¶2(d) lists "Exhibition games scheduled by the Team or the League during
and prior to any Regular Season" with no number.
-/
-- Art. XX §2(a); Exhibit A ¶2(d)
def findPreseasonExhibitionLimit : ExhibitionProvision → Option Nat
  | .articleXXSection2a => some 6
  | .upcParagraph2 => none

/-- The provision that Art. XXIII §1(c) cites for "the six (6) Exhibition games". -/
-- Art. XXIII §1(c)
def citedSourceOfSixGameLimit : ExhibitionProvision := .upcParagraph2

/-- The cited provision states no limit; the limit of six is in Art. XX §2(a). -/
-- Art. XXIII §1(c); Art. XX §2(a); Exhibit A ¶2(d)
theorem sixGameLimit_citesWrongProvision :
    findPreseasonExhibitionLimit citedSourceOfSixGameLimit = none ∧
    findPreseasonExhibitionLimit .articleXXSection2a = some 6 := by
  decide

/-- Returns the smallest power of two that is at least the given number. -/
def computeBracketSize (playoffTeams : Nat) : Nat :=
  go playoffTeams 1
where
  go : Nat → Nat → Nat
    | 0, size => size
    | fuel + 1, size => if playoffTeams ≤ size then size else go fuel (2 * size)

/-- Returns the Teams that skip the first round of a single-elimination bracket. -/
-- Art. XXIII §2; Art. XXIX §8(a)-(b)
def countFirstRoundByes (playoffTeams : Nat) : Nat :=
  computeBracketSize playoffTeams - playoffTeams

/-- The number of Teams in the playoffs. -/
-- Art. XXIX §8(a)
def currentPlayoffTeams : Nat := 16

/--
With 16 playoff Teams, every Team plays the first round, so no Team meets
the condition of the inter-squad scrimmage rule. A field of 20 would give 12
byes.
-/
-- Art. XXIII §2; Art. XXIX §8(a)
theorem interSquadScrimmage_unreachable :
    countFirstRoundByes currentPlayoffTeams = 0 ∧ countFirstRoundByes 20 = 12 := by
  decide

/-- The kind of off-season Basketball Event. -/
-- Art. XXIII §3(a)
inductive BasketballEventKind where
  | summerLeague
  | charitableGame
  | otherEvent
  deriving DecidableEq, Repr

/-- A day of the year without the year. -/
structure MonthDay where
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Returns the last permitted day for an event of the kind. -/
-- Art. XXIII §3(a)(i)(1), §4(d)
def lastPermittedMonthDay : BasketballEventKind → MonthDay
  | .summerLeague => ⟨9, 1⟩
  | _ => ⟨9, 15⟩

/-- Holds when every day of the event falls from July 1 through the last permitted day. -/
-- Art. XXIII §3(a)(i)(1), §4(d)
def isWithinOffSeasonWindow (kind : BasketballEventKind) (firstDay lastDay : Date) : Bool :=
  let deadline := lastPermittedMonthDay kind
  firstDay.year == lastDay.year && 7 ≤ firstDay.month &&
    (lastDay.month < deadline.month ||
      (lastDay.month == deadline.month && lastDay.day ≤ deadline.day))

/-- A summer league ending September 2 violates §4(d) although other events may run to September 15. -/
-- Art. XXIII §3(a)(i)(1), §4(d)
theorem summerLeague_endsBySeptember1 :
    isWithinOffSeasonWindow .summerLeague ⟨2025, 7, 10⟩ ⟨2025, 9, 2⟩ = false ∧
    isWithinOffSeasonWindow .otherEvent ⟨2025, 7, 10⟩ ⟨2025, 9, 2⟩ = true := by
  decide

/-- The facts that decide whether a summer league player counts as a Veteran for §4(a). -/
-- Art. XXIII §4(a)(i)-(iv)
structure SummerLeaguePlayer where
  firstContractStartsNextSeasonOrNone : Bool
  underContractWhenEnrolling : Bool
  gamesMissedLastSeasonForInjury : Nat
  playedInNbaglOrOtherUsLeagueLastSeason : Bool
  deriving DecidableEq, Repr

/-- Returns whether the player counts against the four-Veteran limit. -/
-- Art. XXIII §4(a)(i)-(iv)
def isCountedVeteran (player : SummerLeaguePlayer) : Bool :=
  !player.firstContractStartsNextSeasonOrNone && player.underContractWhenEnrolling &&
    decide (player.gamesMissedLastSeasonForInjury < 25) &&
    !player.playedInNbaglOrOtherUsLeagueLastSeason

/-- Holds when a Team enrolls no more than four counted Veterans at once. -/
-- Art. XXIII §4(a)
def isSummerLeagueRosterAllowed (enrolled : List SummerLeaguePlayer) : Bool :=
  (enrolled.filter isCountedVeteran).length ≤ 4

end NbaCba.ArticleXXIII.OffSeasonEvents
