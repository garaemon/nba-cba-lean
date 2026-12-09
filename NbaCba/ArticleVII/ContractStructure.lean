import NbaCba.Core

/-!
# Salary Cap Contract Structure Rules

Formalizes the annual raise and decrease limits of Art. VII §5(a), and checks
the cross-references to them from Art. I §1(q)-(r) and from §5(c)(4)(ii).
-/

namespace NbaCba.ArticleVII.ContractStructure

open NbaCba

/-- The Exceptions whose Prior Team contracts §5(a)(2) sends back to §5(a)(1). -/
-- Art. VII §5(a)(2), parenthetical
inductive FivePercentCarveOut where
  /-- Art. VII §6(d)(4). -/
  | biAnnual
  /-- Art. VII §6(e)(4). -/
  | nonTaxpayerMidLevel
  /-- Art. VII §6(f)(3). -/
  | taxpayerMidLevel
  /-- Art. VII §6(g)(4). -/
  | roomMidLevel
  /-- Art. VII §8(e)(1). -/
  | signAndTrade
  deriving DecidableEq, Repr

/-- The kinds of agreement that §5(a)(1)-(4) treat differently. -/
-- Art. VII §5(a)(1)-(4)
inductive SalaryAgreement where
  | otherContract
  | priorTeamQualifyingVeteran
  | priorTeamQualifyingVeteranUnder (carveOut : FivePercentCarveOut)
  | ordinaryExtension
  /-- An Extension entered into in connection with a trade under §8(e)(2). -/
  | tradeExtension
  deriving DecidableEq, Repr

/-- Returns the percentage of the base year's amount by which a later year may change. -/
-- Art. VII §5(a)(1)-(4)
def selectAnnualChangePercent : SalaryAgreement → Nat
  | .otherContract => 5
  | .priorTeamQualifyingVeteran => 8
  | .priorTeamQualifyingVeteranUnder _ => 5
  | .ordinaryExtension => 8
  | .tradeExtension => 5

/--
Checks that each year's amount differs from the previous one by at most the
allowed share of the base.
-/
-- Art. VII §5(a)(1)(i)
def respectsAnnualChangeLimit (percent baseAmount : Nat) : List Nat → Bool
  | [] => true
  | [_] => true
  | previous :: next :: rest =>
    decide ((next - previous) * 100 ≤ percent * baseAmount) &&
      decide ((previous - next) * 100 ≤ percent * baseAmount) &&
      respectsAnnualChangeLimit percent baseAmount (next :: rest)

/--
An Extension as §5(a)(3)-(4) see it. `extendedSalaries` and
`extendedRegularSalaries` start with the previous year of the existing
Contract, so the first step is the change into the extended term.
-/
-- Art. VII §5(a)(3)-(4)
structure ExtensionTerms where
  /-- Regular Salary for the first Salary Cap Year covered by the original Contract. -/
  originalFirstRegularSalary : Nat
  extendedSalaries : List Nat
  extendedRegularSalaries : List Nat

/-- Returns the first year of the extended term, which §5(a)(3)(i)(A) uses as its base. -/
def selectExtendedFirstYear (amounts : List Nat) : Nat :=
  amounts.getD 1 0

/--
Checks clause (A) of §5(a)(3)(i): Salary measured against the first year of the
extended term.
-/
-- Art. VII §5(a)(3)(i)(A)
def satisfiesSalaryClause (percent : Nat) (terms : ExtensionTerms) : Bool :=
  respectsAnnualChangeLimit percent (selectExtendedFirstYear terms.extendedSalaries)
    (terms.extendedSalaries.drop 1)

/--
Checks clause (B) of §5(a)(3)(i) as written: Regular Salary measured against the
first year of the Contract.
-/
-- Art. VII §5(a)(3)(i)(B), §5(a)(4)(i)(B)
def satisfiesRegularSalaryClauseLiterally (percent : Nat) (terms : ExtensionTerms) : Bool :=
  respectsAnnualChangeLimit percent terms.originalFirstRegularSalary
    (terms.extendedRegularSalaries.drop 1)

/--
Checks clause (B) read in parallel with clause (A): measured against the first
year of the extended term.
-/
def satisfiesRegularSalaryClauseInParallel (percent : Nat) (terms : ExtensionTerms) : Bool :=
  respectsAnnualChangeLimit percent (selectExtendedFirstYear terms.extendedRegularSalaries)
    (terms.extendedRegularSalaries.drop 1)

/-- A rookie-scale player extended at $30 million, with no bonuses and 8% raises. -/
def rookieExtensionExample : ExtensionTerms :=
  { originalFirstRegularSalary := 2_000_000
    extendedSalaries := [5_000_000, 30_000_000, 32_400_000, 34_800_000]
    extendedRegularSalaries := [5_000_000, 30_000_000, 32_400_000, 34_800_000] }

/--
With no Incentive Compensation, Salary equals Regular Salary, yet clause (A)
allows the 8% raises and the literal clause (B) forbids them.
-/
theorem extensionClausesDisagree :
    satisfiesSalaryClause 8 rookieExtensionExample = true ∧
      satisfiesRegularSalaryClauseInParallel 8 rookieExtensionExample = true ∧
      satisfiesRegularSalaryClauseLiterally 8 rookieExtensionExample = false := by
  decide

/-! ## Cross-references -/

/-- The lettered subsections of Art. VII §5. -/
-- Art. VII §5(a)-(c)
inductive SectionFiveSubsection where
  | annualIncreases
  | performanceBonuses
  | noFuturesContracts
  deriving DecidableEq, Repr

/-- Returns the letter of a §5 subsection. -/
def selectSubsectionLetter : SectionFiveSubsection → Char
  | .annualIncreases => 'a'
  | .performanceBonuses => 'b'
  | .noFuturesContracts => 'c'

/-- §5(c)(4)(ii) refers to "this Section 5(e)(4)(ii)", but §5 has no subsection (e). -/
-- Art. VII §5(c)(4)(ii)
theorem selfReferenceTargetsMissingSubsection :
    ∀ subsection : SectionFiveSubsection, selectSubsectionLetter subsection ≠ 'e' := by
  intro subsection
  cases subsection <;> decide

/-- Seasons from signing covered by a Designated Veteran Player Extension. -/
-- Art. I §1(r)
def designatedVeteranExtensionSeasons : Nat := 6

/-- Returns the most Seasons from signing that a §8(e)(2) trade Extension may cover. -/
-- Art. VII §8(e)(2)(ii)-(iii)
def selectTradeExtensionMaxSeasons (signedYear : SalaryCapYear) : Nat :=
  if signedYear.startYear < 2024 then 3 else 4

/--
Art. I §1(r) sends every Designated Veteran Player Extension to §5(a)(3),
which excludes §8(e)(2) trade Extensions. No conflict arises, because a
six-Season Extension can never be a §8(e)(2) Extension.
-/
theorem designatedVeteranExtensionIsNeverTradeExtension (signedYear : SalaryCapYear) :
    designatedVeteranExtensionSeasons > selectTradeExtensionMaxSeasons signedYear := by
  simp only [designatedVeteranExtensionSeasons, selectTradeExtensionMaxSeasons]
  split <;> decide

/-- Art. I §1(q) and §5(a)(2) agree: a Prior Team Qualifying Veteran contract changes by 8%. -/
-- Art. I §1(q), Art. VII §5(a)(2)
theorem designatedVeteranContractUsesEightPercent :
    selectAnnualChangePercent .priorTeamQualifyingVeteran = 8 := by
  decide

end NbaCba.ArticleVII.ContractStructure
