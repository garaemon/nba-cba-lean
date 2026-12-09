import NbaCba.Core

/-!
# Days Off (Art. XX §9)

Formalizes the minimum number of Days Off in Art. XX §9(a), its proration for
a Player Contract entered into after the first day of the Regular Season
(§9(c)), and the rule for a player acquired by trade or waiver claim (§9(d)).

The proration rounds "up or down to the nearest whole Day Off" and states no
rule for an exact half; `HalfRounding` names the two choices.
-/

namespace NbaCba.ArticleXX.DaysOff

open NbaCba

/-- The minimum Days Off for a player under Contract for the whole Regular Season. -/
-- Art. XX §9(a)
def fullSeasonDaysOff : Nat := 18

/-- Contracts that cover fewer Regular Season days than this earn no Day Off. -/
-- Art. XX §9(c)(i)
def minimumCoveredDays : Nat := 25

/-- The length of one Regular Season in calendar days. -/
-- Art. XX §5(b), §9(c)
structure RegularSeasonLength where
  days : Nat
  positive : 0 < days
  deriving Repr

/-- How an exact half Day Off is rounded. -/
-- Art. XX §9(c)
inductive HalfRounding where
  | up
  | down
  deriving DecidableEq, Repr

/-- Whether a player's Contract is a Two-Way Contract, which earns no Days Off. -/
-- Art. XX §9(c)(i)
inductive DaysOffContractKind where
  | twoWay
  | other
  deriving DecidableEq, Repr

/-- Holds when 18 times the covered days is exactly half-way between two whole Days Off. -/
-- Art. XX §9(c)
def isExactHalf (season : RegularSeasonLength) (coveredDays : Nat) : Bool :=
  2 * (fullSeasonDaysOff * coveredDays % season.days) == season.days

/-- Returns 18 times covered days over season days, rounded to the nearest whole Day Off. -/
-- Art. XX §9(c)
def roundProratedDaysOff (rounding : HalfRounding) (season : RegularSeasonLength)
    (coveredDays : Nat) : Nat :=
  let scaled := fullSeasonDaysOff * coveredDays
  let quotient := scaled / season.days
  let twiceRemainder := 2 * (scaled % season.days)
  if season.days < twiceRemainder then quotient + 1
  else if twiceRemainder < season.days then quotient
  else match rounding with
    | .up => quotient + 1
    | .down => quotient

/--
Returns the minimum Days Off for a Contract that covers `coveredDays` days of
the Regular Season, counting the signing day.
-/
-- Art. XX §9(c), §9(c)(i)
def computeMinimumDaysOff (rounding : HalfRounding) (season : RegularSeasonLength)
    (kind : DaysOffContractKind) (coveredDays : Nat) : Nat :=
  match kind with
  | .twoWay => 0
  | .other =>
    if coveredDays < minimumCoveredDays then 0
    else roundProratedDaysOff rounding season coveredDays

/-- A 174-day Regular Season, the length §5(b) targets. -/
def season174 : RegularSeasonLength := ⟨174, by decide⟩

/-- A 176-day Regular Season, which "approximately one hundred seventy-four (174)" allows. -/
def season176 : RegularSeasonLength := ⟨176, by decide⟩

/-- In a season of exactly 174 days, no Contract lands on an exact half Day Off. -/
-- Art. XX §5(b), §9(c)
theorem exactHalf_unreachable_season174 :
    (List.range 175).all (fun coveredDays => !isExactHalf season174 coveredDays) = true := by
  decide

/-- In a 176-day season, a Contract covering 44 days earns 4.5 Days Off, and the text does not say 4 or 5. -/
-- Art. XX §5(b), §9(c)
theorem exactHalf_reachable_season176 :
    isExactHalf season176 44 = true ∧
    computeMinimumDaysOff .down season176 .other 44 = 4 ∧
    computeMinimumDaysOff .up season176 .other 44 = 5 := by
  decide

/-- A player's Regular Season with one mid-season trade or waiver claim. -/
-- Art. XX §9(d)
structure ReassignedSeason where
  season : RegularSeasonLength
  /-- Days from the trade or claim date through the last day, counting that date. -/
  daysWithAcquiringTeam : Nat
  /-- Days Off the assignor Team actually gave before the reassignment. -/
  daysOffFromAssignor : Nat
  deriving Repr

/-- Returns the Days Off the acquiring Team owes, as if the player signed a Rest-of-Season Contract. -/
-- Art. XX §9(d)
def computeAcquiringTeamDaysOff (rounding : HalfRounding) (record : ReassignedSeason) : Nat :=
  computeMinimumDaysOff rounding record.season .other record.daysWithAcquiringTeam

/--
Holds when both Teams meet §9: the assignor's §9(a) obligation is "deemed
satisfied" whatever it gave, so only the acquiring Team's share is checked.
-/
-- Art. XX §9(a), §9(d)
def isReassignedSeasonCompliant (rounding : HalfRounding) (record : ReassignedSeason)
    (daysOffFromAcquiringTeam : Nat) : Prop :=
  computeAcquiringTeamDaysOff rounding record ≤ daysOffFromAcquiringTeam

instance (rounding : HalfRounding) (record : ReassignedSeason) (daysOff : Nat) :
    Decidable (isReassignedSeasonCompliant rounding record daysOff) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- A player traded with 55 days left whose first Team had scheduled none of his Days Off yet. -/
def lateTradeWithoutEarlierDaysOff : ReassignedSeason := ⟨season174, 55, 0⟩

/--
The first Team may lawfully give no Days Off before a trade with 55 days
left, and the acquiring Team owes 6, so the player gets 6 of the 18 that an
untraded teammate gets.
-/
-- Art. XX §9(a), §9(d)
theorem tradedPlayer_canGetOneThirdOfDaysOff :
    isReassignedSeasonCompliant .down lateTradeWithoutEarlierDaysOff 6 ∧
    lateTradeWithoutEarlierDaysOff.daysOffFromAssignor + 6 < fullSeasonDaysOff := by
  decide

/-- Before 1:00 a.m., or before 2:00 a.m. when flying to a later time zone, a travel day can still be a Day Off. -/
-- Art. XX §9(b)(i)-(ii)
def computeLatestLandingHour (departureClockIsEarlierThanDestination : Bool) : Nat :=
  if departureClockIsEarlierThanDestination then 2 else 1

end NbaCba.ArticleXX.DaysOff
