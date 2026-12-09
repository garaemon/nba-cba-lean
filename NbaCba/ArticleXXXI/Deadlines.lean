import NbaCba.Core

/-!
# Grievance deadlines (Art. XXXI §2-§7, §9(a), §11, §13)

This module computes the deadlines of the grievance procedure:

- the initiation window of §2(c) and its start date under §11(a);
- the decision deadlines of §3(d) and §6(a);
- the hearing notice of §4(a)-(b) and the pre-hearing deadlines of §5;
- the deemed dismissal of §4(e), including two readings of its exception;
- the discharge windows for the Grievance Arbitrator in §7(a);
- the Commissioner appeal deadlines of §9(a)(1)-(5);
- the Expedited Procedure deadlines of §13.

Days are counted from an arbitrary origin. The CBA does not say whether
"days" means calendar days in Art. XXXI except in §5(c) and §5(d), which name
business days and calendar days; this module counts calendar days.

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXXI.Deadlines

open NbaCba

/-- A calendar day, counted from an arbitrary origin. -/
structure DayIndex where
  value : Nat
  deriving DecidableEq, Repr

/-- Returns the day `count` days after `day`. -/
def DayIndex.addDays (day : DayIndex) (count : Nat) : DayIndex := ⟨day.value + count⟩

/-! ## Initiation (§2(c), §11(a)) -/

-- Art. XXXI §2(c): "within thirty (30) days from the date of the occurrence
-- ... or within thirty (30) days from the date upon which the facts of the
-- matter became known or reasonably should have become known ...,
-- whichever is later".
/-- Returns the last day to initiate a Grievance. -/
def computeInitiationDeadline (occurrence knowledge : DayIndex) : DayIndex :=
  ⟨Nat.max occurrence.value knowledge.value + 30⟩

-- Art. XXXI §11(a)
/-- Who initiates a Grievance that challenges a term of a Player Contract. -/
inductive ContractTermChallenger where
  /-- The clock starts when the NBA received the Contract. -/
  | nba (receivedContract : DayIndex)
  /-- The clock starts when the Contract was first made available to the PA. -/
  | playersAssociation (madeAvailable : DayIndex)
  deriving DecidableEq, Repr

/-- Returns the last day to challenge a Player Contract term under §11(a). -/
def computeContractTermDeadline : ContractTermChallenger → DayIndex
  | .nba received => received.addDays 30
  | .playersAssociation available => available.addDays 30

/-! ## Decisions (§3(d), §6(a)) -/

-- Art. XXXI §3(d), §6(a): "In no event shall the award and written opinion be
-- issued more than thirty (30) days following" the argument or hearing, or
-- the date set for post-argument or post-hearing briefs.
/-- Returns the last day for an award and written opinion. -/
def computeAwardDeadline (hearingOrArgumentEnd : DayIndex) (briefDate : Option DayIndex) :
    DayIndex :=
  match briefDate with
  | none => hearingOrArgumentEnd.addDays 30
  | some brief => brief.addDays 30

/-! ## Hearing scheduling (§4(a), §4(b)) -/

-- Art. XXXI §4(a): "Upon at least thirty (30) days' written notice"; §4(b):
-- priority hearings "on or after the tenth day following service".
/-- How a Grievance hearing is scheduled. -/
inductive HearingTrack where
  | ordinary
  /-- One of the two (or, for the PA, three) priority hearings per year. -/
  | priority
  deriving DecidableEq, Repr

/-- Returns the earliest hearing day after notice is served. -/
def computeEarliestHearing (track : HearingTrack) (noticeServed : DayIndex) : DayIndex :=
  match track with
  | .ordinary => noticeServed.addDays 30
  | .priority => noticeServed.addDays 10

-- Art. XXXI §4(b)
/-- Returns the priority hearings a party may request each Salary Cap Year. -/
def countPriorityHearings (requestedByPlayersAssociation : Bool)
    (challengesTeamSuspension : Bool) : Nat :=
  if requestedByPlayersAssociation && challengesTeamSuspension then 3 else 2

