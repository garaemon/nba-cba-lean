import NbaCba.Core

/-!
# Medical staff, disclosure, screenings, and second opinions

Formalizes the decidable parts of Art. XXII §1 (staff qualifications at the
hiring date), §4(d)-(g) (public release of medical information), §7 (the cap
on biomechanics assessments), and §10 (second opinions and the removal of a
Second Opinion Physician).
-/

namespace NbaCba.ArticleXXII.MedicalCare

open NbaCba

/-! ## §1: qualifications of newly hired staff -/

-- Art. XXII §1(a)-(c)
/-- The life-support certifications that §1 accepts. -/
inductive LifeSupportCertification where
  | basicLifeSupport
  | basicTraumaLifeSupport
  | advancedCardiacLifeSupport
  /-- Named only in §1(c), for strength and conditioning coaches. -/
  | advancedLifeSupport
  | advancedTraumaLifeSupport
  deriving DecidableEq, Repr

-- Art. XXII §1(a)-(b)
/-- Returns whether a certification satisfies §1(a) (physicians) and §1(b) (athletic trainers). -/
def satisfiesPhysicianOrTrainerList : LifeSupportCertification → Bool
  | .advancedLifeSupport => false
  | _ => true

-- Art. XXII §1(c)
/-- Returns whether a certification satisfies §1(c) (strength and conditioning coaches). -/
def satisfiesStrengthCoachList : LifeSupportCertification → Bool
  | .advancedCardiacLifeSupport => false
  | _ => true

-- Art. XXII §1(a)
/-- A first-time team physician hire, as of the hiring date. -/
structure PhysicianHire where
  boardCertified : Bool
  hasSportsMedicineQualification : Bool
  yearsClinicalAfterQualification : Nat
  certification : LifeSupportCertification
  deriving DecidableEq, Repr

-- Art. XXII §1(a)
/-- Returns whether a first-time team physician hire meets §1(a)(i)-(iii) and the certification rule. -/
def isQualifiedPhysicianHire (hire : PhysicianHire) : Bool :=
  hire.boardCertified && hire.hasSportsMedicineQualification
    && decide (5 ≤ hire.yearsClinicalAfterQualification)
    && satisfiesPhysicianOrTrainerList hire.certification

-- Art. XXII §1(b)(ii), §1(c)(ii)
/-- Returns whether a head trainer or head strength coach hire has the three years §1 requires. -/
def hasHeadStaffExperience (yearsSinceCertification : Nat) : Bool :=
  decide (3 ≤ yearsSinceCertification)

/-! ## §4(d)-(f): public release of medical information -/

-- Art. XXII §4(e)
/-- Whether a condition needs the player's approval before public release. -/
inductive ConditionSeverity where
  /-- Potentially life- or career-threatening, or not from NBA games or practices. -/
  | requiresPlayerApproval
  | ordinary
  deriving DecidableEq, Repr

-- Art. XXII §4(e)
/-- The state of the player's approval of a release. -/
inductive PlayerApproval where
  | notRequested
  | granted
  | withheld
  deriving DecidableEq, Repr

-- Art. XXII §4(d)-(f)
/-- The most a Team may say in its first public statement about a condition. -/
inductive PermittedStatement where
  | nothing
  /-- §4(e): a condition prevents play, and the length of absence is unknown. -/
  | absenceOfUnknownLength
  /-- §4(d): a description and the date of re-evaluation. -/
  | descriptionAndReevaluationDate
  | allRelevantInformation
  deriving DecidableEq, Repr

-- Art. XXII §4(d)-(f)
/-- The facts that decide what a Team may first say in public. -/
structure DisclosureFacts where
  severity : ConditionSeverity
  approval : PlayerApproval
  expectedAbsenceTwoWeeksOrMore : Bool
  /-- §4(f): the player published information inconsistent with a Team physician's written opinion. -/
  playerPublishedInconsistentInfo : Bool
  deriving DecidableEq, Repr

-- Art. XXII §4(d)-(f)
/-- Returns the most a Team may say in its first public statement about a condition. -/
def computePermittedFirstStatement (facts : DisclosureFacts) : PermittedStatement :=
  if facts.playerPublishedInconsistentInfo then .allRelevantInformation
  else
    let underSection4d :=
      if facts.expectedAbsenceTwoWeeksOrMore then PermittedStatement.descriptionAndReevaluationDate
      else .allRelevantInformation
    match facts.severity, facts.approval with
    | .ordinary, _ => underSection4d
    | .requiresPlayerApproval, .granted => underSection4d
    | .requiresPlayerApproval, .withheld => .absenceOfUnknownLength
    | .requiresPlayerApproval, .notRequested => .nothing

