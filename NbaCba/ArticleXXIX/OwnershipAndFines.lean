import NbaCba.Core

/-!
# Tickets, ownership limits, Team Fines, and pro days (Art. XXIX §9, §12, §13, §19, §21)

This module models the numeric limits of Art. XXIX that are decidable:

- complimentary ticket limits (§9(a), §9(b));
- the player ownership limits of §12(a) and §12(b)(i);
- the Independent WNBA Team limits of §13(a)(i)-(iii) and the
  cross-reference in §13(a)(viii);
- the Team Fine remittance of §19;
- the pro day series limits of §21(a)(ii).

Ownership shares are exact fractions in basis points (1% = 100).

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXIX.OwnershipAndFines

open NbaCba

/-! ## Complimentary tickets (§9) -/

-- Art. XXIX §9(a): "up to four (4) tickets per home game and up to two (2)
-- tickets per road game".
/-- Holds when a per-player complimentary ticket count is allowed. -/
def isAllowedComplimentaryCount (isHomeGame : Bool) (tickets : Nat) : Bool :=
  if isHomeGame then decide (tickets ≤ 4) else decide (tickets ≤ 2)

-- Art. XXIX §9(b): every traveling player gets "the same number of tickets
-- (i.e., either zero (0), one (1), or two (2))".
/-- Holds when road-game complimentary tickets are allowed for all travelers. -/
def isAllowedRoadAllocation (ticketsPerTraveler : List Nat) : Bool :=
  match ticketsPerTraveler with
  | [] => true
  | first :: rest => isAllowedComplimentaryCount false first && rest.all (· == first)

/-! ## Ownership limits (§12, §13) -/

/-- An ownership share in basis points (10,000 = 100%). -/
structure BasisPoints where
  value : Nat
  deriving DecidableEq, Repr

-- Art. XXIX §12(a): "publicly-traded securities constituting less than one
-- percent (1%) of the ownership interests".
/-- Holds when a player's public holding in a Team's owner is allowed. -/
def isAllowedPublicHolding (share : BasisPoints) : Bool := decide (share.value < 100)

-- Art. XXIX §12(b)(i): an investment "may not, at any time, exceed five
-- percent (5%) of the aggregate committed capital".
/-- Holds when a Players Association fund investment is within the cap. -/
def isAllowedFundInvestment (share : BasisPoints) : Bool := decide (share.value ≤ 500)

/-- A player's holding in an Independent WNBA Team. -/
structure WnbaHolding where
  teamIndex : Nat
  share : BasisPoints
  deriving DecidableEq, Repr

-- Art. XXIX §13(a)(i)-(iii): at most 4% per player, 8% for all NBA players
-- together in one team, and one Independent WNBA Team per player.
/-- Holds when the holdings of all NBA players meet §13(a)(i)-(iii). -/
def meetsWnbaLimits (holdingsByPlayer : List (List WnbaHolding)) : Bool :=
  let allHoldings := holdingsByPlayer.flatten
  let perPlayer := holdingsByPlayer.all fun holdings =>
    decide (holdings.length ≤ 1) && holdings.all fun holding => decide (holding.share.value ≤ 400)
  let perTeam := allHoldings.all fun holding =>
    let teamTotal : Nat := (allHoldings.filter (·.teamIndex == holding.teamIndex)).foldl
      (fun (total : Nat) (other : WnbaHolding) => total + other.share.value) 0
    decide (teamTotal ≤ 800)
  perPlayer && perTeam

/-- Two players at the 4% cap fill the 8% aggregate cap; a third cannot join. -/
theorem thirdPlayerBreaksAggregateCap :
    meetsWnbaLimits [[⟨0, ⟨400⟩⟩], [⟨0, ⟨400⟩⟩]] = true ∧
    meetsWnbaLimits [[⟨0, ⟨400⟩⟩], [⟨0, ⟨400⟩⟩], [⟨0, ⟨1⟩⟩]] = false := by
  decide

/-- How a subparagraph label is written. -/
inductive LabelStyle where
  | lowerRoman
  | arabic
  deriving DecidableEq, Repr

-- Art. XXIX §13(a) labels its conditions (i) through (viii).
/-- The label style that §13(a) uses for its subparagraphs. -/
def section13aLabelStyle : LabelStyle := .lowerRoman

