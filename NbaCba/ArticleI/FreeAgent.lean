import NbaCba.Core

/-!
# Free Agent classifications (Art. I §1)

This module models the career of a Veteran Free Agent as a list of Seasons
with the team changes in each, and defines the Qualifying, Early Qualifying,
and Non-Qualifying Veteran Free Agent classifications as decidable
predicates over that history. It also models the Draft Rookie and
Non-Draft Rookie definitions.

Findings are recorded in `docs/findings/free-agency.md`.
-/

namespace NbaCba.ArticleI.FreeAgent

open NbaCba

-- Art. I §1(t), §1(yy)
/-- The means by which a player moved to a Team. -/
inductive TeamChangeMeans where
  | trade
  | waiverClaim
  | signing
  deriving DecidableEq, Repr

-- Art. I §1(ooo)
/-- Places a move inside a Season or in the offseason that precedes it.

A Season runs from the first day of training camp until right after the last
game of the NBA Finals, so an offseason move happens during no Season. -/
inductive ChangeTiming where
  | offseasonBefore
  | duringSeason
  deriving DecidableEq, Repr

/-- One move of a player to a Team. -/
structure TeamChange where
  timing : ChangeTiming
  means : TeamChangeMeans
  newTeam : TeamId
  deriving DecidableEq, Repr

-- Art. I §1(t), §1(yy): "played under one (1) or more Player Contracts
-- covering some or all of each of the ... preceding Seasons".
/-- One Season of a player's career, reduced to what the classification needs. -/
inductive SeasonRecord where
  /-- No Player Contract covered any part of the Season. -/
  | uncovered
  /-- A Player Contract covered the Season. The moves are in chronological
  order, and `offseasonBefore` moves come first. -/
  | covered (changes : List TeamChange)
  deriving DecidableEq, Repr

-- Art. I §1(hhhh)
/-- The career of a Veteran Free Agent up to the moment he became one.

The last Season is the last Season of the Player Contract (other than a
10-Day Contract) that he completed by rendering the playing services. -/
structure VeteranFreeAgentHistory where
  firstTeam : TeamId
  seasons : List SeasonRecord
  deriving DecidableEq, Repr

/-- Returns the moves recorded with a Season. -/
def listChanges : SeasonRecord → List TeamChange
  | .uncovered => []
  | .covered changes => changes

/-- Returns whether a Player Contract covered some or all of the Season. -/
def isCovered : SeasonRecord → Bool
  | .uncovered => false
  | .covered _ => true

/-- Returns the Team a player belongs to after the given moves. -/
def applyChanges (start : TeamId) (changes : List TeamChange) : TeamId :=
  changes.foldl (fun _ change => change.newTeam) start

-- Art. I §1(ww)
/-- Returns the Prior Team: the Team the player was last under Contract with.

(ww) refers back to the classifications that themselves use the Prior Team.
This function breaks the cycle by taking the last Team before the player
became a Veteran Free Agent. -/
def computePriorTeam (history : VeteranFreeAgentHistory) : TeamId :=
  applyChanges history.firstTeam (history.seasons.flatMap listChanges)

/-- The Seasons that a look-back period of fixed length covers. -/
structure LookBackPeriod where
  /-- The Team at the first day of the first Season of the period. -/
  startTeam : TeamId
  /-- The Seasons of the period, oldest first. -/
  seasons : List SeasonRecord
  deriving Repr

/-- Returns the last `seasonCount` Seasons of a career, or `none` when the
career is shorter. -/
def extractLookBackPeriod (seasonCount : Nat) (history : VeteranFreeAgentHistory) :
    Option LookBackPeriod :=
  let careerLength := history.seasons.length
  if careerLength < seasonCount then none else
  let earlierSeasons := history.seasons.take (careerLength - seasonCount)
  let periodSeasons := history.seasons.drop (careerLength - seasonCount)
  let teamBeforePeriod :=
    applyChanges history.firstTeam (earlierSeasons.flatMap listChanges)
  match periodSeasons with
  | [] => none
  | firstSeason :: _ =>
    let offseasonMoves :=
      (listChanges firstSeason).filter (·.timing == .offseasonBefore)
    some ⟨applyChanges teamBeforePeriod offseasonMoves, periodSeasons⟩

/-- A move inside a look-back period, with the Team the player left. -/
structure PeriodChange where
  previousTeam : TeamId
  change : TeamChange
  /-- Holds when the move happened during the first Season of the period. -/
  inFirstSeason : Bool
  deriving Repr

