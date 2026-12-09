import NbaCba.Core

/-!
# Player appearances and NBA Player Days (Art. XXXVII §1, §4)

This module models the NBA Properties appearances (§1(a)), the NBA Player
Day (§1(b)), the fine for failing to appear (§1(d)), and checks them against
the promotional-appearance rules of Art. II §8(a).

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXVII.Appearances

open NbaCba

-- Art. XXXVII §1(a)
/-- The most appearances NBA Properties may require in a Salary Cap Year. -/
def nbaPropertiesAppearanceLimit : Nat := 2

-- Art. XXXVII §1(a)
/-- The least a player is paid for an NBA Properties appearance. -/
def minimumNbaPropertiesAppearancePay : Dollars := 3500

-- Art. II §8(a)(i): seven individual and five group appearances, of which
-- "Up to two (2) of these twelve (12) appearances may be assigned [...] to
-- NBA Properties".
/-- The promotional appearances of Art. II §8(a)(i) in a Salary Cap Year. -/
def articleIIAppearanceTotal : Nat := 7 + 5

-- Art. II §8(a)(i)
/-- The appearances that Art. II lets the Team or the NBA assign to NBA Properties. -/
def articleIIAssignableToNbaProperties : Nat := 2

/-- Art. XXXVII §1(a) and Art. II §8(a)(i) agree on the NBA Properties limit,
which fits inside the twelve appearances. -/
theorem nba_properties_limits_agree :
    nbaPropertiesAppearanceLimit = articleIIAssignableToNbaProperties ∧
      nbaPropertiesAppearanceLimit ≤ articleIIAppearanceTotal := by decide

-- Art. XXXVII §1(b)(i)
/-- A period in which an NBA Player Day may take place. -/
inductive PlayerDayWindow where
  | offSeasonPrecedingSeason
  /-- Only for a player in an All-Star Weekend game or event. -/
  | allStarWeekend
  /-- Only if the player and the NBA agree. -/
  | otherSeasonDateByAgreement
  deriving DecidableEq, Repr

/-- The facts that decide whether a player may be required to attend a Player Day. -/
structure PlayerDayRequest where
  window : PlayerDayWindow
  playerInAllStarEvent : Bool
  playerAgreedToDate : Bool
  durationMinutes : Nat
  playerDaysAlreadyThisSalaryCapYear : Nat
  deriving DecidableEq, Repr

-- Art. XXXVII §1(b): "one (1) time each Salary Cap Year", "no longer than
-- two (2) hours", and the windows of §1(b)(i).
/-- Returns whether the NBA may require the player's participation. -/
def isRequirablePlayerDay (request : PlayerDayRequest) : Bool :=
  let windowAllowed := match request.window with
    | .offSeasonPrecedingSeason => true
    | .allStarWeekend => request.playerInAllStarEvent
    | .otherSeasonDateByAgreement => request.playerAgreedToDate
  windowAllowed && request.durationMinutes ≤ 120 &&
    request.playerDaysAlreadyThisSalaryCapYear == 0

-- Art. XXXVII §1(b)(ii): the off-season window runs from "one (1) week after
-- the Draft" to the start of training camp. The Draft is held in June.
/-- Returns whether the off-season Player Day window opens on or before June 30,
that is, inside the Salary Cap Year before the one the Player Day is for. -/
def doesWindowOpenInPriorSalaryCapYear (draftDayOfJune : Nat) : Bool :=
  draftDayOfJune + 7 ≤ 30

/-- The 2023 Draft was held on June 22, so the window opened on June 29,
two days before the Salary Cap Year began. -/
theorem window_opened_in_june_2023 : doesWindowOpenInPriorSalaryCapYear 22 = true := by
  decide

-- Art. XXXVII §1(b)(iii)
/-- The least notice, in days, before All-Star Weekend for an All-Star Player Day. -/
def allStarPlayerDayNoticeDays : Nat := 15

-- Art. II §8(a)(ii)(E): appearances are scheduled "at least fourteen (14)
-- days in advance".
/-- The All-Star notice meets the general 14-day scheduling notice of Art. II. -/
theorem all_star_notice_meets_appearance_notice : 14 ≤ allStarPlayerDayNoticeDays := by decide

-- Art. XXXVII §1(d)
/-- The largest fine for each unexcused failure to appear or cooperate. -/
def maximumFailureToAppearFine : Dollars := 20000

-- Art. XXXVII §4(a)
/-- An item a player wears during an NBA game or practice. -/
inductive WornItem where
  | sneakers
  /-- Any other clothing or item, such as kneepads, wristbands, and headbands. -/
  | otherItem (suppliedByTeam : Bool)
  deriving DecidableEq, Repr

-- Art. XXXVII §4(a): a player "shall wear only the Uniform as supplied by
-- his Team", and "Uniform" excludes Sneakers.
/-- Returns whether a player may wear the item during an NBA game or practice under §4(a). -/
def isPermittedWornItem : WornItem → Bool
  | .sneakers => true
  | .otherItem suppliedByTeam => suppliedByTeam

end NbaCba.ArticleXXXVII.Appearances
