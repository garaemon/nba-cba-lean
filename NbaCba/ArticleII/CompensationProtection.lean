import NbaCba.Core

/-!
# Compensation protection

Formalizes Art. II §3(i) and §4 of the CBA, with the UPC paragraphs and the
Exhibit 2 form that they refer to:

- §3(i): the protection categories a Contract may hold.
- §4(a)-(e): which UPC paragraphs each category overrides, and which causes
  void the protection.
- §4(i): protection may not rise from one Season to the next.
- §4(j): the death protection cap and the life insurance limits.
- §4(k): the automatic stretch of protected pay after a waiver.
- §4(l): the four kinds of additional conditions.
- §5(b): how far the 2023 rules reach a pre-2023 Contract that is extended.

Money rounds down to a whole dollar wherever the CBA states no rule.
-/

namespace NbaCba.ArticleII.CompensationProtection

open NbaCba

/-! ## §3(i): protection categories -/

/-- The injury category of a Contract. §3(i)(iii) allows at most one of the two. -/
-- Art. II §3(i)(iii)
inductive InjuryProtection where
  | none
  | basketballRelatedInjury
  | injuryOrIllness
  deriving DecidableEq, Repr

/-- The categories a Contract protects. The injury field makes both injury categories unwritable. -/
-- Art. II §3(i)(i)-(iv)
structure ProtectedCategories where
  lackOfSkill : Bool
  death : Bool
  injury : InjuryProtection
  mentalDisability : Bool
  deriving DecidableEq, Repr

/-- One category of protection, as §4(a)-(e) defines each. -/
-- Art. II §4(a)-(e)
inductive ProtectionCategory where
  | lackOfSkill
  | death
  | basketballRelatedInjury
  | injuryOrIllness
  | mentalDisability
  deriving DecidableEq, Repr

/-- The UPC provisions that the "notwithstanding" clauses of §4(a)-(e) name. -/
-- Art. II §4(a)-(e); UPC ¶7, ¶16
inductive UpcProvision where
  | paragraph7b
  | paragraph7c
  | paragraph16a3
  | paragraph16b
  | paragraph16c
  | paragraph16d
  | paragraph16e
  | paragraph16g
  deriving DecidableEq, Repr

/-- Returns the UPC provisions that a category's protection applies "notwithstanding". -/
-- Art. II §4(a)-(e)
def listOverriddenProvisions : ProtectionCategory → List UpcProvision
  | .lackOfSkill => [.paragraph16a3, .paragraph16d, .paragraph16e, .paragraph16g]
  | .death | .mentalDisability =>
    [.paragraph16a3, .paragraph16b, .paragraph16c, .paragraph16d, .paragraph16e, .paragraph16g]
  | .basketballRelatedInjury | .injuryOrIllness =>
    [.paragraph7b, .paragraph7c, .paragraph16a3, .paragraph16b, .paragraph16c, .paragraph16d,
     .paragraph16g]

/-- The UPC ground on which a Team terminates a protected Contract. -/
-- UPC ¶16(a)(iii), ¶16(a)(iv), ¶16(b)
inductive TerminationGround where
  /-- ¶16(a)(iii): lack of skill. -/
  | lackOfSkill
  /-- ¶16(b): disability from an injury sustained playing for the Team. -/
  | injuryPlayingForTeam
  /-- ¶16(a)(iv) outside ¶16(b): failure to render services for any other reason. -/
  | otherFailureToRender
  deriving DecidableEq, Repr

/--
Returns the ground of a termination that only the given category protects.
An injury-or-illness termination here means an off-court injury or an
illness, the case that §4(c) does not already cover.
-/
-- Art. II §4(a)-(e); UPC ¶16(a)(iii)-(iv), ¶16(b)
def classifyTerminationGround : ProtectionCategory → TerminationGround
  | .lackOfSkill => .lackOfSkill
  | .basketballRelatedInjury => .injuryPlayingForTeam
  | .death | .injuryOrIllness | .mentalDisability => .otherFailureToRender