/-- Pairs each move with the Team the player left by it. -/
def annotateChanges (start : TeamId) (inFirstSeason : Bool) :
    List TeamChange → List PeriodChange
  | [] => []
  | change :: rest =>
    ⟨start, change, inFirstSeason⟩ :: annotateChanges change.newTeam inFirstSeason rest

/-- Returns every move inside the period, in order.

The offseason before the first Season lies outside the period, while the
offseasons between Seasons of the period lie inside it. -/
def collectPeriodChanges (period : LookBackPeriod) : List PeriodChange :=
  match period.seasons with
  | [] => []
  | firstSeason :: laterSeasons =>
    let firstSeasonMoves :=
      (listChanges firstSeason).filter (·.timing == .duringSeason)
    let laterMoves := laterSeasons.flatMap listChanges
    annotateChanges period.startTeam true firstSeasonMoves
      ++ annotateChanges (applyChanges period.startTeam firstSeasonMoves) false laterMoves

/-- Returns whether the move put the player on a different Team.

Being waived and re-signed by the same Team is not a change of Teams. -/
def isRealTeamChange (move : PeriodChange) : Bool :=
  !decide (move.change.newTeam = move.previousTeam)

/-- When a waiver claim keeps a player's qualifying status. -/
inductive WaiverTiming where
  | anySeason
  | firstSeasonOnly
  deriving DecidableEq, Repr

/-- The parameters that distinguish §1(t) from §1(yy). -/
structure QualificationRule where
  seasonCount : Nat
  waiverTiming : WaiverTiming
  deriving Repr

-- Art. I §1(yy): "three (3) preceding Seasons", waiver "during the first of
-- the three (3) Seasons".
/-- The rule for a Qualifying Veteran Free Agent. -/
def qualifyingRule : QualificationRule := ⟨3, .firstSeasonOnly⟩

-- Art. I §1(t): "two (2) preceding Seasons", waiver with no time limit.
/-- The rule for an Early Qualifying Veteran Free Agent. -/
def earlyQualifyingRule : QualificationRule := ⟨2, .anySeason⟩

-- Art. I §1(t)(i)-(iii), §1(yy)(i)-(iii)
/-- Returns whether a change of Teams is one of the permitted means. -/
def isPermittedChange (rule : QualificationRule) (priorTeam : TeamId)
    (move : PeriodChange) : Bool :=
  match move.change.means with
  | .trade => true
  | .waiverClaim =>
    match rule.waiverTiming with
    | .anySeason => true
    | .firstSeasonOnly => move.inFirstSeason
  | .signing => move.inFirstSeason && decide (move.change.newTeam = priorTeam)

-- Art. I §1(t), §1(yy)
/-- Returns whether the career meets a qualification rule for the given
Prior Team. -/
def meetsQualificationRule (rule : QualificationRule) (priorTeam : TeamId)
    (history : VeteranFreeAgentHistory) : Bool :=
  match extractLookBackPeriod rule.seasonCount history with
  | none => false
  | some period =>
    let teamChanges := (collectPeriodChanges period).filter isRealTeamChange
    let coversEverySeason := period.seasons.all isCovered
    let playedOnlyForPriorTeam :=
      decide (period.startTeam = priorTeam) && teamChanges.isEmpty
    let changedOnlyByPermittedMeans :=
      teamChanges.all (isPermittedChange rule priorTeam)
    coversEverySeason && (playedOnlyForPriorTeam || changedOnlyByPermittedMeans)

-- Art. I §1(yy)
/-- Returns whether the player is a Qualifying Veteran Free Agent. -/
def isQualifyingVeteranFreeAgent (history : VeteranFreeAgentHistory) : Bool :=
  meetsQualificationRule qualifyingRule (computePriorTeam history) history

-- Art. I §1(t)
/-- Returns whether the player is an Early Qualifying Veteran Free Agent. -/
def isEarlyQualifyingVeteranFreeAgent (history : VeteranFreeAgentHistory) : Bool :=
  meetsQualificationRule earlyQualifyingRule (computePriorTeam history) history

-- Art. I §1(rr)
/-- Returns whether the player is a Non-Qualifying Veteran Free Agent. -/
def isNonQualifyingVeteranFreeAgent (history : VeteranFreeAgentHistory) : Bool :=
  !isQualifyingVeteranFreeAgent history && !isEarlyQualifyingVeteranFreeAgent history

