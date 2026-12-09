import NbaCba.Core

/-!
# Consequences of a positive test (Art. XXXIII §4(h), §4(i), §5, §6, §9-§11, §15, §16)

Article XXXIII states the consequence of a positive test separately for each
basis of testing. This module collects those rules into one table,
`listConsequences`, that returns every consequence the text attaches to a
positive finding under a given basis. An empty list means that the text
attaches no consequence; a list with two different entries means that two
provisions apply.

The module also models the two violation ladders:

- §9(b) for SPEDs, Benzodiazepines, and Diuretics, and
- §10(c) for synthetic cannabinoids.

Findings are recorded in `docs/findings/anti-drug-program.md`.
-/

namespace NbaCba.ArticleXXXIII.Consequences

open NbaCba

-- Art. XXXIII §1(h), §1(w)
/-- Whether a player is a First-Year Player or a Veteran Player. -/
inductive PlayerClass where
  | firstYear
  | veteran
  deriving DecidableEq, Repr

-- Art. XXXIII §4(d); Exhibit I-2. Marijuana and alcohol are not Prohibited
-- Substances, but the treatment programs of §7(d) and §8(a)(ii) test for them.
/-- What a test found. -/
inductive PositiveFinding where
  | benzodiazepine
  /-- A Drug of Abuse other than a Benzodiazepine. -/
  | otherDrugOfAbuse
  | syntheticCannabinoid
  | sped
  | diuretic
  /-- A positive result under §4(d)(iii), (iv), or (v): refusal, a missed
  test, or tampering. -/
  | refusalOrTampering
  | marijuanaOrAlcohol
  deriving DecidableEq, Repr

-- Art. XXXIII §1(g), §1(l), §1(t), §1(u)
/-- A treatment program of the Program. -/
inductive TreatmentProgram where
  | drugsOfAbuse
  | marijuanaAndAlcohol
  | sped
  | syntheticCannabinoid
  deriving DecidableEq, Repr

-- Art. XXXIII §5(c)
/-- The kind of substance that an Authorization for Testing concerns. -/
inductive AuthorizationSubject where
  | benzodiazepine
  | otherDrugOfAbuse
  | syntheticCannabinoid
  | sped
  deriving DecidableEq, Repr

/-- The provision under which a test is conducted. -/
inductive TestBasis where
  /-- §5(c): reasonable cause testing after an Authorization for Testing. -/
  | reasonableCause (subject : AuthorizationSubject)
  /-- §6: random urine testing. -/
  | randomUrine
  /-- §15: random HGH Blood Testing. -/
  | randomHgh
  /-- §16(a): testing after treatment outside the Program. -/
  | outsideTreatment
  /-- §16(b): testing after a criminal charge. -/
  | criminalCharge
  /-- §16(e): testing after possession of a tampering device. -/
  | tamperingDevice
  /-- §4(h): the Re-Test after an invalid result. -/
  | reTest
  /-- §4(i): the follow-up testing after an atypical finding. -/
  | atypicalFollowUp
  /-- §11(e): directed testing of a player in a treatment program. -/
  | directed (program : TreatmentProgram)
  deriving DecidableEq, Repr

/-- A consequence that Article XXXIII attaches to a positive finding. -/
inductive Consequence where
  /-- §12(a): dismissal and disqualification for at least one year. -/
  | dismissal
  /-- §6(b)(i): dismissal for one year, a stipend, and Stage 1. -/
  | firstYearDismissal
  /-- §9(b): the SPED, Benzodiazepine, and Diuretic ladder. -/
  | spedLadder
  /-- §10(c): the synthetic cannabinoid ladder. -/
  | syntheticCannabinoidLadder
  /-- §16(c): advancing two Stages in the Drugs of Abuse Program. -/
  | advanceTwoStages
  /-- §11(a)(ii), §11(b)(ii), §11(c)(ii), §11(d)(ii): the noncompliance
  ladder of a treatment program. -/
  | noncomplianceLadder (program : TreatmentProgram)
  deriving DecidableEq, Repr