/-! ## Deemed dismissal (§4(e), §4(f)) -/

/-- The facts that §4(e) uses. -/
structure SchedulingRecord where
  initiated : DayIndex
  /-- Days tolled under §4(f) (no Grievance Arbitrator, or none available). -/
  tolledDays : Nat
  /-- Whether the initial hearing date was postponed. -/
  wasPostponed : Bool
  /-- The day a hearing is scheduled to take place, if any. -/
  scheduledHearing : Option DayIndex
  deriving DecidableEq, Repr

-- Art. XXXI §4(e)(i)-(ii): one year, or two years after a postponement,
-- extended by the §4(f) tolling.
/-- Holds when §4(e) lets the respondent serve a dismissal notice. -/
def isDismissalNoticeAvailable (record : SchedulingRecord) (today : DayIndex) : Bool :=
  let limitDays := (if record.wasPostponed then 2 * 365 else 365) + record.tolledDays
  let limit := record.initiated.addDays limitDays
  match record.scheduledHearing with
  | some hearing => decide (limit.value < hearing.value) && decide (limit.value < today.value)
  | none => decide (limit.value < today.value)

-- Art. XXXI §4(e): "deemed to have been dismissed with prejudice as of the
-- thirtieth (30th) day following the delivery of such notice".
/-- Returns the day a noticed Grievance is deemed dismissed. -/
def computeDeemedDismissalDay (noticeDelivered : DayIndex) : DayIndex :=
  noticeDelivered.addDays 30

/-- What becomes of a Grievance after a §4(e) notice. -/
inductive DismissalOutcome where
  | dismissedWithPrejudice
  | dismissedWithoutPrejudice
  | proceeds
  deriving DecidableEq, Repr

/-- The arbitrator's findings on a timely §4(e) application. -/
structure UnjustnessFindings where
  withPrejudiceIsUnjust : Bool
  withoutPrejudiceIsUnjust : Bool
  deriving DecidableEq, Repr

-- Art. XXXI §4(e): "unless, upon written application ... the Grievance
-- Arbitrator determines that dismissal of the Grievance without prejudice
-- would be unjust".
/-- Two readings of the §4(e) exception. -/
inductive DismissalExceptionReading where
  /-- Literal: if even a dismissal without prejudice is unjust, no dismissal. -/
  | literal
  /-- Corrected: if dismissal with prejudice is unjust, dismiss without it. -/
  | withoutPrejudiceAsRemedy
  deriving DecidableEq, Repr

/-- Returns the §4(e) outcome under a reading. -/
def decideDismissal (reading : DismissalExceptionReading)
    (findings : UnjustnessFindings) : DismissalOutcome :=
  match reading with
  | .literal =>
    if findings.withoutPrejudiceIsUnjust then .proceeds else .dismissedWithPrejudice
  | .withoutPrejudiceAsRemedy =>
    if findings.withPrejudiceIsUnjust then .dismissedWithoutPrejudice
    else .dismissedWithPrejudice

/-- When only a dismissal with prejudice would be unjust, the literal text still
dismisses with prejudice; the other reading dismisses without prejudice. -/
theorem dismissalException_readingsDiverge :
    decideDismissal .literal ⟨true, false⟩ = .dismissedWithPrejudice ∧
    decideDismissal .withoutPrejudiceAsRemedy ⟨true, false⟩ = .dismissedWithoutPrejudice := by
  decide

/-- Under the literal reading, the named outcome "without prejudice" never
happens. -/
theorem literalReading_neverDismissesWithoutPrejudice (findings : UnjustnessFindings) :
    decideDismissal .literal findings ≠ .dismissedWithoutPrejudice := by
  cases hUnjust : findings.withoutPrejudiceIsUnjust <;>
    simp [decideDismissal, hUnjust]

/-! ## Pre-hearing deadlines (§5) -/

