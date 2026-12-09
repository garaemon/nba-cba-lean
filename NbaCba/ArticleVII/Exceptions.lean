import NbaCba.Core
import NbaCba.ArticleVII.Aprons

/-!
# Salary Cap Exceptions and their apron conditions (Art. VII §6)

This module models the Mid-Level family of Exceptions, the §6(f)(5) deemed
Taxpayer Mid-Level use, and the Exceptions that can give an acquiring Team
"Room" for a sign-and-trade.
-/

namespace NbaCba.ArticleVII.Exceptions

open NbaCba.ArticleVII.Aprons
open NbaCba.ArticleVII.Aprons.RestrictedTransaction

/-- Returns the Bi-annual Exception amount, 3.32% of the Salary Cap. -/
-- Art. VII §6(d)(1)
def computeBiannualAmount (salaryCap : Dollars) : Dollars :=
  ⟨salaryCap.amount * 332 / 10000⟩

/-- Returns the Non-Taxpayer Mid-Level amount, 9.12% of the Salary Cap. -/
-- Art. VII §6(e)(1)
def computeNonTaxpayerMleAmount (salaryCap : Dollars) : Dollars :=
  ⟨salaryCap.amount * 912 / 10000⟩

/-- Returns the Room Mid-Level amount, 5.678% of the Salary Cap. -/
-- Art. VII §6(g)(1)
def computeRoomMleAmount (salaryCap : Dollars) : Dollars :=
  ⟨salaryCap.amount * 5678 / 100000⟩

/-- Returns the Taxpayer Mid-Level amount, $5 million scaled by the cap.

The CBA does not state a rounding rule; this rounds down.
-/
-- Art. VII §6(f)(1)
def computeTaxpayerMleAmount (salaryCap salaryCap2023 : Dollars) : Dollars :=
  ⟨5000000 * salaryCap.amount / salaryCap2023.amount⟩

/-- Returns whether a signing meets the Taxpayer Mid-Level apron proviso.

The Apron Team Salary right after the signing must exceed the First Apron.
-/
-- Art. VII §6(f)(1)
def meetsTaxpayerMleProviso (levels : ApronLevels) (apronAfter : Dollars) :
    Bool :=
  decide (levels.firstApron < apronAfter)

/-- Returns whether a Taxpayer Mid-Level signing is permitted by §2(e) and §6(f).

Table rows and the proviso are both checked.
-/
-- Art. VII §2(e)(4) row K, §6(f)(1)
def permitsTaxpayerMleSigning (reading : TransitionReliefReading)
    (levels : ApronLevels) (year : SalaryCapYear)
    (history : List RestrictedTransaction) (apronAfter : Dollars) : Bool :=
  meetsTaxpayerMleProviso levels apronAfter &&
    permitsRestrictedTransaction reading levels year .throughRegularSeason
      history signWithTaxpayerMle apronAfter

/-! ## Findings -/

/-- No signing passes both the row B test and the Taxpayer Mid-Level proviso.

§6(f)(5) deems an earlier Non-Taxpayer Mid-Level signing to be a Taxpayer
Mid-Level signing "for all purposes under this Article VII". That earlier
signing passed the row B test, so it could never have met the §6(f)(1)
proviso. The deemed use is therefore one that §6(f)(1) itself forbids.
-/
theorem deemedTaxpayerMle_neverMeetsProviso (reading : TransitionReliefReading)
    (levels : ApronLevels) (year : SalaryCapYear) (window : SeasonWindow)
    (history : List RestrictedTransaction) (apronAfter : Dollars)
    (passedRowB : permitsRestrictedTransaction reading levels year window
      history signOrAcquireWithNonTaxpayerMle apronAfter = true) :
    meetsTaxpayerMleProviso levels apronAfter = false := by
  cases reading <;>
  · simp only [permitsRestrictedTransaction, passesOwnCurrentYearTest,
      isRelievedIn, isRowFThroughJ, fitsUnder, getApplicableApronTier,
      ApronLevels.levelOf, Bool.and_false, Bool.and_eq_true,
      decide_eq_true_eq, Dollars.le_iff_amount] at passedRowB
    simp only [meetsTaxpayerMleProviso, decide_eq_false_iff_not,
      Dollars.lt_iff_amount]
    omega

/-! ## Consistency checks that found no defect -/

/-- The row B test and the Taxpayer Mid-Level proviso split every salary.

A signing team can always use exactly one of the two by its apron position.
-/
theorem midLevelApronTests_partition (levels : ApronLevels)
    (apronAfter : Dollars) :
    (decide (apronAfter ≤ levels.firstApron) ||
        meetsTaxpayerMleProviso levels apronAfter) = true ∧
      (decide (apronAfter ≤ levels.firstApron) &&
        meetsTaxpayerMleProviso levels apronAfter) = false := by
  simp only [meetsTaxpayerMleProviso, Bool.or_eq_true, Bool.and_eq_false_iff,
    decide_eq_true_eq, decide_eq_false_iff_not, Dollars.le_iff_amount,
    Dollars.lt_iff_amount]
  omega

/-- The rows that a Taxpayer Mid-Level signing bars in 2024-25 and later. -/
def rowsBarredAfterTaxpayerMle : List RestrictedTransaction :=
  [signOrAcquireWithBiannual, signOrAcquireWithNonTaxpayerMle,
   acquireSignAndTrade, signTerminatedHighSalaryPlayer,
   acquireWithExpandedTpe, acquireWithLateStandardTpe]

/-- From 2024-25, a Taxpayer Mid-Level signing and rows A-F exclude each other.

