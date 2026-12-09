import NbaCba.Core
import NbaCba.ArticleII.MinimumSalary

/-!
# Maximum Annual Salary (Art. II §7, Art. I §1(p)-(r), (gg))

This module models the Maximum Annual Salary tiers, the Designated Veteran
rules, the Higher Max Criteria, and the trade bonus limit literally, and
records where the text conflicts or leaves gaps. See
`docs/findings/salary-limits.md`.
-/

namespace NbaCba.ArticleII.MaximumSalary

open NbaCba
open NbaCba.ArticleII.MinimumSalary

/-! ## Tiers by Years of Service -/

-- Art. II §7(a)(i)-(iii); the same tiers recur in §7(b), (c), and (f).
/-- The three Years of Service tiers of the Maximum Annual Salary. -/
inductive ServiceTier where
  /-- "fewer than seven (7) Years of Service" -/
  | underSeven
  /-- "at least seven (7) but fewer than ten (10) Years of Service" -/
  | sevenToNine
  /-- "ten (10) or more Years of Service" -/
  | tenOrMore
  deriving DecidableEq, Repr

-- Art. II §7(a)(i)-(iii)
/-- Returns the tier that a number of completed Years of Service falls in. -/
def classifyServiceTier (yearsOfService : YearsOfService) : ServiceTier :=
  if yearsOfService.count < 7 then .underSeven
  else if yearsOfService.count < 10 then .sevenToNine
  else .tenOrMore

/-- Checked property: the three textual tier conditions partition the Years of
Service, so exactly 7 and exactly 10 each fall in one tier. -/
theorem serviceTier_matchesText (count : Nat) :
    (classifyServiceTier ⟨count⟩ = .underSeven ↔ count < 7)
      ∧ (classifyServiceTier ⟨count⟩ = .sevenToNine ↔ 7 ≤ count ∧ count < 10)
      ∧ (classifyServiceTier ⟨count⟩ = .tenOrMore ↔ 10 ≤ count) := by
  unfold classifyServiceTier
  by_cases underSeven : count < 7
  · simp [underSeven]
    omega
  · by_cases underTen : count < 10
    · simp [underSeven, underTen]
      omega
    · simp [underSeven, underTen]
      omega

-- Art. II §7(a)(i)(x), (ii)(x), (iii)(x)
/-- Returns the percentage of the Salary Cap that a tier allows. -/
def computeTierCapPercent : ServiceTier → Nat
  | .underSeven => 25
  | .sevenToNine => 30
  | .tenOrMore => 35

-- Art. II §7(a)(i)-(iii): "the greater of (x) ... of the Salary Cap ... or
-- (y) one hundred five percent (105%) of the Salary for the final Season of
-- the player's prior Contract"
/-- Returns the base Maximum Annual Salary for a tier, without designations. -/
def computeBaseMaximum (tier : ServiceTier) (salaryCap priorFinalSalary : Dollars) :
    Dollars :=
  Dollars.max ((Ratio.percent (computeTierCapPercent tier)).applyFloor salaryCap)
    ((Ratio.percent 105).applyFloor priorFinalSalary)

/-! ## Designated Veteran percentages -/

-- Art. I §1(q): "such percentage above thirty percent (30%) but not greater
-- than thirty-five percent (35%)"
/-- Returns whether a first-year percentage fits a Designated Veteran Player
Contract under the definition. -/
def isDesignatedVeteranContractPercent (capShare : Ratio) : Bool :=
  !decide (capShare ≤ Ratio.percent 30) && decide (capShare ≤ Ratio.percent 35)

-- Art. II §7(a)(ii): "up to thirty-five percent (35%)"
/-- Returns whether a first-year percentage fits the §7(a)(ii) proviso. -/
def isDesignatedVeteranProvisoPercent (capShare : Ratio) : Bool :=
  decide (capShare ≤ Ratio.percent 35)

-- Art. I §1(r); Art. II §7(c)(ii) and §7(e): "no less than thirty percent
-- (30%) and no greater than thirty-five percent (35%)"
/-- Returns whether a first-year percentage fits a Designated Veteran Player
Extension. -/
def isDesignatedVeteranExtensionPercent (capShare : Ratio) : Bool :=
  decide (Ratio.percent 30 ≤ capShare) && decide (capShare ≤ Ratio.percent 35)

