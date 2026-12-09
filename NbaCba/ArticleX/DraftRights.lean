import NbaCba.Core

/-!
# Draft rights, Required Tenders, and Non-NBA Signings (Art. X §4, §5, §10)

This module models:

- the Required Tender deadlines of Art. X §4(a) and the Rookie Free Agent
  dates of Art. X §4(e);
- the "twelve-month period from August 1 to July 30" of Art. X §5(a)(ii);
- the notice and tender rules of Art. X §5(b) and §5(c);
- the deadlines of a Combine-Related Eligibility Dispute (Art. X §10).

Calendar days inside a year are `MonthDay` values of a non-leap year.

Findings are recorded in `docs/findings/conduct-term-and-draft.md`.
-/

namespace NbaCba.ArticleX.DraftRights

open NbaCba

/-- A day of a non-leap calendar year. -/
structure MonthDay where
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Returns the number of days in a month of a non-leap year. -/
def countDaysInMonth : Nat → Nat
  | 2 => 28
  | 4 => 30
  | 6 => 30
  | 9 => 30
  | 11 => 30
  | _ => 31

/-- Returns the sort key of a day, so that earlier days have smaller keys. -/
def toSortKey (date : MonthDay) : Nat := date.month * 100 + date.day

/-- Returns whether the first day is on or before the second. -/
def isOnOrBefore (left right : MonthDay) : Bool := toSortKey left ≤ toSortKey right

/-- Returns the next calendar day. December 31 wraps to January 1. -/
def computeNextDay (date : MonthDay) : MonthDay :=
  if date.day < countDaysInMonth date.month then ⟨date.month, date.day + 1⟩
  else if date.month < 12 then ⟨date.month + 1, 1⟩
  else ⟨1, 1⟩

/-- Lists every day of a non-leap year in order. -/
def listDaysOfYear : List MonthDay :=
  (List.range 12).flatMap fun monthIndex =>
    (List.range (countDaysInMonth (monthIndex + 1))).map fun dayIndex =>
      ⟨monthIndex + 1, dayIndex + 1⟩

/-! ## Required Tender deadlines (Art. X §4(a), §4(e)) -/

-- Art. X §4(a)(i)-(iii)
/-- The pick categories that Art. X §4(a) gives different tender deadlines. -/
inductive PickCategory where
  | firstRound
  | secondRoundBefore2024Draft
  | secondRound2024DraftOrLater
  deriving DecidableEq, Repr

-- Art. X §4(a): "(i) on or before the July 15 ... (ii) in the two (2) weeks
-- before the September 5 ... or (iii) on or before the August 5".
/-- Returns whether a Required Tender on the given day meets Art. X §4(a), read literally.

The Draft precedes July 10 (Art. X §2), so every day from July 10 onward
follows the Draft. Two weeks before September 5 runs from August 22 through
September 4. -/
def isTimelyTenderLiterally (category : PickCategory) (tenderDay : MonthDay) : Bool :=
  match category with
  | .firstRound => isOnOrBefore tenderDay ⟨7, 15⟩
  | .secondRoundBefore2024Draft =>
    isOnOrBefore ⟨8, 22⟩ tenderDay && isOnOrBefore tenderDay ⟨9, 4⟩
  | .secondRound2024DraftOrLater => isOnOrBefore tenderDay ⟨8, 5⟩

-- Art. I §1(ddd)(i): delivered "on or before the date specified in Article X".
/-- Returns the last tender day under the "on or before the date" reading of Art. I §1(ddd). -/
def computeLastTenderDayByDefinition : PickCategory → MonthDay
  | .firstRound => ⟨7, 15⟩
  | .secondRoundBefore2024Draft => ⟨9, 5⟩
  | .secondRound2024DraftOrLater => ⟨8, 5⟩

-- Art. X §4(e)
/-- Returns the day an unsigned, untendered pick becomes a Rookie Free Agent. -/
def computeRookieFreeAgentDay : PickCategory → MonthDay
  | .firstRound => ⟨7, 16⟩
  | .secondRoundBefore2024Draft => ⟨9, 6⟩
  | .secondRound2024DraftOrLater => ⟨8, 6⟩

/-- Returns whether the Team still has an open tender window or rights on the day. -/
def isCoveredBySection4 (category : PickCategory) (day : MonthDay) : Bool :=
  isTimelyTenderLiterally category day ||
    isOnOrBefore (computeRookieFreeAgentDay category) day

/-- For the two categories with a single deadline, §4(e) starts the day after §4(a) ends. -/
theorem free_agency_follows_deadline_for_single_date_categories :
    computeRookieFreeAgentDay .firstRound = computeNextDay ⟨7, 15⟩ ∧
    computeRookieFreeAgentDay .secondRound2024DraftOrLater = computeNextDay ⟨8, 5⟩ := by
  decide

/-- For a pre-2024 Second Round Pick, September 5 is neither a tender day nor a free agency day. -/
theorem september_fifth_is_orphaned :
    isTimelyTenderLiterally .secondRoundBefore2024Draft ⟨9, 5⟩ = false ∧
    isOnOrBefore (computeRookieFreeAgentDay .secondRoundBefore2024Draft) ⟨9, 5⟩ = false := by
  decide

