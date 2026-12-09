import NbaCba.Core

/-!
# General rules, Void Contracts, and the Moratorium Period (Art. II §13-§15)

This module models the counted rules of §13 (the 10% Current Base
Compensation floor and the physical examination deadlines), the
Required Tender and Qualifying Offer extension of §14, and the actions that
§15 permits during the Moratorium Period.

Business days are counted as indices, so "the sixth business day after" a
day with index `k` is `k + 6`.

Findings are recorded in `docs/findings/special-contracts.md`.
-/

namespace NbaCba.ArticleII.GeneralRules

open NbaCba

/-! ## §13(e): the Current Base Compensation floor -/

/-- The parts of a Season's Salary that §13(e) uses. -/
structure SeasonPay where
  salary : Dollars
  likelyBonuses : Dollars
  tradeBonusPortion : Dollars
  currentBaseCompensation : Dollars
  deriving DecidableEq, Repr

-- Art. II §13(e): at least 10% of Salary, excluding Likely Bonuses and any
-- trade bonus, must be paid in Current Base Compensation.
/-- Holds when a Season meets the 10% Current Base Compensation floor. -/
def meetsCurrentBaseFloor (pay : SeasonPay) : Bool :=
  (pay.salary.amount - pay.likelyBonuses.amount - pay.tradeBonusPortion.amount)
    ≤ pay.currentBaseCompensation.amount * 10

/-! ## §13(h): physical examinations -/

-- Art. II §13(h)(i)
/-- The latest business day after execution on which the Team may set the physical. -/
def physicalReportDeadlineBusinessDays : Nat := 3

-- Art. II §13(h)(i)
/-- The latest business day after execution for notice that the player failed. -/
def failureNoticeDeadlineBusinessDays : Nat := 6

/-! ## §14: Void Contracts -/

-- Art. II §14(b): the Tender or Qualifying Offer stays open "for no fewer
-- than six (6) business days following" the triggering event.
/-- Returns the last business day on which a revived Tender or Qualifying Offer may be accepted. -/
def computeRevivedAcceptanceDeadline (originalDeadline triggerDay : Nat) : Nat :=
  Nat.max originalDeadline (triggerDay + 6)

-- Art. II §14(c)(i): after a failed physical, the player may not accept for
-- two business days following his receipt of the notice.
/-- Returns the first business day on which the player may accept after a failed physical. -/
def computeFirstAcceptanceDay (noticeReceivedDay : Nat) : Nat :=
  noticeReceivedDay + 3

/-- After a failed physical the player keeps at least four business days to
accept, when he receives notice on the day the Team gives it. -/
theorem failedPhysical_leavesAcceptanceWindow (originalDeadline noticeDay : Nat) :
    computeFirstAcceptanceDay noticeDay + 3
      ≤ computeRevivedAcceptanceDeadline originalDeadline noticeDay := by
  unfold computeFirstAcceptanceDay computeRevivedAcceptanceDeadline
  exact Nat.le_trans (by omega) (Nat.le_max_right _ _)

-- Art. II §14(b) counts from the Team's "issuance of notice", but §14(c)(i)
-- counts from the player's "receipt of notice".
/-- If notice arrives four business days after issuance and the original
deadline has passed, no business day remains on which the player may accept. -/
theorem lateReceipt_closesWindow :
    let issuedDay := 10
    let receivedDay := issuedDay + 4
    computeRevivedAcceptanceDeadline 5 issuedDay < computeFirstAcceptanceDay receivedDay := by
  decide

/-! ## §15: the Moratorium Period -/

/-- The two parts of the Moratorium Period that §15 distinguishes. -/
inductive MoratoriumPart where
  /-- From 12:01 a.m. to 12:00 p.m. eastern time on its first day. -/
  | beforeNoonFirstDay
  /-- From 12:01 p.m. eastern time on its first day to its end. -/
  | fromNoonFirstDay
  deriving DecidableEq, Repr

/-- The Contract terms that decide whether §15(b)(iv) covers a signing. -/
inductive SalaryLevel where
  | twoWayPlayerSalary
  | minimumPlayerSalary
  | aboveMinimum
  deriving DecidableEq, Repr

/-- An action a player or Team may take that touches employment terms. -/
inductive MoratoriumAction where
  | negotiate
  | acceptTenderOrQualifyingOffer
  | exerciseStandardConversion
  | enterOfferSheet
  | enterRookieScaleContract
  | enterSecondRoundExceptionContract
  | enterOtherContract (seasons : Nat) (salary : SalaryLevel) (hasBonus : Bool)
  | exerciseTwoWayConversion
  | enterExtension
  deriving DecidableEq, Repr

-- Art. II §15(a)-(b)
/-- Holds when §15 permits an action during a part of the Moratorium Period. -/
def isPermittedDuringMoratorium (part : MoratoriumPart) : MoratoriumAction → Bool
  | .negotiate => true
  | .acceptTenderOrQualifyingOffer => true
  | .exerciseStandardConversion => true
  | .enterExtension => false
  | .enterOtherContract seasons salary hasBonus =>
    part == .fromNoonFirstDay && seasons ≤ 2 && salary != .aboveMinimum && !hasBonus
  | .enterOfferSheet | .enterRookieScaleContract | .enterSecondRoundExceptionContract
  | .exerciseTwoWayConversion => part == .fromNoonFirstDay

/-- A two-Season Two-Way Contract, the longest that Art. II §11(d) allows,
fits the §15(b)(iv) window, but an Exhibit 10 Contract with an Exhibit 10
Bonus does not. -/
theorem moratoriumWindow_fitsTwoWayTerm :
    isPermittedDuringMoratorium .fromNoonFirstDay
        (.enterOtherContract 2 .twoWayPlayerSalary false) = true
      ∧ isPermittedDuringMoratorium .fromNoonFirstDay
        (.enterOtherContract 1 .minimumPlayerSalary true) = false := by
  decide

end NbaCba.ArticleII.GeneralRules
