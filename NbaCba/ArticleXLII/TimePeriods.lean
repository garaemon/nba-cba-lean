import NbaCba.Core

/-!
# Time periods and deadlines

Formalizes Art. XLII §2: a time period counts calendar days, and a deadline
that falls on a Saturday, Sunday, or Federal Holiday moves to the following
business day.

The module gives `Date` a day number so that other articles can add days and
compare dates. The day number counts days from January 1, 2000, and only
supports dates in 2000 or later. Federal Holidays are an input, because the
CBA does not list them.

See `docs/findings/term-expansion-and-g-league.md`.
-/

namespace NbaCba.ArticleXLII.TimePeriods

open NbaCba

/-- A count of days since January 1, 2000 (day 0, a Saturday). -/
structure DayNumber where
  value : Nat
  deriving DecidableEq, Repr

instance : LE DayNumber := ⟨fun left right => left.value ≤ right.value⟩
instance : LT DayNumber := ⟨fun left right => left.value < right.value⟩

instance (left right : DayNumber) : Decidable (left ≤ right) :=
  inferInstanceAs (Decidable (left.value ≤ right.value))

instance (left right : DayNumber) : Decidable (left < right) :=
  inferInstanceAs (Decidable (left.value < right.value))

/-- Returns the day that lies the given number of calendar days later. -/
-- Art. XLII §2: a period includes non-business days.
def DayNumber.addDays (day : DayNumber) (days : Nat) : DayNumber :=
  ⟨day.value + days⟩

/-- Holds when the Gregorian year has 366 days. -/
def isLeapYear (year : Nat) : Bool :=
  (year % 4 == 0 && year % 100 != 0) || year % 400 == 0

/-- Returns the number of leap years in [2000, year). -/
def countLeapYearsSince2000 (year : Nat) : Nat :=
  let lastYear := year - 1
  (lastYear / 4 - 1999 / 4) - (lastYear / 100 - 1999 / 100)
    + (lastYear / 400 - 1999 / 400)

/-- Returns the number of days in the months before the given month (1-12). -/
def countDaysBeforeMonth (month : Nat) (leap : Bool) : Nat :=
  let leapExtra := if leap && month > 2 then 1 else 0
  let cumulative :=
    match month with
    | 1 => 0 | 2 => 31 | 3 => 59 | 4 => 90 | 5 => 120 | 6 => 151
    | 7 => 181 | 8 => 212 | 9 => 243 | 10 => 273 | 11 => 304 | _ => 334
  cumulative + leapExtra

/-- Returns the day number of a date in 2000 or later. -/
def Date.toDayNumber (date : Date) : DayNumber :=
  ⟨365 * (date.year - 2000) + countLeapYearsSince2000 date.year
    + countDaysBeforeMonth date.month (isLeapYear date.year) + (date.day - 1)⟩

/-- Returns the number of days in a year. -/
def countDaysInYear (year : Nat) : Nat := if isLeapYear year then 366 else 365

/-- Returns the month (1-12) whose days contain the given zero-based day of the year. -/
def findMonth (dayOfYear : Nat) (leap : Bool) : Nat :=
  let monthsAfterJanuary := [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
  monthsAfterJanuary.foldl
    (fun found month => if countDaysBeforeMonth month leap ≤ dayOfYear then month else found) 1

/--
Returns the date of a day number. The year search uses 400 years of fuel, so
day numbers past the year 2399 return a date in 2399.
-/
def DayNumber.toDate (day : DayNumber) : Date :=
  let rec locate (year remainingDays : Nat) : Nat → Date
    | 0 => ⟨year, 12, 31⟩
    | fuel + 1 =>
      if remainingDays < countDaysInYear year then
        let month := findMonth remainingDays (isLeapYear year)
        ⟨year, month, remainingDays - countDaysBeforeMonth month (isLeapYear year) + 1⟩
      else locate (year + 1) (remainingDays - countDaysInYear year) fuel
  locate 2000 day.value 400

/-- The days of the week. -/
inductive Weekday where
  | saturday | sunday | monday | tuesday | wednesday | thursday | friday
  deriving DecidableEq, Repr

/-- Returns the day of the week of a day number. -/
def DayNumber.weekday (day : DayNumber) : Weekday :=
  match day.value % 7 with
  | 0 => .saturday | 1 => .sunday | 2 => .monday | 3 => .tuesday
  | 4 => .wednesday | 5 => .thursday | _ => .friday

/-- Holds when a day is a Saturday, a Sunday, or one of the given Federal Holidays. -/
-- Art. XLII §2
def isNonBusinessDay (federalHolidays : List DayNumber) (day : DayNumber) : Bool :=
  day.weekday == .saturday || day.weekday == .sunday || federalHolidays.contains day

/--
Returns the effective deadline: the stated day, or the following business day
when the stated day is not a business day. The search stops after 7 days,
which suffices unless a holiday list contains a whole business week.
-/
-- Art. XLII §2
def rollDeadlineForward (federalHolidays : List DayNumber) (deadline : DayNumber) :
    DayNumber :=
  let rec searchBusinessDay (day : DayNumber) : Nat → DayNumber
    | 0 => day
    | remaining + 1 =>
      if isNonBusinessDay federalHolidays day then
        searchBusinessDay (day.addDays 1) remaining
      else day
  searchBusinessDay deadline 7

/-- Columbus Day 2028, the second Monday of October 2028. -/
def columbusDay2028 : DayNumber := Date.toDayNumber ⟨2028, 10, 9⟩

/-- The day-number function agrees with a known weekday: July 1, 2023 was a Saturday. -/
theorem july1_2023_isSaturday : (Date.toDayNumber ⟨2023, 7, 1⟩).weekday = .saturday := by
  decide

/-- October 15, 2028, the Art. XXXIX §2 option deadline, is a Sunday. -/
theorem sixthSeasonOptionDeadline_isSunday :
    (Date.toDayNumber ⟨2028, 10, 15⟩).weekday = .sunday := by
  decide

/-- Under Art. XLII §2, the Art. XXXIX §2 option deadline moves to Monday, October 16, 2028. -/
theorem sixthSeasonOptionDeadline_rollsToOctober16 :
    rollDeadlineForward [columbusDay2028] (Date.toDayNumber ⟨2028, 10, 15⟩)
      = Date.toDayNumber ⟨2028, 10, 16⟩ := by
  decide

/-- The day-number conversion round-trips on a leap day and on a year end. -/
theorem toDate_roundTrips :
    (Date.toDayNumber ⟨2028, 2, 29⟩).toDate = ⟨2028, 2, 29⟩ ∧
    (Date.toDayNumber ⟨2030, 12, 31⟩).toDate = ⟨2030, 12, 31⟩ ∧
    (Date.toDayNumber ⟨2027, 3, 1⟩).toDate = ⟨2027, 3, 1⟩ := by
  decide

end NbaCba.ArticleXLII.TimePeriods
