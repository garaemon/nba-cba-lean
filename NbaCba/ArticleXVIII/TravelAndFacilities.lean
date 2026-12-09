import NbaCba.Core

/-!
# Travel accommodations, locker rooms, and parking

Formalizes the numeric rules of Art. XVIII: the $5,000 fines, the head
coach's use of a first class seat, the hotel incidentals discipline, and the
Two-Way Player exemption.

See finding INT-5 in `docs/findings/options-and-integrity.md`.
-/

namespace NbaCba.ArticleXVIII.TravelAndFacilities

open NbaCba

/-- The Sections of Art. XVIII that bind a Team or player on a trip. -/
-- Art. XVIII §1-§5
inductive TravelSection where
  | hotelArrangements
  | firstClassTravel
  | lockerRooms
  | parking
  | hotelIncidentals
  deriving DecidableEq, Repr

/-- The kinds of trips §6 distinguishes. -/
-- Art. XVIII §6
inductive Trip where
  | withNbaTeam
  /-- A Two-Way Player traveling between his NBA Team and its NBAGL team. -/
  | twoWayBetweenNbaAndNbaglTeams
  deriving DecidableEq, Repr

/-- Returns whether a Section applies to a trip. -/
-- Art. XVIII §6
def appliesToTrip : TravelSection → Trip → Bool
  | .hotelArrangements, .twoWayBetweenNbaAndNbaglTeams => false
  | .firstClassTravel, .twoWayBetweenNbaAndNbaglTeams => false
  | .hotelIncidentals, .twoWayBetweenNbaAndNbaglTeams => false
  | _, _ => true

/-- The fine the NBA must impose for a willful violation of §1(a) or §2(a). -/
-- Art. XVIII §1(a), §2(b)
def willfulViolationFine : Dollars := ⟨5_000⟩

/-- Returns whether a trip of this many minutes needs first class travel when it is available. -/
-- Art. XVIII §2(a), "in excess of one (1) hour"
def needsFirstClass (tripMinutes : Nat) : Bool := decide (60 < tripMinutes)

/-- The readings of "when eight (8) or more first class seats are provided to players". -/
inductive SeatCountReading where
  /-- Count the first class seats bought for players before the coach takes one. -/
  | beforeSubstitution
  /-- Count the seats players still hold after the coach takes one. -/
  | afterSubstitution
  deriving DecidableEq, Repr

/-- Returns whether the head coach may fly first class in place of a player. -/
-- Art. XVIII §2(a), proviso
def mayHeadCoachTakePlayerSeat (reading : SeatCountReading) (seatsForPlayers : Nat) : Bool :=
  match reading with
  | .beforeSubstitution => decide (8 ≤ seatsForPlayers)
  | .afterSubstitution => decide (8 ≤ seatsForPlayers - 1)

/-- Returns the payment to the player the Players Association designates when the coach takes a seat. -/
-- Art. XVIII §2(a), last sentence
def computeDisplacedPlayerPayment (firstClassFare seatPurchasedForPlayer : Dollars) : Dollars :=
  firstClassFare - seatPurchasedForPlayer

/--
Finding INT-5: with eight first class seats for players, the head coach may
take one under the first reading but not under the second.
-/
theorem coachSeatDependsOnCountReading :
    mayHeadCoachTakePlayerSeat .beforeSubstitution 8 = true ∧
      mayHeadCoachTakePlayerSeat .afterSubstitution 8 = false := by
  decide

/-- The discipline for failing to pay hotel incidentals. -/
-- Art. XVIII §5
inductive IncidentalsDiscipline where
  | fineUpTo (maximum : Dollars)
  | reasonableDiscipline
  deriving DecidableEq, Repr

/-- Returns the discipline for the n-th occasion (counted from 1) in a Season. -/
-- Art. XVIII §5(i)-(ii)
def computeIncidentalsDiscipline (occasionInSeason : Nat) : IncidentalsDiscipline :=
  if occasionInSeason ≤ 2 then .fineUpTo ⟨100⟩ else .reasonableDiscipline

end NbaCba.ArticleXVIII.TravelAndFacilities
