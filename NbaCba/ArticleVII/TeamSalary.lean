import NbaCba.Core

/-!
# Determination of Team Salary

Formalizes parts of Art. VII §4: Free Agent Amounts (§4(d)), disclosed
agreements (§4(a)(1)(iv)), unsigned First Round Picks (§4(e)), incomplete
roster charges (§4(f)), and renunciation (§4(g)). It also models the
Restricted Free Agent terms of Apron Team Salary (§2(e)(1)), because that
definition adjusts the §4 components.

Dates are day numbers on one running count, so only their order matters.
-/

namespace NbaCba.ArticleVII.TeamSalary

open NbaCba

/-! ## §4(d): Free Agent Amounts -/

/-- The §4(d)(1)-(3) category of a Veteran Free Agent, after any §4(d)(2) renunciation. -/
-- Art. VII §4(d)(1)-(3)
inductive FreeAgentCategory where
  | qualifying
  /-- A Qualifying Veteran Free Agent following the second Option Year of a Rookie Scale Contract. -/
  | qualifyingAfterRookieScale
  | earlyQualifying
  | nonQualifying
  deriving DecidableEq, Repr

/-- The league amounts that bound a Free Agent Amount, as they apply to one player. -/
-- Art. VII §4(d)(4)-(5)
structure FreeAgentBounds where
  estimatedAveragePlayerSalary : Dollars
  /-- The "Minimum Player Salary applicable to such player" that §4(d)(4) compares against. -/
  minimumPlayerSalaryThreshold : Dollars
  /-- The non-reimbursed portion of the then-current Minimum Annual Salary. -/
  minimumNonReimbursedPortion : Dollars
  maximumPlayerSalary : Dollars

/-- Returns the §4(d)(1)-(3) percentage of prior Salary for a category. -/
-- Art. VII §4(d)(1)-(3)
def selectFreeAgentPercent (category : FreeAgentCategory) (atLeastAverage : Bool) : Nat :=
  match category with
  | .qualifying => if atLeastAverage then 150 else 190
  | .qualifyingAfterRookieScale => if atLeastAverage then 250 else 300
  | .earlyQualifying => 130
  | .nonQualifying => 120

/-- Returns the Free Agent Amount under §4(d)(1)-(5), rounding the percentage down. -/
-- Art. VII §4(d)(1)-(5)
def computeFreeAgentAmount (category : FreeAgentCategory) (priorSalary : Dollars)
    (bounds : FreeAgentBounds) : Dollars :=
  if priorSalary.amount ≤ bounds.minimumPlayerSalaryThreshold.amount then
    bounds.minimumNonReimbursedPortion
  else
    let atLeastAverage :=
      decide (bounds.estimatedAveragePlayerSalary.amount ≤ priorSalary.amount)
    let raw := priorSalary.amount * selectFreeAgentPercent category atLeastAverage / 100
    ⟨Nat.max bounds.minimumNonReimbursedPortion.amount
      (Nat.min bounds.maximumPlayerSalary.amount raw)⟩

/-- Bounds that read "Minimum Player Salary" in §4(d)(4) as the prior Season's minimum. -/
def boundsWithPriorMinimum : FreeAgentBounds :=
  ⟨⟨10_000_000⟩, ⟨1_900_000⟩, ⟨2_100_000⟩, ⟨50_000_000⟩⟩

/-- Bounds that read "Minimum Player Salary" in §4(d)(4) as the then-current minimum. -/
def boundsWithCurrentMinimum : FreeAgentBounds :=
  ⟨⟨10_000_000⟩, ⟨2_100_000⟩, ⟨2_100_000⟩, ⟨50_000_000⟩⟩

/--
Finding TS-1: a Qualifying Veteran Free Agent paid $2.0 million, above last
Season's $1.9 million minimum but below this Season's $2.1 million minimum,
gets $3.8 million under one reading of §4(d)(4) and $2.1 million under the other.
-/
theorem minimumThresholdTimingChangesFreeAgentAmount :
    computeFreeAgentAmount .qualifying ⟨2_000_000⟩ boundsWithPriorMinimum = ⟨3_800_000⟩ ∧
    computeFreeAgentAmount .qualifying ⟨2_000_000⟩ boundsWithCurrentMinimum
      = ⟨2_100_000⟩ := by
  decide

/-- What a player was paid in the Season before the Free Agent Amount is computed. -/
-- Art. VII §4(d)(8)
inductive PriorSeasonRecord where
  | underContract (regularSalary signingBonusAllocation incentivesEarned : Dollars)
  /-- The player stayed an unsigned Veteran Free Agent for the whole prior Season. -/
  | unsigned

/-- Returns "prior Salary" as §4(d)(8) literally defines it; no Contract means no Salary. -/
-- Art. VII §4(d)(8)
def computePriorSalary (record : PriorSeasonRecord) : Dollars :=
  match record with
  | .underContract regular bonus incentives => regular + bonus + incentives
  | .unsigned => ⟨0⟩

