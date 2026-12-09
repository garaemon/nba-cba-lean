import NbaCba.Core

/-!
# Restricted Free Agency (Art. XI §5)

This module models the matching deadline for an Offer Sheet (Art. XI §5(g),
§5(i)), whether a ROFR Team over the Salary Cap can match an Offer Sheet
(Art. XI §5(c), §5(d); Art. VII §6(b), §6(e)(5)), the salary structure of an
Offer Sheet under Art. XI §5(d)(ii), the reassertion condition of
Art. XI §5(a), and the physical examination rules of Art. XI §5(k).

Clock times are minutes since 12:00 a.m. eastern time on July 1 of the
Salary Cap Year. A deadline "by 11:59 p.m." is the last minute it allows.

Findings are recorded in `docs/findings/restricted-free-agency.md`.
-/

namespace NbaCba.ArticleXI.RestrictedFreeAgency

open NbaCba

/-! ## Matching deadline -/

/-- A moment in July, in minutes since 12:00 a.m. eastern time on July 1. -/
structure Moment where
  minutes : Nat
  deriving DecidableEq, Repr

/-- The number of minutes in a day. -/
def minutesPerDay : Nat := 1440

/-- Returns 11:59 p.m. of the day `dayIndex` days after July 1. -/
def computeEndOfDay (dayIndex : Nat) : Moment := ⟨dayIndex * 1440 + 1439⟩

-- Art. I §1(mm): "through 12:00 p.m. eastern time on the following July 6".
/-- The last moment of the Moratorium Period: 12:00 p.m. on July 6. -/
def moratoriumEnd : Moment := ⟨5 * 1440 + 720⟩

-- Art. XI §1(a)(ii)(2); Art. II §15(b)(i)
/-- The first moment an Offer Sheet may be signed: 12:01 p.m. on July 1. -/
def firstOfferSheetMoment : Moment := ⟨721⟩

-- Art. VII §6(b): "beginning at 12:01 p.m. eastern time on the last day of
-- the Moratorium Period".
/-- The first moment the Veteran Free Agent Exception can be used. -/
def vfaExceptionStart : Moment := ⟨5 * 1440 + 721⟩

-- Art. XI §5(g)(i), §5(g)(ii)
/-- Returns the §5(g) deadline for an Offer Sheet received at `receipt`. -/
def computeDeadlineBy5g (receipt : Moment) : Moment :=
  let receiptDay := receipt.minutes / 1440
  if receipt.minutes % 1440 < 720 then computeEndOfDay (receiptDay + 1)
  else computeEndOfDay (receiptDay + 2)

-- Art. XI §5(i): "for any Offer Sheet received by the ROFR Team during the
-- Moratorium Period, ... until 11:59 p.m. eastern time on the July 7".
/-- Returns the §5(i) deadline, or `none` outside the Moratorium Period. -/
def computeDeadlineBy5i (receipt : Moment) : Option Moment :=
  if receipt.minutes ≤ moratoriumEnd.minutes then some (computeEndOfDay 6) else none

/-- Returns the matching deadline; §5(i) applies "notwithstanding" §5(g). -/
def computeMatchingDeadline (receipt : Moment) : Moment :=
  match computeDeadlineBy5i receipt with
  | some deadline => deadline
  | none => computeDeadlineBy5g receipt

/-- At exactly 12:00 p.m. on July 6, the Moratorium Period still runs and
§5(g)(ii) already applies. §5(i) wins and cuts the deadline by a day. -/
theorem noonOfJuly6_isCoveredByBothRules :
    computeDeadlineBy5i moratoriumEnd = some (computeEndOfDay 6) ∧
    computeDeadlineBy5g moratoriumEnd = computeEndOfDay 7 := by
  decide

/-- Without §5(i), an Offer Sheet received at 1:00 p.m. on July 1 would
expire before the Veteran Free Agent Exception exists. -/
theorem fiveGAlone_expiresBeforeVfaException :
    (computeDeadlineBy5g ⟨780⟩).minutes < vfaExceptionStart.minutes := by
  decide

