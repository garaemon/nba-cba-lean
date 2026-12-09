import NbaCba.Core

/-!
# Accounting procedures and Players Association audits

Formalizes the timing rules of Art. VII §10 and §11, and the choice of the
Governing Audit Report in §12(a)(18):

- The Audit Report deadline (§10(a)(3)) against the year it describes
  (§10(a)(1), (4)) and against Exhibit J-2.
- The Interim Audit Report path and the Governing Audit Report
  (§10(a)(4), §12(a)(11), §12(a)(18)).
- The installments of an audit-error correction (§10(g)).
- The Players Association audit cascade and its deadlines (§11(a), (g)).

Findings are recorded in `docs/findings/designated-share-and-accounting.md`.
-/

namespace NbaCba.ArticleVII.Accounting

open NbaCba

/-! ## §10(a): when the Audit Report is due, and which year it describes -/

/-- Returns the Salary Cap Year that contains the date (July 1 through June 30). -/
-- Art. I §1 "Salary Cap Year"
def findSalaryCapYear (date : Date) : SalaryCapYear :=
  if 7 ≤ date.month then ⟨date.year⟩ else ⟨date.year - 1⟩

/-- Returns the last day of the Salary Cap Year under audit, when the final Audit Report is due. -/
-- Art. VII §10(a)(3)
def computeAuditReportDeadline (yearUnderAudit : SalaryCapYear) : Date :=
  ⟨yearUnderAudit.startYear + 1, 6, 30⟩

/-- Returns the Salary Cap Year "immediately preceding" the given date. -/
-- Art. VII §10(a)(1): BRI "for the immediately preceding Salary Cap Year"
def findImmediatelyPrecedingYear (date : Date) : SalaryCapYear :=
  ⟨(findSalaryCapYear date).startYear - 1⟩

/-- Returns the last day of the Moratorium Period that follows the year under audit. -/
-- Art. I §1(mm); Exhibit J-2 ("on or before the last day of the Moratorium Period")
def computeExhibitJ2IssuanceDate (yearUnderAudit : SalaryCapYear) : Date :=
  ⟨yearUnderAudit.startYear + 1, 7, 6⟩

/--
On the §10(a)(3) deadline for the 2023-24 audit, the current Salary Cap Year
is still 2023-24. So "the immediately preceding Salary Cap Year" of §10(a)(1)
names 2022-23, not the year under audit.
-/
theorem precedingYearAtDeadlineIsNotYearUnderAudit :
    findSalaryCapYear (computeAuditReportDeadline ⟨2023⟩) = ⟨2023⟩ ∧
      findImmediatelyPrecedingYear (computeAuditReportDeadline ⟨2023⟩) = ⟨2022⟩ := by
  decide

/--
Exhibit J-2 places the Audit Report issuance on July 6, in the next Salary
Cap Year, after the §10(a)(3) deadline that triggers the Interim Audit Report.
On that date the "immediately preceding Salary Cap Year" is the year under
audit, which suggests both texts date from an older, later deadline.
-/
theorem exhibitJ2DateFallsInNextYear :
    findSalaryCapYear (computeExhibitJ2IssuanceDate ⟨2023⟩) = ⟨2024⟩ ∧
      findImmediatelyPrecedingYear (computeExhibitJ2IssuanceDate ⟨2023⟩) = ⟨2023⟩ := by
  decide

/-! ## §10(a)(4), §12(a)(18): the Governing Audit Report -/

/-- How the audit of a Salary Cap Year proceeds. -/
-- Art. VII §10(a)(3)-(4)
inductive AuditPath where
  /-- The final Audit Report arrives by 6:00 p.m. on the last day of the year. -/
  | finalOnTime
  /-- An Interim Audit Report issues; the final report may or may not arrive in time. -/
  | interimIssued (finalBeforeChallengePeriodEnds : Bool)
  deriving DecidableEq, Repr

/-- The two reports that can govern the §12 calculations. -/
-- Art. VII §12(a)(18)
inductive GoverningAuditReport where
  | auditReport
  | interimDesignatedShareAuditReport
  deriving DecidableEq, Repr

/-- Returns the Governing Audit Report for an audit path. -/
-- Art. VII §12(a)(11), §12(a)(18); §10(a)(4) last paragraph
def selectGoverningAuditReport : AuditPath → GoverningAuditReport
  | .finalOnTime => .auditReport
  | .interimIssued true => .auditReport
  | .interimIssued false => .interimDesignatedShareAuditReport