/--
Finding TS-2: a $30 million Qualifying Veteran Free Agent's hold is $45 million.
If he stays unsigned for a Season and is not renounced, the literal §4(d)(8)
gives a prior Salary of zero, so §4(d)(4) drops the hold to the minimum.
-/
theorem unsignedSeasonCollapsesFreeAgentAmount :
    computeFreeAgentAmount .qualifying
        (computePriorSalary (.underContract ⟨30_000_000⟩ ⟨0⟩ ⟨0⟩)) boundsWithCurrentMinimum
      = ⟨45_000_000⟩ ∧
    computeFreeAgentAmount .qualifying (computePriorSalary .unsigned) boundsWithCurrentMinimum
      = ⟨2_100_000⟩ := by
  decide

/-- Every prior Salary falls on exactly one side of the Estimated Average Player Salary test. -/
-- Art. VII §4(d)(1)
theorem averageTestIsAPartition (priorSalary average : Nat) :
    (average ≤ priorSalary) ≠ (priorSalary < average) := by
  by_cases h : average ≤ priorSalary
  · have : ¬ priorSalary < average := by omega
    simp [h, this]
  · have : priorSalary < average := by omega
    simp [h, this]

/-! ## §4(a)(1)(iv): disclosed agreements -/

/--
Returns the amount §4(a)(1)(iv) includes for an agreed but unsigned Contract,
reading "except to the extent that any such Salary is less than a player's
Free Agent Amount" as excluding such a Salary.
-/
-- Art. VII §4(a)(1)(iv)
def computeAgreedSalaryInclusion (agreedSalary freeAgentAmount : Dollars) : Dollars :=
  if agreedSalary.amount < freeAgentAmount.amount then ⟨0⟩ else agreedSalary

/--
Returns the Prior Team's charge for a Veteran Free Agent who agreed to re-sign
but has not signed: §4(d) keeps the Free Agent Amount until he "re-signs", and
§4(a)(1)(iv) adds the agreed Salary.
-/
-- Art. VII §4(a)(1)(iv), §4(a)(2)(i), §4(d)
def computePriorTeamChargeForAgreedReSigning (agreedSalary freeAgentAmount : Dollars) :
    Dollars :=
  freeAgentAmount + computeAgreedSalaryInclusion agreedSalary freeAgentAmount

/-- Finding TS-3: a $20 million agreed re-signing over a $15 million hold counts $35 million. -/
theorem agreedReSigningIsCountedTwice :
    computePriorTeamChargeForAgreedReSigning ⟨20_000_000⟩ ⟨15_000_000⟩ = ⟨35_000_000⟩ := by
  decide

/--
Finding TS-3: a new Team that agrees to pay $5 million to a player whose Prior
Team hold is $10 million includes nothing under the same clause.
-/
theorem cheapAgreementWithNewTeamIsExcluded :
    computeAgreedSalaryInclusion ⟨5_000_000⟩ ⟨10_000_000⟩ = ⟨0⟩ := by
  decide

/-! ## §2(e)(1) and §4(a)(2)(ii): Restricted Free Agents in Apron Team Salary -/

/-- The amounts a Prior Team may carry for one Restricted Free Agent. -/
-- Art. VII §4(a)(2)(ii); §2(e)(1)(v)
structure RestrictedFreeAgentHolds where
  freeAgentAmount : Dollars
  qualifyingOfferSalary : Dollars
  qualifyingOfferUnlikelyBonuses : Dollars
  firstRefusalSalary : Dollars
  firstRefusalUnlikelyBonuses : Dollars

/-- Returns the §4(a)(2)(ii) Team Salary charge: the greatest of the three amounts. -/
-- Art. VII §4(a)(2)(ii)
def computeRestrictedTeamSalaryCharge (holds : RestrictedFreeAgentHolds) : Dollars :=
  ⟨Nat.max holds.freeAgentAmount.amount
    (Nat.max holds.qualifyingOfferSalary.amount holds.firstRefusalSalary.amount)⟩

/-- Which amount §2(e)(1)(iv) subtracts as "Free Agent Amounts as described in Section 4(a)(2)". -/
-- Art. VII §2(e)(1)(iv)
inductive ApronSubtractionReading where
  /-- The defined term of §4(d): the Free Agent Amount itself. -/
  | definedFreeAgentAmount
  /-- Whatever amount §4(a)(2) actually included for the player. -/
  | includedCharge

/-- Returns the Apron Team Salary contribution of one Restricted Free Agent. -/
-- Art. VII §2(e)(1)(iv)-(v)
def computeRestrictedApronCharge (reading : ApronSubtractionReading)
    (holds : RestrictedFreeAgentHolds) : Nat :=
  let teamSalaryCharge := (computeRestrictedTeamSalaryCharge holds).amount
  let subtracted :=
    match reading with
    | .definedFreeAgentAmount => holds.freeAgentAmount.amount
    | .includedCharge => teamSalaryCharge
  let added := Nat.max
    (holds.qualifyingOfferSalary.amount + holds.qualifyingOfferUnlikelyBonuses.amount)
    (holds.firstRefusalSalary.amount + holds.firstRefusalUnlikelyBonuses.amount)
  teamSalaryCharge - subtracted + added