/-- Finding MAX-1: exactly 30% is valid for a Designated Veteran Player
Extension and under the §7(a)(ii) proviso, but not for a Designated Veteran
Player Contract as Art. I §1(q) defines it. -/
theorem thirtyPercent_designatedVeteran_inconsistent :
    isDesignatedVeteranExtensionPercent (Ratio.percent 30) = true
      ∧ isDesignatedVeteranProvisoPercent (Ratio.percent 30) = true
      ∧ isDesignatedVeteranContractPercent (Ratio.percent 30) = false := by
  decide

/-! ## Circular definition of Designated Veteran Player -/

/-- A Contract seen only through the terms that Art. I §1(q) checks. -/
structure DesignationCandidate where
  player : PlayerId
  /-- Five Seasons, a Qualifying Veteran Free Agent, and a valid percentage. -/
  meetsNonCircularTerms : Bool

/-- One assignment of the two defined terms over a set of Contracts. -/
structure DesignationAssignment where
  isDesignatedVeteranPlayer : PlayerId → Bool
  isDesignatedVeteranContract : DesignationCandidate → Bool

-- Art. I §1(p): a Designated Veteran Player is one with whom a Team "has ...
-- entered into ... a Designated Veteran Player Contract".
-- Art. I §1(q): a Designated Veteran Player Contract is one "entered into
-- between a Team and its Designated Veteran Player".
/-- Returns whether an assignment satisfies both definitions on the given
players and Contracts. -/
def satisfiesDesignationDefinitions (players : List PlayerId)
    (candidates : List DesignationCandidate) (assignment : DesignationAssignment) :
    Bool :=
  candidates.all (fun candidate =>
      assignment.isDesignatedVeteranContract candidate
        == (assignment.isDesignatedVeteranPlayer candidate.player
          && candidate.meetsNonCircularTerms))
    && players.all (fun player =>
      assignment.isDesignatedVeteranPlayer player
        == candidates.any (fun candidate =>
          candidate.player == player
            && assignment.isDesignatedVeteranContract candidate))

/-- A single Contract that meets every non-circular term of Art. I §1(q). -/
def qualifyingCandidate : DesignationCandidate := ⟨⟨1⟩, true⟩

/-- Finding MAX-2: the definitions admit both "the Contract is a Designated
Veteran Player Contract" and "it is not", so they do not decide the status. -/
theorem designationDefinitions_circular :
    satisfiesDesignationDefinitions [⟨1⟩] [qualifyingCandidate]
        ⟨fun _ => true, fun _ => true⟩ = true
      ∧ satisfiesDesignationDefinitions [⟨1⟩] [qualifyingCandidate]
        ⟨fun _ => false, fun _ => false⟩ = true := by
  decide

/-! ## The 105% alternative and the Designated Veteran proviso -/

/-- Two readings of the §7(a)(ii) proviso "up to thirty-five percent (35%)". -/
inductive DesignatedVeteranProvisoReading where
  /-- The proviso caps the Contract at 35% of the Salary Cap. -/
  | capShareOnly
  /-- The proviso replaces only clause (x), so the 105% clause (y) remains. -/
  | replacesCapShareClause
  deriving DecidableEq, Repr

-- Art. II §7(a)(ii) proviso
/-- Returns the maximum a Designated Veteran Player Contract allows. -/
def computeDesignatedVeteranMaximum (reading : DesignatedVeteranProvisoReading)
    (salaryCap priorFinalSalary : Dollars) : Dollars :=
  let capShare := (Ratio.percent 35).applyFloor salaryCap
  match reading with
  | .capShareOnly => capShare
  | .replacesCapShareClause =>
    Dollars.max capShare ((Ratio.percent 105).applyFloor priorFinalSalary)