/-- The subject of each §13(a) subparagraph, numbered 1 to 8 for (i)-(viii). -/
inductive Section13aTopic where
  | perPlayerCap
  | aggregateCap
  | oneTeamOnly
  | wnbaRules
  | noGovernanceRights
  | limitedInformation
  | divestment
  | saleToTeamOwner
  deriving DecidableEq, Repr

/-- Returns the subject of §13(a)(i)-(viii) by position. -/
def describeSection13a : Nat → Option Section13aTopic
  | 1 => some .perPlayerCap
  | 2 => some .aggregateCap
  | 3 => some .oneTeamOnly
  | 4 => some .wnbaRules
  | 5 => some .noGovernanceRights
  | 6 => some .limitedInformation
  | 7 => some .divestment
  | 8 => some .saleToTeamOwner
  | _ => none

-- Art. XXIX §13(a)(viii): "such proposed transaction will not be in
-- compliance with Section 13(a)(1) above".
/-- The label style of the §13(a)(viii) citation. -/
def citationLabelStyle : LabelStyle := .arabic

/-- "Section 13(a)(1)" uses a label style §13(a) does not have. Read as
§13(a)(i), it names the 4% per-player cap, which a sale of a minority stake to
a Team Owner does not touch. -/
theorem section13aViii_citesMissingSubparagraph :
    citationLabelStyle ≠ section13aLabelStyle ∧
    describeSection13a 1 = some .perPlayerCap := by
  decide

/-! ## Team Fine remittance (§19) -/

/-- The cap that §19 places on a remittance. -/
inductive PlayerFineCap where
  /-- The CBA or league rules set a maximum fine for a player. -/
  | maximumPlayerFine (amount : Dollars)
  /-- No maximum fine is specified for a player. -/
  | noMaximum
  deriving DecidableEq, Repr

-- Art. XXIX §19: 50% of the amount collected, capped at 50% of the maximum
-- player fine for the conduct, or at $50,000 when no maximum is specified.
/-- Returns the amount the NBA remits to the NBPA-Selected Charitable Organization. -/
def computeTeamFineRemittance (collected : Dollars) (cap : PlayerFineCap) : Dollars :=
  let half := Ratio.applyFloor (Ratio.percent 50) collected
  match cap with
  | .maximumPlayerFine amount => Dollars.min half (Ratio.applyFloor (Ratio.percent 50) amount)
  | .noMaximum => Dollars.min half 50000

/-- A $250,000 tampering fine with no player maximum yields $50,000. -/
theorem tamperingFine_remitsFiftyThousand :
    computeTeamFineRemittance 250000 .noMaximum = 50000 := by
  decide

/-- A player maximum of $50,000 caps the remittance at $25,000, half of the
no-maximum cap. -/
theorem playerMaximum_canLowerRemittance :
    computeTeamFineRemittance 250000 (.maximumPlayerFine 50000) = 25000 := by
  decide

/-! ## Pro days (§21) -/

/-- Where a pro day series takes place. -/
inductive ProDayLocation where
  | california
  | easternTimeZone
  | elsewhere
  deriving DecidableEq, Repr

/-- A Players Association-facilitated pro day series. -/
structure ProDaySeries where
  location : ProDayLocation
  durationDays : Nat
  /-- Whether the NBA and Players Association discussed a three-day series. -/
  threeDayExtensionDiscussed : Bool
  deriving DecidableEq, Repr

-- Art. XXIX §21(a)(ii): at most two series per Salary Cap Year, one in
-- California and the other in the eastern time zone, each at most two days
-- (three days after discussion when two is impracticable).
/-- Holds when one Salary Cap Year's series meet §21(a)(ii). -/
def meetsProDayLimits (series : List ProDaySeries) : Bool :=
  let durationOk := series.all fun one =>
    decide (one.durationDays ≤ 2) || (one.threeDayExtensionDiscussed && decide (one.durationDays ≤ 3))
  let locationOk := match series with
    | [] => true
    | [one] => one.location != .elsewhere
    | [first, second] =>
      (first.location == .california && second.location == .easternTimeZone) ||
        (first.location == .easternTimeZone && second.location == .california)
    | _ => false
  durationOk && locationOk

end NbaCba.ArticleXXIX.OwnershipAndFines
