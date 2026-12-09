import NbaCba.Core
import NbaCba.ArticleVII.CapLevels
import NbaCba.ArticleVII.Aprons
import NbaCba.ArticleVII.Exceptions
import NbaCba.ArticleVII.TradeRules

/-!
# Cross-check: computed league levels against the apron rules

`NbaCba.ArticleVII.CapLevels` computes the five league-wide levels.
`Aprons`, `Exceptions`, and `TradeRules` take the apron levels as free
parameters. This module feeds the computed levels into those rules and checks
what happens when the computed levels are out of order.

See `docs/findings/cross-checks.md`.
-/

namespace NbaCba.CrossChecks.LevelsAndAprons

open NbaCba
open NbaCba.ArticleVII.CapLevels
open NbaCba.ArticleVII.Aprons
open NbaCba.ArticleVII.Exceptions
open NbaCba.ArticleVII.TradeRules

/-! ## The apron rules never read the Tax Level -/

/-- The apron view of the levels does not depend on the Tax Level.

Every predicate in `Aprons`, `Exceptions`, and `TradeRules` reads the levels
only through `ApronLevels`, so no apron, Mid-Level, or matching rule changes
when the Tax Level changes. Art. VII §2(e), §6(d)-(g), and §6(j) never use the
Tax Level either.
-/
theorem apronLevels_ignoreTaxLevel (levels : LeagueLevels) (otherTaxLevel : Dollars) :
    ApronLevels.ofLeagueLevels { levels with taxLevel := otherTaxLevel } =
      ApronLevels.ofLeagueLevels levels :=
  rfl

/-! ## Finding X-1: First Apron below the Tax Level -/

/--
The 2024-25 levels of `CapLevels.amountsInForceReadingBreaksOrder`: a 17% jump
in the 2023-24 formula Salary Cap under the amounts-in-force reading.
-/
-- Art. VII §2(a)(1)-(6)
def invertedLevels2024 : LeagueLevels :=
  computeLevels2024 .amountsInForce reportedLevels2022 ⟨145_000_000⟩ ⟨150_000_000⟩

/-- The computed 2024-25 levels put the Tax Level strictly between the aprons. -/
theorem invertedLevels2024_taxBetweenAprons :
    invertedLevels2024.firstApronLevel = ⟨178_540_705⟩ ∧
      invertedLevels2024.taxLevel = ⟨181_823_070⟩ ∧
      invertedLevels2024.secondApronLevel = ⟨189_096_931⟩ := by
  decide

/--
A Team Salary of $180 million, for a Team with no Incentive Compensation and
none of the §2(d)(1)(i) or §2(e)(1) adjustments, so that Tax Team Salary and
Apron Team Salary both equal it.
-/
def bandSalary : Dollars := ⟨180_000_000⟩

/--
Under the computed 2024-25 levels, a Team that pays no tax gets the treatment
the CBA names for taxpayers:

- It is at or under the Tax Level, so it pays no tax under §2(d)(2).
- It cannot sign with the Non-Taxpayer Mid-Level Exception (row B).
- It can sign with the Taxpayer Mid-Level Exception (§6(f)(1), row K).
- Its Traded Player Exceptions lose the $250,000 allowance (§6(j)(3)).
-/
-- Art. VII §2(d)(2), §2(e)(4) rows B and K, §6(e)(1), §6(f)(1), §6(j)(3)
theorem nonTaxpayer_getsTaxpayerTreatment (reading : TransitionReliefReading) :
    let levels := ApronLevels.ofLeagueLevels invertedLevels2024
    bandSalary ≤ invertedLevels2024.taxLevel ∧
      permitsRestrictedTransaction reading levels ⟨2024⟩ .throughRegularSeason []
        .signOrAcquireWithNonTaxpayerMle bandSalary = false ∧
      permitsTaxpayerMleSigning reading levels ⟨2024⟩ [] bandSalary = true ∧
      computeCushion levels bandSalary = 0 := by
  cases reading <;> decide

/-! ## Finding X-2: Second Apron at or below the First Apron -/

