import NbaCba.Core

/-!
# Qualifying Offers (Art. XI §1(e), §4, §5(a))

This module models who may receive a Qualifying Offer (Art. XI §4(a), §4(b)),
the amount of the Qualifying Offer (Art. XI §1(e)(ii)-(iv)), the deadlines
for tendering, accepting, extending, and withdrawing it (Art. XI §4(c)), and
the reassertion of a Right of First Refusal (Art. XI §5(a)).

Days inside a Salary Cap Year are counted from July 1 (day 0) of a
non-leap year, so October 1 is day 92 and March 1 is day 243.

Findings are recorded in `docs/findings/restricted-free-agency.md`.
-/

namespace NbaCba.ArticleXI.QualifyingOffer

open NbaCba

/-! ## Eligibility -/

-- Art. XI §4(b): "other than a First Round Pick whose first Option Year or
-- second Option Year was not exercised".
/-- How a player entered the NBA. -/
inductive DraftStatus where
  /-- `optionDeclined` records that a Team ever declined an Option Year of
  his Rookie Scale Contract. -/
  | firstRoundPick (optionDeclined : Bool)
  | secondRoundPick
  | undrafted
  deriving DecidableEq, Repr

-- Art. XI §4(a)(i), §4(b)
/-- The Player Contract that the player is finishing. -/
inductive FinishingContract where
  /-- A Rookie Scale Contract whose both Option Years were exercised. -/
  | rookieScaleCompleted
  /-- A Rookie Scale Contract that ended because an Option was declined. -/
  | rookieScaleOptionDeclined
  | twoWay (draft : DraftStatus)
  | otherContract (draft : DraftStatus)
  deriving DecidableEq, Repr

/-- A Veteran Free Agent at the end of the last Season of his Player Contract. -/
structure QoCandidate where
  contract : FinishingContract
  /-- Years of Service as of the June 30 following the last Season. -/
  yearsOfService : YearsOfService
  deriving DecidableEq, Repr

-- Art. XI §4(a)(i), §4(b)(i), §4(b)(ii)
/-- The provision under which a Qualifying Offer makes the player restricted. -/
inductive QoRoute where
  | rookieScale
  | lowService
  | twoWay
  deriving DecidableEq, Repr

/-- Returns whether the §4(b) exclusion of First Round Picks applies. -/
def isExcludedFirstRoundPick : DraftStatus → Bool
  | .firstRoundPick optionDeclined => optionDeclined
  | .secondRoundPick => false
  | .undrafted => false

-- Art. XI §4(a)(i), §4(b)
/-- Returns the provision that lets the Prior Team make the player a
Restricted Free Agent, or `none` when the player can only become an
Unrestricted Free Agent. -/
def determineQoRoute (candidate : QoCandidate) : Option QoRoute :=
  match candidate.contract with
  | .rookieScaleCompleted => some .rookieScale
  | .rookieScaleOptionDeclined => none
  | .twoWay draft =>
    if isExcludedFirstRoundPick draft then none else some .twoWay
  | .otherContract draft =>
    if isExcludedFirstRoundPick draft then none
    else if candidate.yearsOfService.count ≤ 3 then some .lowService
    else none

/-- A First Round Pick whose third-year Option was declined, who then
finished a one-Season Contract elsewhere with three Years of Service. -/
def declinedPickOnSecondContract : QoCandidate :=
  ⟨.otherContract (.firstRoundPick true), ⟨3⟩⟩

/-- The same career for a Second Round Pick. -/
def secondRoundPickOnSecondContract : QoCandidate :=
  ⟨.otherContract .secondRoundPick, ⟨3⟩⟩

/-- The §4(b) exclusion has no time limit: it bars a later Contract too. -/
theorem declinedOptionExcludesEveryLaterContract :
    determineQoRoute declinedPickOnSecondContract = none ∧
    determineQoRoute secondRoundPickOnSecondContract = some .lowService := by
  decide

/-- The exclusion also bars a Two-Way Contract signed years after the decline. -/
theorem declinedOptionExcludesLaterTwoWay :
    determineQoRoute ⟨.twoWay (.firstRoundPick true), ⟨2⟩⟩ = none := by
  decide

/-! ## Comparing Qualifying Offer amounts -/

