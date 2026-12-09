import NbaCba.Core

/-!
# Right of Set-Off (Art. XXVII)

Formalizes the three-step set-off calculation of Art. XXVII §1(a), the
net-of-tax gross-up of §1(b), and the allocation of a set-off amount over a
stretched payment schedule in §5(a). The examples (X), (Y), and (Z) of
§5(c) are checked against the model.

Step 3 takes 50% of a whole-dollar amount and §5(a) divides by a number of
Seasons; the CBA states no rounding rule, so both divisions round down here.
-/

namespace NbaCba.ArticleXXVII.SetOff

open NbaCba

/-- The player's Years of Service when the First Contract was terminated, as Step 2 distinguishes them. -/
-- Art. XXVII §1(a), Step 2
inductive ServiceAtTermination where
  | noYears
  | oneOrMoreYears
  deriving DecidableEq, Repr

/-- The two Minimum Annual Salaries of the termination Salary Cap Year that Step 2 may subtract. -/
-- Art. XXVII §1(a), Step 2
structure TerminationYearMinimums where
  zeroYearsMinimum : Dollars
  oneYearMinimum : Dollars
  deriving DecidableEq, Repr

/-- Returns the amount that Step 2 subtracts. -/
-- Art. XXVII §1(a), Step 2
def selectStep2Deduction (minimums : TerminationYearMinimums) : ServiceAtTermination → Dollars
  | .noYears => minimums.zeroYearsMinimum
  | .oneOrMoreYears => minimums.oneYearMinimum

/--
Returns the set-off amount for one Salary Cap Year: half of the Subsequent
Team compensation above the Step 2 deduction, or zero.
-/
-- Art. XXVII §1(a), Steps 1-3
def computeSetOffAmount (minimums : TerminationYearMinimums) (service : ServiceAtTermination)
    (subsequentCompensation : Dollars) : Dollars :=
  ⟨(subsequentCompensation - selectStep2Deduction minimums service).amount / 2⟩

/-- Returns the compensation deemed earned from net-of-tax pay: net divided by 0.65, rounded down. -/
-- Art. XXVII §1(b)
def grossUpNetOfTax (netCompensation : Dollars) : Dollars :=
  ⟨netCompensation.amount * 100 / 65⟩

/-- Returns the number of Seasons over which Art. II §4(k)(ii)(y) stretches the remaining protected pay. -/
-- Art. II §4(k)(ii)(y)
def computeStretchSeasons (remainingSeasons : Nat) : Nat := 2 * remainingSeasons + 1

/-- Returns the per-Season reduction when a set-off amount is spread over the stretch Seasons left. -/
-- Art. XXVII §5(a)
def allocateOverStretch (setOff : Dollars) (stretchSeasonsLeft : Nat) : Dollars :=
  ⟨setOff.amount / stretchSeasonsLeft⟩

/-- Example (X): a $600,000 set-off over a three-Season stretch of $1 million payments. -/
-- Art. XXVII §5(c)(X)
theorem exampleX_matches :
    computeStretchSeasons 1 = 3 ∧ allocateOverStretch 600000 3 = 200000 := by decide

/--
Examples (Y) and (Z): $6 million stretched over five Seasons, then reduced by
$600,000 over five Seasons and by $500,000 over the four Seasons left.
-/
-- Art. XXVII §5(c)(Y)-(Z)
theorem examplesYZ_match :
    computeStretchSeasons 2 = 5 ∧
    allocateOverStretch 6000000 5 = 1200000 ∧
    (1200000 : Dollars) - allocateOverStretch 600000 5 = 1080000 ∧
    (1080000 : Dollars) - allocateOverStretch 500000 4 = 955000 := by
  decide

/-- Illustrative 2023-24 minimums: the Exhibit C amounts raised by the 2023-24 Salary Cap growth. -/
def minimums2023 : TerminationYearMinimums := ⟨1119563, 1801769⟩

/--
The facts of example (Y), except that Subsequent Team B pays $10 million for
2025-26, whose unearned Base Compensation under the First Contract is $3
million.
-/
def unearnedBaseFor2025 : Dollars := 3000000

/-- The stretched payments left after 2024-25 in example (Y): four of $1,080,000. -/
def remainingStretchedPay : Dollars := ⟨4 * 1080000⟩

/-- The Step 3 amount for a $10 million Subsequent Team salary. -/
def largeSetOff : Dollars := computeSetOffAmount minimums2023 .oneOrMoreYears 10000000

/--
How a set-off larger than the year's unearned Base Compensation reduces a
stretched schedule.
-/
-- Art. XXVII §1(a), Step 3, §5(a)
inductive SetOffCapReading where
  /-- §5(a) spreads the whole Step 3 amount, uncapped. -/
  | uncapped
  /-- Step 3 reduces only the liability "in respect of the relevant Salary Cap Year". -/
  | cappedAtYearLiability
  deriving DecidableEq, Repr

/-- Returns the stretched pay left after the set-off under a reading. -/
-- Art. XXVII §1(a), Step 3, §5(a)
def computePayAfterSetOff (reading : SetOffCapReading) : Dollars :=
  match reading with
  | .uncapped => remainingStretchedPay - largeSetOff
  | .cappedAtYearLiability => remainingStretchedPay - Dollars.min largeSetOff unearnedBaseFor2025

/--
The Step 3 amount ($4,099,115) exceeds the $3 million owed for 2025-26. The
uncapped §5(a) allocation also consumes $1,099,115 of pay owed for 2024-25.
-/
-- Art. XXVII §1(a), Step 3, §5(a)
theorem stretchedSetOff_exceedsYearLiability :
    largeSetOff = 4099115 ∧
    unearnedBaseFor2025 < largeSetOff ∧
    computePayAfterSetOff .uncapped = 220885 ∧
    computePayAfterSetOff .cappedAtYearLiability = 1320000 :=
  ⟨rfl, by decide, rfl, rfl⟩

end NbaCba.ArticleXXVII.SetOff
