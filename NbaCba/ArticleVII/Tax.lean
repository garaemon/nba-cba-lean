import NbaCba.Core

/-!
# Luxury tax

Formalizes the Tax Bracket Amount of Art. VII §2(d)(1)(ii), the tax rate
tables of §2(d)(2)(i)-(ii), and the choice between Standard and Repeater
Tax Rates in §2(d)(2).

Tax rates are kept in cents per dollar, so "$1.75-for-$1" is 175.
-/

namespace NbaCba.ArticleVII.Tax

open NbaCba

/-- Returns $5 million scaled by the Salary Cap of the year over the 2023-24 Salary Cap. -/
-- Art. VII §2(d)(1)(ii)
def computeTaxBracketAmount (capOfYear cap2023 : Dollars) : Dollars :=
  ⟨5_000_000 * capOfYear.amount / cap2023.amount⟩

/-- The two rate tables of §2(d)(2). -/
-- Art. VII §2(d)(2)(A)-(B)
inductive RateTable where
  | standard
  | repeater
  deriving DecidableEq, Repr

/-- The two columns of each rate table. -/
-- Art. VII §2(d)(2)(i)-(ii), column headings
inductive RatePeriod where
  /-- The 2023-24 and 2024-25 Salary Cap Years. -/
  | firstTwoYears
  /-- The 2025-26 Salary Cap Year and later. -/
  | fromTwentyTwentyFive
  deriving DecidableEq, Repr

/-- Returns the rate column that applies to a Salary Cap Year. -/
-- Art. VII §2(d)(2)(i)-(ii), column headings
def selectRatePeriod (year : SalaryCapYear) : RatePeriod :=
  if year.startYear ≤ 2024 then .firstTwoYears else .fromTwentyTwentyFive

/-- Returns the rate in cents per dollar for the bracket with the given zero-based index. -/
-- Art. VII §2(d)(2)(i)-(ii)
def selectRateCents (table : RateTable) (period : RatePeriod) (bracketIndex : Nat) : Nat :=
  let listedRates : List Nat := match table, period with
    | .standard, .firstTwoYears => [150, 175, 250, 325]
    | .standard, .fromTwentyTwentyFive => [100, 125, 350, 475]
    | .repeater, .firstTwoYears => [250, 275, 350, 425]
    | .repeater, .fromTwentyTwentyFive => [300, 325, 550, 675]
  -- From 400% of the Tax Bracket Amount on, each further 100% adds $0.50.
  listedRates.getD bracketIndex (listedRates.getD 3 0 + 50 * (bracketIndex - 3))

/--
Returns the tax in cents on an amount above the Tax Level, charging each full
bracket at its rate and the remainder at the next bracket's rate.
-/
-- Art. VII §2(d)(2)
def computeTaxCents (table : RateTable) (period : RatePeriod)
    (bracketAmount excessOverTaxLevel : Dollars) : Nat :=
  let fullBrackets := excessOverTaxLevel.amount / bracketAmount.amount
  let remainder := excessOverTaxLevel.amount % bracketAmount.amount
  let fullBracketTax := ((List.range fullBrackets).map fun index =>
    selectRateCents table period index * bracketAmount.amount).sum
  fullBracketTax + selectRateCents table period fullBrackets * remainder

/-- The first tax example of §2(d)(2): $28.75 million. -/
theorem taxExampleTeamA :
    computeTaxCents .standard .firstTwoYears ⟨5_000_000⟩ ⟨15_000_000⟩ = 2_875_000_000 := by
  decide

/-- The second tax example of §2(d)(2): $24 million. -/
theorem taxExampleTeamB :
    computeTaxCents .standard .fromTwentyTwentyFive ⟨6_000_000⟩ ⟨15_000_000⟩
      = 2_400_000_000 := by
  decide

/-- The third tax example of §2(d)(2): $51.625 million. -/
theorem taxExampleTeamC :
    computeTaxCents .repeater .fromTwentyTwentyFive ⟨6_500_000⟩ ⟨15_000_000⟩
      = 5_162_500_000 := by
  decide

/-- The open-ended row matches its own example: 400%-500% is $3.75 (standard, 2023-25). -/
theorem openEndedRowMatchesExample :
    selectRateCents .standard .firstTwoYears 4 = 375 ∧
      selectRateCents .standard .fromTwentyTwentyFive 4 = 525 ∧
      selectRateCents .repeater .firstTwoYears 4 = 475 ∧
      selectRateCents .repeater .fromTwentyTwentyFive 4 = 725 := by
  decide