/-- Holds when UPC ¶16(e) limits a termination after the first Regular Season game. -/
-- UPC ¶16(e)
def isParagraph16eApplicable (ground : TerminationGround) : Bool :=
  match ground with
  | .lackOfSkill | .injuryPlayingForTeam => false
  | .otherFailureToRender => true

/-- A termination after the first game of a Regular Season. -/
-- UPC ¶16(e); Art. II §4(a)-(e)
structure InSeasonTermination where
  regularSeasonDays : Nat
  daysPast : Nat
  daysPastWithinSeason : daysPast ≤ regularSeasonDays
  currentSeasonBase : Dollars
  /-- The protected Base Compensation not yet paid, this Season and later ones together. -/
  protectedUnpaid : Dollars

/--
Returns what the player may collect when the text is read literally: ¶16(e)'s
pro rata sum is "full payment" unless the category overrides ¶16(e).
-/
-- Art. II §4(a)-(e); UPC ¶16(e)
def computeLiteralEntitlement (category : ProtectionCategory)
    (termination : InSeasonTermination) : Dollars :=
  if isParagraph16eApplicable (classifyTerminationGround category) &&
      !(listOverriddenProvisions category).contains .paragraph16e then
    ⟨termination.currentSeasonBase.amount * termination.daysPast /
      termination.regularSeasonDays⟩
  else
    termination.protectedUnpaid

/-- A $10 million player, fully protected for two Seasons, terminated halfway through Season 1. -/
def midSeasonTermination : InSeasonTermination where
  regularSeasonDays := 174
  daysPast := 87
  daysPastWithinSeason := by decide
  currentSeasonBase := 10_000_000
  protectedUnpaid := 15_000_000

/--
§4(d) omits ¶16(e) from its "notwithstanding" list, while §4(a), (b), and (e)
include it. Read literally, a player protected for injury or illness and
terminated for an illness mid-Season collects only the ¶16(e) pro rata sum,
while the same facts under mental disability protection pay the protection.
-/
-- Art. II §4(d), §4(e); UPC ¶16(e)
theorem injuryOrIllness_cappedByParagraph16e :
    computeLiteralEntitlement .injuryOrIllness midSeasonTermination = 5_000_000 ∧
      computeLiteralEntitlement .mentalDisability midSeasonTermination = 15_000_000 ∧
      computeLiteralEntitlement .death midSeasonTermination = 15_000_000 := by decide

/-- Basketball-related injury escapes ¶16(e) through its own exception for ¶16(b) cases. -/
-- Art. II §4(c); UPC ¶16(e)
theorem basketballRelatedInjury_notCappedByParagraph16e :
    computeLiteralEntitlement .basketballRelatedInjury midSeasonTermination = 15_000_000 := by
  decide

/-! ## §4(a)-(e) and Exhibit 2: causes that void protection -/

/-- A cause of the loss that the standard conditions exclude from protection. -/
-- Art. II §4(a)(i)-(e)(i); Exhibit 2, Standard Conditions or Limitations
inductive ExcludedCause where
  | paragraph12Activity
  | suicide
  | attemptedSuicide
  | selfInflictedInjury
  | alcoholAbuse
  | prohibitedOrControlledSubstance
  | prescriptionDrugAbuse
  | felonyConduct
  | riotOrWar
  | paragraph7Noncompliance
  deriving DecidableEq, Repr

/-- Causes that every category of §4 excludes. -/
-- Art. II §4(a)(i)-(e)(i)
def commonSection4Exclusions : List ExcludedCause :=
  [.paragraph12Activity, .selfInflictedInjury, .prohibitedOrControlledSubstance,
   .prescriptionDrugAbuse, .felonyConduct, .riotOrWar, .paragraph7Noncompliance]