-- Art. XXXIII §4(h)(iii), §5(d), §6(b)(iii), §6(c), §16(d), §16(e): "he shall
-- suffer the applicable consequences set forth in Section 9 or 10".
/-- Returns the ladder for a SPED, Benzodiazepine, Diuretic, or synthetic
cannabinoid finding, or `none` for any other finding. -/
def determineLadder : PositiveFinding → Option Consequence
  | .benzodiazepine => some .spedLadder
  | .sped => some .spedLadder
  | .diuretic => some .spedLadder
  | .syntheticCannabinoid => some .syntheticCannabinoidLadder
  | _ => none

-- Art. XXXIII §5(d): a Diuretic carries "the applicable consequences of a
-- positive test for the Prohibited Substance for which the Authorization for
-- Testing was issued".
/-- Returns the consequence of a Diuretic found in reasonable cause testing. -/
def determineAuthorizedConsequence : AuthorizationSubject → Consequence
  | .benzodiazepine => .spedLadder
  | .otherDrugOfAbuse => .dismissal
  | .syntheticCannabinoid => .syntheticCannabinoidLadder
  | .sped => .spedLadder

-- Art. XXXIII §6(b)(i), §6(c), §6(d)
/-- Returns the consequences of a positive finding in §6 random testing. -/
def listRandomUrineConsequences : PlayerClass → PositiveFinding → List Consequence
  | .firstYear, .otherDrugOfAbuse => [.firstYearDismissal]
  | .veteran, .otherDrugOfAbuse => [.dismissal]
  -- §6(d) deems the result "a positive test result for a Drug of Abuse",
  -- which also meets the §6(b)(i) condition for a First-Year Player.
  | .firstYear, .refusalOrTampering => [.firstYearDismissal, .dismissal]
  | .veteran, .refusalOrTampering => [.dismissal]
  | _, finding => (determineLadder finding).toList

-- Art. XXXIII §11(e)(w)-(z). Clause (x) reads "for marijuana and/or alcohol
-- pursuant to Section 4(d)(iii), (iv), or (v)"; this function reads it
-- literally, so only a §4(d)(iii)-(v) result triggers it.
/-- Returns the consequences of a positive finding in §11(e) directed testing. -/
def listDirectedConsequences : TreatmentProgram → PositiveFinding → List Consequence
  | .drugsOfAbuse, .benzodiazepine => [.noncomplianceLadder .drugsOfAbuse]
  | .drugsOfAbuse, .otherDrugOfAbuse => [.noncomplianceLadder .drugsOfAbuse]
  | .drugsOfAbuse, .refusalOrTampering => [.noncomplianceLadder .drugsOfAbuse]
  | .marijuanaAndAlcohol, .refusalOrTampering => [.noncomplianceLadder .marijuanaAndAlcohol]
  | .sped, .sped => [.noncomplianceLadder .sped]
  | .sped, .refusalOrTampering => [.noncomplianceLadder .sped]
  | .syntheticCannabinoid, .syntheticCannabinoid =>
    [.noncomplianceLadder .syntheticCannabinoid]
  | .syntheticCannabinoid, .refusalOrTampering =>
    [.noncomplianceLadder .syntheticCannabinoid]
  -- "the applicable consequences of a positive test for the Prohibited
  -- Substance for which he entered the Program"
  | program, .diuretic => [.noncomplianceLadder program]
  | _, _ => []

