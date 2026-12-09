import NbaCba.Core

/-!
# Trade bonuses and no-trade clauses (Art. XXIV)

Formalizes the trade bonus rules of Art. XXIV §2(a): the 15% cap, the trade
on which the bonus becomes payable, and the allowed amendments at an
Extension. It also formalizes who may receive a no-trade clause under
§2(b), and which Team such a clause binds.

Art. I §1(iiii) credits a Year of Service to a player, not to a Team, so
"Years of Service for the Team" in §2(b) needs a reading;
`TeamServiceReading` names two.
-/

namespace NbaCba.ArticleXXIV.NoTrade

open NbaCba

/-- The largest trade bonus share of remaining Base Compensation, in percent. -/
-- Art. XXIV §2(a)(ii)
def maximumTradeBonusPercent : Nat := 15

/-- Holds when the bonus is at most 15% of the Base Compensation still to be earned. -/
-- Art. XXIV §2(a)(ii)
def isTradeBonusWithinCap (bonus remainingBaseCompensation : Dollars) : Prop :=
  bonus.amount * 100 ≤ remainingBaseCompensation.amount * maximumTradeBonusPercent

instance (bonus remaining : Dollars) : Decidable (isTradeBonusWithinCap bonus remaining) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- How the Contract that holds the trade bonus was signed or extended. -/
-- Art. XXIV §2(a)(i), §2(a)(iv); Art. VII §8(e)
inductive TradeBonusOrigin where
  | ordinary
  /-- Signed or extended under an agreement to trade it, per Art. VII §8(e). -/
  | signAndTrade
  deriving DecidableEq, Repr

/-- Returns the one-based trade on which the bonus becomes payable. -/
-- Art. XXIV §2(a)(i), §2(a)(iv)
def computePayableTradeNumber : TradeBonusOrigin → Nat
  | .ordinary => 1
  | .signAndTrade => 2

/-- Returns the bonus paid on the given trade; the bonus is paid at most once. -/
-- Art. XXIV §2(a)(i), §2(a)(vi)
def computeTradeBonusPayment (origin : TradeBonusOrigin) (bonus : Dollars) (tradeNumber : Nat) :
    Dollars :=
  if tradeNumber = computePayableTradeNumber origin then bonus else 0

/-- The amendment that an Extension makes to an unearned trade bonus. -/
-- Art. XXIV §2(a)(iii)(B)
inductive BonusAmendment where
  | increase
  | reduce
  | excludeExtendedTerm
  deriving DecidableEq, Repr

/-- Returns whether an Extension of the given origin may make the amendment. -/
-- Art. XXIV §2(a)(iii)(B)(1)-(2)
def isExtensionAmendmentAllowed : TradeBonusOrigin → BonusAmendment → Bool
  | .ordinary, _ => true
  | .signAndTrade, .increase => false
  | .signAndTrade, _ => true

/-- Holds when a player has the service §2(b) requires for a no-trade clause. -/
-- Art. XXIV §2(b)
def isNoTradeClauseAllowed (totalYears yearsForTeam : YearsOfService) : Prop :=
  8 ≤ totalYears.count ∧ 4 ≤ yearsForTeam.count

instance (totalYears yearsForTeam : YearsOfService) :
    Decidable (isNoTradeClauseAllowed totalYears yearsForTeam) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- The Teams whose Active or Inactive List held the player during one credited Season, in order. -/
-- Art. I §1(iiii)
structure CreditedSeason where
  teamsInOrder : List TeamId
  deriving DecidableEq, Repr

/-- Two readings of "rendered ... Years of Service for the Team". -/
-- Art. XXIV §2(b)
inductive TeamServiceReading where
  /-- A Season counts for every Team that listed the player for at least one day. -/
  | anyDayOnList
  /-- A Season counts only for the Team that finished it with the player. -/
  | finishedSeason
  deriving DecidableEq, Repr

/-- Returns the Years of Service the player rendered for the Team under a reading. -/
-- Art. I §1(iiii); Art. XXIV §2(b)
def countYearsForTeam (reading : TeamServiceReading) (team : TeamId)
    (history : List CreditedSeason) : YearsOfService :=
  let countsForTeam (season : CreditedSeason) : Bool :=
    match reading with
    | .anyDayOnList => season.teamsInOrder.contains team
    | .finishedSeason => season.teamsInOrder.getLast? == some team
  ⟨(history.filter countsForTeam).length⟩

/-- The original Team. -/
def originalTeam : TeamId := ⟨1⟩

/-- The Team that acquired the player by trade in his fourth Season. -/
def otherTeam : TeamId := ⟨2⟩

/--
Three full Seasons with the original Team, a fourth Season in which it
traded him in February, and four Seasons elsewhere. He then returns to the
original Team as a free agent with 8 Years of Service.
-/
def returningPlayerHistory : List CreditedSeason :=
  List.replicate 3 ⟨[originalTeam]⟩ ++ [⟨[originalTeam, otherTeam]⟩] ++
    List.replicate 4 ⟨[otherTeam]⟩

/-- The returning player may receive a no-trade clause under one reading but not the other. -/
-- Art. XXIV §2(b); Art. I §1(iiii)
theorem noTradeEligibility_dependsOnReading :
    let totalYears : YearsOfService := ⟨returningPlayerHistory.length⟩
    isNoTradeClauseAllowed totalYears
        (countYearsForTeam .anyDayOnList originalTeam returningPlayerHistory) ∧
      ¬ isNoTradeClauseAllowed totalYears
        (countYearsForTeam .finishedSeason originalTeam returningPlayerHistory) := by
  decide

/-- Returns whether a no-trade clause limits the Team that now holds the Contract. -/
-- Art. XXIV §1, §2(b)
def doesNoTradeClauseBind (contractingTeam currentHolder : TeamId) : Bool :=
  contractingTeam == currentHolder

/--
§2(b) permits a limit only on "such Team's right to trade", and §1 bars any
other limit, so the clause stops binding once the player consents to a trade.
Art. VII §8(b), by contrast, says the statutory consent right continues.
-/
-- Art. XXIV §1, §2(b); Art. VII §8(b)
theorem noTradeClause_lapsesAfterTrade :
    doesNoTradeClauseBind originalTeam originalTeam = true ∧
    doesNoTradeClauseBind originalTeam otherTeam = false := by
  decide

end NbaCba.ArticleXXIV.NoTrade