-- Art. XXXI §5(a): joint statement "Not later than seven (7) days prior";
-- §5(d): post-hearing briefs "not later than seven (7) calendar days after".
/-- Returns the last day for the joint statement of issues. -/
def computeJointStatementDeadline (hearing : DayIndex) : DayIndex :=
  ⟨hearing.value - 7⟩

/-- Returns the last day for post-hearing briefs absent agreement. -/
def computePostHearingBriefDeadline (hearingEnd : DayIndex) : DayIndex :=
  hearingEnd.addDays 7

/-! ## Grievance Arbitrator discharge (§7(a)) -/

/-- A month and day, compared in calendar order. -/
def toMonthDayKey (date : Date) : Nat := date.month * 100 + date.day

-- Art. XXXI §7(a)
/-- The two kinds of effective discharge date. -/
inductive DischargeDate where
  /-- "as of September 1, 2024, and as of each successive September 1". -/
  | septemberFirst (year : Nat)
  /-- "as of the April 30 of the last Season covered by this Agreement". -/
  | finalAprilThirty (year : Nat)
  deriving DecidableEq, Repr

-- Art. XXXI §7(a): notice "during the period July 27 through August 1" or
-- "during the period March 26 through March 31" immediately preceding.
/-- Holds when a discharge notice is served inside its window. -/
def isTimelyDischargeNotice (notice : Date) : DischargeDate → Bool
  | .septemberFirst year =>
    decide (2024 ≤ year) && notice.year == year &&
      decide (727 ≤ toMonthDayKey notice) && decide (toMonthDayKey notice ≤ 801)
  | .finalAprilThirty year =>
    notice.year == year &&
      decide (326 ≤ toMonthDayKey notice) && decide (toMonthDayKey notice ≤ 331)

/-- A notice on August 2 is too late for the September 1 discharge. -/
theorem augustSecond_isLate :
    isTimelyDischargeNotice ⟨2025, 8, 2⟩ (.septemberFirst 2025) = false ∧
    isTimelyDischargeNotice ⟨2025, 8, 1⟩ (.septemberFirst 2025) = true := by
  decide

-- Art. XXXI §7(a)(ii): a discharged arbitrator keeps "Grievances filed within
-- the thirty (30) day period preceding the service of a notice of discharge",
-- with a hearing "no later than thirty (30) days following the effective date".
/-- Holds when a discharged arbitrator keeps a Grievance under §7(a)(ii). -/
def isRetainedFiling (filed noticeServed : DayIndex) : Bool :=
  decide (filed.value ≤ noticeServed.value) && decide (noticeServed.value ≤ filed.value + 30)

/-! ## Commissioner appeal (§9(a)) -/

-- Art. XXXI §9(a)(1), §9(a)(3), §9(a)(5)
/-- Returns the last day for the Players Association to appeal. -/
def computeAppealDeadline (notification : DayIndex) : DayIndex := notification.addDays 20

/-- Returns the last day for the Commissioner's written decision. -/
def computeCommissionerDecisionDeadline (hearingEnd : DayIndex) : DayIndex :=
  hearingEnd.addDays 20

/-- Returns the last day to request Player Discipline Arbitrator review. -/
def computeReviewRequestDeadline (decision : DayIndex) : DayIndex := decision.addDays 10

/-! ## Expedited Procedure (§13) -/

/-- A moment in hours from an arbitrary origin. -/
structure HourIndex where
  value : Nat
  deriving DecidableEq, Repr

-- Art. XXXI §13(b)-(c): hearing within 24 hours of the arbitrator's receipt of
-- notice; award within 24 hours after the hearing ends.
/-- Returns the latest hearing start under §13(b). -/
def computeExpeditedHearingDeadline (noticeReceived : HourIndex) : HourIndex :=
  ⟨noticeReceived.value + 24⟩

/-- Returns the latest award under §13(c). -/
def computeExpeditedAwardDeadline (hearingEnd : HourIndex) : HourIndex :=
  ⟨hearingEnd.value + 24⟩

end NbaCba.ArticleXXXI.Deadlines