-- Art. XXII §4(g)
/-- The target, in business hours after the request, for giving a player his own records. -/
def medicalRecordsTargetBusinessHours : Nat := 48

/-! ## §7: biomechanics assessments -/

-- Art. XXII §7
/-- Returns whether a league-wide biomechanics program stays within four assessments per Season. -/
def isWithinBiomechanicsCap (assessmentsThisSeason : Nat) : Bool := decide (assessmentsThisSeason ≤ 4)

/-! ## §10: second opinions -/

-- Art. XXII §10(a)(iv)-(v)
/-- The Team physician's direction about surgery. -/
inductive SurgeryDirection where
  | noDirection
  | undergoSurgery
  | doNotUndergoSurgery
  deriving DecidableEq, Repr

-- Art. XXII §10(a)
/-- The facts about a condition that §10(a)(i)-(v) test. -/
structure SecondOpinionFacts where
  /-- Weeks the condition has kept the player out of Regular Season, Play-In, or playoff games. -/
  weeksOutOfCountedGames : Nat
  physicianPredictsTwoWeeksOut : Bool
  physicianSaysNoSignificantAggravation : Bool
  playerReasonablyFearsAggravation : Bool
  surgeryDirection : SurgeryDirection
  playerReasonablyBelievesSurgeryNeeded : Bool
  deriving DecidableEq, Repr

-- Art. XXII §10(a)(i)-(v)
/-- Returns whether one of §10(a)(i)-(v) gives the player a second opinion at the Team's expense. -/
def hasPaidSecondOpinionTrigger (facts : SecondOpinionFacts) : Bool :=
  decide (2 ≤ facts.weeksOutOfCountedGames)
    || facts.physicianPredictsTwoWeeksOut
    || (facts.physicianSaysNoSignificantAggravation && facts.playerReasonablyFearsAggravation)
    || facts.surgeryDirection == .undergoSurgery
    || (facts.surgeryDirection == .doNotUndergoSurgery && facts.playerReasonablyBelievesSurgeryNeeded)

-- Art. XXII §10(d)-(e)
/-- The procedural facts that §10(d)-(e) attach to payment. -/
structure SecondOpinionRequest where
  physicianOnSecondOpinionList : Bool
  writtenNoticeBeforeEvaluation : Bool
  costReasonable : Bool
  deriving DecidableEq, Repr

-- Art. XXII §10(a), §10(d)-(e)
/-- Returns whether the Team must pay the medical costs of the second opinion. -/
def mustTeamPayForSecondOpinion (facts : SecondOpinionFacts) (request : SecondOpinionRequest) :
    Bool :=
  hasPaidSecondOpinionTrigger facts && request.physicianOnSecondOpinionList
    && request.writtenNoticeBeforeEvaluation && request.costReasonable

-- Art. XXII §10(c)(ii)
/-- A Second Opinion Physician's record of late consultation reports to Teams. -/
inductive LateReportHistory where
  | noFailure
  /-- First failure; the warning has not been issued. -/
  | firstFailureUnwarned
  /-- First failure, warned; whether the information came within two business days of the warning. -/
  | firstFailureWarned (curedWithinTwoBusinessDays : Bool)
  /-- A second or later failure to report within two business days. -/
  | repeatedFailure
  deriving DecidableEq, Repr

-- Art. XXII §10(c)(ii)
/-- Returns whether a party may remove the physician for cause at any time of the year. -/
def mayRemoveForLateReport : LateReportHistory → Bool
  | .firstFailureWarned cured => !cured
  | .repeatedFailure => true
  | .noFailure | .firstFailureUnwarned => false

/-- A first failure never permits removal until the warning has gone unanswered. -/
-- Art. XXII §10(c)(ii)
theorem firstFailure_needsUnansweredWarning :
    mayRemoveForLateReport .firstFailureUnwarned = false
    ∧ mayRemoveForLateReport (.firstFailureWarned true) = false
    ∧ mayRemoveForLateReport (.firstFailureWarned false) = true := by
  decide

end NbaCba.ArticleXXII.MedicalCare