/-- Returns the causes that the proviso (i) of the category's §4 subsection excludes. -/
-- Art. II §4(a)(i), (b)(i), (c)(i), (d)(i), (e)(i)
def listSection4Exclusions : ProtectionCategory → List ExcludedCause
  | .death => .suicide :: .alcoholAbuse :: commonSection4Exclusions
  | .mentalDisability => .attemptedSuicide :: commonSection4Exclusions
  | .lackOfSkill | .basketballRelatedInjury | .injuryOrIllness =>
    .attemptedSuicide :: .alcoholAbuse :: commonSection4Exclusions

/-- The causes that the Exhibit 2 form excludes for every protected category. -/
-- Exhibit A, Exhibit 2, Standard Conditions or Limitations (1)-(8)
def listExhibit2Exclusions : List ExcludedCause :=
  [.paragraph12Activity, .selfInflictedInjury, .attemptedSuicide, .suicide, .alcoholAbuse,
   .prohibitedOrControlledSubstance, .prescriptionDrugAbuse, .felonyConduct, .riotOrWar,
   .paragraph7Noncompliance]

/--
§4(e)(i) does not exclude a mental disability that results from alcohol abuse,
but the Exhibit 2 form excludes it for every category, and §4(l) calls the
form the same standard conditions "set forth above in this Section 4".
-/
-- Art. II §4(e)(i), §4(l); Exhibit 2
theorem mentalDisabilityAlcoholExclusion_differs :
    (listSection4Exclusions .mentalDisability).contains .alcoholAbuse = false ∧
      listExhibit2Exclusions.contains .alcoholAbuse = true := by decide

/-- Every §4 exclusion appears in the Exhibit 2 form, so the form never narrows §4. -/
-- Art. II §4(a)(i)-(e)(i); Exhibit 2
theorem section4Exclusions_withinExhibit2 :
    [ProtectionCategory.lackOfSkill, .death, .basketballRelatedInjury, .injuryOrIllness,
      .mentalDisability].all
      (fun category => (listSection4Exclusions category).all listExhibit2Exclusions.contains)
      = true := by decide

/-! ## §4(i): protection may not rise -/

/-- A whole percentage from 0 to 100. -/
structure Percent where
  value : Nat
  atMostHundred : value ≤ 100 := by decide
  deriving Repr

/-- When a condition that raises a Season's protection can first be met. -/
-- Art. II §4(i)
inductive ConditionTiming where
  /-- Only after the prior Season is complete, such as being on the roster on August 1. -/
  | afterPriorSeasonCompletes
  | duringOrBeforePriorSeason
  deriving DecidableEq, Repr

/-- One Season's protection as written at signing. -/
-- Art. II §4(i)
inductive SeasonProtection where
  | fixed (percent : Percent)
  | conditionalIncrease (base raised : Percent) (timing : ConditionTiming)

/-- Returns the percentage that §4(i) compares against earlier Seasons. -/
-- Art. II §4(i)
def selectComparedPercent : SeasonProtection → Nat
  | .fixed percent => percent.value
  | .conditionalIncrease base _ .afterPriorSeasonCompletes => base.value
  | .conditionalIncrease _ raised .duringOrBeforePriorSeason => raised.value

/-- Returns the highest percentage a Season may reach, which later Seasons may not exceed. -/
-- Art. II §4(i)
def selectCeilingPercent : SeasonProtection → Nat
  | .fixed percent => percent.value
  | .conditionalIncrease _ raised _ => raised.value

/-- Holds when no Season's protection exceeds that of the Season before it. -/
-- Art. II §4(i)
def isProtectionNonIncreasing : List SeasonProtection → Bool
  | [] | [_] => true
  | prior :: next :: rest =>
    decide (selectComparedPercent next ≤ selectCeilingPercent prior) &&
      isProtectionNonIncreasing (next :: rest)

