import NbaCba.Core
import NbaCba.ArticleXLII.TimePeriods

/-!
# Term of Agreement and early termination

Formalizes Art. XXXIX §§1-9 as dates: when the Agreement ends under each
termination right, and which Salary Cap Year is then the last one in force.

The module then checks Art. VII §2(a)(3), which names a fixed final Salary
Cap Year for its audit true-up, against the termination dates that
Art. XXXIX allows.

See `docs/findings/term-expansion-and-g-league.md`.
-/

namespace NbaCba.ArticleXXXIX.Termination

open NbaCba
open NbaCba.ArticleXLII.TimePeriods

/-- The first day of the Agreement. -/
-- Art. XXXIX §1
def agreementStartDate : Date := ⟨2023, 7, 1⟩

/-- The last day of the Agreement unless it ends early. -/
-- Art. XXXIX §1
def scheduledExpirationDate : Date := ⟨2030, 6, 30⟩

/-- The way in which the Agreement ends, with the dates each way depends on. -/
-- Art. XXXIX §§1-9
inductive Ending where
  /-- The Agreement runs through June 30, 2030. -/
  | expiration
  /-- Either party exercises the option to end the Agreement on June 30, 2029. -/
  | sixthSeasonOption
  /-- The Players Association serves notice after an anti-collusion finding. -/
  | antiCollusion (noticeServed : Date)
  /-- The NBA ends the Agreement before the first Season of the Successor Agreements. -/
  | nationalTvRevenues (firstSuccessorSeason : Season)
  /-- The NBA delivers notice after a Force Majeure Event. -/
  | forceMajeure (noticeDelivered : Date)
  /-- A court invalidates part of Article VII, X, XI, or XIV; the notice names the date. -/
  | courtInvalidation (namedTerminationDate : Date)
  /-- A party exercises the League Financial Results option after a Trigger Salary Cap Year. -/
  | leagueFinancialResults (trigger : SalaryCapYear)
  /-- A party exercises the Designated Share option after a Trigger Salary Cap Year. -/
  | designatedShare (trigger : SalaryCapYear)
  /-- A party serves notice after a League-related entity transaction. -/
  | leagueEntityTransaction (noticeServed : Date)
  deriving Repr

/--
Returns the first June 30 strictly after the given date. The text says "the
June 30 immediately following"; a notice served on June 30 itself is read
to point at the next year's June 30.
-/
def findJune30After (date : Date) : Date :=
  if date.month < 6 ∨ (date.month = 6 ∧ date.day < 30) then ⟨date.year, 6, 30⟩
  else ⟨date.year + 1, 6, 30⟩

/-- Returns the June 30 on which a Salary Cap Year ends. -/
def findLastDayOfSalaryCapYear (year : SalaryCapYear) : Date := ⟨year.startYear + 1, 6, 30⟩

/-- Returns the last day on which the Agreement is in force. -/
-- Art. XXXIX §§1-9
def computeLastDayInForce : Ending → Date
  | .expiration => scheduledExpirationDate
  -- §2
  | .sixthSeasonOption => ⟨2029, 6, 30⟩
  -- §3(b)
  | .antiCollusion noticeServed => findJune30After noticeServed
  -- §4(b)
  | .nationalTvRevenues firstSuccessorSeason => ⟨firstSuccessorSeason.startYear, 6, 30⟩
  -- §5(d): "as of the sixtieth (60th) day following delivery"
  | .forceMajeure noticeDelivered =>
    ((Date.toDayNumber noticeDelivered).addDays 60).toDate
  -- §6
  | .courtInvalidation namedTerminationDate => namedTerminationDate
  -- §7(ii), §8(ii): "the June 30 of the Salary Cap Year immediately following"
  | .leagueFinancialResults trigger => findLastDayOfSalaryCapYear trigger.next
  | .designatedShare trigger => findLastDayOfSalaryCapYear trigger.next
  -- §9: the next June 30, or the first June 30 at least 60 days after notice
  | .leagueEntityTransaction noticeServed =>
    let nextJune30 := findJune30After noticeServed
    let earliestAllowed := (Date.toDayNumber noticeServed).addDays 60
    if earliestAllowed ≤ Date.toDayNumber nextJune30 then nextJune30
    else ⟨nextJune30.year + 1, 6, 30⟩

/-- Returns the Salary Cap Year that contains the given date. -/
def findSalaryCapYear (date : Date) : SalaryCapYear :=
  if date.month ≥ 7 then ⟨date.year⟩ else ⟨date.year - 1⟩

/-- Returns the last Salary Cap Year in which the Agreement is in force. -/
def findLastSalaryCapYearInForce (ending : Ending) : SalaryCapYear :=
  findSalaryCapYear (computeLastDayInForce ending)

/--
Holds when Article XXXIX calls the termination power an "option". Sections 2,
7, and 8 say "option"; Sections 3-6 and 9 say "right".
-/
-- Art. XXXIX §§2-9 wording
def isTerminationOption : Ending → Bool
  | .sixthSeasonOption | .leagueFinancialResults _ | .designatedShare _ => true
  | _ => false

