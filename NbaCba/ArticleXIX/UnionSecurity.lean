import NbaCba.Core
import NbaCba.ArticleXII.Calendar

/-!
# Union security, dues, and check-off

Formalizes the numeric rules of Art. XIX: the payment day for financial core
fees, the check-off installments, the forwarding period, and the seven-day
period before a suspension.
-/

namespace NbaCba.ArticleXIX.UnionSecurity

open NbaCba
open NbaCba.ArticleXII.Calendar

/-- Returns the day a non-member must pay financial core fees: the later of the two 30th days. -/
-- Art. XIX §1(b)
def computeFinancialCoreFeeDay (employmentStart agreementExecution : Date) : DayNumber :=
  ⟨Nat.max (toDayNumber employmentStart).value (toDayNumber agreementExecution).value + 30⟩

/-- The number of Paragraph 3(a) payments over which a check-off is spread. -/
-- Art. XIX §2
structure InstallmentCount where
  value : Nat
  positive : 0 < value
  atMostFour : value ≤ 4

/-- The default of four installments. -/
def fourInstallments : InstallmentCount := ⟨4, by decide, by decide⟩

/-- An equal whole-dollar installment and the remainder that equal installments cannot carry. -/
-- Art. XIX §2
structure CheckOffSchedule where
  installment : Dollars
  remainder : Dollars
  deriving DecidableEq, Repr

/-- Returns the check-off schedule for an amount due. -/
-- Art. XIX §2
def computeCheckOffSchedule (amountDue : Dollars) (count : InstallmentCount) : CheckOffSchedule :=
  ⟨⟨amountDue.amount / count.value⟩, ⟨amountDue.amount % count.value⟩⟩

/-- Returns the day interest starts to accrue on check-off money not yet forwarded. -/
-- Art. XIX §2; interest is 7% per annum, payable to the Players Association
def computeInterestStartDay (checkOff : Date) : DayNumber := addDays (toDayNumber checkOff) 14

/-- Returns the first day on which the Players Association may request a suspension. -/
-- Art. XIX §3(a)
def computeSuspensionRequestDay (nbaRaisesMatter : Date) : DayNumber :=
  addDays (toDayNumber nbaRaisesMatter) 7

/-- Equal installments of an amount not divisible by four leave a remainder that the CBA does not place. -/
theorem checkOffLeavesRemainder :
    computeCheckOffSchedule ⟨1_001⟩ fourInstallments = ⟨⟨250⟩, ⟨1⟩⟩ := by
  decide

end NbaCba.ArticleXIX.UnionSecurity
