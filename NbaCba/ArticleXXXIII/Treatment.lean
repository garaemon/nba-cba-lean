import NbaCba.ArticleXXXIII.Consequences

/-!
# Treatment programs and noncompliance (Art. XXXIII §7, §8, §9(a), §10(b), §11)

This module models:

- the Stage in which a player enters the Drugs of Abuse Program (§6(b)(i),
  §7(a), §7(b)(ii), §11, §16(c)) and the noncompliance rule that depends on
  it (§11(a)(ii)),
- the protection for a player who Comes Forward Voluntarily (§7(a)(iv)),
- the fines for failing to start a prescribed program (§8(a)(iii),
  §9(a)(ii), §10(b)(ii)), and
- the noncompliance ladders of §11(b)(ii), §11(c)(ii), and §11(d)(ii).

Findings are recorded in `docs/findings/anti-drug-program.md`.
-/

namespace NbaCba.ArticleXXXIII.Treatment

open NbaCba
open NbaCba.ArticleXXXIII.Consequences

/-! ## Stages of the Drugs of Abuse Program -/

-- Art. XXXIII §7(b), §7(c)
/-- A Stage of the Drugs of Abuse Program. -/
inductive Stage where
  | stage1
  | stage2
  deriving DecidableEq, Repr

/-- A route by which a player enters the Drugs of Abuse Program. -/
inductive EntryRoute where
  /-- §7(a)(ii): Coming Forward Voluntarily for the first time. -/
  | voluntaryFirstTime
  /-- §7(a)(iii): Coming Forward Voluntarily after completing Stage 1. -/
  | voluntaryAfterStage1
  /-- §6(b)(i): a First-Year Player's random positive. -/
  | firstYearRandomPositive
  /-- §11(b)(iii), §11(d)(iii): a Drug of Abuse found in another program. -/
  | otherProgramPositive
  /-- §16(c): advancing two Stages without an earlier Stage 1. -/
  | advanceTwoStages
  /-- §9(b)(A), §9(b)(B): a Benzodiazepine violation. -/
  | benzodiazepineViolation
  deriving DecidableEq, Repr

-- Art. XXXIII §6(b)(i), §7(a)(ii), §7(a)(iii), §11(b)(iii), §11(d)(iii),
-- §16(c). §9(b) says only "required to enter [...] the Drugs of Abuse
-- Program if the positive test [...] is for a Benzodiazepine".
/-- Returns the Stage that a route enters, or `none` when the text names none. -/
def determineEntryStage : EntryRoute → Option Stage
  | .voluntaryFirstTime => some .stage1
  | .voluntaryAfterStage1 => some .stage2
  | .firstYearRandomPositive => some .stage1
  | .otherProgramPositive => some .stage1
  | .advanceTwoStages => some .stage2
  | .benzodiazepineViolation => none

-- Art. XXXIII §11(a)(ii)(1), §11(a)(ii)(2)
/-- A penalty for mindful disregard or an unexpected positive in the Drugs of
Abuse Program. -/
inductive DrugsOfAbuseNoncompliancePenalty where
  | advanceToStage2AndSuspend
  | dismissal
  deriving DecidableEq, Repr

-- Art. XXXIII §11(a)(ii): "any player who [...] after entering Stage 1 or
-- Stage 2 of the Drugs of Abuse Program, fails to comply".
/-- Returns the §11(a)(ii) penalty for a player in a Stage, or `none` when the
player is in no Stage. -/
def determineDrugsOfAbuseNoncompliance :
    Option Stage → Option DrugsOfAbuseNoncompliancePenalty
  | some .stage1 => some .advanceToStage2AndSuspend
  | some .stage2 => some .dismissal
  | none => none

/-- A player who entered the Drugs of Abuse Program through a §9(b)
Benzodiazepine violation is in no Stage, so §11(a)(ii) gives him no penalty. -/
theorem benzodiazepineEntrant_escapesNoncomplianceLadder :
    determineDrugsOfAbuseNoncompliance (determineEntryStage .benzodiazepineViolation) = none ∧
    determineDrugsOfAbuseNoncompliance (determineEntryStage .voluntaryFirstTime) =
      some .advanceToStage2AndSuspend := by
  decide

/-! ## Coming Forward Voluntarily -/

-- Art. XXXIII §7(c)(iii), §7(c)(iv)
/-- A penalty that attaches to a player in Stage 2. -/
inductive Stage2Penalty where
  /-- §7(c)(iii): suspension during in-patient treatment and at least the
  first six months of aftercare. -/
  | entrySuspension
  /-- §7(c)(iv): dismissal for later use or a further advance. -/
  | laterUseDismissal
  deriving DecidableEq, Repr