-- Art. XI §1(e)(ii), §1(e)(iv): "the Salary (excluding Incentive
-- Compensation), Likely Bonuses, and Unlikely Bonuses ..., respectively".
/-- The three amounts that a Qualifying Offer carries over from a Contract. -/
structure SalaryComponents where
  salaryExcludingIncentives : Dollars
  likelyBonuses : Dollars
  unlikelyBonuses : Dollars
  deriving DecidableEq, Repr

/-- The terms of a Qualifying Offer. -/
inductive QoTerms where
  /-- Each component scaled from a prior Contract. -/
  | scaled (components : SalaryComponents)
  /-- "Base Compensation ... (with no bonuses of any kind)". -/
  | baseOnly (amount : Dollars)
  deriving DecidableEq, Repr

-- Art. XI §1(e)(ii)(B), §1(e)(iv): the text compares a three-part amount
-- with a single amount and does not say how.
/-- A reading of how a three-part amount compares with one dollar figure. -/
inductive ComparisonReading where
  | salaryOnly
  | salaryAndLikelyBonuses
  | allComponents
  deriving DecidableEq, Repr

/-- Returns the single figure that a reading uses for a three-part amount. -/
def measureComponents (reading : ComparisonReading) (components : SalaryComponents) :
    Dollars :=
  match reading with
  | .salaryOnly => components.salaryExcludingIncentives
  | .salaryAndLikelyBonuses => components.salaryExcludingIncentives + components.likelyBonuses
  | .allComponents =>
    components.salaryExcludingIncentives + components.likelyBonuses + components.unlikelyBonuses

/-- Returns the single figure that a reading uses for Qualifying Offer terms. -/
def measureTerms (reading : ComparisonReading) : QoTerms → Dollars
  | .scaled components => measureComponents reading components
  | .baseOnly amount => amount

/-- Applies one ratio to every component. -/
def scaleComponents (ratio : Ratio) (components : SalaryComponents) : SalaryComponents :=
  ⟨ratio.applyFloor components.salaryExcludingIncentives,
   ratio.applyFloor components.likelyBonuses,
   ratio.applyFloor components.unlikelyBonuses⟩

/-! ## Art. XI §1(e)(iv): other players -/

/-- The inputs of the §1(e)(iv) amount rule. -/
structure VeteranQoInputs where
  /-- The last Salary Cap Year of the player's prior Contract. -/
  priorComponents : SalaryComponents
  priorContractSignedBefore2023 : Bool
  /-- The Minimum Annual Salary for the Season covered by the offer, fixed
  on the July 1 that follows the offer. -/
  minimumAnnualSalary : Dollars
  /-- The twenty-first player's Qualifying Offer, present only for a Second
  Round Pick or undrafted player with 2 or 3 Years of Service who met the
  Starter Criteria. -/
  starterAmount : Option Dollars
  deriving Repr

-- Art. XI §1(e)(iv)
/-- Returns the "Prior Salary Qualifying Offer Amount": 135%, or 125% for a
Contract signed before the 2023-24 Salary Cap Year. -/
def computePriorSalaryQoAmount (inputs : VeteranQoInputs) : SalaryComponents :=
  let ratio := if inputs.priorContractSignedBefore2023 then Ratio.percent 125 else Ratio.percent 135
  scaleComponents ratio inputs.priorComponents

-- Art. XI §1(e)(iv): "the Minimum-Plus Qualifying Offer Amount".
/-- Returns the Minimum Annual Salary plus $200,000. -/
def computeMinimumPlusAmount (inputs : VeteranQoInputs) : Dollars :=
  inputs.minimumAnnualSalary + 200000

-- Art. XI §1(e)(iv)
/-- Returns the Qualifying Offer terms of §1(e)(iv) under a comparison reading. -/
def computeVeteranQo (reading : ComparisonReading) (inputs : VeteranQoInputs) : QoTerms :=
  let priorAmount := computePriorSalaryQoAmount inputs
  let minimumPlus := computeMinimumPlusAmount inputs
  let priorMeasure := measureComponents reading priorAmount
  let withoutStarter :=
    if priorMeasure < minimumPlus then QoTerms.baseOnly minimumPlus else .scaled priorAmount
  match inputs.starterAmount with
  | some starter =>
    if Dollars.max priorMeasure minimumPlus < starter then .baseOnly starter else withoutStarter
  | none => withoutStarter