/-- The three Veteran Free Agent classifications of Art. I §1. -/
inductive VeteranFreeAgentClass where
  | qualifying
  | earlyQualifying
  | nonQualifying
  deriving DecidableEq, Repr

/-- Returns every classification whose definition the player meets, read
literally. A partition would always return exactly one element. -/
def listMatchingClasses (history : VeteranFreeAgentHistory) :
    List VeteranFreeAgentClass :=
  (if isQualifyingVeteranFreeAgent history then [.qualifying] else [])
    ++ (if isEarlyQualifyingVeteranFreeAgent history then [.earlyQualifying] else [])
    ++ (if isNonQualifyingVeteranFreeAgent history then [.nonQualifying] else [])

/-! ## Sample Teams and careers -/

/-- A sample Team. -/
def teamA : TeamId := ⟨1⟩

/-- A second sample Team. -/
def teamB : TeamId := ⟨2⟩

/-- Builds a three-Season career with Team A that has one move in one Season. -/
def buildThreeSeasonCareer (moveSeason : Nat) (move : TeamChange) :
    VeteranFreeAgentHistory :=
  ⟨teamA, (List.range 3).map fun index =>
    if index = moveSeason then .covered [move] else .covered []⟩

/-- Three full Seasons with Team A and no moves. -/
def careerWithOneTeam : VeteranFreeAgentHistory :=
  ⟨teamA, [.covered [], .covered [], .covered []]⟩

/-- Team B claims the player off waivers during the final Season. -/
def careerWithFinalSeasonWaiverClaim : VeteranFreeAgentHistory :=
  buildThreeSeasonCareer 2 ⟨.duringSeason, .waiverClaim, teamB⟩

/-- Team A waives the player during the final Season, and Team B signs him
after he clears waivers. -/
def careerWithFinalSeasonSigning : VeteranFreeAgentHistory :=
  buildThreeSeasonCareer 2 ⟨.duringSeason, .signing, teamB⟩

/-- Team B claims the player off waivers during the second of three Seasons. -/
def careerWithSecondSeasonWaiverClaim : VeteranFreeAgentHistory :=
  buildThreeSeasonCareer 1 ⟨.duringSeason, .waiverClaim, teamB⟩

/-- Team B signs the player during the second of three Seasons. -/
def careerWithSecondSeasonSigning : VeteranFreeAgentHistory :=
  buildThreeSeasonCareer 1 ⟨.duringSeason, .signing, teamB⟩

/-- Team B claims the player off waivers during the NBA Finals of the first
of three Seasons. -/
def careerWithFirstSeasonWaiverClaim : VeteranFreeAgentHistory :=
  buildThreeSeasonCareer 0 ⟨.duringSeason, .waiverClaim, teamB⟩

/-- Team B claims the player off waivers in the offseason right after the
first of three Seasons. -/
def careerWithOffseasonWaiverClaim : VeteranFreeAgentHistory :=
  buildThreeSeasonCareer 1 ⟨.offseasonBefore, .waiverClaim, teamB⟩

/-! ## Findings -/

/-- The classifications are exhaustive: every Veteran Free Agent meets at
least one definition, because §1(rr) is defined as the complement. -/
theorem classes_are_exhaustive (history : VeteranFreeAgentHistory) :
    listMatchingClasses history ≠ [] := by
  unfold listMatchingClasses isNonQualifyingVeteranFreeAgent
  cases isQualifyingVeteranFreeAgent history <;>
    cases isEarlyQualifyingVeteranFreeAgent history <;> simp

/-- The classifications are not mutually exclusive: a player with three
Seasons on one Team is both a Qualifying and an Early Qualifying Veteran Free
Agent. -/
theorem qualifying_and_early_qualifying_overlap :
    listMatchingClasses careerWithOneTeam = [.qualifying, .earlyQualifying] := by
  decide

/-- Every move that a sample career can contain: each timing, means, and
Team. -/
def listSampleMoves : List TeamChange :=
  [ChangeTiming.offseasonBefore, .duringSeason].flatMap fun timing =>
    [TeamChangeMeans.trade, .waiverClaim, .signing].flatMap fun means =>
      [teamA, teamB].map fun team => ⟨timing, means, team⟩