-- Art. XXXIII §7(c)(iii): "A player in Stage 2 [...] shall be suspended".
/-- Returns whether the penalty follows from being in Stage 2 alone. -/
def followsFromStage2Entry : Stage2Penalty → Bool
  | .entrySuspension => true
  | .laterUseDismissal => false

-- Art. XXXIII §7(a)(iv): "No penalty of any kind will be imposed [...] as a
-- result of having Come Forward Voluntarily [...]. The foregoing sentence
-- shall not preclude the imposition of a penalty under Section 7(c)(iv) below
-- as a result of the player's entering Stage 2".
/-- Returns whether §7(a)(iv) lets the penalty reach a player who entered
Stage 2 by Coming Forward Voluntarily, before any later conduct. -/
def isExceptedFromVoluntaryProtection : Stage2Penalty → Bool
  | .entrySuspension => false
  | .laterUseDismissal => true

/-- The §7(c)(iii) suspension follows from entering Stage 2, but §7(a)(iv)
excepts only §7(c)(iv), so a voluntary Stage 2 entrant cannot be suspended. -/
theorem voluntaryStage2Suspension_isMandatedButBarred :
    followsFromStage2Entry .entrySuspension = true ∧
    isExceptedFromVoluntaryProtection .entrySuspension = false := by
  decide

/-! ## Fines for failing to start a program -/

-- Art. XXXIII §8(a)(iii), §9(a)(ii), §10(b)(ii). `daysSinceNotice` counts
-- whole days of noncompliance after the notice.
/-- Returns the total fine for failing to start a prescribed program, capped
at the player's total Compensation. -/
def computeStartFines (daysSinceNotice : Nat) (totalCompensation : Dollars) : Dollars :=
  let uncapped : Nat :=
    if daysSinceNotice < 5 then 0
    else if daysSinceNotice < 8 then 10000
    else 20000 + 10000 * (daysSinceNotice - 8)
  Dollars.min ⟨uncapped⟩ totalCompensation

example : computeStartFines 10 ⟨1000000⟩ = ⟨40000⟩ := by decide

/-! ## The §11(b)(ii) ladder for marijuana and alcohol -/

-- Art. XXXIII §8(a)(iii), §11(b)(ii)
/-- The earlier marijuana and alcohol discipline of a player. -/
structure MarijuanaAlcoholHistory where
  /-- $10,000 fines under §8(a)(iii) for failing to start the program. -/
  startFines : Nat
  /-- $25,000 fines under §11(b)(ii)(1). -/
  ladderFines : Nat
  /-- Games of the latest suspension under §11(b)(ii), if any. -/
  latestSuspensionGames : Option Nat
  deriving DecidableEq, Repr

-- Art. XXXIII §8(c) is "Non-Exclusivity" and imposes no fine; §11(b)(ii)
-- imposes $25,000 fines, never $10,000 fines.
/-- Returns the number of "$10,000 [fines] under Section 8(c) above or this
Section 11(b)(ii)" under the literal cross-reference. -/
def countLiteralTenThousandFines (_history : MarijuanaAlcoholHistory) : Nat := 0

/-- The two readings of "Section 8(c)" in §11(b)(ii)(1) and (2). -/
inductive CrossReferenceReading where
  /-- Section 8(c) as written. -/
  | literal
  /-- Section 8(a)(iii), the only $10,000 fine of §8. -/
  | section8aiii
  deriving DecidableEq, Repr

/-- Returns the number of $10,000 fines that §11(b)(ii) counts. -/
def countTenThousandFines (reading : CrossReferenceReading)
    (history : MarijuanaAlcoholHistory) : Nat :=
  match reading with
  | .literal => countLiteralTenThousandFines history
  | .section8aiii => history.startFines

-- Art. XXXIII §11(b)(ii)(1): "if the player has not previously been fined
-- $10,000 under Section 8(c) above or this Section 11(b)(ii)".
/-- Returns whether §11(b)(ii)(1), a $25,000 fine, applies. -/
def appliesMarijuanaClause1 (reading : CrossReferenceReading)
    (history : MarijuanaAlcoholHistory) : Bool :=
  countTenThousandFines reading history == 0

