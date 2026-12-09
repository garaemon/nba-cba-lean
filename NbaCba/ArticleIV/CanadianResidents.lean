import NbaCba.Core

/-!
# Cash payments to Canadian Residents

Formalizes the Adjusted Gross Amount of Art. IV §7(a)(4). The definition is
circular: the Ontario Employer Health Tax (EHT) is computed "on such adjusted
gross amount", the very amount being defined. In exact arithmetic the equation
`adjusted + rate * adjusted = gross` has the one solution
`gross / (1 + rate)`, which this module uses.
-/

namespace NbaCba.ArticleIV.CanadianResidents

open NbaCba

/-- Returns whether `adjusted` satisfies §7(a)(4) exactly for the EHT rate. -/
-- Art. IV §7(a)(4)
def isAdjustedGrossAmount (ehtRate : Ratio) (gross adjusted : Dollars) : Prop :=
  adjusted.amount * (ehtRate.denominator + ehtRate.numerator) = gross.amount * ehtRate.denominator

instance (ehtRate : Ratio) (gross adjusted : Dollars) :
    Decidable (isAdjustedGrossAmount ehtRate gross adjusted) :=
  inferInstanceAs (Decidable (_ = _))

/-- Returns the Adjusted Gross Amount `gross / (1 + rate)`, rounded down to a whole dollar. -/
-- Art. IV §7(a)(4)
def computeAdjustedGrossAmount (ehtRate : Ratio) (gross : Dollars) : Dollars :=
  ⟨gross.amount * ehtRate.denominator / (ehtRate.denominator + ehtRate.numerator)⟩

/-- At a 1.95% EHT rate, a $101,950 Gross Amount yields exactly $100,000. -/
-- Art. IV §7(a)(4)
example : isAdjustedGrossAmount ⟨195, 10_000, by decide⟩ 101_950
    (computeAdjustedGrossAmount ⟨195, 10_000, by decide⟩ 101_950) := by
  decide

end NbaCba.ArticleIV.CanadianResidents
