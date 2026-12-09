import NbaCba.Core

/-!
# Circumvention

Formalizes the decidable parts of Art. XIII:

- §2(c): the passive investment safe harbor and its 12.5% ceiling.
- §3: the maximum fines and the remedies for violations of §1 and §2.
- §5: when the NBA may challenge a transaction with a retired player, and
  the outcome of a successful challenge.
- §6: the caps on charitable contributions.

See finding INT-3 in `docs/findings/options-and-integrity.md`.
-/

namespace NbaCba.ArticleXIII.Circumvention

open NbaCba

/-! ## §2(c): passive investments -/

/-- The facts that §2(c) tests for a common passive investment of a Team Affiliate and a player. -/
-- Art. XIII §2(c)
structure CommonInvestment where
  teamAffiliateInterest : Ratio
  playerInterest : Ratio
  /-- Neither investor holds a management, governance, voting, executive, or operational role. -/
  bothPassive : Bool
  madeInCoordination : Bool
  opportunityFurnishedByTheOther : Bool

/-- 12.5%, the largest interest §2(c)(i) allows either investor to hold. -/
def passiveInterestCeiling : Ratio := Ratio.perMille 125

/-- Holds when §2(c) keeps a common investment from violating §2(a) or §2(b). -/
-- Art. XIII §2(c)(i)-(iii)
def isSafeHarborInvestment (investment : CommonInvestment) : Prop :=
  investment.bothPassive = true ∧
  investment.teamAffiliateInterest ≤ passiveInterestCeiling ∧
  investment.playerInterest ≤ passiveInterestCeiling ∧
  investment.madeInCoordination = false ∧
  investment.opportunityFurnishedByTheOther = false

instance (investment : CommonInvestment) : Decidable (isSafeHarborInvestment investment) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _))

/-- An interest of exactly 12.5% stays inside the safe harbor; "more than" excludes the boundary. -/
theorem exactCeilingInterestIsSafe :
    isSafeHarborInvestment ⟨Ratio.perMille 125, Ratio.percent 5, true, false, false⟩ := by
  decide

/-! ## §3: penalties -/

/-- The violations §3 penalizes, with the facts that set the maximum Team fine. -/
-- Art. XIII §3(a), §3(b), §3(d)
inductive Violation where
  /-- A §1 violation; the count includes this violation. -/
  | generalProhibition (violationCountOfTeam : Nat)
  | unauthorizedAgreement
  /-- A §2 violation fined by the Commissioner without the System Arbitrator. -/
  | unauthorizedAgreementFinedByCommissioner
  deriving DecidableEq, Repr

/-- Returns the maximum fine on a Team for a violation. -/
-- Art. XIII §3(a)(i)-(ii), §3(b)(i), §3(d)
def computeMaximumTeamFine : Violation → Dollars
  | .generalProhibition count => if count ≤ 1 then ⟨4_500_000⟩ else ⟨5_500_000⟩
  | .unauthorizedAgreement => ⟨7_500_000⟩
  | .unauthorizedAgreementFinedByCommissioner => ⟨1_000_000⟩

/-- The maximum fine on a player when both the player and the Team violated §2. -/
-- Art. XIII §3(b)(iii)(B)
def maximumPlayerFine : Dollars := ⟨350_000⟩

/-- Where a fine goes: half to the NBA and half to the NBPA-Selected Charitable Organization. -/
-- Art. XIII §3(a)(i)-(ii), §3(b)(i), §3(b)(iii)(B), §3(d); Art. VI §6(a)
structure FineSplit where
  toNba : Dollars
  toCharity : Dollars
  deriving DecidableEq, Repr

/-- Returns the 50/50 split of a fine; an odd-dollar fine leaves its last dollar with neither. -/
def splitFine (fine : Dollars) : FineSplit := ⟨⟨fine.amount / 2⟩, ⟨fine.amount / 2⟩⟩