/-- §4(i)'s two examples: 50% then 100% is barred, and 50% then a raise on August 1 is allowed. -/
-- Art. II §4(i), examples
theorem section4i_examplesMatch :
    isProtectionNonIncreasing [.fixed ⟨50, by decide⟩, .fixed ⟨100, by decide⟩] = false ∧
      isProtectionNonIncreasing
        [.fixed ⟨50, by decide⟩,
         .conditionalIncrease ⟨50, by decide⟩ ⟨100, by decide⟩ .afterPriorSeasonCompletes]
        = true := by decide

/-! ## §4(j): death protection and life insurance -/

/-- The largest aggregate Base Compensation that a Contract may protect for death. -/
-- Art. II §4(j)(i)
def maximumDeathProtection : Dollars := 30_000_000

/-- Returns the life insurance coverage whose premiums a Team may reimburse in a Season. -/
-- Art. II §4(j)(ii)(A)
def computeReimbursableCoverage (unearnedNotProtectedForDeath unearnedProtectedForDeath : Dollars) :
    Dollars :=
  Dollars.min unearnedNotProtectedForDeath (85_000_000 - unearnedProtectedForDeath)

/-- Holds when the player may not buy life insurance for 90 days after signing. -/
-- Art. II §4(j)(iii)
def blocksPlayerLifeInsurance (deathProtection : Dollars) : Bool :=
  decide (10_000_000 ≤ deathProtection.amount)

/-- Within the death cap, the reimbursable coverage never drops below $55 million for lack of room. -/
-- Art. II §4(j)(i), §4(j)(ii)(A)(y)
theorem reimbursableCoverageRoom (protectedForDeath : Dollars)
    (withinCap : protectedForDeath ≤ maximumDeathProtection) :
    55_000_000 ≤ (85_000_000 - protectedForDeath).amount := by
  have capAmount : protectedForDeath.amount ≤ 30_000_000 := withinCap
  show 55_000_000 ≤ 85_000_000 - protectedForDeath.amount
  omega

/-- The two readings of "Player Contracts entered into or extended on or after the effective date". -/
-- Art. II §4(j), §4(k); compare §4(l), last sentence, and §5(b)
inductive ExtensionScope where
  /-- The rule reaches the whole extended Contract, the original term included. -/
  | wholeContract
  /-- The rule reaches only the extended term, as §4(l) says expressly. -/
  | extendedTermOnly
  deriving DecidableEq, Repr

/-- Death protection in an extended Contract, split by term. -/
-- Art. II §4(j)(i)
structure ExtendedDeathProtection where
  originalTerm : Dollars
  extendedTerm : Dollars

/-- Holds when the death protection satisfies the $30 million cap under the reading. -/
-- Art. II §4(j)(i)
def satisfiesDeathCap (scope : ExtensionScope) (protection : ExtendedDeathProtection) : Bool :=
  match scope with
  | .wholeContract =>
    decide (protection.originalTerm.amount + protection.extendedTerm.amount ≤
      maximumDeathProtection.amount)
  | .extendedTermOnly => decide (protection.extendedTerm ≤ maximumDeathProtection)

/-- A pre-2023 Contract with $20 million of death protection left, extended in 2024 with $20 million more. -/
def extendedStarDeathProtection : ExtendedDeathProtection := ⟨20_000_000, 20_000_000⟩

/--
The readings disagree on how much the Extension may protect for death: $30
million when only the extended term counts, $10 million when the original
term's remaining protection counts toward the cap.
-/
-- Art. II §4(j)(i), §4(l), §5(b)
theorem deathCapReadingsDiffer :
    satisfiesDeathCap .wholeContract extendedStarDeathProtection = false ∧
      satisfiesDeathCap .extendedTermOnly extendedStarDeathProtection = true ∧
      satisfiesDeathCap .wholeContract ⟨20_000_000, 10_000_000⟩ = true ∧
      satisfiesDeathCap .extendedTermOnly ⟨20_000_000, 30_000_000⟩ = true := by decide

