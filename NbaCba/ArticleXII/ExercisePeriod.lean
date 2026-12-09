import NbaCba.Core
import NbaCba.ArticleXII.Calendar
import NbaCba.ArticleXII.OptionClauses

/-!
# Option exercise periods

Formalizes Art. XII §4 (the deadlines for exercising an Option or ETO) and its
interaction with three other rules:

- The §2(a) rule that an Option with language (B) may not be exercisable
  before the day after the Team's last game of the Season.
- The Art. XI §4(b) Qualifying Offer, which decides whether a player "would
  become a Restricted Free Agent".
- The Art. XLII §2 rule that moves a deadline off a weekend or holiday.

See findings OPT-1 to OPT-3 in `docs/findings/options-and-integrity.md`.
-/

namespace NbaCba.ArticleXII.ExercisePeriod

open NbaCba
open NbaCba.ArticleXII.Calendar
open NbaCba.ArticleXII.OptionClauses

/-- A deadline, as a minute number in eastern time. -/
inductive Deadline where
  /-- "by 5:00 p.m. ... on the June 29": the named minute itself is still timely. -/
  | atOrBefore (minuteNumber : Nat)
  /-- "prior to the June 25": the named minute is already late. -/
  | strictlyBefore (minuteNumber : Nat)
  deriving DecidableEq, Repr

/-- Returns whether an exercise at the given minute meets the deadline. -/
def Deadline.isMetAt : Deadline → Nat → Bool
  | .atOrBefore limit, minute => minute ≤ limit
  | .strictlyBefore limit, minute => minute < limit

/-! ## OPT-2: "would become a Restricted Free Agent" -/

/--
The facts that bear on whether a player "would become a Restricted Free Agent
if the Option were not exercised".
-/
-- Art. XII §4; Art. XI §4(b)
structure RestrictedFreeAgencyFacts where
  /-- Three or fewer Years of Service, or completing a Two-Way Contract (Art. XI §4(b)(i)-(ii)). -/
  eligibleForQualifyingOffer : Bool
  /-- The Prior Team's choice, which Art. XI §4(b) lets it make through 5:00 p.m. on June 29. -/
  teamWouldMakeQualifyingOffer : Bool
  deriving DecidableEq, Repr

/-- The two readings of "would become a Restricted Free Agent". -/
inductive RestrictedFreeAgencyReading where
  /-- The player is eligible for a Qualifying Offer. -/
  | eligibility
  /-- The Team would in fact make the Qualifying Offer, which Art. XI §4(b) requires. -/
  | qualifyingOfferMade
  deriving DecidableEq, Repr

/-- Returns whether the player "would become a Restricted Free Agent" under a reading. -/
-- Art. XII §4; Art. XI §4(b)
def wouldBecomeRestrictedFreeAgent :
    RestrictedFreeAgencyReading → RestrictedFreeAgencyFacts → Bool
  | .eligibility, facts => facts.eligibleForQualifyingOffer
  | .qualifyingOfferMade, facts =>
    facts.eligibleForQualifyingOffer && facts.teamWouldMakeQualifyingOffer

/-- A right whose exercise §4 times. -/
-- Art. XII §4
inductive ExercisableRight where
  | eto
  | teamOption
  | playerOption (facts : RestrictedFreeAgencyFacts)
  deriving DecidableEq, Repr

/-- Returns the minute number of 5:00 p.m. on June 29 of the year. -/
def computeJune29FivePm (year : Nat) : Nat :=
  toMinuteNumberOfDay (toDayNumber ⟨year, 6, 29⟩) fivePm

/--
Returns the §4 deadline for exercising a right that covers the Season (or
Effective Season) starting in the given year, before any Art. XLII §2 move.
-/
-- Art. XII §4
def computeDeadline (reading : RestrictedFreeAgencyReading) (right : ExercisableRight)
    (seasonStartYear : Nat) : Deadline :=
  match right with
  | .playerOption facts =>
    if wouldBecomeRestrictedFreeAgent reading facts then
      .strictlyBefore (toMinuteNumberOfDay (toDayNumber ⟨seasonStartYear, 6, 25⟩) midnight)
    else
      .atOrBefore (computeJune29FivePm seasonStartYear)
  | .eto | .teamOption => .atOrBefore (computeJune29FivePm seasonStartYear)

/-- A player Option of an eligible player whose Team will not make a Qualifying Offer. -/
def optionOfEligiblePlayerWithoutQualifyingOffer : ExercisableRight :=
  .playerOption ⟨true, false⟩

/-- Noon on June 27, 2026, between the two candidate deadlines. -/
def noonJune27 : Nat := toMinuteNumberOfDay (toDayNumber ⟨2026, 6, 27⟩) ⟨12 * 60, by decide⟩

/--
Finding OPT-2: an exercise at noon on June 27 is late under the eligibility
reading and timely under the Qualifying Offer reading. Under the second
reading, the timeliness depends on a Team decision that may come after the
exercise.
-/
theorem playerOptionTimelinessDependsOnLaterQualifyingOffer :
    (computeDeadline .eligibility optionOfEligiblePlayerWithoutQualifyingOffer 2026).isMetAt
        noonJune27 = false ∧
      (computeDeadline .qualifyingOfferMade optionOfEligiblePlayerWithoutQualifyingOffer
        2026).isMetAt noonJune27 = true ∧
      (computeDeadline .qualifyingOfferMade (.playerOption ⟨true, true⟩) 2026).isMetAt
        noonJune27 = false := by
  decide

/-! ## OPT-1: Options with language (B) -/