/-- Every Season with at most one move. -/
def listSampleSeasons : List SeasonRecord :=
  .uncovered :: .covered [] :: listSampleMoves.map fun move => .covered [move]

/-- Every three-Season career that starts with Team A and has at most one
move per Season (3,375 careers). -/
def listSampleCareers : List VeteranFreeAgentHistory :=
  listSampleSeasons.flatMap fun first => listSampleSeasons.flatMap fun second =>
    listSampleSeasons.map fun third => ⟨teamA, [first, second, third]⟩

/-- Every Qualifying Veteran Free Agent among the sample careers is also an
Early Qualifying Veteran Free Agent, so the overlap is systematic rather than
an edge case. -/
theorem qualifying_implies_early_qualifying_on_sample_careers :
    listSampleCareers.all (fun history =>
      !isQualifyingVeteranFreeAgent history
        || isEarlyQualifyingVeteranFreeAgent history) = true := by
  decide +kernel

-- Art. VII §4(d)(1)(i), §4(d)(2), §4(d)(3)
/-- Returns the Free Agent Amount percentages of prior Salary that apply to
the player, one for each classification he meets. §4(d)(1)(ii), (4), and
(5) are not modeled. -/
def listFreeAgentAmountPercents (history : VeteranFreeAgentHistory)
    (priorSalaryAtLeastEstimatedAverage : Bool) : List Nat :=
  (listMatchingClasses history).map fun
    | .qualifying => if priorSalaryAtLeastEstimatedAverage then 150 else 190
    | .earlyQualifying => 130
    | .nonQualifying => 120

/-- Art. VII §4(d) says a Veteran Free Agent is included at "one of" the Free
Agent Amounts, but the overlap makes both 150% and 130% apply. -/
theorem free_agent_amount_is_not_unique :
    listFreeAgentAmountPercents careerWithOneTeam true = [150, 130] := by
  decide

/-- A waiver claim in the final Season keeps Early Qualifying status but not
Qualifying status. -/
theorem final_season_waiver_claim_is_early_qualifying_only :
    listMatchingClasses careerWithFinalSeasonWaiverClaim = [.earlyQualifying] := by
  decide

/-- A signing in the final Season makes the player Non-Qualifying, although
the tenure with the Prior Team equals that after a final-Season waiver
claim. §1(yy) treats both means alike, but §1(t) does not. -/
theorem final_season_signing_is_non_qualifying :
    listMatchingClasses careerWithFinalSeasonSigning = [.nonQualifying] := by
  decide

/-- §1(t) and §1(yy) disagree on whether a waiver claim must happen in the
first Season of the period: the same history is a permitted waiver claim
under §1(t) but not under §1(yy), while a signing at the same time is
rejected by both. -/
theorem waiver_and_signing_diverge_only_under_early_qualifying :
    isEarlyQualifyingVeteranFreeAgent careerWithFinalSeasonWaiverClaim
        ≠ isEarlyQualifyingVeteranFreeAgent careerWithFinalSeasonSigning
      ∧ isQualifyingVeteranFreeAgent careerWithFinalSeasonWaiverClaim
        = isQualifyingVeteranFreeAgent careerWithFinalSeasonSigning := by
  decide

/-- A waiver claim and a signing in the second of three Seasons both give
Early Qualifying status only; the asymmetry above shows only in the last
Season. -/
theorem second_season_moves_are_early_qualifying_only :
    listMatchingClasses careerWithSecondSeasonWaiverClaim = [.earlyQualifying]
      ∧ listMatchingClasses careerWithSecondSeasonSigning = [.earlyQualifying] := by
  decide

/-- A waiver claim during the NBA Finals of the first Season keeps Qualifying
status, but the same claim a few days later in the offseason loses it,
because the offseason is part of no Season. -/
theorem offseason_waiver_claim_loses_qualifying_status :
    isQualifyingVeteranFreeAgent careerWithFirstSeasonWaiverClaim = true
      ∧ isQualifyingVeteranFreeAgent careerWithOffseasonWaiverClaim = false := by
  decide

/-- The classifications change if the Prior Team is read as any Team other
than the last one, so §1(ww) must be read non-circularly. -/
theorem classification_depends_on_prior_team_reading :
    meetsQualificationRule earlyQualifyingRule teamB careerWithSecondSeasonSigning = true
      ∧ meetsQualificationRule earlyQualifyingRule teamA careerWithSecondSeasonSigning
        = false := by
  decide