/-- A Restricted Free Agent with a $5 million hold and an $8 million Qualifying Offer. -/
def restrictedWithLargeQualifyingOffer : RestrictedFreeAgentHolds :=
  ⟨⟨5_000_000⟩, ⟨8_000_000⟩, ⟨0⟩, ⟨0⟩, ⟨0⟩⟩

/-- Finding TS-4: the defined-term reading counts the $8 million offer as $11 million. -/
theorem apronCountsQualifyingOfferTwiceUnderDefinedTermReading :
    computeRestrictedApronCharge .definedFreeAgentAmount restrictedWithLargeQualifyingOffer
      = 11_000_000 ∧
    computeRestrictedApronCharge .includedCharge restrictedWithLargeQualifyingOffer
      = 8_000_000 := by
  decide

/-! ## §4(e)(2): First Round Picks under non-NBA contracts -/

/-- The dates §4(e)(2) uses for a First Round Pick who signs with a non-NBA team. -/
-- Art. VII §4(e)(2)
structure NonNbaContractDates where
  signingDay : Nat
  regularSeasonStartDay : Nat
  nonNbaContractEndDay : Nat
  followingJulyFirstDay : Nat

/-- Returns the day the Rookie Scale Cap Hold Amount leaves Team Salary: the later date. -/
-- Art. VII §4(e)(2), first sentence
def computeExclusionStartDay (dates : NonNbaContractDates) : Nat :=
  Nat.max dates.signingDay dates.regularSeasonStartDay

/-- Returns the day the Rookie Scale Cap Hold Amount returns to Team Salary: the earlier date. -/
-- Art. VII §4(e)(2), first sentence
def computeReinclusionDay (dates : NonNbaContractDates) : Nat :=
  Nat.min dates.followingJulyFirstDay dates.nonNbaContractEndDay

/-- A non-NBA contract signed on day 30 that ends on day 75, before the Regular Season starts on day 115. -/
def shortPreseasonContract : NonNbaContractDates := ⟨30, 115, 75, 365⟩

/-- Finding TS-5: the hold returns (day 75) before it is ever excluded (day 115). -/
theorem capHoldReturnsBeforeItIsExcluded :
    computeReinclusionDay shortPreseasonContract
      < computeExclusionStartDay shortPreseasonContract := by
  decide

/-! ## §4(f): incomplete roster charges -/

/-- Returns the §4(f)(1) charge for a Team with `countedPlayers` players under §4(f)(2). -/
-- Art. VII §4(f)(1) STEPS 1-2
def computeIncompleteRosterCharge (countedPlayers : Nat) (zeroYearMinimum : Dollars) :
    Dollars :=
  ⟨(12 - countedPlayers) * zeroYearMinimum.amount⟩

/-- The charge is defined for every roster size and vanishes exactly at twelve or more players. -/
-- Art. VII §4(f)(1)
theorem incompleteRosterChargeIsZeroIffTwelveOrMore (countedPlayers minimum : Nat)
    (minimumPositive : 0 < minimum) :
    (computeIncompleteRosterCharge countedPlayers ⟨minimum⟩).amount = 0
      ↔ 12 ≤ countedPlayers := by
  unfold computeIncompleteRosterCharge
  simp only [Nat.mul_eq_zero]
  omega

/-! ## §4(g): renunciation -/

/-- The provision under which a Team renounced a player. -/
-- Art. VII §4(g)(1); Art. X §4(g)
inductive RenunciationProvision where
  | articleVIISection4g
  | articleVIISection6g
  | articleXSection4g
  deriving DecidableEq, Repr

/-- Holds when §4(g)(1) literally allows rescinding a renunciation made to create Room for an Offer Sheet. -/
-- Art. VII §4(g)(1), third sentence: "pursuant to this Section 6(g) (or ... Article X, Section 4(g))"
def isRescissionProvisionLiteral (provision : RenunciationProvision) : Bool :=
  provision == .articleVIISection6g || provision == .articleXSection4g

/-- Finding TS-6: a Veteran Free Agent renounced under §4(g) itself does not meet the cross-reference. -/
theorem section4gRenunciationIsNotRescindableLiterally :
    isRescissionProvisionLiteral .articleVIISection4g = false := by
  decide

/-- The two §4(g)(1) bars on rescission cover a Team at, below, or above the Cap at renunciation. -/
-- Art. VII §4(g)(1), proviso (i)-(ii)
def isRescissionBarred (cap salaryAtRenunciation salaryAfterUnrenouncing : Nat) : Bool :=
  if salaryAtRenunciation ≤ cap then
    decide (cap < salaryAfterUnrenouncing)
  else
    decide (salaryAtRenunciation - cap < salaryAfterUnrenouncing - cap)

/-- Unrenouncing that keeps Team Salary at the level it had at renunciation is never barred. -/
-- Art. VII §4(g)(1), proviso (i)-(ii)
theorem rescissionAtSameLevelIsNotBarred (cap salary : Nat) :
    isRescissionBarred cap salary salary = false := by
  unfold isRescissionBarred
  split <;> simp <;> omega

end NbaCba.ArticleVII.TeamSalary