/-- A player whose prior Contract paid $1,300,000 with $195,000 of Unlikely
Bonuses (15%), facing a $1,637,966 minimum. The amounts are illustrative and
use the Exhibit C baseline for one Year of Service. -/
def bonusHeavyVeteran : VeteranQoInputs :=
  { priorComponents := ⟨1300000, 0, 195000⟩
    priorContractSignedBefore2023 := false
    minimumAnnualSalary := 1637966
    starterAmount := none }

/-- The Minimum-Plus test gives different offers under different readings. -/
theorem minimumPlusTest_dependsOnReading :
    computeVeteranQo .salaryOnly bonusHeavyVeteran = .baseOnly 1837966 ∧
    computeVeteranQo .allComponents bonusHeavyVeteran = .scaled ⟨1755000, 0, 263250⟩ := by
  decide

/-! ## Art. XI §1(e)(ii): First Round Picks finishing Rookie Scale Contracts -/

/-- A first-round draft position. -/
structure FirstRoundPosition where
  number : Nat
  isValid : 1 ≤ number ∧ number ≤ 30
  deriving Repr

-- Art. XI §1(e)(ii)(A), §1(e)(ii)(B)
/-- The rule that sets a First Round Pick's Qualifying Offer. -/
inductive FirstRoundQoRule where
  /-- §1(e)(ii) as written: the Fourth Year Salary increased by the scale. -/
  | ownScale
  /-- §1(e)(ii)(A): the ninth player's Qualifying Offer. -/
  | ninthPlayerAmount
  /-- §1(e)(ii)(B): the lesser of the own amount and the fifteenth player's. -/
  | lesserOfFifteenthPlayer
  deriving DecidableEq, Repr

-- Art. XI §1(e)(ii)(A), §1(e)(ii)(B)
/-- Returns the rule that applies to a pick, given the Starter Criteria result. -/
def selectFirstRoundQoRule (pick : FirstRoundPosition) (metStarterCriteria : Bool) :
    FirstRoundQoRule :=
  if metStarterCriteria && 9 < pick.number then .ninthPlayerAmount
  else if !metStarterCriteria && pick.number ≤ 14 then .lesserOfFifteenthPlayer
  else .ownScale

/-- The conditions of (A) and (B) never hold together, so the selection
above does not depend on the order of its tests. -/
theorem firstRoundQoConditions_disjoint :
    ∀ number : Fin 31, ∀ metStarterCriteria : Bool,
      ¬((metStarterCriteria && 9 < number.val) = true ∧
        (!metStarterCriteria && number.val ≤ 14) = true) := by
  decide

-- Art. XI §1(e)(ii)(A): "the Fourth Year Salary of the ninth player shall be
-- deemed to equal one hundred twenty percent (120%) of the Rookie Scale
-- Amount applicable to the ninth player". Exhibit B has no dollar amount for
-- the fourth year, so the referenced Rookie Scale Amount is unclear.
/-- A reading of "the Rookie Scale Amount applicable to the ninth player". -/
inductive ScaleAmountReading where
  | firstYearAmount
  | thirdYearAmount
  /-- The third-year amount raised by the fourth-year Option percentage. -/
  | derivedFourthYearAmount
  deriving DecidableEq, Repr

/-- The Exhibit B baseline row of one pick, in dollars and tenths of a percent. -/
structure RookieScaleRow where
  firstYearSalary : Dollars
  thirdYearSalary : Dollars
  fourthYearOptionPerMille : Nat
  qualifyingOfferPerMille : Nat
  deriving Repr

-- Exhibit B, pick 9.
/-- The ninth pick's baseline row. -/
def ninthPickRow : RookieScaleRow := ⟨4219600, 4641700, 1274, 1455⟩

-- Exhibit B, pick 10.
/-- The tenth pick's baseline row. -/
def tenthPickRow : RookieScaleRow := ⟨4008600, 4409300, 1275, 1462⟩

/-- Returns the fourth-year scale amount derived from the third year. -/
def deriveFourthYearAmount (row : RookieScaleRow) : Dollars :=
  (Ratio.perMille row.fourthYearOptionPerMille).applyFloor row.thirdYearSalary

