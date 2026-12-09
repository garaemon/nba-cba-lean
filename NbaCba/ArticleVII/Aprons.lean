import NbaCba.Core

/-!
# Apron restrictions (Art. VII §2(e))

This module models the Transaction Restrictions Table and the rules that
attach a First Apron or Second Apron limit to each listed transaction.

Simplifications:

- The apron levels are parameters. `NbaCba.ArticleVII.CapLevels` computes them.
- A team's history is the list of table transactions that it made earlier in
  the same Salary Cap Year. Hard caps carried over from the prior year's
  post-season window are not modeled.
-/

namespace NbaCba.ArticleVII.Aprons

/-- The two apron thresholds that the Transaction Restrictions Table uses. -/
-- Art. VII §2(e)(4)
inductive ApronTier where
  | first
  | second
  deriving DecidableEq, Repr

/-- Reduces an order on `Dollars` to the order on the whole-dollar amounts. -/
theorem dollars_le_iff (left right : Dollars) :
    left ≤ right ↔ left.amount ≤ right.amount := Iff.rfl

/-- Reduces a strict order on `Dollars` to the order on the amounts. -/
theorem dollars_lt_iff (left right : Dollars) :
    left < right ↔ left.amount < right.amount := Iff.rfl

/-- The First and Second Apron Levels of one Salary Cap Year. -/
-- Art. VII §2(a)(4)(iii)
structure ApronLevels where
  firstApron : Dollars
  secondApron : Dollars
  deriving Repr

/-- Returns the dollar level of an apron tier. -/
def ApronLevels.levelOf (levels : ApronLevels) : ApronTier → Dollars
  | .first => levels.firstApron
  | .second => levels.secondApron

/-- The eleven rows (A through K) of the Transaction Restrictions Table. -/
-- Art. VII §2(e)(4)
inductive RestrictedTransaction where
  /-- Row A: sign or acquire with the Bi-annual Exception. -/
  | signOrAcquireWithBiannual
  /-- Row B: sign or acquire with the Non-Taxpayer Mid-Level Exception. -/
  | signOrAcquireWithNonTaxpayerMle
  /-- Row C: acquire a sign-and-trade Contract under §8(e)(1). -/
  | acquireSignAndTrade
  /-- Row D: sign a player whose high-salary Contract was terminated. -/
  | signTerminatedHighSalaryPlayer
  /-- Row E: acquire with the Expanded Traded Player Exception. -/
  | acquireWithExpandedTpe
  /-- Row F: acquire with a Standard Traded Player Exception late. -/
  | acquireWithLateStandardTpe
  /-- Row G: acquire with the Transition Traded Player Exception. -/
  | acquireWithTransitionTpe
  /-- Row H: acquire with the Aggregated Standard Traded Player Exception. -/
  | acquireWithAggregatedTpe
  /-- Row I: pay cash to another Team in a trade under §8(a). -/
  | payCashInTrade
  /-- Row J: acquire with a Traded Player Exception from a sign-and-trade. -/
  | acquireWithSignAndTradeTpe
  /-- Row K: sign with the Taxpayer Mid-Level Exception. -/
  | signWithTaxpayerMle
  deriving DecidableEq, Repr

open RestrictedTransaction

/-- Every row of the Transaction Restrictions Table, in table order. -/
def allRestrictedTransactions : List RestrictedTransaction :=
  [signOrAcquireWithBiannual, signOrAcquireWithNonTaxpayerMle,
   acquireSignAndTrade, signTerminatedHighSalaryPlayer,
   acquireWithExpandedTpe, acquireWithLateStandardTpe,
   acquireWithTransitionTpe, acquireWithAggregatedTpe, payCashInTrade,
   acquireWithSignAndTradeTpe, signWithTaxpayerMle]

/-- Returns the "Applicable Apron Level" column of the table. -/
-- Art. VII §2(e)(4)
def getApplicableApronTier : RestrictedTransaction → ApronTier
  | signOrAcquireWithBiannual => .first
  | signOrAcquireWithNonTaxpayerMle => .first
  | acquireSignAndTrade => .first
  | signTerminatedHighSalaryPlayer => .first
  | acquireWithExpandedTpe => .first
  | acquireWithLateStandardTpe => .first
  | acquireWithTransitionTpe => .first
  | acquireWithAggregatedTpe => .second
  | payCashInTrade => .second
  | acquireWithSignAndTradeTpe => .second
  | signWithTaxpayerMle => .second

/-- Returns whether the row is one of rows E through J. -/
-- Art. VII §2(e)(2)(ii)
def isTestedAgainstSubsequentYear : RestrictedTransaction → Bool
  | acquireWithExpandedTpe | acquireWithLateStandardTpe
  | acquireWithTransitionTpe | acquireWithAggregatedTpe | payCashInTrade
  | acquireWithSignAndTradeTpe => true
  | _ => false

/-- Returns whether the row is one of rows F through J. -/
-- Art. VII §2(e)(5)
def isRowFThroughJ : RestrictedTransaction → Bool
  | acquireWithLateStandardTpe | acquireWithTransitionTpe
  | acquireWithAggregatedTpe | payCashInTrade
  | acquireWithSignAndTradeTpe => true
  | _ => false