/-- Returns whether a Team is a Second Apron Team for the Salary Cap Year.

`apronAtLastGame` is the Apron Team Salary at the start of the Team's last
Regular Season game.
-/
-- Art. VII §2(f)(1)(i)
def isSecondApronTeam (levels : ApronLevels) (apronAtLastGame : Dollars) : Bool :=
  decide (levels.secondApron < apronAtLastGame)

/--
When the Second Apron Level is at or below the First Apron Level, no Team can
use the Taxpayer Mid-Level Exception. §6(f)(1) needs an Apron Team Salary above
the First Apron, and row K needs it at or under the Second Apron.
-/
-- Art. VII §2(e)(4) row K, §6(f)(1)
theorem taxpayerMle_unusable_whenApronsInverted (reading : TransitionReliefReading)
    (levels : ApronLevels) (year : SalaryCapYear) (history : List RestrictedTransaction)
    (apronAfter : Dollars) (inverted : levels.secondApron.amount ≤ levels.firstApron.amount) :
    permitsTaxpayerMleSigning reading levels year history apronAfter = false := by
  cases reading <;>
  · simp only [permitsTaxpayerMleSigning, meetsTaxpayerMleProviso,
      permitsRestrictedTransaction, passesOwnCurrentYearTest, isRelievedIn,
      isRowFThroughJ, Bool.and_false, fitsUnder, getApplicableApronTier,
      ApronLevels.levelOf, Bool.and_eq_false_iff, decide_eq_false_iff_not,
      Dollars.lt_iff_amount, Dollars.le_iff_amount]
    omega

/-- Apron levels in the inverted order that §2(a)(4) yields under large Salary Cap growth. -/
def invertedApronLevels : ApronLevels :=
  { firstApron := 200_000_000, secondApron := 190_000_000 }

/--
With inverted aprons, a Team at $195 million is a Second Apron Team, yet it may
still sign with the Non-Taxpayer Mid-Level Exception, a First Apron row.
-/
-- Art. VII §2(e)(4) row B, §2(f)(1)(i)
theorem secondApronTeam_stillUsesFirstApronRows (reading : TransitionReliefReading) :
    isSecondApronTeam invertedApronLevels ⟨195_000_000⟩ = true ∧
      permitsRestrictedTransaction reading invertedApronLevels ⟨2030⟩ .throughRegularSeason
        [] .signOrAcquireWithNonTaxpayerMle ⟨195_000_000⟩ = true := by
  cases reading <;> decide

/-! ## Checks that found no defect -/

/--
Salary matching stays well-defined under the computed inverted levels: it is
downward closed in the incoming Salary for every exception, because the only
level it reads is the First Apron.
-/
theorem matching_downwardClosed_onInvertedLevels
    (exception : TradedPlayerException)
    (outgoing expandedFixedAmount baseline incoming smaller : Nat)
    (isSmaller : smaller ≤ incoming)
    (permitted : permitsMatching (ApronLevels.ofLeagueLevels invertedLevels2024) exception
      outgoing expandedFixedAmount baseline incoming = true) :
    permitsMatching (ApronLevels.ofLeagueLevels invertedLevels2024) exception outgoing
      expandedFixedAmount baseline smaller = true :=
  matching_downwardClosed _ exception outgoing expandedFixedAmount baseline incoming smaller
    isSmaller permitted

/--
The 2024-25 levels that the formula-amount reading gives for the same inputs
keep the Taxpayer Mid-Level window open: a $195 million signing passes.
-/
theorem formulaReadingLevels_keepTaxpayerMleWindow (reading : TransitionReliefReading) :
    permitsTaxpayerMleSigning reading
      (ApronLevels.ofLeagueLevels
        (computeLevels2024 .formulaAmounts reportedLevels2022 ⟨145_000_000⟩ ⟨150_000_000⟩))
      ⟨2024⟩ [] ⟨195_000_000⟩ = true := by
  cases reading <;> decide

end NbaCba.CrossChecks.LevelsAndAprons