/-- States the matching deadline as one arithmetic expression. -/
theorem matchingDeadline_minutes (receipt : Moment) :
    (computeMatchingDeadline receipt).minutes =
      if receipt.minutes ≤ 5 * 1440 + 720 then 6 * 1440 + 1439
      else if receipt.minutes % 1440 < 720 then (receipt.minutes / 1440 + 1) * 1440 + 1439
      else (receipt.minutes / 1440 + 2) * 1440 + 1439 := by
  unfold computeMatchingDeadline computeDeadlineBy5i computeDeadlineBy5g
  by_cases inMoratorium : receipt.minutes ≤ 5 * 1440 + 720 <;>
    by_cases beforeNoon : receipt.minutes % 1440 < 720 <;>
    simp [inMoratorium, beforeNoon, moratoriumEnd, computeEndOfDay]

/-- With §5(i), every Offer Sheet leaves the ROFR Team time after the Veteran
Free Agent Exception becomes usable. -/
theorem matchingDeadline_followsVfaExceptionStart (receipt : Moment) :
    vfaExceptionStart.minutes < (computeMatchingDeadline receipt).minutes := by
  rw [matchingDeadline_minutes]
  simp only [vfaExceptionStart]
  split <;> (try split) <;> omega

/-- A later receipt never gets an earlier deadline. -/
theorem matchingDeadline_isMonotone (earlier later : Moment)
    (ordered : earlier.minutes ≤ later.minutes) :
    (computeMatchingDeadline earlier).minutes ≤ (computeMatchingDeadline later).minutes := by
  rw [matchingDeadline_minutes, matchingDeadline_minutes]
  repeat' split
  all_goals omega

/-! ## Can the ROFR Team match? -/

-- Art. I §1(t), §1(rr), §1(yy)
/-- The Veteran Free Agent class of the Restricted Free Agent. -/
inductive VeteranClass where
  | qualifying
  | earlyQualifying
  | nonQualifying
  deriving DecidableEq, Repr

/-- The facts about a Restricted Free Agent that matching depends on. -/
structure RfaProfile where
  yearsOfService : YearsOfService
  veteranClass : VeteranClass
  /-- Salary plus Unlikely Bonuses in the final year of the prior Contract. -/
  priorSalary : Dollars
  qualifyingOfferAmount : Dollars
  deriving DecidableEq, Repr

/-- League-wide amounts for the Salary Cap Year of the Offer Sheet. -/
structure LeagueAmounts where
  /-- Art. II §7(a)(i): 25% of the Salary Cap. -/
  maximumSalary : Dollars
  /-- Art. VII §6(e)(1): 9.12% of the Salary Cap. -/
  nonTaxpayerMle : Dollars
  /-- Art. VII §6(b)(3)(i)(B): 105% of the prior Average Player Salary. -/
  earlyQualifyingFloor : Dollars
  minimumAnnualSalary : Dollars
  deriving DecidableEq, Repr

-- Art. XI §5(d)(i); Art. II §7(a)
/-- Returns the most an Offer Sheet may pay in its first Salary Cap Year. -/
def computeOfferSheetCeiling (profile : RfaProfile) (league : LeagueAmounts) : Dollars :=
  let count := profile.yearsOfService.count
  if count = 1 ∨ count = 2 then league.nonTaxpayerMle else league.maximumSalary

-- Art. VII §6(b)(1)-(3)
/-- Returns the first-year amount of the player's Veteran Free Agent Exception. -/
def computeVfaExceptionAmount (profile : RfaProfile) (league : LeagueAmounts) : Dollars :=
  match profile.veteranClass with
  | .qualifying => league.maximumSalary
  | .earlyQualifying =>
    Dollars.max ((Ratio.percent 175).applyFloor profile.priorSalary) league.earlyQualifyingFloor
  | .nonQualifying =>
    Dollars.max ((Ratio.percent 120).applyFloor profile.priorSalary)
      (Dollars.max ((Ratio.percent 120).applyFloor league.minimumAnnualSalary)
        profile.qualifyingOfferAmount)

-- Art. XI §5(c); Art. I §1(kkk) ("Room" includes the Non-Taxpayer Mid-Level
-- Salary Exception); Art. VII §6(e)(5)
/-- Returns the largest first-year amount a ROFR Team over the Salary Cap can
match, assuming its Non-Taxpayer Mid-Level Salary Exception is unused. -/
def computeOverCapMatchCeiling (profile : RfaProfile) (league : LeagueAmounts) : Dollars :=
  Dollars.max (computeVfaExceptionAmount profile league) league.nonTaxpayerMle