The order does not matter:

- A row A-F transaction first sets a First Apron hard cap, which defeats the
  Taxpayer Mid-Level proviso.
- A Taxpayer Mid-Level signing first triggers the §2(e)(2)(iii)(B) bar.
-/
theorem taxpayerMle_excludesRowsAThroughF_inEitherOrder
    (reading : TransitionReliefReading) (levels : ApronLevels)
    (year : SalaryCapYear) (laterYear : year.startYear ≠ 2023)
    (window : SeasonWindow) (apronAfter : Dollars) :
    ∀ row ∈ rowsBarredAfterTaxpayerMle,
      permitsTaxpayerMleSigning reading levels year [row] apronAfter = false ∧
        permitsRestrictedTransaction reading levels year window
          [signWithTaxpayerMle] row apronAfter = false := by
  have notYear : (year.startYear == 2023) = false := by simpa using laterYear
  intro row member
  simp only [rowsBarredAfterTaxpayerMle, List.mem_cons, List.mem_nil_iff,
    or_false] at member
  rcases member with h | h | h | h | h | h <;> subst h <;>
  · constructor
    · simp only [permitsTaxpayerMleSigning, meetsTaxpayerMleProviso,
        permitsRestrictedTransaction, collectActiveHardCaps, isRelievedIn,
        isRowFThroughJ, notYear, Bool.false_and, Bool.not_false, List.filter_cons, List.filter_nil, ite_true,
        List.map_cons, List.map_nil, List.all_cons, List.all_nil,
        getApplicableApronTier, fitsUnder, ApronLevels.levelOf]
      simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not,
        Dollars.le_iff_amount, Dollars.lt_iff_amount]
      omega
    · simp [permitsRestrictedTransaction, isBlockedAfterTaxpayerMle, laterYear]

/-! ## Room for a sign-and-trade -/

/-- The sources of "Room" listed in the definition of the term. -/
-- Art. I §1(kkk)
inductive RoomSource where
  | capRoom
  | disabledPlayer
  | biannual
  | nonTaxpayerMle
  | taxpayerMle
  | roomMle
  | tradedPlayer
  deriving DecidableEq, Repr

/-- The longest remaining term of a Contract that a Room source can absorb. -/
inductive AcquisitionTermLimit where
  | cannotAcquire
  | unlimited
  | atMostSeasons (seasons : Nat)
  deriving Repr

/-- Returns how long a Contract a Room source can acquire by assignment. -/
-- Art. VII §6(c)(1)(iii): one Season remaining.
-- Art. VII §6(d)(1)-(2), §6(e)(1)-(2), §6(g)(1)-(2): no assignment before
-- 2024-25, then at most 2, 4, and 3 Seasons.
-- Art. VII §6(f)(1): the Taxpayer Mid-Level Exception only signs players.
def getAcquisitionTermLimit (year : SalaryCapYear) :
    RoomSource → AcquisitionTermLimit
  | .capRoom => .unlimited
  | .tradedPlayer => .unlimited
  | .disabledPlayer => .atMostSeasons 1
  | .taxpayerMle => .cannotAcquire
  | .biannual => if year.startYear < 2024 then .cannotAcquire else .atMostSeasons 2
  | .nonTaxpayerMle =>
    if year.startYear < 2024 then .cannotAcquire else .atMostSeasons 4
  | .roomMle => if year.startYear < 2024 then .cannotAcquire else .atMostSeasons 3

/-- Returns whether a Room source can absorb a sign-and-trade of a given term.

The Contract is signed before the Regular Season (§8(e)(1)(v)), so its
remaining term equals its full term.
-/
-- Art. VII §8(e)(1)(ii), (vii)
def canSupplySignAndTradeRoom (year : SalaryCapYear) (source : RoomSource)
    (contractSeasons : Nat) : Bool :=
  3 ≤ contractSeasons && contractSeasons ≤ 4 &&
    match getAcquisitionTermLimit year source with
    | .cannotAcquire => false
    | .unlimited => true
    | .atMostSeasons limit => contractSeasons ≤ limit

/-- Three of the Room sources can never absorb a sign-and-trade.

The Disabled Player, Bi-annual, and Taxpayer Mid-Level Exceptions appear in
the definition of Room, but none of them can satisfy §8(e)(1)(vii).
-/
theorem signAndTradeRoom_unreachableSources (year : SalaryCapYear)
    (contractSeasons : Nat) :
    canSupplySignAndTradeRoom year .disabledPlayer contractSeasons = false ∧
      canSupplySignAndTradeRoom year .biannual contractSeasons = false ∧
      canSupplySignAndTradeRoom year .taxpayerMle contractSeasons = false := by
  by_cases early : year.startYear < 2024 <;>
    simp only [canSupplySignAndTradeRoom, getAcquisitionTermLimit, early,
      ite_true, ite_false, Bool.and_false, Bool.and_eq_false_iff,
      decide_eq_false_iff_not, and_true]
  · omega
  · exact ⟨by omega, by omega⟩

/-- From 2024-25 the Room Mid-Level Exception absorbs only 3-Season deals. -/
theorem signAndTradeRoom_roomMleOnlyThreeSeasons :
    canSupplySignAndTradeRoom ⟨2024⟩ .roomMle 3 = true ∧
      canSupplySignAndTradeRoom ⟨2024⟩ .roomMle 4 = false ∧
      canSupplySignAndTradeRoom ⟨2024⟩ .nonTaxpayerMle 4 = true := by
  decide

end NbaCba.ArticleVII.Exceptions