/-- Every maximum fine of §3 splits evenly. -/
theorem maximumFinesSplitEvenly :
    [computeMaximumTeamFine (.generalProhibition 1), computeMaximumTeamFine (.generalProhibition 2),
      computeMaximumTeamFine .unauthorizedAgreement,
      computeMaximumTeamFine .unauthorizedAgreementFinedByCommissioner,
      maximumPlayerFine].all (fun fine => fine.amount % 2 == 0) = true := by
  decide

/--
The two readings of the "unless the player establishes [...] that he was
unaware of the violation" clause at the end of §3(b)(v).
-/
inductive UnawarenessScope where
  /-- The clause limits only the disgorgement that directly precedes it. -/
  | disgorgementOnly
  /-- The clause limits the whole of §3(b)(v): voiding and disgorgement. -/
  | voidingAndDisgorgement
  deriving DecidableEq, Repr

/-- The remedies of §3(b) that can reach a Player Contract or what a player received. -/
-- Art. XIII §3(b)(iii)(A), §3(b)(v)
structure PlayerRemedies where
  mayVoidPlayerContract : Bool
  mayOrderDisgorgement : Bool
  deriving DecidableEq, Repr

/-- The findings that decide which §3(b) remedies reach a player. -/
-- Art. XIII §3(b)
structure SectionTwoFinding where
  teamViolated : Bool
  playerViolated : Bool
  /-- The Player Contract is itself an agreement found to have violated §2. -/
  playerContractViolated : Bool
  playerProvedUnaware : Bool
  deriving DecidableEq, Repr

/-- Returns the remedies of §3(b)(iii)(A) and §3(b)(v) under a reading of the unawareness clause. -/
-- Art. XIII §3(b)(iii)(A), §3(b)(v)
def computePlayerRemedies (scope : UnawarenessScope) (finding : SectionTwoFinding) :
    PlayerRemedies :=
  let voidUnderThree := finding.teamViolated && finding.playerViolated
  let voidUnderFive := finding.playerContractViolated &&
    match scope with
    | .disgorgementOnly => true
    | .voidingAndDisgorgement => !finding.playerProvedUnaware
  ⟨voidUnderThree || voidUnderFive,
    finding.playerContractViolated && !finding.playerProvedUnaware⟩

/-- A Team-only §2 violation embodied in a Player Contract, with a player who proves he was unaware. -/
def teamOnlyViolationWithUnawarePlayer : SectionTwoFinding := ⟨true, false, true, true⟩

/--
Finding INT-3: for a Team-only violation and an unaware player, the
narrow reading lets the Commissioner void the Player Contract under §3(b)(v),
which §3(b)(iii)(A) allows only when both sides violated. The broad reading
does not.
-/
theorem unawarePlayerContractVoidabilityDependsOnScope :
    (computePlayerRemedies .disgorgementOnly teamOnlyViolationWithUnawarePlayer).mayVoidPlayerContract
        = true ∧
      (computePlayerRemedies .voidingAndDisgorgement
        teamOnlyViolationWithUnawarePlayer).mayVoidPlayerContract = false := by
  decide

/-! ## §5: transactions with retired players -/

/-- What a retired player receives in a §5 transaction. -/
-- Art. XIII §5(a)(i)
inductive RetiredPlayerBenefit where
  | compensation (amount : Dollars)
  | investmentOrBusinessOpportunity
  deriving DecidableEq, Repr

/-- The facts that §5(a) tests before the NBA may challenge a transaction. -/
-- Art. XIII §5(a)
structure RetiredPlayerTransaction where
  benefit : RetiredPlayerBenefit
  /-- Whole years between the retired player's last play for the Team and the transaction. -/
  yearsSinceLastPlayedForTeam : Nat
  /-- The player's Team compensation was substantially below fair market value. -/
  wasUnderpaidAsPlayer : Bool
  enteredAfterAgreementDate : Bool
  deriving DecidableEq, Repr