/-- Returns whether every permitted Offer Sheet can be matched over the Cap. -/
def isAlwaysMatchable (profile : RfaProfile) (league : LeagueAmounts) : Bool :=
  decide (computeOfferSheetCeiling profile league ≤ computeOverCapMatchCeiling profile league)

/-- Illustrative 2023-24 amounts: a $136,021,000 Salary Cap and an assumed
$11,000,000 Early Qualifying floor. -/
def illustrativeLeague : LeagueAmounts :=
  { maximumSalary := 34005250
    nonTaxpayerMle := 12405115
    earlyQualifyingFloor := 11000000
    minimumAnnualSalary := 1119563 }

/-- §5(d) protects every Restricted Free Agent with one or two Years of
Service, whatever the league amounts. -/
theorem arenasProvision_protectsOneAndTwoYears (profile : RfaProfile)
    (league : LeagueAmounts)
    (covered : profile.yearsOfService.count = 1 ∨ profile.yearsOfService.count = 2) :
    isAlwaysMatchable profile league = true := by
  simp only [isAlwaysMatchable, computeOfferSheetCeiling, computeOverCapMatchCeiling,
    covered, ite_true, decide_eq_true_eq, Dollars.le_iff_amount, Dollars.max]
  exact Nat.le_max_right _ _

/-- A Restricted Free Agent with three Years of Service who is an Early
Qualifying Veteran Free Agent on a $2,000,000 Contract. -/
def threeYearEarlyQualifier : RfaProfile := ⟨⟨3⟩, .earlyQualifying, 2000000, 2700000⟩

/-- A Two-Way player who was never on an Active List (zero Years of Service). -/
def zeroYearTwoWayPlayer : RfaProfile := ⟨⟨0⟩, .nonQualifying, 578577, 1119563⟩

/-- Restricted Free Agents with zero or three Years of Service can receive
Offer Sheets that a ROFR Team over the Cap cannot match. -/
theorem unprotectedServiceLevels_canBeUnmatchable :
    isAlwaysMatchable threeYearEarlyQualifier illustrativeLeague = false ∧
    isAlwaysMatchable zeroYearTwoWayPlayer illustrativeLeague = false := by
  decide

/-! ## Art. XI §5(d)(ii): the third-year salary jump -/

-- Art. VII §5(a)(1)(i): each change is at most 5% of the first year.
/-- Returns whether each year differs from the previous one by at most
`percent` percent of the first year. -/
def respectsChangeLimit (percent : Nat) : List Dollars → Bool
  | [] => true
  | firstYear :: laterYears =>
    let allowance := (Ratio.percent percent).applyFloor firstYear
    let pairs := (firstYear :: laterYears).zip laterYears
    pairs.all fun (previous, next) =>
      decide (next.amount ≤ previous.amount + allowance.amount) &&
        decide (previous.amount ≤ next.amount + allowance.amount)

-- Art. XI §5(d)(ii)
/-- Returns a four-year Offer Sheet at the §5(d)(ii) limits: two years at the
Mid-Level amount, a third year at the deemed maximum, and a fourth year
raised by 4.5% of the third. -/
def buildPoisonPillSchedule (league : LeagueAmounts) : List Dollars :=
  let firstYear := league.nonTaxpayerMle
  let secondYear := firstYear + (Ratio.percent 5).applyFloor firstYear
  let thirdYear := league.maximumSalary + (Ratio.percent 10).applyFloor league.maximumSalary
  let fourthYear := thirdYear + (Ratio.perMille 45).applyFloor thirdYear
  [firstYear, secondYear, thirdYear, fourthYear]

/-- The schedule that §5(d)(ii) permits breaks the Art. VII §5(a)(1) limit
that §5(d)(i) imposes on the same Offer Sheet, and also the limit that
Art. VII §6(e)(4) imposes on a Mid-Level match. -/
theorem poisonPill_breaksFivePercentRule :
    respectsChangeLimit 5 (buildPoisonPillSchedule illustrativeLeague) = false := by
  decide

/-- Even the fourth-year step alone breaks the 5% rule: 4.5% of the third
year exceeds 5% of the first year. -/
theorem poisonPillFourthYearStep_breaksFivePercentRule :
    respectsChangeLimit 5
      ((buildPoisonPillSchedule illustrativeLeague).take 1 ++
        (buildPoisonPillSchedule illustrativeLeague).drop 2) = false := by
  decide