/-- Holds when the Agreement ends because a party exercised an Article XXXIX power. -/
def isEarlyTermination : Ending → Bool
  | .expiration => false
  | _ => true

/-! ## Art. VII §2(a)(3): the final-year audit true-up -/

/--
Returns the Salary Cap Year that Art. VII §2(a)(3) treats as final, read
literally: 2029-30, or 2028-29 "if either the NBA or Players Association
exercises its option to terminate this Agreement pursuant to Article XXXIX".
In that year the true-up applies to the current Salary Cap, not the next one.
-/
-- Art. VII §2(a)(3)
def selectLiteralTrueUpFinalYear (ending : Ending) : SalaryCapYear :=
  if isTerminationOption ending then ⟨2028⟩ else ⟨2029⟩

/-- Holds when the literal final year of §2(a)(3) is the last Salary Cap Year in force. -/
def trueUpFinalYearMatches (ending : Ending) : Prop :=
  selectLiteralTrueUpFinalYear ending = findLastSalaryCapYearInForce ending

instance (ending : Ending) : Decidable (trueUpFinalYearMatches ending) :=
  inferInstanceAs (Decidable (_ = _))

/-- The literal rule fits the two endings its drafters named. -/
theorem trueUpFinalYear_fitsExpirationAndSixthSeasonOption :
    trueUpFinalYearMatches .expiration ∧ trueUpFinalYearMatches .sixthSeasonOption := by
  decide +kernel

/--
A §7 termination after Trigger Salary Cap Year 2025-26 ends the Agreement on
June 30, 2027, so 2026-27 is the last Salary Cap Year in force. Art. VII
§2(a)(3) still names 2028-29 as the final year, which lies after the
Agreement has ended.
-/
theorem leagueFinancialResults2025_trueUpNamesWrongYear :
    findLastSalaryCapYearInForce (.leagueFinancialResults ⟨2025⟩) = ⟨2026⟩ ∧
    selectLiteralTrueUpFinalYear (.leagueFinancialResults ⟨2025⟩) = ⟨2028⟩ := by
  decide +kernel

/--
A Force Majeure termination is a "right", not an "option", so Art. VII
§2(a)(3) names 2029-30 as the final year. A notice delivered on
March 15, 2027 ends the Agreement on May 14, 2027, inside 2026-27.
-/
theorem forceMajeure2027_trueUpNamesWrongYear :
    computeLastDayInForce (.forceMajeure ⟨2027, 3, 15⟩) = ⟨2027, 5, 14⟩ ∧
    findLastSalaryCapYearInForce (.forceMajeure ⟨2027, 3, 15⟩) = ⟨2026⟩ ∧
    selectLiteralTrueUpFinalYear (.forceMajeure ⟨2027, 3, 15⟩) = ⟨2029⟩ := by
  decide +kernel

/-! ## Reach of the §7 and §8 options over the term -/

/-- Holds when a §7 option for the trigger year ends the Agreement before June 30, 2030. -/
def financialResultsOptionShortensTerm (trigger : SalaryCapYear) : Prop :=
  Date.toDayNumber (computeLastDayInForce (.leagueFinancialResults trigger))
    < Date.toDayNumber scheduledExpirationDate

instance (trigger : SalaryCapYear) : Decidable (financialResultsOptionShortensTerm trigger) :=
  inferInstanceAs (Decidable (_ < _))

/--
Only Trigger Salary Cap Years 2023-24 through 2027-28 can shorten the term.
For 2028-29 the option date is the scheduled expiration, and for 2029-30 it
falls after the Agreement has expired.
-/
theorem financialResultsOption_reachesOnlyFirstFiveTriggerYears :
    financialResultsOptionShortensTerm ⟨2023⟩ ∧
    financialResultsOptionShortensTerm ⟨2027⟩ ∧
    ¬ financialResultsOptionShortensTerm ⟨2028⟩ ∧
    ¬ financialResultsOptionShortensTerm ⟨2029⟩ := by
  decide +kernel

/-- A 2027-28 trigger ends the Agreement on the same day as the §2 option. -/
theorem financialResults2027_coincidesWithSixthSeasonOption :
    computeLastDayInForce (.leagueFinancialResults ⟨2027⟩)
      = computeLastDayInForce .sixthSeasonOption := by
  decide +kernel

/-! ## §9: the 60-day floor on the termination date -/

/-- A §9 notice served on May 15, 2026 cannot end the Agreement on June 30, 2026. -/
theorem leagueEntityNoticeInMay_skipsToNextYear :
    computeLastDayInForce (.leagueEntityTransaction ⟨2026, 5, 15⟩) = ⟨2027, 6, 30⟩ := by
  decide +kernel

/-- A §9 notice served on April 1, 2026 ends the Agreement on June 30, 2026. -/
theorem leagueEntityNoticeInApril_endsSameYear :
    computeLastDayInForce (.leagueEntityTransaction ⟨2026, 4, 1⟩) = ⟨2026, 6, 30⟩ := by
  decide +kernel

end NbaCba.ArticleXXXIX.Termination