/-- Art. I §1(ddd) accepts an August 1 tender to a pre-2024 Second Round Pick; Art. X §4(a)(ii) does not. -/
theorem early_tender_accepted_by_definition_but_not_by_window :
    isOnOrBefore ⟨8, 1⟩ (computeLastTenderDayByDefinition .secondRoundBefore2024Draft) = true ∧
    isTimelyTenderLiterally .secondRoundBefore2024Draft ⟨8, 1⟩ = false := by
  decide

/-! ## The notice period of Art. X §5(a)(ii) -/

-- Art. X §5(a)(ii): "the twelve-month period from August 1 to July 30".
/-- Returns the calendar year in which the notice period that contains the day starts.

A day from August 1 through December 31 lies in the period starting that
year. A day from January 1 through July 30 lies in the period that started
the previous year, which the result reports as an offset of one. July 31
lies in no period. -/
def findNoticePeriodOffset (date : MonthDay) : Option Nat :=
  if isOnOrBefore ⟨8, 1⟩ date then some 0
  else if isOnOrBefore date ⟨7, 30⟩ then some 1
  else none

/-- July 31 falls in no "twelve-month period from August 1 to July 30". -/
theorem july_thirty_first_is_in_no_notice_period :
    findNoticePeriodOffset ⟨7, 31⟩ = none := by
  decide

/-- July 31 is the only day of the year outside every notice period. -/
theorem only_july_thirty_first_is_uncovered :
    listDaysOfYear.filter (fun date => (findNoticePeriodOffset date).isNone)
      = [⟨7, 31⟩] := by
  decide +kernel

/-- The named "twelve-month period" holds 364 days, not 365. -/
theorem notice_period_is_one_day_short :
    (listDaysOfYear.filter (fun date => (findNoticePeriodOffset date).isSome)).length
      = 364 := by
  decide +kernel

/-! ## Notice of availability (Art. X §5(b), §5(c)) -/

-- Art. X §5(b)(ii): the player notifies "by July 1 of any year following
-- 2023" that "by August 1 of such year he will ... be under no contractual
-- or other legal impediment", "provided that on such August 1 the player is
-- in fact under no such ... impediment".
/-- A timely notice by a drafted player who signed with a non-NBA team. -/
structure AvailabilityNotice where
  /-- Whether the player is in fact free of every impediment on the clearance date. -/
  isFreeOnClearanceDate : Bool
  deriving DecidableEq, Repr

-- Art. X §5(b)
/-- Returns whether §5(b) requires a Required Tender for the Team to keep its rights. -/
def isTenderRequiredUnderB (notice : AvailabilityNotice) : Bool :=
  notice.isFreeOnClearanceDate

-- Art. X §5(c): "If the player gives the required notice by July 1 of any
-- year, and the Team ... fails to make a Required Tender by ... August 10
-- ..., the player shall thereupon become a Rookie Free Agent."
/-- Returns whether §5(c), read literally, makes the player a Rookie Free Agent. -/
def becomesRookieFreeAgentUnderC (_notice : AvailabilityNotice) (tendered : Bool) : Bool :=
  !tendered

/-- §5(c) frees a player whom §5(b) did not require the Team to tender. -/
theorem section_5c_frees_player_without_section_5b_duty :
    let notice : AvailabilityNotice := ⟨false⟩
    isTenderRequiredUnderB notice = false ∧
      becomesRookieFreeAgentUnderC notice false = true := by
  decide

/-! ## Combine-Related Eligibility Disputes (Art. X §10) -/

-- Art. X §10(c)-(f). Days are counted on one line, with the Draft on `draftDay`.
/-- The dates of one Combine-Related Eligibility Dispute. -/
structure DisputeTimeline where
  draftDay : Nat
  determinationDay : Nat
  filingDay : Nat
  nbaSubmissionDay : Nat
  hearingDay : Nat
  decisionDay : Nat
  deriving DecidableEq, Repr

-- Art. X §10(c): determination "no later than the day that is ten (10) days
-- prior to the date of such Draft"; §10(d): filing "within two (2) days",
-- NBA materials "no later than the second day following"; §10(e): hearing
-- "within three (3) days"; §10(f): decision "within one (1) day".
/-- Holds when every step meets its Art. X §10 deadline. -/
def IsTimely (timeline : DisputeTimeline) : Prop :=
  timeline.determinationDay + 10 ≤ timeline.draftDay ∧
  timeline.determinationDay ≤ timeline.filingDay ∧
  timeline.filingDay ≤ timeline.determinationDay + 2 ∧
  timeline.nbaSubmissionDay ≤ timeline.filingDay + 2 ∧
  timeline.hearingDay ≤ timeline.nbaSubmissionDay + 3 ∧
  timeline.decisionDay ≤ timeline.hearingDay + 1

/-- A timely dispute is decided at least two days before the Draft. -/
theorem timely_dispute_is_decided_before_draft (timeline : DisputeTimeline)
    (timely : IsTimely timeline) :
    timeline.decisionDay + 2 ≤ timeline.draftDay := by
  unfold IsTimely at timely
  omega

end NbaCba.ArticleX.DraftRights
