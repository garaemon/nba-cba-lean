import NbaCba.Core

/-!
# Withholding services (Art. XI §3)

A player who withholds services for more than 30 days after the start of the
last Season of his Player Contract is not a Veteran Free Agent. He may sign
with another team only if "the Team for which the player last played"
consents. This module models that rule and compares it with the matching
Years of Service rule of Art. I §1(iiii).

Findings are recorded in `docs/findings/definitions-and-free-agency-rules.md`.
-/

namespace NbaCba.ArticleXI.WithholdingServices

open NbaCba

/-- The last Season of a player's Player Contract, reduced to what §3 tests. -/
structure LastSeasonRecord where
  /-- Days, after the Season began, on which the player withheld services. -/
  daysWithheld : Nat
  /-- The Team that holds the Player Contract at the end of the Season. -/
  holdingTeam : TeamId
  /-- The Team for which the player last played a game, if any. -/
  lastTeamPlayedFor : Option TeamId
  deriving DecidableEq, Repr

-- Art. XI §3: "for more than thirty (30) days after the start of the last
-- Season covered by his Player Contract shall be deemed not to have
-- 'complet[ed] his Player Contract by rendering the playing services called
-- for thereunder.'"
/-- Returns whether §3 deems the player not to have completed his Contract. -/
def isDeemedIncomplete (record : LastSeasonRecord) : Bool := decide (30 < record.daysWithheld)

-- Art. I §1(iiii)(i): no Year of Service for a year in which he "withholds
-- playing services ... for more than thirty (30) days after the Season begins".
/-- Returns whether Art. I §1(iiii)(i) denies the Year of Service. -/
def losesYearOfService (record : LastSeasonRecord) : Bool := decide (30 < record.daysWithheld)

/-- §3 and §1(iiii)(i) use the same 30-day threshold. -/
theorem thresholds_agree (record : LastSeasonRecord) :
    isDeemedIncomplete record = losesYearOfService record := rfl

-- Art. XI §3: "shall not be entitled to negotiate or sign a Player Contract
-- with any other professional basketball team unless and until the Team for
-- which the player last played expressly agrees otherwise."
/-- Returns the Team whose consent §3 requires, if any Team fits the text. -/
def selectConsentingTeam (record : LastSeasonRecord) : Option TeamId :=
  record.lastTeamPlayedFor

/-- Returns whether the consenting Team named by §3 is the Team that holds the
player's Contract. -/
def consentRestsWithHoldingTeam (record : LastSeasonRecord) : Bool :=
  selectConsentingTeam record == some record.holdingTeam

/-- A player who held out, was traded from Team 1 to Team 2 during the holdout,
and never reported to Team 2. -/
def tradedHoldout : LastSeasonRecord := ⟨120, ⟨2⟩, some ⟨1⟩⟩

/-- A player who signed a one-Season Contract with Team 2 after playing for
Team 1, then withheld services for the whole Season. -/
def oneSeasonHoldout : LastSeasonRecord := ⟨200, ⟨2⟩, some ⟨1⟩⟩

/-- A Rookie whose first Contract is a one-Season Contract that he never
played under. -/
def rookieHoldout : LastSeasonRecord := ⟨200, ⟨2⟩, none⟩

/-- Finding: in all three cases §3 applies, but the consent it requires does not
rest with the Team that holds the Contract. For the traded and one-Season
holdouts it rests with a former Team. For the Rookie no Team fits the text. -/
theorem consent_misses_holding_team :
    isDeemedIncomplete tradedHoldout = true ∧
      consentRestsWithHoldingTeam tradedHoldout = false ∧
      isDeemedIncomplete oneSeasonHoldout = true ∧
      consentRestsWithHoldingTeam oneSeasonHoldout = false ∧
      isDeemedIncomplete rookieHoldout = true ∧
      selectConsentingTeam rookieHoldout = none := by
  decide

end NbaCba.ArticleXI.WithholdingServices