/-! ## Renunciation (Art. VII §4(g)(1)) -/

/-- An arbitrary assignment of the four statuses to one player, used to test
whether any assignment satisfies all the rules at once. -/
structure ClassificationStatus where
  isVeteranFreeAgent : Bool
  isQualifying : Bool
  isEarlyQualifying : Bool
  isNonQualifying : Bool
  deriving DecidableEq, Repr

-- Art. I §1(rr)
/-- Holds when the status follows the complement definition of §1(rr). -/
def obeysNonQualifyingDefinition (status : ClassificationStatus) : Prop :=
  status.isNonQualifying
    = (status.isVeteranFreeAgent && !status.isQualifying && !status.isEarlyQualifying)

-- Art. VII §4(g)(1): "the player will no longer qualify as a Qualifying
-- Veteran Free Agent, Early Qualifying Veteran Free Agent, or Non-Qualifying
-- Veteran Free Agent".
/-- Holds when a renounced player has none of the three classifications. -/
def obeysRenunciationRule (status : ClassificationStatus) : Prop :=
  status.isQualifying = false ∧ status.isEarlyQualifying = false
    ∧ status.isNonQualifying = false

/-- A renounced player stays a Veteran Free Agent under §1(hhhh), since that
definition depends only on completing his Contract. No status then satisfies
both §1(rr) and Art. VII §4(g)(1). -/
theorem renounced_veteran_free_agent_has_no_consistent_status
    (status : ClassificationStatus) (stillVeteranFreeAgent : status.isVeteranFreeAgent = true) :
    ¬ (obeysNonQualifyingDefinition status ∧ obeysRenunciationRule status) := by
  cases status with
  | mk vfa q eq nq =>
    simp only at stillVeteranFreeAgent
    subst stillVeteranFreeAgent
    unfold obeysNonQualifyingDefinition obeysRenunciationRule
    cases q <;> cases eq <;> cases nq <;> simp

/-! ## Rookies (Art. I §1(fff), §1(ggg)) -/

/-- What happened to a player in one NBA Draft for which he was eligible. -/
inductive DraftOutcome where
  | selected
  | notSelected
  /-- An Early Entry player withdrew under Art. X §8(c). -/
  | withdrew
  deriving DecidableEq, Repr

/-- The Drafts for which a Rookie was eligible, oldest first. -/
structure RookieDraftRecord where
  eligibleDrafts : List DraftOutcome
  deriving DecidableEq, Repr

-- Art. I §1(fff)(i)
/-- Returns whether the Rookie is a Draft Rookie. -/
def isDraftRookie (record : RookieDraftRecord) : Bool :=
  record.eligibleDrafts.contains .selected

-- Art. I §1(fff)(ii)
/-- Returns whether the Rookie is a Non-Draft Rookie. -/
def isNonDraftRookie (record : RookieDraftRecord) : Bool :=
  match record.eligibleDrafts.head? with
  | some .selected => false
  | some _ => true
  | none => false

-- Art. I §1(ggg)(ii)
/-- Returns whether the Rookie is a Rookie Free Agent by being a Non-Draft
Rookie. Clause (i) needs Art. VIII and X, so this module omits it. -/
def isRookieFreeAgentAsNonDraftRookie (record : RookieDraftRecord) : Bool :=
  isNonDraftRookie record

/-- An Early Entry player who withdrew from his first eligible Draft. -/
def earlyEntryWithdrawal : RookieDraftRecord := ⟨[.withdrew]⟩

/-- An Early Entry player who withdrew once and was selected the next year. -/
def earlyEntryWithdrawalThenSelected : RookieDraftRecord := ⟨[.withdrew, .selected]⟩

/-- A player who withdraws from his first eligible Draft becomes a Non-Draft
Rookie and so a Rookie Free Agent, even if he returns to college. -/
theorem early_entry_withdrawal_makes_rookie_free_agent :
    isRookieFreeAgentAsNonDraftRookie earlyEntryWithdrawal = true := by
  decide

/-- The same player, selected in a later Draft, is both a Draft Rookie and a
Non-Draft Rookie. -/
theorem draft_and_non_draft_rookie_overlap :
    isDraftRookie earlyEntryWithdrawalThenSelected = true
      ∧ isNonDraftRookie earlyEntryWithdrawalThenSelected = true := by
  decide

end NbaCba.ArticleI.FreeAgent
