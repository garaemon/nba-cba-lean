import NbaCba.Core

/-!
# Compensation and expenses in connection with military duty

Formalizes the eligibility conditions of Art. V §2. Art. V §1 leaves the
amount of Compensation to negotiation between the player and the Team, so it
has no decidable content beyond the condition that the player stays on the
Active or Inactive List.
-/

namespace NbaCba.ArticleV.MilitaryDuty

open NbaCba

/-- The travel for which Art. V §2 reimburses a player on military weekend duty. -/
-- Art. V §2(a)-(b)
inductive MilitaryTravel where
  /-- In-Season travel from the place of duty to join the Team for a Regular Season game. -/
  | toJoinTeamForRegularSeasonGame
  /-- Off-season travel between home and the place of duty after an assignment. -/
  | offSeasonAfterAssignment (monthsSinceAssignment : Nat)
      (madeReasonableEffortsToMoveUnit : Bool)
  deriving DecidableEq, Repr

/-- The number of months after the assignment that the §2(b) reimbursement lasts. -/
-- Art. V §2(b)(ii)
def offSeasonReimbursementMonths : Nat := 6

/-- Returns whether §2 obliges the Team to reimburse the travel. -/
-- Art. V §2(a)-(b)
def isTravelReimbursable : MilitaryTravel → Bool
  | .toJoinTeamForRegularSeasonGame => true
  | .offSeasonAfterAssignment monthsSinceAssignment madeReasonableEffortsToMoveUnit =>
    madeReasonableEffortsToMoveUnit && decide (monthsSinceAssignment < offSeasonReimbursementMonths)

/-- Off-season travel seven months after the assignment is no longer reimbursed. -/
-- Art. V §2(b)(ii)
example : isTravelReimbursable (.offSeasonAfterAssignment 7 true) = false := by decide

end NbaCba.ArticleV.MilitaryDuty
