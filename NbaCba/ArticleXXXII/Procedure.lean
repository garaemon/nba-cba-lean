import NbaCba.Core

/-!
# System Arbitration procedure (Art. XXXII §2-§8, §10)

This module models the procedural numbers of Art. XXXII:

- the deadlines of the three tracks (general, Interim Audit Report, and
  Adjustment Schedules);
- the appealability of Adjustment Schedule awards (§10(d));
- the postponement fee (§4(b));
- the selection lists for the System Arbitrator and the Appeals Panel
  (§6(a), §7(a));
- the hold-over jurisdiction of a terminated System Arbitrator (§6(b));
- the filing window for Adjustment Schedule disputes (§10(b), compared with
  Art. VII §12(c)(4)).

Days are whole numbers counted from an arbitrary day 0. Within a Salary Cap
Year, day 0 is July 1 of a non-leap year, so May 10 is day 313 and June 30 is
day 364.

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXII.Procedure

open NbaCba

/-- Whether a deadline counts calendar days or business days. -/
inductive DayKind where
  | calendar
  | business
  deriving DecidableEq, Repr

/-- A deadline of `count` days of the given kind. -/
structure Deadline where
  count : Nat
  kind : DayKind
  deriving DecidableEq, Repr

-- Art. XXXII §3, §8, §9(d), §10(e)
/-- The procedural track of a System Arbitration. -/
inductive Track where
  /-- §3 and §8. -/
  | general
  /-- §9, disputes over an Interim Audit Report. -/
  | interimAuditReport
  /-- §10, disputes over the Adjustment Schedules of Art. VII §12. -/
  | adjustmentSchedules
  deriving DecidableEq, Repr

-- Art. XXXII §3(d), §8(a), §9(d), §10(e)
/-- Returns the time to serve a notice of appeal, counted from the award. -/
def appealNoticeDeadline : Track → Deadline
  | .general => ⟨10, .calendar⟩
  | .interimAuditReport => ⟨5, .calendar⟩
  | .adjustmentSchedules => ⟨2, .business⟩

-- Art. XXXII §3(b), §9(d), §10(e)
/-- Returns the latest day of the award, counted from the close of the record or hearing. -/
def awardDeadline : Track → Deadline
  | .general => ⟨30, .calendar⟩
  | .interimAuditReport => ⟨15, .calendar⟩
  | .adjustmentSchedules => ⟨10, .calendar⟩

-- Art. XXXII §8(b), §9(d), §10(e)
/-- Returns the time the Appeals Panel has to decide. The general track counts
from oral argument; the special tracks count from receipt of the opposition brief. -/
def appealDecisionDeadline : Track → Deadline
  | .general => ⟨30, .calendar⟩
  | .interimAuditReport => ⟨20, .calendar⟩
  | .adjustmentSchedules => ⟨20, .calendar⟩

/-- Each special track allows less time to notice an appeal than the general track. -/
theorem special_tracks_are_faster :
    (appealNoticeDeadline .interimAuditReport).count < (appealNoticeDeadline .general).count ∧
    (appealNoticeDeadline .adjustmentSchedules).count <
      (appealNoticeDeadline .interimAuditReport).count := by decide

-- Art. XXXII §8(b)
/-- Returns the earliest and latest last-day for an appellant's brief under §8(b). -/
def generalBriefWindow (awardDay opinionDay panelSelectedDay : Nat) : Nat × Nat :=
  let anchor := Nat.max awardDay (Nat.max opinionDay panelSelectedDay)
  (anchor + 15, anchor + 25)

/-- The §8(b) floor of 15 days never exceeds its ceiling of 25 days. -/
theorem general_brief_window_is_nonempty (awardDay opinionDay panelSelectedDay : Nat) :
    (generalBriefWindow awardDay opinionDay panelSelectedDay).1 ≤
      (generalBriefWindow awardDay opinionDay panelSelectedDay).2 := by
  simp only [generalBriefWindow]; omega

-- Art. XXXII §10(d): "$5 million or less [...] there shall be no appeal";
-- "more than $5 million, either party may appeal".
/-- Returns whether an Adjustment Schedule award may go to the Appeals Panel. -/
def isAdjustmentAwardAppealable (amountInControversy : Dollars) : Bool :=
  decide (amountInControversy > (5000000 : Dollars))

/-- The §10(d) threshold has no gap at exactly $5 million. -/
theorem five_million_is_not_appealable :
    isAdjustmentAwardAppealable 5000000 = false ∧
    isAdjustmentAwardAppealable 5000001 = true := by decide

-- Art. XXXII §4(b)
/-- Who pays the System Arbitrator's postponement fee. -/
inductive PostponementFeeAllocation where
  | requestingParty
  | sharedEqually
  deriving DecidableEq, Repr

-- Art. XXXII §4(b)
/-- Returns who pays a postponement fee after a requested postponement. -/
def allocatePostponementFee (requesterObjected goodCauseFound : Bool) :
    PostponementFeeAllocation :=
  if requesterObjected && goodCauseFound then .sharedEqually else .requestingParty

/-! ## Selection lists -/

-- Art. XXXII §6(a): a list of eleven names, "with up to five (5) names
-- deleted therefrom by each party".
/-- Returns how many names remain after each party deletes some names. -/
def remainingSystemArbitratorNames (deletedByLeague deletedByUnion : Nat) : Nat :=
  11 - deletedByLeague - deletedByUnion

