import NbaCba.Core

/-!
# NBAGL Work Assignments and Two-Way suspensions

Formalizes the following rules:

- Art. XLI §1(a): which players an NBA Team may assign to an NBAGL team.
- Art. XLI §2(a): the 48-hour reporting window.
- Art. XLI §4(e)(v): where a suspended Two-Way Player must be listed.

It then checks §4(e)(v) against the Two-Way Active List limits of
Art. II §11(b)(ii)-(iii). Those limits are defined here, because no shared
module defines them yet.

See `docs/findings/term-expansion-and-g-league.md`.
-/

namespace NbaCba.ArticleXLI.WorkAssignments

open NbaCba

/-! ## §1(a): who may be assigned -/

/-- The NBA roster list a player is on. -/
-- Art. XXIX §§1-3
inductive RosterList where
  | active
  | inactive
  | twoWay
  deriving DecidableEq, Repr

/-- The written consents to an NBAGL Work Assignment that exist. -/
-- Art. XLI §1(a)(ii)
inductive AssignmentConsent where
  | none
  | playerOnly
  | playersAssociationOnly
  | playerAndPlayersAssociation
  deriving DecidableEq, Repr

/-- A player at the moment an NBA Team proposes an NBAGL Work Assignment. -/
structure AssignmentCandidate where
  contractKind : ContractKind
  rosterList : RosterList
  yearsOfService : YearsOfService
  consent : AssignmentConsent
  deriving Repr

/-- Holds when the Team may give the player an NBAGL Work Assignment. -/
-- Art. XLI §1(a)
def mayAssignToNbagl (candidate : AssignmentCandidate) : Bool :=
  candidate.contractKind != .twoWay
    && (candidate.rosterList == .active || candidate.rosterList == .inactive)
    && (candidate.yearsOfService.count ≤ 2
      || candidate.consent == .playerAndPlayersAssociation)

/-- A player with three Years of Service needs both his and the Players Association's consent. -/
theorem threeYearPlayer_needsBothConsents :
    mayAssignToNbagl ⟨.standard, .active, ⟨3⟩, .playerOnly⟩ = false ∧
    mayAssignToNbagl ⟨.standard, .active, ⟨3⟩, .playerAndPlayersAssociation⟩ = true := by
  decide

/-- The reporting window after written notice of an assignment or recall, in hours. -/
-- Art. XLI §2(a)
def reportingWindowHours : Nat := 48

/-! ## Art. II §11(b): Two-Way Active List limits -/

/-- Returns the Active List game limit for a Two-Way Player signed with the given days left. -/
-- Art. II §11(b)(ii): 50 games, prorated, rounded to nearest (ties up), never below 1.
def computeTwoWayActiveListLimit (daysRemaining seasonDays : Nat) : Nat :=
  if daysRemaining ≥ seasonDays then 50
  else Nat.max 1 ((50 * daysRemaining * 2 + seasonDays) / (2 * seasonDays))

/-- The Team-wide limit on Under-Fifteen Games with a Two-Way Player on the Active List. -/
-- Art. II §11(b)(iii)
def underFifteenGameLimit : Nat := 90

/-! ## §4(e)(v): suspended Two-Way Players -/

/-- The body that suspends a Two-Way Player. -/
-- Art. XLI §4(e)(v)
inductive Suspender where
  | team
  | nbaglTeam
  | nba
  | nbagl
  deriving DecidableEq, Repr

/-- A suspension of a Two-Way Player. -/
structure TwoWaySuspension where
  suspender : Suspender
  games : Nat
  /-- The player was on the Active List when the conduct occurred. -/
  wasOnActiveListAtConduct : Bool
  deriving Repr

/--
Returns the number of suspension games that the player must spend on the
Active List: the full term, but at most five games, when the NBA suspends a
player who was on the Active List.
-/
-- Art. XLI §4(e)(v)
def countRequiredActiveListGames (suspension : TwoWaySuspension) : Nat :=
  if suspension.suspender = .nba ∧ suspension.wasOnActiveListAtConduct then
    Nat.min suspension.games 5
  else 0

/--
Holds when a Team can obey both §4(e)(v) and the 50-game limit of
Art. II §11(b)(ii) while keeping the player under his Two-Way Contract.
-/
def suspensionFitsGameLimit (gamesAlreadyActive limit : Nat) (suspension : TwoWaySuspension) :
    Prop :=
  gamesAlreadyActive + countRequiredActiveListGames suspension ≤ limit

instance (gamesAlreadyActive limit : Nat) (suspension : TwoWaySuspension) :
    Decidable (suspensionFitsGameLimit gamesAlreadyActive limit suspension) :=
  inferInstanceAs (Decidable (_ ≤ _))

/--
A Two-Way Player plays his 50th Active List game, and the NBA suspends him
two games for conduct in that game. §4(e)(v) keeps him on the Active List for
two more games, and Art. II §11(b)(ii) forbids any game past the 50th.
-/
theorem fiftiethGameSuspension_breaksGameLimit :
    ¬ suspensionFitsGameLimit 50 (computeTwoWayActiveListLimit 174 174) ⟨.nba, 2, true⟩ := by
  decide

/-- A player signed with 4 days left gets the floor of one game, so any NBA suspension conflicts. -/
theorem lateSigning_anySuspensionBreaksLimit :
    computeTwoWayActiveListLimit 4 174 = 1 ∧
    ¬ suspensionFitsGameLimit 1 (computeTwoWayActiveListLimit 4 174) ⟨.nba, 1, true⟩ := by
  decide

/--
The same conflict arises with the Team-wide limit of 90 Under-Fifteen Games:
a Team at the limit cannot keep the suspended player on the Active List for
another Under-Fifteen Game.
-/
theorem underFifteenLimit_breaksToo :
    ¬ suspensionFitsGameLimit 90 underFifteenGameLimit ⟨.nba, 1, true⟩ := by
  decide

/-- A Team suspension never forces Active List games, so it never conflicts. -/
theorem teamSuspension_alwaysFits (gamesAlreadyActive games : Nat) (conduct : Bool)
    (atOrBelowLimit : gamesAlreadyActive ≤ 50) :
    suspensionFitsGameLimit gamesAlreadyActive 50 ⟨.team, games, conduct⟩ := by
  simp [suspensionFitsGameLimit, countRequiredActiveListGames]
  omega

end NbaCba.ArticleXLI.WorkAssignments