/-! ## §4(k): the automatic stretch -/

/-- Returns the number of Seasons over which §4(k)(ii)(y) spreads the remaining protected pay. -/
-- Art. II §4(k)(ii)(y)
def computeStretchSeasons (remainingSeasons : Nat) : Nat := 2 * remainingSeasons + 1

/-- Where in the year the request for waivers falls. -/
-- Art. II §4(k)(ii)(x)-(y)
inductive WaiverTiming where
  /-- September 1 through June 30, the "current season". -/
  | currentSeason
  /-- July 1 through August 31. -/
  | offSeason
  deriving DecidableEq, Repr

/-- The protected Base Compensation owed under Exhibit 2 when the player separates. -/
-- Art. II §4(k)
structure ProtectedPayOwed where
  /-- Owed for the Season in progress; zero when the waiver falls in July or August. -/
  currentSeason : Dollars
  /-- Owed for each later Season, in order. -/
  laterSeasons : List Dollars

/-- How §4(k) pays the protected amount. -/
-- Art. II §4(k)(i)-(ii)
inductive PaymentPlan where
  /-- §4(k)(i): the Contract's own installments, at the last per-period rate. -/
  | contractSchedule (total : Dollars)
  /-- §4(k)(ii): the current Season on schedule, the rest in equal annual amounts. -/
  | stretched (currentSeason : Dollars) (annualAmount : Dollars) (seasons : Nat)
  deriving DecidableEq, Repr

/-- Returns the sum of a list of amounts. -/
def sumDollars (amounts : List Dollars) : Dollars :=
  amounts.foldl (· + ·) 0

/-- Returns the §4(k) payment plan for the protected pay owed at separation. -/
-- Art. II §4(k)(i)-(ii)
def planProtectedPayments (owed : ProtectedPayOwed) : PaymentPlan :=
  let laterTotal := sumDollars owed.laterSeasons
  let total := owed.currentSeason + laterTotal
  if total.amount ≤ 500_000 then
    .contractSchedule total
  else
    let seasons := computeStretchSeasons owed.laterSeasons.length
    .stretched owed.currentSeason ⟨laterTotal.amount / seasons⟩ seasons

/--
§4(k)'s worked example: waived on December 1 of Season 1, the $14 million for
Seasons 2-4 is paid at $2 million over seven Seasons; waived on July 30 before
Season 1, the $18 million is paid at $2 million over nine Seasons.
-/
-- Art. II §4(k), example
theorem section4k_examplesMatch :
    planProtectedPayments ⟨4_000_000, [4_300_000, 4_700_000, 5_000_000]⟩ =
        .stretched 4_000_000 2_000_000 7 ∧
      planProtectedPayments ⟨0, [4_000_000, 4_300_000, 4_700_000, 5_000_000]⟩ =
        .stretched 0 2_000_000 9 := by decide

/-! ## §4(l): additional conditions -/

/-- The only kinds of individually negotiated condition §4(l) allows. -/
-- Art. II §4(l)(i)-(iv)
inductive AdditionalCondition where
  | waiverByDate
  /-- Must rest on official NBA statistics and reward positive achievement. -/
  | performanceOrPhysicalBenchmark (officialStatistics positiveIncentive : Bool)
  | particularMedicalCondition
  | insurabilityWithinPeriod
  deriving DecidableEq, Repr

/-- Holds when an additional condition meets the limits of §4(l). -/
-- Art. II §4(l)(i)-(iv)
def isAdditionalConditionPermitted : AdditionalCondition → Bool
  | .performanceOrPhysicalBenchmark officialStatistics positiveIncentive =>
    officialStatistics && positiveIncentive
  | .waiverByDate | .particularMedicalCondition | .insurabilityWithinPeriod => true

end NbaCba.ArticleII.CompensationProtection