/-- Returns whether a prior Taxpayer Mid-Level signing bars the row. -/
-- Art. VII §2(e)(2)(iii)(A)-(B): rows A-E in 2023-24, rows A-F afterwards.
def isBlockedAfterTaxpayerMle (year : SalaryCapYear) :
    RestrictedTransaction → Bool
  | signOrAcquireWithBiannual | signOrAcquireWithNonTaxpayerMle
  | acquireSignAndTrade | signTerminatedHighSalaryPlayer
  | acquireWithExpandedTpe => true
  | acquireWithLateStandardTpe => year.startYear != 2023
  | _ => false

/-- Returns whether the row's transaction can occur after the Regular Season.

The (ii) window starts on the day after the last day of the Regular Season.
-/
-- Art. VII §6(d)(5), §6(e)(6), §6(f)(4): the Bi-annual and both Mid-Level
-- Exceptions expire at the start of the Team's last Regular Season game.
-- Art. VII §8(e)(1)(v): a sign-and-trade Contract precedes the Regular Season.
-- Art. VII §2(e)(4) row D: the signing happens "during the Regular Season".
def canOccurAfterRegularSeason : RestrictedTransaction → Bool
  | signOrAcquireWithBiannual => false
  | signOrAcquireWithNonTaxpayerMle => false
  | acquireSignAndTrade => false
  | signTerminatedHighSalaryPlayer => false
  | signWithTaxpayerMle => false
  | _ => true

/-- Two readings of the 2023-24 relief in §2(e)(5). -/
-- Art. VII §2(e)(5) and its Example 5
inductive TransitionReliefReading where
  /-- The relief lifts only the ongoing limit of §2(e)(2)(i)(B). -/
  | liftsOngoingLimitOnly
  /-- The relief also lifts the immediate test of §2(e)(2)(i)(A). -/
  | liftsImmediateTestToo
  deriving DecidableEq, Repr

/-- Returns whether §2(e)(5) relieves the row in the given year. -/
-- Art. VII §2(e)(5)
def isRelievedIn (year : SalaryCapYear) (transaction : RestrictedTransaction) :
    Bool :=
  year.startYear == 2023 && isRowFThroughJ transaction

/-- Returns whether an Apron Team Salary is at or under an apron tier. -/
def fitsUnder (levels : ApronLevels) (apronTeamSalary : Dollars)
    (tier : ApronTier) : Bool :=
  decide (apronTeamSalary ≤ levels.levelOf tier)

/-- Returns the apron tiers that earlier transactions impose for the year. -/
-- Art. VII §2(e)(2)(i)(B), relieved by §2(e)(5)
def collectActiveHardCaps (year : SalaryCapYear)
    (history : List RestrictedTransaction) : List ApronTier :=
  (history.filter (fun earlier => !isRelievedIn year earlier)).map
    getApplicableApronTier

/-- Returns whether the transaction passes its own current-year apron test. -/
-- Art. VII §2(e)(2)(i)(A) and §2(e)(2)(i)(B) at the instant after the
-- transaction, with the §2(e)(5) relief applied per `reading`.
def passesOwnCurrentYearTest (reading : TransitionReliefReading)
    (levels : ApronLevels) (year : SalaryCapYear)
    (transaction : RestrictedTransaction) (apronAfter : Dollars) : Bool :=
  let tier := getApplicableApronTier transaction
  match reading, isRelievedIn year transaction with
  | .liftsImmediateTestToo, true => true
  | _, _ => fitsUnder levels apronAfter tier

/-- The part of the Salary Cap Year in which a transaction happens.

Only the post-season window carries a projected Apron Team Salary for the
Subsequent Salary Cap Year.
-/
-- Art. VII §2(e)(2)(ii) and §2(e)(3)
inductive SeasonWindow where
  | throughRegularSeason
  | afterRegularSeason (projectedSubsequentApron : Dollars)
  deriving Repr

/-- Returns whether the transaction passes the Subsequent Salary Cap Year test.

The projection uses the current year's apron levels, as §2(e)(3)(ii) states.
-/
-- Art. VII §2(e)(2)(ii)(A), §2(e)(3)(ii)
def passesSubsequentYearTest (levels : ApronLevels) (window : SeasonWindow)
    (transaction : RestrictedTransaction) : Bool :=
  match window with
  | .throughRegularSeason => true
  | .afterRegularSeason projected =>
    !isTestedAgainstSubsequentYear transaction ||
      fitsUnder levels projected (getApplicableApronTier transaction)

/-- Returns whether §2(e) permits a table transaction.

`history` holds the table transactions made earlier in the same year.
-/
-- Art. VII §2(e)(2)(i)-(iii), §2(e)(5)
def permitsRestrictedTransaction (reading : TransitionReliefReading)
    (levels : ApronLevels) (year : SalaryCapYear) (window : SeasonWindow)
    (history : List RestrictedTransaction)
    (transaction : RestrictedTransaction) (apronAfter : Dollars) : Bool :=
  passesOwnCurrentYearTest reading levels year transaction apronAfter &&
    (collectActiveHardCaps year history).all (fitsUnder levels apronAfter) &&
    !(history.contains signWithTaxpayerMle &&
      isBlockedAfterTaxpayerMle year transaction) &&
    passesSubsequentYearTest levels window transaction

