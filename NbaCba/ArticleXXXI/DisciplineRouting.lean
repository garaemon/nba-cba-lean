import NbaCba.Core

/-!
# Routing of player discipline disputes (Art. XXXI §1(b)(ii), §9, §14, §15(c))

This module decides which forum hears a dispute about player discipline:

- the Commissioner appeal of §9(a)(1)-(4), with Player Discipline Arbitrator
  review under §9(a)(5) for in-game conduct involving another player;
- the Grievance Arbitrator under §9(b) ("arbitrary and capricious") or under
  §2-§7 ("just cause", §15(c));
- no arbitral review, when a §14 threshold is not met.

Findings are recorded in `docs/findings/miscellaneous-and-grievances.md`.
-/

namespace NbaCba.ArticleXXXI.DisciplineRouting

open NbaCba

/-! ## Inputs -/

/-- A fine, a suspension, or both, imposed by the Commissioner (or designee). -/
inductive Penalty where
  | fineOnly (fine : Dollars)
  | suspensionOnly (games : Nat)
  | fineAndSuspension (fine : Dollars) (games : Nat)
  deriving DecidableEq, Repr

-- Art. XXXI §9(c)(i)-(ii), §14
/-- A disciplinary action, classified by who imposed it and for what. -/
inductive DisciplineCase where
  /-- A fine or suspension imposed by a Team (§14, first sentence). -/
  | teamImposed (financialImpact : Dollars)
  /-- §9(c)(ii): in-game conduct exclusively between players. -/
  | inGameConductWithPlayer (penalty : Penalty)
  /-- §9(c)(i): other conduct within an arena in connection with a game. -/
  | otherConductOnPlayingCourt (penalty : Penalty)
  /-- §9(a)(ii), §9(b)(ii): action on the integrity of the game. -/
  | integrityAction (financialImpact : Dollars)
  /-- §14, second sentence: Commissioner discipline for other conduct. -/
  | offCourtConduct (financialImpact : Dollars)
  deriving DecidableEq, Repr

/-- The standard the Grievance Arbitrator applies. -/
inductive ReviewStandard where
  /-- §15(c): "whether there has been just cause for the penalty imposed". -/
  | justCause
  /-- §9(b), §15(c): "arbitrary and capricious". -/
  | arbitraryAndCapricious
  deriving DecidableEq, Repr

/-- The forum that hears a discipline dispute. -/
inductive Forum where
  /-- §9(a)(1)-(4), then §9(a)(5) review of the financial impact. -/
  | commissionerAppealWithArbitratorReview
  /-- §9(a)(1)-(4) only. -/
  | commissionerAppeal
  | grievanceArbitrator (standard : ReviewStandard)
  /-- No provision of Art. XXXI gives a hearing. -/
  | noArbitralReview
  deriving DecidableEq, Repr

/-! ## §9(a)(i) and §9(b)(i) -/

/-- The fine threshold of §9(a)(i), §9(a)(ii), §9(b), §9(d), and §14. -/
def commissionerThreshold : Dollars := 50000

/-- The suspension threshold of §9(a)(i) and §9(b)(i), in games. -/
def suspensionThresholdGames : Nat := 12

-- Art. XXXI §9(a)(i): "a fine of $50,000 or less or a suspension of twelve
-- (12) games or fewer (or both such fine and suspension)".
/-- Two readings of §9(a)(i) for a penalty with both a fine and a suspension. -/
inductive CombinedPenaltyReading where
  /-- Literal "or": either component within its threshold suffices. -/
  | eitherWithin
  /-- Both components must be within their thresholds. -/
  | bothWithin
  deriving DecidableEq, Repr

/-- Holds when §9(a)(i) covers the penalty. -/
def isCoveredBy9a (reading : CombinedPenaltyReading) : Penalty → Bool
  | .fineOnly fine => decide (fine ≤ commissionerThreshold)
  | .suspensionOnly games => decide (games ≤ suspensionThresholdGames)
  | .fineAndSuspension fine games =>
    match reading with
    | .eitherWithin =>
      decide (fine ≤ commissionerThreshold) || decide (games ≤ suspensionThresholdGames)
    | .bothWithin =>
      decide (fine ≤ commissionerThreshold) && decide (games ≤ suspensionThresholdGames)

