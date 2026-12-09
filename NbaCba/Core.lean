/-!
# Core vocabulary of the NBA CBA (July 2023)

This module defines the domain types that every article of the formalization
shares. Each article lives in its own module and imports this one.

Conventions:

- Money is a whole number of US dollars. The CBA rounds some amounts, and each
  rounding rule is modeled explicitly where the CBA states it.
- Percentages and fractions are exact ratios of natural numbers, so
  "104.5%" is `Ratio.mk 1045 1000`.
- A Salary Cap Year runs from July 1 through the following June 30, and is
  identified by the calendar year in which it starts (2023 means 2023-24).
-/

namespace NbaCba

/-- An amount of money in whole US dollars. -/
structure Dollars where
  amount : Nat
  deriving DecidableEq, Repr, Inhabited

namespace Dollars

instance : Add Dollars := ⟨fun left right => ⟨left.amount + right.amount⟩⟩
instance : Sub Dollars := ⟨fun left right => ⟨left.amount - right.amount⟩⟩
instance : LE Dollars := ⟨fun left right => left.amount ≤ right.amount⟩
instance : LT Dollars := ⟨fun left right => left.amount < right.amount⟩
instance : OfNat Dollars n := ⟨⟨n⟩⟩

instance (left right : Dollars) : Decidable (left ≤ right) :=
  inferInstanceAs (Decidable (left.amount ≤ right.amount))

instance (left right : Dollars) : Decidable (left < right) :=
  inferInstanceAs (Decidable (left.amount < right.amount))

/-- Reduces an order on `Dollars` to the order on the whole-dollar amounts. -/
theorem le_iff_amount (left right : Dollars) :
    left ≤ right ↔ left.amount ≤ right.amount := Iff.rfl

/-- Reduces a strict order on `Dollars` to the order on the whole-dollar amounts. -/
theorem lt_iff_amount (left right : Dollars) :
    left < right ↔ left.amount < right.amount := Iff.rfl

/-- Returns the larger of two amounts. -/
def max (left right : Dollars) : Dollars := ⟨Nat.max left.amount right.amount⟩

/-- Returns the smaller of two amounts. -/
def min (left right : Dollars) : Dollars := ⟨Nat.min left.amount right.amount⟩

end Dollars

/-- An exact non-negative ratio, used for percentages and day fractions. -/
structure Ratio where
  numerator : Nat
  denominator : Nat
  denominatorPositive : 0 < denominator := by decide
  deriving Repr

namespace Ratio

/-- Returns `p` percent as a ratio, such as `percent 30` for 30%. -/
def percent (p : Nat) : Ratio := ⟨p, 100, by decide⟩

/-- Returns `p` tenths of a percent, such as `perMille 1045` for 104.5%. -/
def perMille (p : Nat) : Ratio := ⟨p, 1000, by decide⟩

/-- Applies the ratio to an amount and rounds down to a whole dollar. -/
def applyFloor (ratio : Ratio) (money : Dollars) : Dollars :=
  ⟨money.amount * ratio.numerator / ratio.denominator⟩

/-- Compares two ratios exactly by cross-multiplication. -/
def le (left right : Ratio) : Prop :=
  left.numerator * right.denominator ≤ right.numerator * left.denominator

/-- Compares two ratios strictly by cross-multiplication. -/
def lt (left right : Ratio) : Prop :=
  left.numerator * right.denominator < right.numerator * left.denominator

instance : LE Ratio := ⟨le⟩
instance : LT Ratio := ⟨lt⟩

instance (left right : Ratio) : Decidable (left ≤ right) :=
  inferInstanceAs (Decidable (left.numerator * right.denominator
    ≤ right.numerator * left.denominator))

instance (left right : Ratio) : Decidable (left < right) :=
  inferInstanceAs (Decidable (left.numerator * right.denominator
    < right.numerator * left.denominator))

end Ratio

/-- A Salary Cap Year, identified by the calendar year of its July 1 start. -/
structure SalaryCapYear where
  startYear : Nat
  deriving DecidableEq, Repr, Ord

/-- Returns the Salary Cap Year that follows the given one. -/
def SalaryCapYear.next (year : SalaryCapYear) : SalaryCapYear := ⟨year.startYear + 1⟩

/-- An NBA Season, identified by the calendar year in which it starts. -/
structure Season where
  startYear : Nat
  deriving DecidableEq, Repr, Ord

/-- A calendar date. The formalization does not validate day ranges. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Identifies an NBA Team. -/
structure TeamId where
  value : Nat
  deriving DecidableEq, Repr

/-- Identifies a player. -/
structure PlayerId where
  value : Nat
  deriving DecidableEq, Repr

/-- The kinds of Player Contract that the CBA treats differently. -/
inductive ContractKind where
  | standard
  | tenDay
  | restOfSeason
  | twoWay
  | rookieScale
  deriving DecidableEq, Repr

-- Art. I §1(iiii)
/-- The number of Years of Service credited to a player. -/
structure YearsOfService where
  count : Nat
  deriving DecidableEq, Repr

-- Art. I §1(t), §1(yy); Art. VII §8
/-- The means by which a player moved to a Team. -/
inductive TeamChangeMeans where
  | trade
  | waiverClaim
  | signing
  deriving DecidableEq, Repr

-- Art. VII §2(a)(1), §2(a)(4)
/-- The five league-wide amounts that Art. VII §2(a) fixes for a Salary Cap Year. -/
structure LeagueLevels where
  minimumTeamSalary : Dollars
  salaryCap : Dollars
  taxLevel : Dollars
  firstApronLevel : Dollars
  secondApronLevel : Dollars
  deriving DecidableEq, Repr

/-- Holds when Minimum Team Salary < Salary Cap < Tax Level < First Apron < Second Apron. -/
def LeagueLevels.IsStrictlyOrdered (levels : LeagueLevels) : Prop :=
  levels.minimumTeamSalary.amount < levels.salaryCap.amount ∧
  levels.salaryCap.amount < levels.taxLevel.amount ∧
  levels.taxLevel.amount < levels.firstApronLevel.amount ∧
  levels.firstApronLevel.amount < levels.secondApronLevel.amount

instance (levels : LeagueLevels) : Decidable levels.IsStrictlyOrdered :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

end NbaCba
