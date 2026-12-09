import NbaCba.Core

/-!
# Bonuses (Art. II §12)

This module models the bonus limits of §12(a), the signing bonus refund of
§12(b), the off-season program limit of §12(c)(i), and the internal
cross-reference of §12(c)(ii).

Findings are recorded in `docs/findings/special-contracts.md`.
-/

namespace NbaCba.ArticleII.Bonuses

open NbaCba

/-! ## §12(a): limits -/

-- Art. II §12(a)(i): Incentive Compensation for a Season may not exceed
-- 20% of the Regular Salary for that Season.
/-- Holds when a Season's Incentive Compensation is within the limit. -/
def isIncentiveWithinLimit (incentiveCompensation regularSalary : Dollars) : Bool :=
  incentiveCompensation.amount * 100 ≤ regularSalary.amount * 20

/-- Whether a signing bonus is in a Contract or an Offer Sheet. -/
inductive SigningBonusInstrument where
  | contract
  | offerSheet
  deriving DecidableEq, Repr

/-- Returns the signing bonus cap in percent for an instrument. -/
def SigningBonusInstrument.capPercent : SigningBonusInstrument → Nat
  | .contract => 15
  | .offerSheet => 10

-- Art. II §12(a)(ii)-(iii). A signing bonus is a §3(b)(i) bonus, which
-- Art. I §1(ee) leaves out of Incentive Compensation, so the base includes
-- the bonus itself.
/-- Holds when a signing bonus is within the cap.

`otherNonIncentiveCompensation` is the Compensation called for by the
Contract, excluding Incentive Compensation and the signing bonus. -/
def isSigningBonusWithinLimit (instrument : SigningBonusInstrument)
    (signingBonus otherNonIncentiveCompensation : Dollars) : Bool :=
  signingBonus.amount * 100
    ≤ (signingBonus.amount + otherNonIncentiveCompensation.amount) * instrument.capPercent

/-- Because the base includes the bonus, a $100M Contract allows a bonus of
$17,647,058 on top, which is 15% of the $117,647,058 total. -/
theorem signingBonusBase_includesBonus :
    isSigningBonusWithinLimit .contract 17647058 100000000 = true
      ∧ isSigningBonusWithinLimit .contract 17647060 100000000 = false := by
  decide

/-! ## §12(b): refund for a suspension -/

-- Art. II §12(b). The CBA gives no rounding rule; this rounds down.
/-- Returns the signing bonus a Team may recover after a suspension.

`gamesInTermExcludingOptionYear` is the denominator of §12(b). -/
def computeSigningBonusRefund (signingBonus : Dollars) (gamesSuspended : Nat)
    (gamesInTermExcludingOptionYear : Nat) : Dollars :=
  ⟨signingBonus.amount * gamesSuspended / gamesInTermExcludingOptionYear⟩

/-- The numerator of §12(b) counts all suspended games, including games in an
exercised Option Year, but the denominator leaves the Option Year out. A
one-Season Contract with an exercised Option Year and an 83-game holdout
returns more than the whole bonus. -/
theorem refund_canExceedBonus :
    let bonus : Dollars := 1000000
    bonus < computeSigningBonusRefund bonus 83 82 := by
  decide

/-! ## §12(c): off-season programs and the cross-reference of §12(c)(ii) -/

-- Art. II §12(c)(i)
/-- The longest off-season skill or conditioning program a Contract may require, in weeks. -/
def maximumOffSeasonProgramWeeks : Nat := 2

/-- The provisions of Art. II §12, by label. -/
inductive Section12Provision where
  | incentiveLimit
  | contractSigningBonusLimit
  | offerSheetSigningBonusLimit
  | suspensionRefund
  | offSeasonProgramLength
  | offSeasonBonusPaidAnyway
  | reasonableOpportunity
  | rosterBonusBan
  | incentiveAmendmentBan
  deriving DecidableEq, Repr

-- Art. II §12 (PDF pages 82-84). §12(b) and §12(d)-(e) have no numbered items.
/-- Returns the provision at a subsection and optional item number of §12, if it exists. -/
def lookupSection12 : Char → Option Nat → Option Section12Provision
  | 'a', some 1 => some .incentiveLimit
  | 'a', some 2 => some .contractSigningBonusLimit
  | 'a', some 3 => some .offerSheetSigningBonusLimit
  | 'b', none => some .suspensionRefund
  | 'c', some 1 => some .offSeasonProgramLength
  | 'c', some 2 => some .offSeasonBonusPaidAnyway
  | 'c', some 3 => some .reasonableOpportunity
  | 'd', none => some .rosterBonusBan
  | 'e', none => some .incentiveAmendmentBan
  | _, _ => none

-- Art. II §12(c)(ii) (PDF page 83): "an off-season skill and/or conditioning
-- program in accordance with subsection b(i) above".
/-- Finding BON-1: §12(c)(ii) cites "subsection b(i)", which does not exist;
the program limit it needs is §12(c)(i). -/
theorem section12c_citesMissingItem :
    lookupSection12 'b' (some 1) = none
      ∧ lookupSection12 'c' (some 1) = some .offSeasonProgramLength := by
  decide

end NbaCba.ArticleII.Bonuses