/-- Returns whether the benefit crosses the §5(a)(i) threshold. -/
-- Art. XIII §5(a)(i)
def exceedsBenefitThreshold : RetiredPlayerBenefit → Bool
  | .compensation amount => decide (10_000 < amount.amount)
  | .investmentOrBusinessOpportunity => true

/--
Returns whether the NBA may challenge the transaction. A gap of fewer than
five whole years models "within the five-year (5) period preceding".
-/
-- Art. XIII §5(a)
def mayNbaChallenge (transaction : RetiredPlayerTransaction) : Bool :=
  transaction.enteredAfterAgreementDate &&
    decide (transaction.yearsSinceLastPlayedForTeam < 5) &&
    exceedsBenefitThreshold transaction.benefit &&
    transaction.wasUnderpaidAsPlayer

/-- The outcome of a successful §5 challenge. -/
-- Art. XIII §5(b)(ii)
inductive ChallengeOutcome where
  | includedInTeamSalary (amount : Dollars)
  | rescinded
  deriving DecidableEq, Repr

/-- Returns the outcome: the excess counts in Team Salary unless it exceeds the Team's Room. -/
-- Art. XIII §5(b)(ii); Art. I §1(kkk)
def computeChallengeOutcome (excessOverFairValue room : Dollars) : ChallengeOutcome :=
  if excessOverFairValue ≤ room then .includedInTeamSalary excessOverFairValue else .rescinded

/-- Exactly $10,000 of compensation does not cross the "in excess of $10,000" threshold. -/
theorem tenThousandDollarsCannotBeChallenged :
    mayNbaChallenge ⟨.compensation ⟨10_000⟩, 1, true, true⟩ = false ∧
      mayNbaChallenge ⟨.compensation ⟨10_001⟩, 1, true, true⟩ = true := by
  decide

/-! ## §6: charitable contributions -/

/-- A Team donation in respect of a player during one Salary Cap Year. -/
-- Art. XIII §6(a)
structure TeamDonation where
  player : PlayerId
  amount : Dollars
  deriving DecidableEq, Repr

/-- Returns the total of the donations in respect of the player. -/
def sumDonationsForPlayer (donations : List TeamDonation) (player : PlayerId) : Nat :=
  ((donations.filter (·.player == player)).map (·.amount.amount)).foldl (· + ·) 0

/-- Returns the total of all donations. -/
def sumDonations (donations : List TeamDonation) : Nat :=
  (donations.map (·.amount.amount)).foldl (· + ·) 0

/-- Returns whether a Salary Cap Year's Team donations stay within $20,000 per player and $75,000 in total. -/
-- Art. XIII §6(a)
def isWithinTeamDonationCaps (donations : List TeamDonation) : Bool :=
  donations.all (fun donation => sumDonationsForPlayer donations donation.player ≤ 20_000) &&
    decide (sumDonations donations ≤ 75_000)

/-- Returns whether a player's donations to Team-related charities in a Salary Cap Year stay within $20,000. -/
-- Art. XIII §6(b)
def isWithinPlayerDonationCap (donationsToTeamCharities : List Dollars) : Bool :=
  decide ((donationsToTeamCharities.map (·.amount)).foldl (· + ·) 0 ≤ 20_000)

/-- Four players at the $20,000 cap exceed the $75,000 Team total, so the total cap binds. -/
theorem fourPlayersAtCapExceedTeamTotal :
    isWithinTeamDonationCaps
      [⟨⟨1⟩, ⟨20_000⟩⟩, ⟨⟨2⟩, ⟨20_000⟩⟩, ⟨⟨3⟩, ⟨20_000⟩⟩, ⟨⟨4⟩, ⟨20_000⟩⟩] = false ∧
      isWithinTeamDonationCaps
        [⟨⟨1⟩, ⟨20_000⟩⟩, ⟨⟨2⟩, ⟨20_000⟩⟩, ⟨⟨3⟩, ⟨20_000⟩⟩, ⟨⟨4⟩, ⟨15_000⟩⟩] = true := by
  decide

end NbaCba.ArticleXIII.Circumvention
