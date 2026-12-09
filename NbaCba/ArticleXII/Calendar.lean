import NbaCba.Core

/-!
# Calendar arithmetic for exercise periods and time limits

Articles XII, XIV, and XIX state deadlines as calendar dates ("June 29",
"September 15") and as day counts ("within ninety (90) days"). This module
gives each `Date` a day number in the proleptic Gregorian calendar, a weekday,
and an Eastern-time moment, so that the deadlines compare exactly.

It also models the Art. XLII §2 rule that moves a deadline that falls on a
Saturday, Sunday, or Federal Holiday to the next business day, because the
Art. XII §4 deadlines interact with that rule.
-/

namespace NbaCba.ArticleXII.Calendar

open NbaCba

/-- A day counted from 0001-01-01, which is day 1. -/
structure DayNumber where
  value : Nat
  deriving DecidableEq, Repr

/-- Returns whether the Gregorian calendar makes the year a leap year. -/
def isLeapYear (year : Nat) : Bool :=
  (year % 4 == 0 && year % 100 != 0) || year % 400 == 0

/-- Returns the number of days in a month; any month number outside 1-12 counts as 31 days. -/
def countDaysInMonth (year month : Nat) : Nat :=
  match month with
  | 2 => if isLeapYear year then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- Returns the number of days in the year before the first day of the month. -/
def countDaysBeforeMonth (year : Nat) : Nat → Nat
  | 0 => 0
  | 1 => 0
  | month + 1 => countDaysBeforeMonth year month + countDaysInMonth year month

/-- Returns the number of days from 0001-01-01 up to, but not including, January 1 of the year. -/
def countDaysBeforeYear (year : Nat) : Nat :=
  let previousYear := year - 1
  365 * previousYear + previousYear / 4 - previousYear / 100 + previousYear / 400

/-- Returns the day number of a date. -/
def toDayNumber (date : Date) : DayNumber :=
  ⟨countDaysBeforeYear date.year + countDaysBeforeMonth date.year date.month + date.day⟩

/-- Returns the day number that lies the given number of days later. -/
def addDays (day : DayNumber) (dayCount : Nat) : DayNumber := ⟨day.value + dayCount⟩

/-- The days of the week. -/
inductive Weekday where
  | monday
  | tuesday
  | wednesday
  | thursday
  | friday
  | saturday
  | sunday
  deriving DecidableEq, Repr

/-- Returns the weekday of a day number; day 1 (0001-01-01) is a Monday. -/
def computeWeekday (day : DayNumber) : Weekday :=
  match (day.value + 6) % 7 with
  | 0 => .monday
  | 1 => .tuesday
  | 2 => .wednesday
  | 3 => .thursday
  | 4 => .friday
  | 5 => .saturday
  | _ => .sunday

/-- Returns whether a day is neither a weekend day nor one of the listed Federal Holidays. -/
-- Art. XLII §2
def isBusinessDay (federalHolidays : List DayNumber) (day : DayNumber) : Bool :=
  match computeWeekday day with
  | .saturday | .sunday => false
  | _ => !federalHolidays.contains day

/-- Returns the first business day on or after the day, searching at most `fuel` days ahead. -/
def findBusinessDayFrom (federalHolidays : List DayNumber) (day : DayNumber) : Nat → DayNumber
  | 0 => day
  | fuel + 1 =>
    if isBusinessDay federalHolidays day then day
    else findBusinessDayFrom federalHolidays (addDays day 1) fuel

/--
Returns the day on which a deadline falls after Art. XLII §2 moves it off a
Saturday, Sunday, or Federal Holiday.

At most two weekend days and every listed holiday can block the search, so
`length + 3` steps always reach a business day.
-/
-- Art. XLII §2
def rollDeadlineToBusinessDay (federalHolidays : List DayNumber) (day : DayNumber) :
    DayNumber :=
  findBusinessDayFrom federalHolidays day (federalHolidays.length + 3)

/-- A moment in eastern time: a date and a minute of that day. -/
structure EasternMoment where
  date : Date
  minuteOfDay : Fin 1440
  deriving DecidableEq, Repr

/-- Returns the number of minutes from the start of day 0 to the moment. -/
def EasternMoment.toMinuteNumber (moment : EasternMoment) : Nat :=
  (toDayNumber moment.date).value * 1440 + moment.minuteOfDay.val

/-- Returns the minute number of the given minute of a day number. -/
def toMinuteNumberOfDay (day : DayNumber) (minuteOfDay : Fin 1440) : Nat :=
  day.value * 1440 + minuteOfDay.val

/-- 5:00 p.m., the time of day of most Art. XII §4 and Art. XI deadlines. -/
def fivePm : Fin 1440 := ⟨17 * 60, by decide⟩

/-- 6:00 p.m., the time at which Art. XI §1(a) opens free agent negotiations on June 30. -/
def sixPm : Fin 1440 := ⟨18 * 60, by decide⟩

/-- Midnight at the start of a day. -/
def midnight : Fin 1440 := ⟨0, by decide⟩

/-- Checks the weekday computation against four known dates. -/
theorem knownWeekdays :
    computeWeekday (toDayNumber ⟨2023, 7, 1⟩) = .saturday ∧
    computeWeekday (toDayNumber ⟨2024, 6, 29⟩) = .saturday ∧
    computeWeekday (toDayNumber ⟨2025, 6, 29⟩) = .sunday ∧
    computeWeekday (toDayNumber ⟨2024, 2, 29⟩) = .thursday := by
  decide

end NbaCba.ArticleXII.Calendar