/-- At least one name always remains for the CPR Institute to choose. -/
theorem system_arbitrator_list_never_empties (deletedByLeague deletedByUnion : Nat)
    (leagueLimit : deletedByLeague ≤ 5) (unionLimit : deletedByUnion ≤ 5) :
    1 ≤ remainingSystemArbitratorNames deletedByLeague deletedByUnion := by
  simp only [remainingSystemArbitratorNames]; omega

-- Art. XXXII §7(a): fifteen names, struck one at a time "until three (3)
-- names on the list remain".
/-- The alternate strikes are even: each party strikes six names. -/
theorem appeals_panel_strikes_are_even : (15 - 3) % 2 = 0 ∧ (15 - 3) / 2 = 6 := by decide

/-! ## Hold-over jurisdiction after a notice of termination -/

-- Art. XXXII §6(b)
/-- The hearing status of a pending System Arbitration. -/
inductive HearingStatus where
  | notScheduled
  | scheduledForDateCertain
  | commenced
  deriving DecidableEq, Repr

/-- A System Arbitration pending when a notice of termination is served. -/
structure PendingArbitration where
  initiatedDay : Nat
  hearing : HearingStatus
  deriving DecidableEq, Repr

-- Art. XXXII §6(b): the terminated System Arbitrator "shall continue to have
-- jurisdiction only with respect to (i) System Arbitrations in which a
-- hearing has been commenced or scheduled for a date certain, and
-- (ii) System Arbitrations initiated [...] within the thirty (30) day period
-- preceding the service of the notice of termination".
/-- Returns whether the terminated System Arbitrator keeps the case, read literally. -/
def keepsJurisdiction (noticeDay : Nat) (pending : PendingArbitration) : Bool :=
  pending.hearing != .notScheduled ||
    (pending.initiatedDay < noticeDay && noticeDay ≤ pending.initiatedDay + 30)

/-- May 12 of the final year of a term, inside the May 10-15 notice window. -/
def noticeDay : Nat := 315

/-- June 30, the last day of the term. -/
def termEndDay : Nat := 364

/-- A case initiated on June 1, after the notice and before the term ends,
with no hearing yet scheduled, falls outside both hold-over clauses. -/
theorem case_filed_after_notice_is_orphaned :
    let pending : PendingArbitration := ⟨335, .notScheduled⟩
    noticeDay < pending.initiatedDay ∧ pending.initiatedDay ≤ termEndDay ∧
      keepsJurisdiction noticeDay pending = false := by decide

/-- An older unscheduled case is dropped while a newer one is kept. -/
theorem older_unscheduled_case_is_dropped :
    keepsJurisdiction noticeDay ⟨275, .notScheduled⟩ = false ∧
    keepsJurisdiction noticeDay ⟨300, .notScheduled⟩ = true := by decide

/-! ## Filing window for Adjustment Schedule disputes -/

/-- The dates relevant to a Players Association challenge to an Adjustment Schedule. -/
structure AdjustmentChallenge where
  scheduleTransmittedDay : Nat
  /-- The day the Players Association received the schedule; never before transmittal. -/
  scheduleReceivedDay : Nat
  /-- A later event that the Players Association believes warrants a change. -/
  changeEventDay : Option Nat
  filedDay : Nat
  deriving DecidableEq, Repr

-- Art. VII §12(c)(4): "Within seven (7) days after receiving any set of
-- Adjustment Schedules [...], or within seven (7) days after any event that
-- the Players Association believes warrants a change in any
-- previously-issued Adjustment Schedules".
/-- Returns whether the challenge is timely under Art. VII §12(c)(4). -/
def isTimelyUnderArticleVII (challenge : AdjustmentChallenge) : Bool :=
  let afterReceipt := challenge.scheduleReceivedDay ≤ challenge.filedDay &&
    challenge.filedDay ≤ challenge.scheduleReceivedDay + 7
  let afterEvent := match challenge.changeEventDay with
    | some eventDay => eventDay ≤ challenge.filedDay && challenge.filedDay ≤ eventDay + 7
    | none => false
  afterReceipt || afterEvent

-- Art. XXXII §10(b): "no more than seven (7) days following the transmittal
-- to the Players Association of any of such schedules". §10(a): §10 controls
-- over any conflicting procedure elsewhere in the Agreement.
/-- Returns whether the challenge is timely under Art. XXXII §10(b). -/
def isTimelyUnderArticleXXXII (challenge : AdjustmentChallenge) : Bool :=
  decide (challenge.filedDay ≤ challenge.scheduleTransmittedDay + 7)

/-- A challenge filed five days after a trade that changes a schedule issued
three weeks earlier is timely under Art. VII but barred under Art. XXXII §10(b). -/
theorem event_triggered_challenge_is_barred_by_section_ten :
    let challenge : AdjustmentChallenge := ⟨100, 100, some 116, 121⟩
    isTimelyUnderArticleVII challenge = true ∧
      isTimelyUnderArticleXXXII challenge = false := by decide

/-- A schedule received two days after transmittal gives Art. VII two extra days. -/
theorem receipt_and_transmittal_windows_differ :
    let challenge : AdjustmentChallenge := ⟨100, 102, none, 109⟩
    isTimelyUnderArticleVII challenge = true ∧
      isTimelyUnderArticleXXXII challenge = false := by decide

end NbaCba.ArticleXXXII.Procedure