/-- Finding MAX-3: for a player whose prior Salary exceeds 1/3 of the Salary
Cap, the readings differ, and under the first reading the "higher" designated
route allows less than the ordinary §7(a)(ii) route. -/
theorem designatedVeteranProviso_readingsDiffer :
    computeDesignatedVeteranMaximum .capShareOnly 140000000 48000000 = 49000000
      ∧ computeDesignatedVeteranMaximum .replacesCapShareClause 140000000 48000000
        = 50400000
      ∧ computeBaseMaximum .sevenToNine 140000000 48000000 = 50400000 := by
  decide

/-! ## Trade bonus limit, §7(f) -/

/-- Two readings of the "or in the case of a Designated Veteran Player ...
[__]% of the Salary Cap" clause of §7(f)(ii). -/
inductive TradeBonusLimitReading where
  /-- The designated percentage is a third option of "the greater of". -/
  | designatedPercentAsThirdAlternative
  /-- The designated percentage replaces the whole "greater of" test. -/
  | designatedPercentReplacesBase
  deriving DecidableEq, Repr

-- Art. II §7(f)(ii)
/-- Returns the §7(f)(ii) limit on Salary plus Unlikely Bonuses for a
Designated Veteran Player in the Salary Cap Year of a trade. -/
def computeDesignatedTradeBonusLimit (reading : TradeBonusLimitReading)
    (salaryCapAtTrade priorSeasonSalary : Dollars) (designatedShare : Ratio) :
    Dollars :=
  let baseLimit := computeBaseMaximum .sevenToNine salaryCapAtTrade priorSeasonSalary
  let designatedLimit := designatedShare.applyFloor salaryCapAtTrade
  match reading with
  | .designatedPercentAsThirdAlternative => Dollars.max baseLimit designatedLimit
  | .designatedPercentReplacesBase => designatedLimit

/-- Finding MAX-4: a Designated Veteran Player who signed at 32% gets a lower
trade bonus limit under the replacement reading than a non-designated player
in the same tier would. -/
theorem designatedTradeBonusLimit_readingsDiffer :
    computeDesignatedTradeBonusLimit .designatedPercentAsThirdAlternative
        140000000 47000000 (Ratio.percent 32) = 49350000
      ∧ computeDesignatedTradeBonusLimit .designatedPercentReplacesBase
        140000000 47000000 (Ratio.percent 32) = 44800000 := by
  decide

-- Art. VII §5(a)(2)(i): raises of up to eight percent (8%) of the first
-- Salary Cap Year's Salary for a Qualifying Veteran Free Agent's Prior Team.
/-- Returns the largest Salary allowed in a later Season of a Contract.

`seasonsAfterFirst` is 0 for the first Salary Cap Year. -/
def computeLargestRaisedSalary (firstYearSalary : Dollars) (seasonsAfterFirst : Nat) :
    Dollars :=
  let largestAnnualRaise := (Ratio.percent 8).applyFloor firstYearSalary
  ⟨firstYearSalary.amount + largestAnnualRaise.amount * seasonsAfterFirst⟩

/-- Finding MAX-5: a 10+ year player signed at 35% of a $140M Salary Cap with
8% raises earns more in the second Season than the §7(f)(iii) limit when the
Salary Cap rises 3%, even with no trade bonus. Reducing the trade bonus, the
only remedy §7(f) provides, cannot reach the limit. -/
theorem tradeBonusLimit_belowSalaryWithoutBonus :
    let firstYearSalary := (Ratio.percent 35).applyFloor 140000000
    let secondYearSalary := computeLargestRaisedSalary firstYearSalary 1
    let limit := computeBaseMaximum .tenOrMore 144200000 firstYearSalary
    firstYearSalary = 49000000
      ∧ secondYearSalary = 52920000
      ∧ limit = 51450000
      ∧ limit < secondYearSalary := by
  decide

/-! ## Higher Max Criteria timing -/

/-- An honor that counts toward the Higher Max Criteria of §7(a)(i). -/
inductive SeasonHonor where
  | allNbaFirstTeam
  | allNbaSecondTeam
  | allNbaThirdTeam
  | defensivePlayerOfTheYear
  | mostValuablePlayer
  deriving DecidableEq, Repr

