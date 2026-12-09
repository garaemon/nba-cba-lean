import NbaCba.Core

/-!
# BRI Expense Ratios and the accounting procedures (Exhibits D and J-2)

Checks Exhibit D against the Art. VII §1(a) provisions that cite it, and the
audit timing of Exhibit J-2 against Art. VII §10(a)(3).

Findings are recorded in `docs/findings/exhibits.md`.
-/

namespace NbaCba.Exhibits.AuditExhibits

open NbaCba

/-! ## Exhibit D -/

/-- The revenue categories of League-related entities in Art. VII §1(a)(1)(ix). -/
-- Art. VII §1(a)(1)(ix)(A)-(F)
inductive LeagueRevenueCategory where
  | internationalTelevision
  | sponsorships
  | nbaEntertainment
  | allStarGame
  | otherSpecialEvents
  | allOtherSources
  deriving DecidableEq, Repr

/-- Returns the Exhibit D ratio of expenses to revenues, in percent, if any. -/
-- Exhibit D, "League Expenses": Sponsorships 19%, NBA Entertainment 35%,
-- International Television 22%, Special Events 100%. The All-Star Game is read
-- as a Special Event because §1(a)(1)(ix)(E) says "other NBA special events".
def findLeagueExpenseRatio : LeagueRevenueCategory → Option Nat
  | .internationalTelevision => some 22
  | .sponsorships => some 19
  | .nbaEntertainment => some 35
  | .allStarGame => some 100
  | .otherSpecialEvents => some 100
  | .allOtherSources => none

/-- Category (F), "all other sources of revenue", has no Exhibit D ratio. -/
theorem otherSources_haveNoRatio :
    findLeagueExpenseRatio .allOtherSources = none := by
  decide

/-- The Exhibit D uniform cap on Team and Related Party expenses, in tenths of a percent. -/
-- Exhibit D, "Uniform Expense Cap 11.1%"
def exhibitDUniformCap : Ratio := Ratio.perMille 111

/-- The cap stated in the body of Art. VII. -/
-- Art. VII §1(a)(6)(v): "eleven and one-tenth percent (11.1%)"
def section1a6vUniformCap : Ratio := ⟨111, 1000, by decide⟩

/-- Exhibit D and Art. VII §1(a)(6)(v) state the same cap. -/
theorem uniformCap_agrees :
    exhibitDUniformCap.numerator = section1a6vUniformCap.numerator ∧
    exhibitDUniformCap.denominator = section1a6vUniformCap.denominator := by
  decide

/-! ## Exhibit J-2 and Art. VII §10(a)(3) -/

/-- Returns the date by which the Accountants must submit the final Audit Report. -/
-- Art. VII §10(a)(3): "by 6:00 p.m. eastern time on the last day of the Salary
-- Cap Year under audit"
def computeSection10Deadline (yearUnderAudit : SalaryCapYear) : Date :=
  ⟨yearUnderAudit.startYear + 1, 6, 30⟩

/-- Returns the last day of the Moratorium Period of a Salary Cap Year. -/
-- Art. I §1(mm): "through 12:00 p.m. eastern time on the following July 6"
def computeMoratoriumEnd (year : SalaryCapYear) : Date := ⟨year.startYear, 7, 6⟩

/-- The J-2 deadline, under either Moratorium Period a reader might pick. -/
-- Exhibit J-2: "prior to the issuance of the Audit Report on or before the
-- last day of the Moratorium Period"
inductive MoratoriumReading where
  /-- The Moratorium Period that starts the Salary Cap Year under audit. -/
  | sameYear
  /-- The Moratorium Period right after the Salary Cap Year under audit ends. -/
  | followingYear
  deriving DecidableEq, Repr

/-- Returns the J-2 issuance date under a reading. -/
def computeJ2Deadline (reading : MoratoriumReading) (yearUnderAudit : SalaryCapYear) : Date :=
  match reading with
  | .sameYear => computeMoratoriumEnd yearUnderAudit
  | .followingYear => computeMoratoriumEnd yearUnderAudit.next

/-- Neither reading of J-2 gives the June 30 deadline of Art. VII §10(a)(3);
the nearer one is six days later. -/
theorem j2Deadline_neverMatchesSection10 (reading : MoratoriumReading)
    (yearUnderAudit : SalaryCapYear) :
    computeJ2Deadline reading yearUnderAudit ≠ computeSection10Deadline yearUnderAudit := by
  cases reading <;> simp [computeJ2Deadline, computeMoratoriumEnd,
    computeSection10Deadline, SalaryCapYear.next]

end NbaCba.Exhibits.AuditExhibits