/--
Returns the first minute at which the player may exercise an Option, if
§2(a) sets one: language (B) bars exercise before the day after the Team's
last game of the Season before the Option Year.
-/
-- Art. XII §2(a), sentence after (B)
def computeEarliestExerciseMinute (protection : PlayerOptionYearProtection)
    (teamLastGame : Date) : Option Nat :=
  match protection with
  | .protectedWithLanguageB =>
    some (toMinuteNumberOfDay (addDays (toDayNumber teamLastGame) 1) midnight)
  | .unprotected | .protectedWithLanguageA => none

/-- Returns whether a player Option may be exercised at the given minute. -/
-- Art. XII §2(a), §4
def isWithinExerciseWindow (reading : RestrictedFreeAgencyReading)
    (facts : RestrictedFreeAgencyFacts) (protection : PlayerOptionYearProtection)
    (teamLastGame : Date) (seasonStartYear minute : Nat) : Bool :=
  let opened :=
    match computeEarliestExerciseMinute protection teamLastGame with
    | some earliest => earliest ≤ minute
    | none => true
  opened && (computeDeadline reading (.playerOption facts) seasonStartYear).isMetAt minute

/-- An eligible player whose Team would make a Qualifying Offer, so both readings agree. -/
def restrictedFreeAgentFacts : RestrictedFreeAgencyFacts := ⟨true, true⟩

/--
Finding OPT-1: if the Team's last game is on June 24, a player Option with
language (B) for a player who would become a Restricted Free Agent has no
minute at which it may be exercised.
-/
theorem languageBOptionHasEmptyWindowAfterLateFinals (reading : RestrictedFreeAgencyReading)
    (minute : Nat) :
    isWithinExerciseWindow reading restrictedFreeAgentFacts .protectedWithLanguageB
      ⟨2027, 6, 24⟩ 2027 minute = false := by
  have opening :
      toMinuteNumberOfDay (addDays (toDayNumber ⟨2027, 6, 24⟩) 1) midnight =
        toMinuteNumberOfDay (toDayNumber ⟨2027, 6, 25⟩) midnight := by decide
  cases reading <;>
    simp [isWithinExerciseWindow, computeEarliestExerciseMinute, computeDeadline,
      wouldBecomeRestrictedFreeAgent, restrictedFreeAgentFacts, Deadline.isMetAt, opening] <;>
    omega

/--
Finding OPT-1, second case: without the Restricted Free Agent rule, a last game
on June 29 leaves no minute either, because the window opens at midnight of
June 30 and the deadline is 5:00 p.m. on June 29.
-/
theorem languageBOptionHasEmptyWindowAfterJune29Finals (minute : Nat) :
    isWithinExerciseWindow .eligibility ⟨false, false⟩ .protectedWithLanguageB
      ⟨2027, 6, 29⟩ 2027 minute = false := by
  have opening :
      toMinuteNumberOfDay (addDays (toDayNumber ⟨2027, 6, 29⟩) 1) midnight =
        computeJune29FivePm 2027 + 7 * 60 := by decide
  simp [isWithinExerciseWindow, computeEarliestExerciseMinute, computeDeadline,
    wouldBecomeRestrictedFreeAgent, Deadline.isMetAt, opening]
  omega

/-! ## OPT-3: Art. XLII §2 moves the June 29 deadline -/

/--
Returns the June 29, 5:00 p.m. deadline of §4 after Art. XLII §2 moves it to
the next business day.
-/
-- Art. XII §4; Art. XLII §2
def computeRolledJune29Deadline (federalHolidays : List DayNumber) (year : Nat) : Nat :=
  toMinuteNumberOfDay (rollDeadlineToBusinessDay federalHolidays (toDayNumber ⟨year, 6, 29⟩))
    fivePm

/-- Returns the minute at which Art. XI §1(a)(i)-(ii) lets free agents begin to negotiate. -/
-- Art. XI §1(a)(i), (ii)
def computeNegotiationStart (year : Nat) : Nat :=
  toMinuteNumberOfDay (toDayNumber ⟨year, 6, 30⟩) sixPm

/-- Returns the first minute of the Salary Cap Year that starts in the year. -/
-- Art. I §1(nnn)
def computeSalaryCapYearStart (year : Nat) : Nat :=
  toMinuteNumberOfDay (toDayNumber ⟨year, 7, 1⟩) midnight

/-- The Federal Holidays near the end of June and start of July 2024. -/
def federalHolidays2024 : List DayNumber :=
  [toDayNumber ⟨2024, 6, 19⟩, toDayNumber ⟨2024, 7, 4⟩]

/--
Finding OPT-3: June 29, 2024 was a Saturday, so Art. XLII §2 moves the §4
deadline to 5:00 p.m. on Monday, July 1, 2024. That is after free agent
negotiations open at 6:00 p.m. on June 30 and after the 2024-25 Salary Cap
Year begins.
-/
theorem rolledDeadline2024FollowsFreeAgencyOpening :
    computeRolledJune29Deadline federalHolidays2024 2024 =
        toMinuteNumberOfDay (toDayNumber ⟨2024, 7, 1⟩) fivePm ∧
      computeNegotiationStart 2024 < computeRolledJune29Deadline federalHolidays2024 2024 ∧
      computeSalaryCapYearStart 2024 < computeRolledJune29Deadline federalHolidays2024 2024 := by
  decide

/-- In 2023, with June 29 on a Thursday, the deadline precedes the opening of free agency. -/
theorem deadline2023PrecedesFreeAgencyOpening :
    computeRolledJune29Deadline [] 2023 < computeNegotiationStart 2023 := by
  decide

end NbaCba.ArticleXII.ExercisePeriod