/--
A shared bracket boundary, such as "$0 - 100%" and "100% - 200%", does not
change the tax: charging the amount at the boundary to either bracket gives the
same total.
-/
theorem bracketBoundaryIsHarmless (table : RateTable) (period : RatePeriod)
    (bracketAmount : Nat) (bracketCount : Nat) :
    computeTaxCents table period ⟨bracketAmount + 1⟩ ⟨(bracketAmount + 1) * (bracketCount + 1)⟩
      = ((List.range bracketCount).map fun index =>
          selectRateCents table period index * (bracketAmount + 1)).sum
        + selectRateCents table period bracketCount * (bracketAmount + 1) := by
  simp only [computeTaxCents]
  rw [Nat.mul_div_cancel_left _ (Nat.succ_pos _), Nat.mul_mod_right,
    List.range_succ, List.map_append, List.sum_append]
  simp

/--
The 2023-24 tax on $5,000,001 above the Tax Level includes a fraction of a
cent, and the CBA states no rounding rule for the tax.
-/
theorem taxCanBeFractional :
    computeTaxCents .standard .firstTwoYears ⟨5_000_000⟩ ⟨5_000_001⟩ % 100 ≠ 0 := by
  decide

/--
A Tax Bracket Amount is not a whole dollar for every Salary Cap; the CBA states
no rounding rule.
-/
theorem taxBracketAmountCanBeFractional :
    (5_000_000 * 140_588_000) % 136_021_000 ≠ 0 := by
  decide

/--
§2(d)(1)(ii) does not say whether "the Salary Cap" is the amount in force or
the §2(a)(1)-(3) amount; the "For clarity" sentence in §2(a)(4) covers only
§2(a)(4). The two readings give different brackets.
-/
theorem taxBracketAmountDependsOnCapStage :
    computeTaxBracketAmount ⟨136_021_000⟩ ⟨136_021_000⟩
      ≠ computeTaxBracketAmount ⟨136_021_000⟩ ⟨140_000_000⟩ := by
  decide

/-! ## Standard versus Repeater Tax Rates -/

/-- Whether the Team's Tax Team Salary exceeded the Tax Level in one preceding Salary Cap Year. -/
-- Art. VII §2(d)(2)
inductive PrecedingYearStatus where
  | exceededTaxLevel
  | didNotExceedTaxLevel
  deriving DecidableEq, Repr

/-- Counts the preceding years with the given status. -/
def countYearsWithStatus (status : PrecedingYearStatus)
    (precedingYears : List PrecedingYearStatus) : Nat :=
  (precedingYears.filter (· == status)).length

/--
Literal §2(d)(2)(A): did not exceed the Tax Level in three or more of the four
preceding years.
-/
-- Art. VII §2(d)(2)(A)
def qualifiesForStandardRatesLiterally (precedingYears : List PrecedingYearStatus) : Bool :=
  countYearsWithStatus .didNotExceedTaxLevel (precedingYears.take 4) ≥ 3

/-- §2(d)(2)(B): exceeded the Tax Level in three or more of the four preceding years. -/
-- Art. VII §2(d)(2)(B)
def qualifiesForRepeaterRates (precedingYears : List PrecedingYearStatus) : Bool :=
  countYearsWithStatus .exceededTaxLevel (precedingYears.take 4) ≥ 3

/--
A team that paid tax in exactly two of the four preceding years fits neither
literal rate table.
-/
theorem twoOfFourTaxpayerFitsNeitherTable :
    let history := [PrecedingYearStatus.exceededTaxLevel, .exceededTaxLevel,
      .didNotExceedTaxLevel, .didNotExceedTaxLevel]
    qualifiesForStandardRatesLiterally history = false ∧
      qualifiesForRepeaterRates history = false := by
  decide

/--
A Team with fewer than three preceding years, such as a new Expansion Team, fits
neither literal table.
-/
theorem shortHistoryFitsNeitherTable :
    let history := [PrecedingYearStatus.didNotExceedTaxLevel]
    qualifiesForStandardRatesLiterally history = false ∧
      qualifiesForRepeaterRates history = false := by
  decide

/-- Reading §2(d)(2)(A) as "not (B)" makes the two tables cover every history. -/
theorem complementReadingCoversEveryHistory (precedingYears : List PrecedingYearStatus) :
    (!qualifiesForRepeaterRates precedingYears) || qualifiesForRepeaterRates precedingYears := by
  cases qualifiesForRepeaterRates precedingYears <;> rfl

end NbaCba.ArticleVII.Tax