-- Art. XXXIII §4(h), §5(d), §6, §11(e), §15(b), §16(c)-(e)
/-- Returns every consequence that Article XXXIII attaches to a positive
finding under a testing basis. -/
def listConsequences (basis : TestBasis) (player : PlayerClass) (finding : PositiveFinding) :
    List Consequence :=
  match basis, finding with
  | .reasonableCause _, .otherDrugOfAbuse => [.dismissal]
  | .reasonableCause _, .refusalOrTampering => [.dismissal]
  | .reasonableCause subject, .diuretic => [determineAuthorizedConsequence subject]
  | .reasonableCause _, other => (determineLadder other).toList
  | .randomUrine, _ => listRandomUrineConsequences player finding
  -- §15(b) speaks only of a positive test "for a Human Growth Hormone".
  | .randomHgh, .sped => [.spedLadder]
  | .randomHgh, _ => []
  | .outsideTreatment, .otherDrugOfAbuse => [.advanceTwoStages]
  | .outsideTreatment, .refusalOrTampering => [.advanceTwoStages]
  | .outsideTreatment, other => (determineLadder other).toList
  -- §16(c) covers a §16(b) test only when it is positive for a Drug of Abuse.
  | .criminalCharge, .otherDrugOfAbuse => [.advanceTwoStages]
  | .criminalCharge, other => (determineLadder other).toList
  | .tamperingDevice, .otherDrugOfAbuse => [.dismissal]
  | .tamperingDevice, .refusalOrTampering => [.dismissal]
  | .tamperingDevice, other => (determineLadder other).toList
  | .reTest, .otherDrugOfAbuse => [.dismissal]
  | .reTest, .refusalOrTampering => [.dismissal]
  | .reTest, other => (determineLadder other).toList
  -- §4(i) authorizes the follow-up tests but states no consequence for them.
  | .atypicalFollowUp, _ => []
  | .directed program, _ => listDirectedConsequences program finding

/-- No positive finding in §4(i) follow-up testing has a consequence. -/
theorem atypicalFollowUp_hasNoConsequence (player : PlayerClass) (finding : PositiveFinding) :
    listConsequences .atypicalFollowUp player finding = [] := rfl

/-- A SPED found in §4(i) follow-up testing has no consequence, while the
same SPED found in §6 random testing starts the §9(b) ladder. -/
theorem atypicalFollowUp_spedIsUnpunished :
    listConsequences .atypicalFollowUp .veteran .sped = [] ∧
    listConsequences .randomUrine .veteran .sped = [.spedLadder] := by
  decide

/-- A refusal of the §16(b) urine test after a criminal charge has no
consequence, while a refusal of a §16(a) test advances two Stages. -/
theorem criminalChargeRefusal_hasNoConsequence :
    listConsequences .criminalCharge .veteran .refusalOrTampering = [] ∧
    listConsequences .outsideTreatment .veteran .refusalOrTampering = [.advanceTwoStages] := by
  decide

/-- A cocaine positive in a §11(e) directed test of a player in the Marijuana
and Alcohol Treatment Program has no consequence, while the same result in a
§6 random test dismisses a Veteran Player. -/
theorem directedTest_otherProgramDrugIsUnpunished :
    listConsequences (.directed .marijuanaAndAlcohol) .veteran .otherDrugOfAbuse = [] ∧
    listConsequences .randomUrine .veteran .otherDrugOfAbuse = [.dismissal] := by
  decide

/-- Under the literal clause (x) of §11(e), a marijuana positive in a directed
test of a player in the Marijuana and Alcohol Treatment Program has no
consequence. -/
theorem directedTest_marijuanaIsUnpunished :
    listConsequences (.directed .marijuanaAndAlcohol) .veteran .marijuanaOrAlcohol = [] := by
  decide

/-- A First-Year Player who refuses a §6 random test falls under both §6(b)(i)
and §6(d), which prescribe different dismissals. -/
theorem firstYearRefusal_hasTwoDismissals :
    listConsequences .randomUrine .firstYear .refusalOrTampering =
      [.firstYearDismissal, .dismissal] := by
  decide

/-! ## The §9(b) ladder -/

-- Art. XXXIII §9(b)(A)-(C)
/-- A penalty of the §9(b) ladder. Program entry is not modeled. -/
inductive SpedLadderPenalty where
  | suspension (games : Nat)
  | dismissal
  deriving DecidableEq, Repr

-- Art. XXXIII §9(b): "For the first such violation [...]; for the second such
-- violation [...]; and for the third such violation [...]".
/-- Returns the §9(b) penalty given the number of earlier §9(b) violations,
or `none` when §9(b) names no penalty. -/
def determineSpedLadderPenalty : Nat → Option SpedLadderPenalty
  | 0 => some (.suspension 25)
  | 1 => some (.suspension 55)
  | 2 => some .dismissal
  | _ => none

/-- §9(b) names no penalty for a fourth violation, such as one after
reinstatement under §13. -/
theorem spedLadder_fourthViolationHasNoPenalty : determineSpedLadderPenalty 3 = none := rfl

/-! ## The §10(c) ladder -/