/-- The 2023-24 apron levels that the §2(e) examples assume. -/
-- Art. VII §2(e), examples following §2(e)(5)
def exampleLevels2023 : ApronLevels :=
  { firstApron := 170000000, secondApron := 180500000 }

/-- The 2023-24 Salary Cap Year. -/
def year2023 : SalaryCapYear := ⟨2023⟩

/-! ## Findings -/

/-- Example 5 of §2(e) is prohibited if §2(e)(5) lifts only §2(e)(2)(i)(B).

Team E uses the Transition Traded Player Exception after the 2023-24 Regular
Season. The 2023-24 Apron Team Salary afterwards is $175 million, above the
$170 million First Apron Level. The projected 2024-25 amount is $168 million.
-/
theorem exampleFive_dependsOnReadingOfRelief :
    permitsRestrictedTransaction .liftsOngoingLimitOnly exampleLevels2023
        year2023 (.afterRegularSeason 168000000) [] acquireWithTransitionTpe
        175000000 = false ∧
      permitsRestrictedTransaction .liftsImmediateTestToo exampleLevels2023
        year2023 (.afterRegularSeason 168000000) [] acquireWithTransitionTpe
        175000000 = true := by
  decide

/-- Outside the §2(e)(5) relief, the immediate test adds nothing.

The ongoing limit of §2(e)(2)(i)(B) covers the instant after the transaction,
so §2(e)(2)(i)(A) has independent force only for relieved rows. That is the
only place where the two readings of §2(e)(5) differ.
-/
theorem readings_agree_outsideRelief (levels : ApronLevels)
    (year : SalaryCapYear) (transaction : RestrictedTransaction)
    (apronAfter : Dollars) (notRelieved : isRelievedIn year transaction = false) :
    passesOwnCurrentYearTest .liftsOngoingLimitOnly levels year transaction
        apronAfter =
      passesOwnCurrentYearTest .liftsImmediateTestToo levels year transaction
        apronAfter := by
  simp [passesOwnCurrentYearTest, notRelieved]

/-- Under the Example 5 reading, row G never limits the current year.

The Transition Traded Player Exception exists only in 2023-24 (§6(j)(1)(iii)),
and §2(e)(5) relieves row G in exactly that year. Row G then binds only
through the post-season test against the Subsequent Salary Cap Year.
-/
theorem transitionRow_neverLimitsCurrentYear (levels : ApronLevels)
    (apronAfter : Dollars) (history : List RestrictedTransaction) :
    passesOwnCurrentYearTest .liftsImmediateTestToo levels year2023
        acquireWithTransitionTpe apronAfter = true ∧
      collectActiveHardCaps year2023 (acquireWithTransitionTpe :: history) =
        collectActiveHardCaps year2023 history := by
  constructor <;> rfl

/-! ## Consistency checks that found no defect -/

/-- The 2024-25 apron levels that the §2(e) examples assume. -/
-- Art. VII §2(e), examples following §2(e)(5)
def exampleLevels2024 : ApronLevels :=
  { firstApron := 178500000, secondApron := 189500000 }

/-- The model reproduces the outcomes of Examples 2 and 4 of §2(e).

Example 2 permits a late Standard Traded Player Exception trade. Example 4
prohibits an Aggregated trade that ends at $195 million.
-/
theorem examplesTwoAndFour_reproduced (reading : TransitionReliefReading) :
    permitsRestrictedTransaction reading exampleLevels2024 ⟨2024⟩
        (.afterRegularSeason 175000000) [] acquireWithLateStandardTpe
        177000000 = true ∧
      permitsRestrictedTransaction reading exampleLevels2024 ⟨2024⟩
        .throughRegularSeason [] acquireWithAggregatedTpe 195000000 = false := by
  cases reading <;> decide

/-- Every row that can occur after the Regular Season is in rows E through J.

So restricting the post-season test of §2(e)(2)(ii) to rows E-J leaves no
table transaction untested in that window.
-/
theorem postSeasonRows_coveredBySubsequentYearTest :
    ∀ transaction ∈ allRestrictedTransactions,
      canOccurAfterRegularSeason transaction = true →
        isTestedAgainstSubsequentYear transaction = true := by
  decide

/-- The §2(e)(2)(iii) bar after a Taxpayer Mid-Level signing matches §2(e)(5).

Row F is relieved in 2023-24, and it is also the only row that the 2023-24 bar
omits but the later bar includes.
-/
theorem taxpayerMleBar_alignedWithRelief :
    ∀ transaction ∈ allRestrictedTransactions,
      (isBlockedAfterTaxpayerMle ⟨2024⟩ transaction &&
          !isBlockedAfterTaxpayerMle year2023 transaction) =
        (transaction == acquireWithLateStandardTpe) := by
  decide

end NbaCba.ArticleVII.Aprons
