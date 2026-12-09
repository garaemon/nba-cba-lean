import NbaCba.Core

/-!
# NBA All-Star Game (Art. XXI)

Formalizes the All-Star awards of Art. XXI §2, the mandatory Skills
Competition rule of §1(c), and the award rule for an excused All-Star in
§1(f).

The prize tables of §2(c) were checked against the PDF (printed pages 377-378).
-/

namespace NbaCba.ArticleXXI.AllStar

open NbaCba

/-- The result of the All-Star Game for a player's team. -/
-- Art. XXI §2(a)
inductive AllStarGameResult where
  | winningTeam
  | losingTeam
  deriving DecidableEq, Repr

/-- Returns the All-Star Game award for a participating player. -/
-- Art. XXI §2(a)
def computeAllStarGameAward : AllStarGameResult → Dollars
  | .winningTeam => 100000
  | .losingTeam => 25000

/-- The finishing place of a team in the Rookie-Sophomore Game. -/
-- Art. XXI §2(b)
inductive RookieSophomorePlace where
  | winner
  /-- Second place, which exists only when more than two teams play. -/
  | secondOfThreeOrMore
  | other
  deriving DecidableEq, Repr

/-- Returns the Rookie-Sophomore Game award. -/
-- Art. XXI §2(b)
def computeRookieSophomoreAward : RookieSophomorePlace → Dollars
  | .winner => 25000
  | .secondOfThreeOrMore => 15000
  | .other => 10000

/-- Slam Dunk awards by place, first place first. -/
-- Art. XXI §2(c)
def slamDunkAwards : List Dollars := [105000, 55000, 20000, 20000]

/-- Three-Point Shootout awards by place, first place first. -/
-- Art. XXI §2(c)
def threePointAwards : List Dollars :=
  [60000, 40000, 25000, 15000, 15000, 15000, 15000, 10000]

/-- Skills Challenge awards by place, first place first. -/
-- Art. XXI §2(c)
def skillsChallengeAwards : List Dollars :=
  [55000, 40000, 20000, 20000, 15000, 15000, 15000, 15000]

/-- Each table pays a lower place no more than a higher place. -/
-- Art. XXI §2(c)
theorem skillsAwards_nonIncreasing :
    [slamDunkAwards, threePointAwards, skillsChallengeAwards].all
      (fun awards => (awards.zip awards.tail).all fun pair => pair.2.amount ≤ pair.1.amount) = true := by
  decide

/--
Returns whether a selected player must take part in a Skills Competition,
given the consecutive prior years in which he was required to.
-/
-- Art. XXI §1(c)
def isSkillsParticipationRequired (consecutivePriorRequiredYears : Nat)
    (wonPriorYear : Bool) : Bool :=
  wonPriorYear || consecutivePriorRequiredYears < 2

/-- Why the Commissioner excused a selected player. -/
-- Art. XXI §1(e)(i)-(ii)
inductive ExcuseReason where
  | injuryOrIllness
  | otherReason
  deriving DecidableEq, Repr

/--
What a player selected for the All-Star Game did around the Game. An excused
player still has the result of the team he was named to.
-/
-- Art. XXI §1(e)-(f), §2(a)
inductive SelectedPlayerOutcome where
  | participated (result : AllStarGameResult)
  | excused (reason : ExcuseReason) (rosterTeamResult : AllStarGameResult)
      (playedLastGameBefore playedFirstGameAfter : Bool)
  deriving DecidableEq, Repr

/--
Returns the award, or zero when §1(f) withholds it. §1(f) speaks of "the
All-Star award due to him", so this module reads §2(a) as paying an excused
player by the result of the team he was named to.
-/
-- Art. XXI §1(f), §2(a)
def computeSelectedPlayerAward : SelectedPlayerOutcome → Dollars
  | .participated result => computeAllStarGameAward result
  | .excused _ rosterTeamResult playedLastGameBefore playedFirstGameAfter =>
    if playedLastGameBefore && playedFirstGameAfter then 0
    else computeAllStarGameAward rosterTeamResult

/-- An excused All-Star loses the award only by playing both games next to the All-Star break. -/
-- Art. XXI §1(f)
theorem excusedAllStar_losesAwardOnlyByPlayingBothGames :
    computeSelectedPlayerAward (.excused .injuryOrIllness .winningTeam true true) = 0 ∧
    computeSelectedPlayerAward (.excused .injuryOrIllness .winningTeam true false) = 100000 ∧
    computeSelectedPlayerAward (.excused .otherReason .losingTeam false true) = 25000 := by
  decide

end NbaCba.ArticleXXI.AllStar
