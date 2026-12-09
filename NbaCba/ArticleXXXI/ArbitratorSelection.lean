import NbaCba.Core

/-!
# Selection of arbitrators (Art. XXXI §7(b), §9(a)(5)(d))

This module models the two fallback procedures for choosing an arbitrator
when the NBA and the Players Association cannot agree:

- §7(b): the CPR Institute submits eleven attorneys, each party deletes up to
  five, and the CPR Institute chooses from the rest.
- §9(a)(5)(d): each party serves a list of five names, and the parties
  alternate striking names "from such list" until one remains; a coin flip
  decides who strikes first.

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXXI.ArbitratorSelection

/-! ## Grievance Arbitrator (§7(b)) -/

-- Art. XXXI §7(b): "a list of eleven (11) attorneys" and "up to five (5)
-- names deleted therefrom by each party".
/-- Returns the names left for the CPR Institute to choose from. -/
def countRemainingCprNames (deletedByNba deletedByPlayersAssociation : Nat) : Nat :=
  11 - deletedByNba - deletedByPlayersAssociation

/-- The deletions of §7(b) always leave at least one name. -/
theorem cprList_neverEmpty (deletedByNba deletedByPlayersAssociation : Nat)
    (hNba : deletedByNba ≤ 5) (hPa : deletedByPlayersAssociation ≤ 5) :
    1 ≤ countRemainingCprNames deletedByNba deletedByPlayersAssociation := by
  unfold countRemainingCprNames
  omega

/-! ## Player Discipline Arbitrator (§9(a)(5)(d)) -/

/-- The party that nominated a name, relative to the coin flip. -/
inductive Nominator where
  /-- The party that won the coin flip and strikes first. -/
  | firstStriker
  | secondStriker
  deriving DecidableEq, Repr

/-- The names still on the combined list, by nominator. -/
structure StrikeState where
  firstStrikerNames : Nat
  secondStrikerNames : Nat
  deriving DecidableEq, Repr

-- Art. XXXI §9(a)(5)(d): "each party shall simultaneously serve upon the
-- other a list of the names of five (5) individuals".
/-- The combined list before any strike. -/
def initialStrikeState : StrikeState := ⟨5, 5⟩

/-- Strikes one name nominated by `target`, or another name if none is left. -/
def applyStrike (state : StrikeState) (target : Nominator) : StrikeState :=
  match target with
  | .firstStriker =>
    if 0 < state.firstStrikerNames then ⟨state.firstStrikerNames - 1, state.secondStrikerNames⟩
    else ⟨state.firstStrikerNames, state.secondStrikerNames - 1⟩
  | .secondStriker =>
    if 0 < state.secondStrikerNames then ⟨state.firstStrikerNames, state.secondStrikerNames - 1⟩
    else ⟨state.firstStrikerNames - 1, state.secondStrikerNames⟩

-- Art. XXXI §9(a)(5)(d): the parties "shall alternate in striking names from
-- such list until only one (1) such name remains". Ten names take nine
-- strikes: five by the first striker and four by the second.
/-- Plays the strikes when the first striker always strikes the other side's
names and the second striker strikes `secondStrikerChoices` in order. -/
def runStrikes : StrikeState → List Nominator → StrikeState
  | state, [] => applyStrike state .secondStriker
  | state, choice :: rest => runStrikes (applyStrike (applyStrike state .secondStriker) choice) rest

/-- Whatever the second striker does, the first striker can make the last name
one of its own nominees. The procedure reduces to a coin flip between the two
parties' lists. -/
theorem firstStriker_alwaysKeepsOwnNominee (first second third fourth : Nominator) :
    runStrikes initialStrikeState [first, second, third, fourth] = ⟨1, 0⟩ := by
  cases first <;> cases second <;> cases third <;> cases fourth <;> decide

end NbaCba.ArticleXXXI.ArbitratorSelection