/-- Returns the referenced Rookie Scale Amount under a reading. -/
def selectScaleAmount (reading : ScaleAmountReading) (row : RookieScaleRow) : Dollars :=
  match reading with
  | .firstYearAmount => row.firstYearSalary
  | .thirdYearAmount => row.thirdYearSalary
  | .derivedFourthYearAmount => deriveFourthYearAmount row

-- Art. XI §1(e)(ii)(A)
/-- Returns the ninth player's Qualifying Offer, with the Fourth Year Salary
deemed to be 120% of the referenced Rookie Scale Amount. -/
def computeNinthPlayerQo (reading : ScaleAmountReading) : Dollars :=
  let deemedFourthYear := (Ratio.perMille 1200).applyFloor (selectScaleAmount reading ninthPickRow)
  (Ratio.perMille ninthPickRow.qualifyingOfferPerMille).applyFloor deemedFourthYear

/-- Returns the tenth pick's own Qualifying Offer when he signed for 120% of
scale, the most a Rookie Scale Contract allows (Art. VIII §1(c)(i)). -/
def computeTenthPickOwnQo : Dollars :=
  let thirdYear := (Ratio.perMille 1200).applyFloor tenthPickRow.thirdYearSalary
  let fourthYear := (Ratio.perMille tenthPickRow.fourthYearOptionPerMille).applyFloor thirdYear
  (Ratio.perMille tenthPickRow.qualifyingOfferPerMille).applyFloor fourthYear

/-- Under the first-year and third-year readings, meeting the Starter
Criteria lowers the tenth pick's Qualifying Offer, because §1(e)(ii)(A) says
"instead" without the "if such amount exceeds" guard of §1(e)(iv). -/
theorem starterCriteria_canLowerQo :
    computeNinthPlayerQo .firstYearAmount < computeTenthPickOwnQo ∧
    computeNinthPlayerQo .thirdYearAmount < computeTenthPickOwnQo ∧
    computeTenthPickOwnQo < computeNinthPlayerQo .derivedFourthYearAmount := by
  decide

/-! ## Art. XI §4(c): accepting, extending, and withdrawing -/

/-- A day of a Salary Cap Year, counted from July 1 (day 0). -/
structure CapYearDay where
  index : Nat
  deriving DecidableEq, Repr

/-- July 13, the last day of unilateral withdrawal. -/
def july13 : CapYearDay := ⟨12⟩

/-- October 1, the default acceptance deadline. -/
def october1 : CapYearDay := ⟨92⟩

/-- March 1 of a non-leap year, the latest acceptance deadline. -/
def march1 : CapYearDay := ⟨243⟩

-- Art. XI §4(c)(i): "unless the Team, prior to October 1, extends the date
-- ... there shall be no limit on the number of times".
/-- Returns whether the Team may move the acceptance deadline on a given day. -/
def canExtendAcceptance (today currentDeadline newDeadline : CapYearDay) : Bool :=
  today.index < october1.index && today.index ≤ currentDeadline.index &&
    currentDeadline.index < newDeadline.index && newDeadline.index ≤ march1.index

/-- A Team that extended the deadline to November 15 cannot extend it again
on October 15, although the deadline has not passed and March 1 is far. -/
theorem secondExtensionAfterOctober1_isBarred :
    canExtendAcceptance ⟨60⟩ october1 ⟨137⟩ = true ∧
    canExtendAcceptance ⟨106⟩ ⟨137⟩ ⟨167⟩ = false := by
  decide

/-- How a Team may withdraw a Qualifying Offer. -/
inductive WithdrawalPermission where
  | unilateral
  | withPlayerConsent
  deriving DecidableEq, Repr

-- Art. XI §4(c)(i)
/-- Returns how the Team may withdraw the offer on a given day. -/
def selectWithdrawalPermission (today : CapYearDay) : WithdrawalPermission :=
  if today.index ≤ july13.index then .unilateral else .withPlayerConsent

-- Art. XI §5(o): no relinquishment "during the period that the player has
-- been given to accept a Qualifying Offer".
/-- Returns whether the Team may relinquish its Right of First Refusal. -/
def canRelinquish (today acceptanceDeadline : CapYearDay) : Bool :=
  acceptanceDeadline.index < today.index