-- Art. XXXIII §11(b)(ii)(2): "if the player has previously been fined
-- $10,000 under Section 8(c) above or $25,000 under this Section 11(b)(ii)".
/-- Returns whether §11(b)(ii)(2), a five-game suspension, applies. -/
def appliesMarijuanaClause2 (reading : CrossReferenceReading)
    (history : MarijuanaAlcoholHistory) : Bool :=
  0 < countTenThousandFines reading history || 0 < history.ladderFines

/-- Under the literal cross-reference, §11(b)(ii)(1) applies to every player. -/
theorem marijuanaClause1_alwaysAppliesLiterally (history : MarijuanaAlcoholHistory) :
    appliesMarijuanaClause1 .literal history = true := rfl

/-- After one $25,000 fine, both the $25,000 fine of clause (1) and the
five-game suspension of clause (2) apply, under either reading. -/
theorem marijuanaClauses1And2_overlap (reading : CrossReferenceReading) :
    let history : MarijuanaAlcoholHistory := ⟨0, 1, none⟩
    appliesMarijuanaClause1 reading history = true ∧
    appliesMarijuanaClause2 reading history = true := by
  cases reading <;> decide

/-- A player fined $10,000 under §8(a)(iii) gets a $25,000 fine under the
literal text but a five-game suspension under the corrected cross-reference. -/
theorem marijuanaStartFine_countsOnlyWhenCorrected :
    let history : MarijuanaAlcoholHistory := ⟨1, 0, none⟩
    (appliesMarijuanaClause1 .literal history, appliesMarijuanaClause2 .literal history) =
      (true, false) ∧
    (appliesMarijuanaClause1 .section8aiii history,
      appliesMarijuanaClause2 .section8aiii history) = (false, true) := by
  decide

-- Art. XXXIII §11(d)(ii)(1), §11(d)(ii)(2): both clauses test the same
-- "$25,000 under Section 10(c) above or this Section 11(d)(ii)" fact.
/-- Returns whether §11(d)(ii)(1) and §11(d)(ii)(2) apply, given whether the
player was fined $25,000 before. -/
def appliesSyntheticCannabinoidClauses (finedBefore : Bool) : Bool × Bool :=
  (!finedBefore, finedBefore)

/-- The parallel §11(d)(ii) clauses (1) and (2) never overlap. -/
theorem syntheticCannabinoidClauses_areExclusive (finedBefore : Bool) :
    (appliesSyntheticCannabinoidClauses finedBefore).1 !=
      (appliesSyntheticCannabinoidClauses finedBefore).2 := by
  cases finedBefore <;> rfl

/-! ## The §11(c)(ii) ladder for SPEDs -/

-- Art. XXXIII §9(b), §11(c)(ii)
/-- The earlier SPED discipline of a player. -/
structure SpedHistory where
  /-- Violations counted by §9(b). -/
  ladderViolations : Nat
  /-- Games of each suspension served under §9(b) or §11(c)(ii), oldest first. -/
  suspensionGames : List Nat
  deriving DecidableEq, Repr

-- Art. XXXIII §11(c)(ii)(1)-(3). Clauses (2) and (3) overlap literally; this
-- function applies the most severe clause whose condition holds.
/-- Returns the §11(c)(ii) penalty for an unexpected SPED positive. -/
def determineSpedNoncompliancePenalty (history : SpedHistory) : SpedLadderPenalty :=
  if history.suspensionGames.contains 55 then .dismissal
  else if history.suspensionGames.contains 25 then .suspension 55
  else .suspension 25

/-- Returns the §9(b) penalty for the next violation. -/
def determineNextLadderPenalty (history : SpedHistory) : Option SpedLadderPenalty :=
  determineSpedLadderPenalty history.ladderViolations

/-- After a first §9(b) suspension reduced to 10 games under §9(c) and §20,
the next SPED positive costs 55 games under §9(b) but 25 games under
§11(c)(ii). -/
theorem reducedFirstSuspension_laddersDisagree :
    let history : SpedHistory := ⟨1, [10]⟩
    determineNextLadderPenalty history = some (.suspension 55) ∧
    determineSpedNoncompliancePenalty history = .suspension 25 := by
  decide

/-- After a 25-game §9(b) suspension and a 55-game §11(c)(ii) suspension, the
next SPED positive costs 55 games under §9(b) but dismissal under §11(c)(ii). -/
theorem noncomplianceSuspension_laddersDisagree :
    let history : SpedHistory := ⟨1, [25, 55]⟩
    determineNextLadderPenalty history = some (.suspension 55) ∧
    determineSpedNoncompliancePenalty history = .dismissal := by
  decide

end NbaCba.ArticleXXXIII.Treatment