-- Art. XXXIII §10(c)(A)-(D)
/-- A penalty of the §10(c) ladder, besides any required Program entry. -/
inductive SyntheticCannabinoidPenalty where
  | programEntryOnly
  | fine (amount : Dollars)
  | suspension (games : Nat)
  deriving DecidableEq, Repr

-- Art. XXXIII §10(c)(D): "suspended for five (5) games longer than his
-- immediately-preceding suspension for violating the Synthetic Cannabinoid
-- Program".
/-- Returns the §10(c) penalty given the number of earlier §10(c) violations
and the length of the immediately-preceding suspension. -/
def determineSyntheticCannabinoidPenalty (priorViolations : Nat)
    (precedingSuspensionGames : Nat) : SyntheticCannabinoidPenalty :=
  match priorViolations with
  | 0 => .programEntryOnly
  | 1 => .fine 25000
  | 2 => .suspension 5
  | _ + 3 => .suspension (precedingSuspensionGames + 5)

-- Art. XXXIII §10(c)(D), §11(d)(ii)(3)
/-- The provision under which a synthetic cannabinoid suspension was imposed. -/
inductive SuspensionSource where
  | section10c
  | section11dii
  deriving DecidableEq, Repr

/-- A suspension imposed in connection with synthetic cannabinoids. -/
structure PastSuspension where
  source : SuspensionSource
  games : Nat
  deriving DecidableEq, Repr

/-- The two readings of "suspension for violating the Synthetic Cannabinoid
Program" in §10(c)(D). -/
inductive PrecedingSuspensionReading where
  /-- Only §10(c) suspensions count. -/
  | ladderOnly
  /-- §11(d)(ii) noncompliance suspensions count too. -/
  | anyProgramSuspension
  deriving DecidableEq, Repr

/-- Returns the length of the latest suspension that counts under a reading.
The history lists suspensions oldest first. -/
def findPrecedingSuspension (reading : PrecedingSuspensionReading)
    (history : List PastSuspension) : Nat :=
  let counted : List PastSuspension := match reading with
    | .ladderOnly =>
      history.filter (fun (past : PastSuspension) => past.source == SuspensionSource.section10c)
    | .anyProgramSuspension => history
  match counted.getLast? with
  | some past => past.games
  | none => 0

/-- Fourth violation after a third-violation suspension of 5 games and a
§11(d)(ii)(3) suspension of the minimum 10 games: the readings give 10 and 15
games. -/
theorem syntheticCannabinoid_fourthViolationDependsOnReading :
    let history := [⟨.section10c, 5⟩, ⟨.section11dii, 10⟩]
    determineSyntheticCannabinoidPenalty 3 (findPrecedingSuspension .ladderOnly history) =
      .suspension 10 ∧
    determineSyntheticCannabinoidPenalty 3
        (findPrecedingSuspension .anyProgramSuspension history) =
      .suspension 15 := by
  decide

/-- Orders §10(c) penalties: program entry, then the fine, then suspensions
by length. -/
def rankSyntheticCannabinoidPenalty : SyntheticCannabinoidPenalty → Nat
  | .programEntryOnly => 0
  | .fine _ => 1
  | .suspension games => games + 1

/-- Returns the §10(c) penalty when only §10(c) suspensions count. -/
def determineLadderOnlyPenalty (priorViolations : Nat) : SyntheticCannabinoidPenalty :=
  determineSyntheticCannabinoidPenalty priorViolations (5 * (priorViolations - 2))

/-- With only §10(c) suspensions counted, the §10(c) ladder never gets milder. -/
theorem syntheticCannabinoidLadder_isMonotone (priorViolations : Nat) :
    rankSyntheticCannabinoidPenalty (determineLadderOnlyPenalty priorViolations) ≤
      rankSyntheticCannabinoidPenalty (determineLadderOnlyPenalty (priorViolations + 1)) := by
  match priorViolations with
  | 0 => decide
  | 1 => decide
  | 2 => decide
  | n + 3 =>
    simp only [determineLadderOnlyPenalty, determineSyntheticCannabinoidPenalty,
      rankSyntheticCannabinoidPenalty]
    omega

end NbaCba.ArticleXXXIII.Consequences
