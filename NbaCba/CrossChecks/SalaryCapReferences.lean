import NbaCba.Core
import NbaCba.ArticleII.MaximumSalary
import NbaCba.ArticleVII.Exceptions

/-!
# Cross-check: amounts stated as a share of "the Salary Cap"

The Maximum Annual Salary (Art. II §7) and the Mid-Level and Bi-annual
amounts (Art. VII §6) are shares of "the Salary Cap". This module checks those
amounts against the Expansion Team Salary Caps of Art. VII §2(g), and checks
how far the 105% clause of Art. II §7 lets a Salary outgrow a flat Salary Cap.

See `docs/findings/cross-checks.md`.
-/

namespace NbaCba.CrossChecks.SalaryCapReferences

open NbaCba
open NbaCba.ArticleII.MaximumSalary
open NbaCba.ArticleVII.Exceptions

/-! ## Finding X-3: which Salary Cap an Expansion Team uses -/

/-- The position of a Team in its life as an Expansion Team. -/
-- Art. VII §2(g)(1)-(2)
inductive ExpansionStage where
  | firstSalaryCapYear
  | secondSalaryCapYear
  | established
  deriving DecidableEq, Repr

/-- Returns the Salary Cap a Team has under §2(g), rounding down. -/
-- Art. VII §2(g)(1)-(2)
def computeTeamSalaryCap (leagueSalaryCap : Dollars) : ExpansionStage → Dollars
  | .firstSalaryCapYear => ⟨leagueSalaryCap.amount * 2 / 3⟩
  | .secondSalaryCapYear => ⟨leagueSalaryCap.amount * 80 / 100⟩
  | .established => leagueSalaryCap

/-- Two readings of "the Salary Cap" in a cap-share amount for an Expansion Team. -/
inductive CapShareReading where
  /-- The Team's own Salary Cap under §2(g). -/
  | teamSalaryCap
  /-- The Salary Cap calculated under §2(a), shared by all Teams. -/
  | leagueSalaryCap
  deriving DecidableEq, Repr

/-- Returns the Salary Cap that a cap-share amount uses under a reading. -/
def selectCapForShares (reading : CapShareReading) (stage : ExpansionStage)
    (leagueSalaryCap : Dollars) : Dollars :=
  match reading with
  | .teamSalaryCap => computeTeamSalaryCap leagueSalaryCap stage
  | .leagueSalaryCap => leagueSalaryCap

/-- An assumed $140 million Salary Cap under §2(a). -/
def exampleLeagueSalaryCap : Dollars := ⟨140_000_000⟩

/--
Under the own-cap reading, a first-year Expansion Team may offer a 10+ year
veteran at most $32,666,666, which is less than the 25% ($35 million) that any
other Team may offer a player with fewer than seven Years of Service. Under
the league-cap reading the limit is $49 million. The Non-Taxpayer Mid-Level
amount differs in the same way.
-/
-- Art. II §7(a)(i), (iii); Art. VII §2(g)(1), §6(e)(1)
theorem expansionTeam_capShareReadingsDiffer :
    let ownCap := selectCapForShares .teamSalaryCap .firstSalaryCapYear exampleLeagueSalaryCap
    let leagueCap :=
      selectCapForShares .leagueSalaryCap .firstSalaryCapYear exampleLeagueSalaryCap
    computeBaseMaximum .tenOrMore ownCap ⟨0⟩ = ⟨32_666_666⟩ ∧
      computeBaseMaximum .tenOrMore leagueCap ⟨0⟩ = ⟨49_000_000⟩ ∧
      (computeBaseMaximum .tenOrMore ownCap ⟨0⟩).amount <
        (computeBaseMaximum .underSeven exampleLeagueSalaryCap ⟨0⟩).amount ∧
      computeNonTaxpayerMleAmount ownCap ≠ computeNonTaxpayerMleAmount leagueCap := by
  decide

/-! ## Checked: the 105% clause lets a Salary outgrow the Salary Cap -/

/-- Returns the fifth-Season Salary of a five-Season Contract with the largest 8% raises. -/
-- Art. VII §5(a)(2)(i)
def computeFifthSeasonSalary (firstSeasonSalary : Dollars) : Dollars :=
  computeLargestRaisedSalary firstSeasonSalary 4

/--
Returns the first-Season maximum of the `contractIndex`-th consecutive
five-Season Contract of a 10+ year player whose earlier Contracts were each at
the maximum with the largest raises, while the Salary Cap stays flat.
-/
-- Art. II §7(a)(iii); Art. VII §2(a)(6)(a) allows a flat Salary Cap.
def computeChainedMaximum (salaryCap : Dollars) : Nat → Dollars
  | 0 => computeBaseMaximum .tenOrMore salaryCap ⟨0⟩
  | contractIndex + 1 =>
    computeBaseMaximum .tenOrMore salaryCap
      (computeFifthSeasonSalary (computeChainedMaximum salaryCap contractIndex))

/--
With a flat $140 million Salary Cap, the fifth Season of the fourth
consecutive maximum Contract pays more than the Salary Cap. Each step is
lawful, and no rule in the modeled Articles limits a single Salary against
the Salary Cap, so this is a property, not a defect.
-/
theorem chainedMaximum_exceedsSalaryCap :
    (computeFifthSeasonSalary (computeChainedMaximum exampleLeagueSalaryCap 3)).amount >
      exampleLeagueSalaryCap.amount := by
  decide

end NbaCba.CrossChecks.SalaryCapReferences