-- Art. XI §5(d)(ii): "had the player's Salary for the first two (2) Salary
-- Cap Years been the maximum amount permitted under Article II, Section 7(a)
-- and Article VII, Section 5(b)(1)".
/-- The rule that each cited provision imposes. -/
inductive CitedLimit where
  /-- Art. II §7(a): Salary plus Unlikely Bonuses of the first Season. -/
  | firstSeasonMaximum
  /-- Art. VII §5(a)(1): year-over-year change in Salary. -/
  | annualChange
  /-- Art. VII §5(b)(1): Unlikely Bonuses as a share of Regular Salary. -/
  | unlikelyBonusShare
  deriving DecidableEq, Repr

/-- Returns whether a limit bounds the Salary of the second Salary Cap Year. -/
def boundsSecondYearSalary : CitedLimit → Bool
  | .firstSeasonMaximum => false
  | .annualChange => true
  | .unlikelyBonusShare => false

/-- The provisions that §5(d)(ii) cites. -/
def limitsCitedIn5dii : List CitedLimit := [.firstSeasonMaximum, .unlikelyBonusShare]

/-- No cited provision bounds the second-year Salary, so the "maximum amount
permitted" for that year is undefined as written. -/
theorem citedLimits_leaveSecondYearUnbounded :
    limitsCitedIn5dii.any boundsSecondYearSalary = false := by
  decide

/-! ## Art. XI §5(a): reasserting after an Offer Sheet -/

/-- What became of an Offer Sheet the player signed. -/
inductive OfferSheetFate where
  | matched
  | notMatched
  /-- §5(n): revoked with the consent of all three parties. -/
  | revokedByConsent
  /-- §5(k)(ii)(1): invalidated by a withdrawn First Refusal Exercise Notice. -/
  | invalidatedByWithdrawnExercise
  /-- §5(l)(i): the player failed the New Team physical and the ROFR Team
  kept its rights. -/
  | failedNewTeamPhysicalRightsKept
  deriving DecidableEq, Repr

/-- Returns whether the ROFR Team still holds a Right of First Refusal after
the Offer Sheet, and the player is still unsigned. -/
def leavesPlayerRestrictedAndUnsigned : OfferSheetFate → Bool
  | .matched => false
  | .notMatched => false
  | .revokedByConsent => true
  | .invalidatedByWithdrawnExercise => true
  | .failedNewTeamPhysicalRightsKept => true

-- Art. XI §5(a): "If a Restricted Free Agent does not sign an Offer Sheet
-- with any Team by March 1 ..., and does not sign a Player Contract with the
-- ROFR Team before that Season ends".
/-- Returns whether the ROFR Team may reassert its Right of First Refusal. -/
def canReassert (signedOfferSheetByMarch1 signedWithRofrTeam : Bool) : Bool :=
  !signedOfferSheetByMarch1 && !signedWithRofrTeam

/-- After a revoked or invalidated Offer Sheet, the player is still restricted
and unsigned, but the Team cannot reassert for the next Season. -/
theorem failedOfferSheet_blocksReassertion :
    [OfferSheetFate.revokedByConsent, .invalidatedByWithdrawnExercise,
      .failedNewTeamPhysicalRightsKept].all
        (fun fate => leavesPlayerRestrictedAndUnsigned fate && !canReassert true false) = true := by
  decide

/-! ## Art. XI §5(k): conditioned exercise -/

/-- What happened after a First Refusal Exercise Notice conditioned on a physical. -/
inductive PhysicalOutcome where
  | notSubmitted
  | submittedAndFailed
  | submittedAndPassed
  deriving DecidableEq, Repr

/-- The subsection of §5(k) that states the result of an outcome. -/
inductive PhysicalRule where
  | fiveKTwo
  | fiveKThree
  deriving DecidableEq, Repr

-- Art. XI §5(k)(ii), §5(k)(iii)
/-- Returns the subsection that states the consequence, if any. -/
def findPhysicalRule : PhysicalOutcome → Option PhysicalRule
  | .notSubmitted => some .fiveKTwo
  | .submittedAndFailed => some .fiveKThree
  | .submittedAndPassed => none

/-- §5(k) states no consequence for a player who submits and passes. -/
theorem passedPhysical_hasNoStatedConsequence :
    findPhysicalRule .submittedAndPassed = none := by
  decide

end NbaCba.ArticleXI.RestrictedFreeAgency