/-! ## §10(g): correcting an audit error -/

/-- Two readings of "in equal annual amounts over the then-current and subsequent Salary Cap Years". -/
-- Art. VII §10(g)
inductive InstallmentReading where
  /-- Spread over the current year and every remaining year of the Agreement. -/
  | throughFinalYear
  /-- Spread over the current year and the one that follows it. -/
  | currentAndNextYear
  deriving DecidableEq, Repr

/-- The last Salary Cap Year of the Agreement, absent early termination. -/
-- Art. XXXIX §1
def finalSalaryCapYear : SalaryCapYear := ⟨2029⟩

/-- Returns the number of annual installments under a reading. -/
-- Art. VII §10(g)
def countInstallments (reading : InstallmentReading) (currentYear : SalaryCapYear) : Nat :=
  match reading with
  | .throughFinalYear => finalSalaryCapYear.startYear + 1 - currentYear.startYear
  | .currentAndNextYear => 2

/-- Returns the part of a correction added to (or removed from) BRI in the current year. -/
-- Art. VII §10(g)
def computeCurrentInstallment (reading : InstallmentReading) (currentYear : SalaryCapYear)
    (correctionWithInterest : Dollars) : Dollars :=
  ⟨correctionWithInterest.amount / countInstallments reading currentYear⟩

/-- A $60 million correction found in 2024-25 adds $10 million or $30 million to 2024-25 BRI. -/
theorem installmentReadingsDiffer :
    computeCurrentInstallment .throughFinalYear ⟨2024⟩ ⟨60_000_000⟩ = ⟨10_000_000⟩ ∧
      computeCurrentInstallment .currentAndNextYear ⟨2024⟩ ⟨60_000_000⟩ = ⟨30_000_000⟩ := by
  decide

/-- Found in the final year, the "through the final year" reading leaves one installment: no spreading. -/
theorem finalYearCorrectionIsNotSpread :
    countInstallments .throughFinalYear finalSalaryCapYear = 1 := by
  decide

/-! ## §11(a), (g): Players Association audits -/

/--
A day in the audit cycle, counted from the §10(a)(3) deadline.

Day 0 is June 30 of the year under audit; day 268 is the next March 25 and
day 304 the next April 30, in a year without February 29.
-/
-- Art. VII §11(g)
structure CycleDay where
  value : Nat
  deriving DecidableEq, Repr

/-- The March 25 deadline for proposed adjustments, in cycle days. -/
-- Art. VII §11(g)
def proposalDeadline : CycleDay := ⟨268⟩

/-- The April 30 deadline for resolving proposed adjustments, in cycle days. -/
-- Art. VII §11(g)
def resolutionDeadline : CycleDay := ⟨304⟩

/-- Holds when a Second Audit can produce proposals in time after the First Audit resolves. -/
-- Art. VII §11(a) ("Second Audit"), §11(g)
def canProposeSecondAuditInTime (firstAuditResolution : CycleDay) : Prop :=
  ∃ secondAuditProposal : CycleDay,
    firstAuditResolution.value < secondAuditProposal.value ∧
      secondAuditProposal.value ≤ proposalDeadline.value

/--
First Audit adjustments resolved on April 15 (day 289) meet the April 30
deadline and open the Second Audit right, but no Second Audit proposal can
then meet the March 25 deadline.
-/
theorem secondAuditOpenedAfterMarch25IsDead :
    (⟨289⟩ : CycleDay).value ≤ resolutionDeadline.value ∧
      ¬ canProposeSecondAuditInTime ⟨289⟩ := by
  refine ⟨by decide, ?_⟩
  intro ⟨proposalDay, afterResolution, beforeDeadline⟩
  simp only [proposalDeadline] at afterResolution beforeDeadline
  omega

/-- Returns the last day to notice an audit: 90 days after the final Audit Report. -/
-- Art. VII §11(g)
def computeNoticeDeadline (finalAuditReport : CycleDay) : CycleDay :=
  ⟨finalAuditReport.value + 90⟩

/--
After an Interim Audit Report, the final Audit Report can issue months
late. If "the following calendar year" counts from the year under audit, a
final report on January 15 (day 199) lets the Players Association notice an
audit until day 289, after proposals were due on day 268.
-/
theorem lateFinalReportOpensNoticeAfterProposalDeadline :
    proposalDeadline.value < (computeNoticeDeadline ⟨199⟩).value := by
  decide

end NbaCba.ArticleVII.Accounting