-- Art. XI §5(l)(ii): the Team may "decline to continue to possess such
-- rights", whereupon the Qualifying Offer is "deemed withdrawn pursuant to
-- Section 4(c)(i)" and the Right of First Refusal "deemed relinquished
-- pursuant to Section 5(o)".
/-- An Offer Sheet whose New Team physical failed on July 20, with the
Qualifying Offer open until October 1. -/
def physicalFailureDay : CapYearDay := ⟨19⟩

/-- On that day §4(c)(i) needs the player's consent and §5(o) forbids
relinquishment, yet §5(l)(ii) lets the Team do both alone. -/
theorem fiveLTwo_actsOutsideItsReferencedRules :
    selectWithdrawalPermission physicalFailureDay = .withPlayerConsent ∧
    canRelinquish physicalFailureDay october1 = false := by
  decide

/-! ## Art. XI §4(a), §4(b): the tender window -/

/-- A day of a calendar year counted from January 1 (day 0) of a non-leap
year, extended past December 31 into the next year. -/
structure CalendarDay where
  index : Nat
  deriving DecidableEq, Repr

/-- June 29 of the year in which the Season ends. -/
def june29 : CalendarDay := ⟨179⟩

/-- The days on which a Qualifying Offer may be tendered. -/
structure TenderWindow where
  firstDay : CalendarDay
  lastDay : CalendarDay
  deriving DecidableEq, Repr

-- Art. XI §4(a)(i), §4(b): "from the day following such Season through
-- 5:00 p.m. eastern time on the immediately following June 29".
/-- Returns the tender window for a Season that ends on `seasonEnd`. -/
def computeTenderWindow (seasonEnd : CalendarDay) : TenderWindow :=
  let firstDay : CalendarDay := ⟨seasonEnd.index + 1⟩
  let lastDay : CalendarDay :=
    if firstDay.index ≤ june29.index then june29 else ⟨june29.index + 365⟩
  ⟨firstDay, lastDay⟩

/-- Returns the number of days in a tender window. -/
def countWindowDays (window : TenderWindow) : Nat :=
  window.lastDay.index + 1 - window.firstDay.index

/-- Finals that end on June 18 leave an eleven-day window; Finals that end
on July 5 leave a window that runs to June 29 of the next year. -/
theorem lateFinals_stretchTenderWindow :
    countWindowDays (computeTenderWindow ⟨168⟩) = 11 ∧
    countWindowDays (computeTenderWindow ⟨185⟩) = 359 := by
  decide

/-! ## Art. XI §5(a): reasserting the Right of First Refusal -/

-- Art. XI §5(a): "another Qualifying Offer (with the same terms, including
-- the amount of Salary ...) that were included in the prior Qualifying Offer".
/-- Returns the terms of a reasserted Qualifying Offer. -/
def reassertQo (priorOffer : QoTerms) : QoTerms := priorOffer

/-- The same player one year later: the Minimum Annual Salary for the next
Season has grown with the Salary Cap (Art. II §6). The amounts are
illustrative. -/
def bonusHeavyVeteranNextYear : VeteranQoInputs :=
  { bonusHeavyVeteran with minimumAnnualSalary := 1900000 }

/-- §5(a) keeps the old amount while §5(a)'s own pointer to the general rules
recomputes the Minimum-Plus amount on the next July 1, so the two disagree. -/
theorem reassertedQo_conflictsWithMinimumPlus :
    reassertQo (computeVeteranQo .allComponents bonusHeavyVeteran)
      ≠ computeVeteranQo .allComponents bonusHeavyVeteranNextYear := by
  decide

-- Art. XI §1(e)(iii)(A): "Base Compensation in an amount equal to the
-- Minimum Player Salary applicable to the player for the next Salary Cap Year".
/-- A reasserted Two-Way Qualifying Offer pays less than the next minimum
whenever the Minimum Player Salary rises. -/
theorem reassertedMinimumQo_fallsBelowNewMinimum (oldMinimum newMinimum : Dollars)
    (rising : oldMinimum < newMinimum) :
    measureTerms .allComponents (reassertQo (.baseOnly oldMinimum)) < newMinimum := by
  simpa [reassertQo, measureTerms] using rising

end NbaCba.ArticleXI.QualifyingOffer