/-- Returns whether an honor counts under §7(a)(i)(A). -/
def isAllNbaOrDefensiveHonor : SeasonHonor → Bool
  | .allNbaFirstTeam | .allNbaSecondTeam | .allNbaThirdTeam
  | .defensivePlayerOfTheYear => true
  | .mostValuablePlayer => false

/-- A player's honors; element `k` lists the honors of his Season `k + 1`. -/
structure HonorHistory where
  honorsBySeason : List (List SeasonHonor)

/-- Returns the honors of a 1-based Season, or an empty list for an unknown Season. -/
def lookupHonors (history : HonorHistory) (seasonNumber : Nat) : List SeasonHonor :=
  match seasonNumber with
  | 0 => []
  | index + 1 => history.honorsBySeason.getD index []

-- Art. II §7(a)(i)(A)-(B), evaluated after `seasonsCompleted` Seasons.
/-- Returns whether a player meets the Higher Max Criteria after a Season. -/
def meetsHigherMaxCriteria (history : HonorHistory) (seasonsCompleted : Nat) : Bool :=
  let precedingThree :=
    [seasonsCompleted, seasonsCompleted - 1, seasonsCompleted - 2].filter (· ≥ 1)
  let hasAllNbaOrDefensive (season : Nat) :=
    (lookupHonors history season).any isAllNbaOrDefensiveHonor
  let hasMvp (season : Nat) :=
    (lookupHonors history season).contains .mostValuablePlayer
  hasAllNbaOrDefensive seasonsCompleted
    || decide (2 ≤ (precedingThree.filter hasAllNbaOrDefensive).length)
    || precedingThree.any hasMvp

-- Art. II §7(d)(ii)-(iii): "meets at least one of the applicable Higher Max
-- Criteria during the fourth Season of his Rookie Scale Contract"
/-- Returns whether a player earns a criterion honor within one Season. -/
def earnsHonorDuringSeason (history : HonorHistory) (seasonNumber : Nat) : Bool :=
  (lookupHonors history seasonNumber).any (fun honor =>
    isAllNbaOrDefensiveHonor honor || honor == .mostValuablePlayer)

/-- All-NBA Third Team in the second and third Seasons, nothing in the fourth. -/
def allNbaInSeasonsTwoAndThree : HonorHistory :=
  ⟨[[], [.allNbaThirdTeam], [.allNbaThirdTeam], []]⟩

/-- Finding MAX-6: the player meets the Higher Max Criteria as of the July 1
after his fourth Season, yet earns nothing "during the fourth Season", which
is the trigger that a §7(d)(ii) Rookie Scale Extension uses. -/
theorem higherMaxCriteria_timingDiffers :
    meetsHigherMaxCriteria allNbaInSeasonsTwoAndThree 4 = true
      ∧ earnsHonorDuringSeason allNbaInSeasonsTwoAndThree 4 = false := by
  decide

/-! ## Checked property: a minimum never exceeds a maximum -/

/-- The largest amount in Exhibit C. -/
def largestBaselineMinimum : Nat := 3487023

/-- Every Exhibit C amount is at most `largestBaselineMinimum`. -/
theorem baselineMinimum_bounded :
    baselineMinimumScaleRows.all (·.all (· ≤ largestBaselineMinimum)) = true := by
  decide

/-- One §1(jj) adjustment with `floorExactRatio` keeps a scale amount at most
proportional to the Salary Cap. -/
theorem scaleAdjustment_preservesProportion (baseline baseCap scale cap nextCap : Nat)
    (capPositive : 0 < cap) (proportional : scale * baseCap ≤ baseline * cap) :
    (scale * nextCap / cap) * baseCap ≤ baseline * nextCap := by
  have roundedDown : (scale * nextCap / cap) * cap ≤ scale * nextCap :=
    Nat.div_mul_le_self _ _
  have scaledRounded : (scale * nextCap / cap) * cap * baseCap ≤ scale * nextCap * baseCap :=
    Nat.mul_le_mul_right baseCap roundedDown
  have scaledProportional : scale * baseCap * nextCap ≤ baseline * cap * nextCap :=
    Nat.mul_le_mul_right nextCap proportional
  have cancellable : cap * ((scale * nextCap / cap) * baseCap) ≤ cap * (baseline * nextCap) := by
    have reorderLeft : cap * ((scale * nextCap / cap) * baseCap)
        = (scale * nextCap / cap) * cap * baseCap := by
      rw [Nat.mul_comm cap, Nat.mul_right_comm]
    have reorderMiddle : scale * nextCap * baseCap = scale * baseCap * nextCap :=
      Nat.mul_right_comm _ _ _
    have reorderRight : baseline * cap * nextCap = cap * (baseline * nextCap) := by
      rw [Nat.mul_comm baseline cap, Nat.mul_assoc]
    rw [reorderLeft, ← reorderRight]
    rw [reorderMiddle] at scaledRounded
    exact Nat.le_trans scaledRounded scaledProportional
  exact Nat.le_of_mul_le_mul_left cancellable capPositive

