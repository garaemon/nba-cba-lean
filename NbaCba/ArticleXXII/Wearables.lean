import NbaCba.Core

/-!
# Wearables

Formalizes Art. XXII §13: which Wearables a Team may ask a player to use
(§13(e)-(g)), the ban on game use (§13(f), §13(i)), the Wearables Committee
(§13(b)), and the fine for misuse of data (§13(h)).
-/

namespace NbaCba.ArticleXXII.Wearables

open NbaCba

-- Art. XXII §13(e)-(f)
/-- The approval status of one wearable device. -/
inductive DeviceStatus where
  /-- Named in the §13(f) list, and not rejected by the Committee. -/
  | listedInSection13f
  /-- Named in the §13(f) list, then reviewed and not approved by the Committee. -/
  | listedButRejected
  /-- Not named in §13(f); the Committee approved the device and the Team's cybersecurity standards. -/
  | committeeApproved
  | neverApproved
  deriving DecidableEq, Repr

-- Art. XXII §13(f), §13(i)
/-- Where a player would wear the device. -/
inductive UseSetting where
  | game
  | practiceOrOtherNonGame
  deriving DecidableEq, Repr

-- Art. XXII §13(f)
/-- Returns whether a device is one of the "Approved Wearables": the closed §13(f) list. -/
def isApprovedWearable : DeviceStatus → Bool
  | .listedInSection13f => true
  | _ => false

-- Art. XXII §13(e), §13(g)
/-- Returns whether §13(e) and §13(g) let a Team ask a player to wear the device. -/
def mayTeamRequest (status : DeviceStatus) (setting : UseSetting)
    (writtenExplanationGiven : Bool) : Bool :=
  let deviceAllowed :=
    match status with
    | .listedInSection13f | .committeeApproved => true
    | .listedButRejected | .neverApproved => false
  -- §13(g) asks for the written explanation only before a request for a Committee-approved device.
  let explanationOk :=
    match status with
    | .committeeApproved => writtenExplanationGiven
    | _ => true
  deviceAllowed && setting == .practiceOrOtherNonGame && explanationOk

-- Art. XXII §13(f)
/-- Returns whether the third sentence of §13(f) prohibits use of the device. -/
def isUseProhibitedBySection13f (status : DeviceStatus) (setting : UseSetting) : Bool :=
  setting == .game || !isApprovedWearable status

/--
Finding WEAR-1: §13(e) and §13(g) let a Team ask a player to wear a device that
the Committee approved after signing, but §13(f) prohibits use of any wearable
outside the closed "Approved Wearables" list.
-/
-- Art. XXII §13(e)-(g)
theorem committeeApprovedDevice_permittedAndProhibited :
    mayTeamRequest .committeeApproved .practiceOrOtherNonGame true = true
    ∧ isUseProhibitedBySection13f .committeeApproved .practiceOrOtherNonGame = true := by
  decide

/--
Under the same Committee-approval reading of lowercase "approved" in §13(g),
a listed device needs no written explanation before the request.
-/
-- Art. XXII §13(f)-(g)
theorem listedDevice_needsNoExplanation :
    mayTeamRequest .listedInSection13f .practiceOrOtherNonGame false = true := by
  decide

/-- No setting lets a Team ask for game use of any device. -/
-- Art. XXII §13(f), §13(i)
theorem noGameRequest (status : DeviceStatus) (explanation : Bool) :
    mayTeamRequest status .game explanation = false := by
  cases status <;> cases explanation <;> decide

/-! ## §13(b): the Wearables Committee -/

-- Art. XXII §13(b)
/-- A vote of the six-member Committee: how many of each side's three members approve. -/
structure CommitteeVote where
  nbaApprovals : Nat
  playersAssociationApprovals : Nat
  nbaAtMostThree : nbaApprovals ≤ 3 := by decide
  playersAssociationAtMostThree : playersAssociationApprovals ≤ 3 := by decide

-- Art. XXII §13(b)-(c)
/-- Candidate decision rules; §13 states none. -/
inductive ApprovalRule where
  | majorityOfMembers
  | majorityOfEachSide
  | unanimity
  deriving DecidableEq, Repr

-- Art. XXII §13(c)
/-- Returns whether the Committee approves a device under the given rule. -/
def isDeviceApproved (rule : ApprovalRule) (vote : CommitteeVote) : Bool :=
  match rule with
  | .majorityOfMembers => decide (4 ≤ vote.nbaApprovals + vote.playersAssociationApprovals)
  | .majorityOfEachSide => decide (2 ≤ vote.nbaApprovals) && decide (2 ≤ vote.playersAssociationApprovals)
  | .unanimity => vote.nbaApprovals == 3 && vote.playersAssociationApprovals == 3

/--
Finding WEAR-2: with all three NBA members and one NBPA member in favor, the
outcome depends on a voting rule that §13 does not state.
-/
-- Art. XXII §13(b)-(c)
theorem committeeOutcome_dependsOnRule :
    isDeviceApproved .majorityOfMembers ⟨3, 1, by decide, by decide⟩ = true
    ∧ isDeviceApproved .majorityOfEachSide ⟨3, 1, by decide, by decide⟩ = false := by
  decide

-- Art. XXII §13(h)
/-- The largest fine the Grievance Arbitrator may impose for misuse of Wearable data. -/
def maxWearableDataFine : Dollars := 250_000

-- Art. XXII §13(h)
/-- Returns whether a proposed fine is within the Grievance Arbitrator's authority. -/
def isAuthorizedWearableDataFine (fine : Dollars) : Bool := decide (fine ≤ maxWearableDataFine)

end NbaCba.ArticleXXII.Wearables