-- Art. XXXI §9(b)(i): "a fine of more than $50,000 and/or a suspension of
-- more than twelve (12) games".
/-- Holds when §9(b)(i) covers the penalty. -/
def isCoveredBy9b : Penalty → Bool
  | .fineOnly fine => decide (commissionerThreshold < fine)
  | .suspensionOnly games => decide (suspensionThresholdGames < games)
  | .fineAndSuspension fine games =>
    decide (commissionerThreshold < fine) || decide (suspensionThresholdGames < games)

/-- Under the literal reading, a $40,000 fine with a 20-game suspension falls
under both §9(a)(i), which bars a Grievance, and §9(b)(i), which requires one. -/
theorem literalReading_overlaps :
    isCoveredBy9a .eitherWithin (.fineAndSuspension 40000 20) = true ∧
    isCoveredBy9b (.fineAndSuspension 40000 20) = true := by
  decide

/-- A non-strict comparison of amounts is the negation of the strict one. -/
theorem decide_dollarsLe_eq_not_lt (left right : Dollars) :
    decide (left ≤ right) = !decide (right < left) := by
  by_cases hLe : left ≤ right
  · have hNotLt : ¬ right < left := by
      rw [Dollars.le_iff_amount] at hLe
      rw [Dollars.lt_iff_amount]
      omega
    simp [hLe, hNotLt]
  · have hLt : right < left := by
      rw [Dollars.le_iff_amount] at hLe
      rw [Dollars.lt_iff_amount]
      omega
    simp [hLe, hLt]

/-- A non-strict comparison of game counts is the negation of the strict one. -/
theorem decide_natLe_eq_not_lt (left right : Nat) :
    decide (left ≤ right) = !decide (right < left) := by
  by_cases hLe : left ≤ right
  · simp [hLe, Nat.not_lt.mpr hLe]
  · simp [hLe, Nat.lt_of_not_le hLe]

/-- Under the "both within" reading, §9(a)(i) and §9(b)(i) partition every
penalty. -/
theorem bothWithinReading_partitions (penalty : Penalty) :
    isCoveredBy9a .bothWithin penalty = !isCoveredBy9b penalty := by
  cases penalty <;>
    simp only [isCoveredBy9a, isCoveredBy9b, decide_dollarsLe_eq_not_lt,
      decide_natLe_eq_not_lt, Bool.not_or]

/-! ## Routing -/

-- Art. XXXI §1(b)(ii), §9(a), §9(b), §14, §15(c)
/-- Returns the forum for a discipline dispute under the given reading. -/
def routeDispute (reading : CombinedPenaltyReading) : DisciplineCase → Forum
  | .teamImposed impact =>
    if (5000 : Dollars) < impact then .grievanceArbitrator .justCause else .noArbitralReview
  | .inGameConductWithPlayer penalty =>
    if isCoveredBy9a reading penalty then .commissionerAppealWithArbitratorReview
    else .grievanceArbitrator .arbitraryAndCapricious
  | .otherConductOnPlayingCourt penalty =>
    if isCoveredBy9a reading penalty then .commissionerAppeal
    else .grievanceArbitrator .arbitraryAndCapricious
  | .integrityAction impact =>
    if impact ≤ commissionerThreshold then .commissionerAppeal
    else .grievanceArbitrator .arbitraryAndCapricious
  | .offCourtConduct impact =>
    if commissionerThreshold < impact then .grievanceArbitrator .justCause
    else .noArbitralReview

/-- The §14 Team threshold is strict: $5,000 gets no hearing, $5,001 does. -/
theorem teamThreshold_isStrict :
    routeDispute .bothWithin (.teamImposed 5000) = .noArbitralReview ∧
    routeDispute .bothWithin (.teamImposed 5001) = .grievanceArbitrator .justCause := by
  decide

/-- A twelve-game suspension stays with the Commissioner whatever salary it
costs, because §9(a)(i) counts games, not financial impact. -/
theorem twelveGames_stayWithCommissioner :
    routeDispute .bothWithin (.otherConductOnPlayingCourt (.suspensionOnly 12))
      = .commissionerAppeal := by
  decide

end NbaCba.ArticleXXXI.DisciplineRouting