/-- A scale amount proportional to the Salary Cap, from a baseline at most a
quarter of the base Salary Cap, is at most 25% of the Salary Cap. -/
theorem proportionalScale_le_quarterCap (baseline baseCap scale cap : Nat)
    (baseCapPositive : 0 < baseCap) (proportional : scale * baseCap ≤ baseline * cap)
    (baselineSmall : 4 * baseline ≤ baseCap) :
    scale ≤ cap * 25 / 100 := by
  have scaledBaseline : 4 * baseline * cap ≤ baseCap * cap :=
    Nat.mul_le_mul_right cap baselineSmall
  have cancellable : baseCap * (4 * scale) ≤ baseCap * cap := by
    have reorder : baseCap * (4 * scale) = 4 * (scale * baseCap) := by
      rw [Nat.mul_comm baseCap, Nat.mul_assoc]
    have quadrupled : 4 * (scale * baseCap) ≤ 4 * baseline * cap := by
      rw [Nat.mul_assoc]
      exact Nat.mul_le_mul_left 4 proportional
    rw [reorder]
    exact Nat.le_trans quadrupled scaledBaseline
  have quarterBound : 4 * scale ≤ cap := Nat.le_of_mul_le_mul_left cancellable baseCapPositive
  exact (Nat.le_div_iff_mul_le (by decide)).mpr (by omega)

/-- Every tier allows at least 25% of the Salary Cap. -/
theorem baseMaximum_ge_quarterCap (tier : ServiceTier) (salaryCap priorFinalSalary : Dollars) :
    salaryCap.amount * 25 / 100
      ≤ (computeBaseMaximum tier salaryCap priorFinalSalary).amount := by
  have tierAtLeastQuarter : 25 ≤ computeTierCapPercent tier := by
    cases tier <;> decide
  have capShareBound : salaryCap.amount * 25 / 100
      ≤ salaryCap.amount * computeTierCapPercent tier / 100 :=
    Nat.div_le_div_right (Nat.mul_le_mul_left salaryCap.amount tierAtLeastQuarter)
  exact Nat.le_trans capShareBound (Nat.le_max_left _ _)

/-- Checked property: a scale amount derived from Exhibit C by proportional
adjustment never exceeds the Maximum Annual Salary of any tier for the same
Salary Cap. -/
theorem minimum_le_maximum (baseline scale : Nat) (salaryCap priorFinalSalary : Dollars)
    (tier : ServiceTier) (baselineInTable : baseline ≤ largestBaselineMinimum)
    (proportional : scale * salaryCap2022.amount ≤ baseline * salaryCap.amount) :
    (⟨scale⟩ : Dollars) ≤ computeBaseMaximum tier salaryCap priorFinalSalary := by
  have baselineSmall : 4 * baseline ≤ salaryCap2022.amount := by
    have tableSmall : 4 * largestBaselineMinimum ≤ salaryCap2022.amount := by decide
    omega
  have quarter := proportionalScale_le_quarterCap baseline salaryCap2022.amount scale
    salaryCap.amount (by decide) proportional baselineSmall
  exact Nat.le_trans quarter (baseMaximum_ge_quarterCap tier salaryCap priorFinalSalary)

end NbaCba.ArticleII.MaximumSalary
