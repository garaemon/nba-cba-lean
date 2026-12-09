import NbaCba.Core

/-!
# No-strike and no-lockout carve-outs (Art. XXX §1, §2)

Art. XXX §1 and §2 bar strikes and lockouts during the term, but preserve the
termination rights of Art. XXXIX. This module checks that each carve-out
names termination rights that its party actually holds under Art. XXXIX.

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXX.NoStrikeNoLockout

/-- A party to the Agreement. -/
inductive Party where
  | nba
  | playersAssociation
  deriving DecidableEq, Repr

-- Art. XXXIX §2-§9, by heading.
/-- The termination rights of Art. XXXIX. -/
inductive TerminationRight where
  /-- §2: Mutual Options to Terminate Following Sixth Season. -/
  | sixthSeasonOption
  /-- §3: Termination by Players Association/Anti-Collusion. -/
  | antiCollusion
  /-- §4: Termination by NBA/National TV Revenues. -/
  | nationalTvRevenues
  /-- §5: Termination by NBA/Force Majeure. -/
  | forceMajeure
  /-- §6: Mutual Right of Termination. -/
  | mutual
  /-- §7: Mutual Right of Termination -- League Financial Results. -/
  | leagueFinancialResults
  /-- §8: Mutual Right of Termination -- Designated Share. -/
  | designatedShare
  /-- §9: Mutual Right of Termination -- League Entity Transaction. -/
  | leagueEntityTransaction
  deriving DecidableEq, Repr

-- Art. XXXIX headings: §3 belongs to the Players Association, §4 and §5 to the
-- NBA, and §2 and §6-§9 to both parties.
/-- Holds when a party holds a termination right under Art. XXXIX. -/
def holdsRight (party : Party) : TerminationRight → Bool
  | .antiCollusion => party == .playersAssociation
  | .nationalTvRevenues => party == .nba
  | .forceMajeure => party == .nba
  | .sixthSeasonOption => true
  | .mutual => true
  | .leagueFinancialResults => true
  | .designatedShare => true
  | .leagueEntityTransaction => true

-- Art. XXX §1 (Players Association) and §2 (NBA).
/-- Returns the termination rights that Art. XXX preserves for a party. -/
def listPreservedRights : Party → List TerminationRight
  | .playersAssociation =>
    [.antiCollusion, .mutual, .leagueFinancialResults, .designatedShare,
      .leagueEntityTransaction]
  | .nba =>
    [.nationalTvRevenues, .forceMajeure, .mutual, .leagueFinancialResults,
      .designatedShare, .leagueEntityTransaction]

/-- Every right that Art. XXX preserves for a party is one that party holds. -/
theorem preservedRights_areHeld :
    (listPreservedRights .playersAssociation).all (holdsRight .playersAssociation) = true ∧
    (listPreservedRights .nba).all (holdsRight .nba) = true := by
  decide

/-- The sixth-season option of Art. XXXIX §2 is held by both parties but is
preserved for neither. -/
theorem sixthSeasonOption_isNotListed :
    holdsRight .nba .sixthSeasonOption = true ∧
    .sixthSeasonOption ∉ listPreservedRights .nba ∧
    .sixthSeasonOption ∉ listPreservedRights .playersAssociation := by
  decide

end NbaCba.ArticleXXX.NoStrikeNoLockout
