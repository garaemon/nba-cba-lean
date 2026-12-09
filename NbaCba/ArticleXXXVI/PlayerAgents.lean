import NbaCba.Core

/-!
# Player Agents (Art. XXXVI)

This module models the Team fine for negotiating with an uncertified agent
(§2) and its safe harbor, the approval rule (§1), the agent-list update
cadence (§5), the confirmation default (§6), and the agent fine cap (§7(b)).

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXVI.PlayerAgents

open NbaCba

-- Art. XXXVI §1
/-- Who represented the player in negotiating a Player Contract. -/
inductive Representation where
  | self
  /-- `isAuthorized` records that the player authorized this agent. -/
  | certifiedAgent (isAuthorized : Bool)
  | uncertifiedAgent
  deriving DecidableEq, Repr

-- Art. XXXVI §1
/-- Returns whether the NBA may approve the Player Contract. -/
def mayApproveContract : Representation → Bool
  | .self => true
  | .certifiedAgent isAuthorized => isAuthorized
  | .uncertifiedAgent => false

/-- What the Team knew and did when it negotiated with an uncertified agent. -/
structure TeamConduct where
  knewAgentUncertified : Bool
  madeReasonableInquiryOfNba : Bool
  /-- The agent appeared as the player's authorized agent on the
  then-current list that §5 requires. -/
  agentListedForPlayer : Bool
  deriving DecidableEq, Repr

-- Art. XXXVI §2
/-- The fine for negotiating with an uncertified agent. -/
def uncertifiedAgentFine : Dollars := 50000

-- Art. XXXVI §2
/-- Returns the fine the NBA must impose on the Team. -/
def assessTeamFine (representation : Representation) (conduct : TeamConduct) : Dollars :=
  match representation with
  | .uncertifiedAgent =>
    if conduct.agentListedForPlayer then 0
    else if conduct.knewAgentUncertified || !conduct.madeReasonableInquiryOfNba then
      uncertifiedAgentFine
    else 0
  | _ => 0

/-- The list safe harbor overrides even actual knowledge that the agent is uncertified. -/
theorem listed_agent_is_never_fined (conduct : TeamConduct)
    (listed : conduct.agentListedForPlayer = true) :
    assessTeamFine .uncertifiedAgent conduct = 0 := by
  simp [assessTeamFine, listed]

/-- A certified agent whom the player did not authorize draws no fine, though
§1 bars approval of the contract. -/
theorem unauthorized_certified_agent_blocks_approval_without_fine (conduct : TeamConduct) :
    mayApproveContract (.certifiedAgent false) = false ∧
      assessTeamFine (.certifiedAgent false) conduct = 0 := by
  constructor <;> rfl

-- Art. XXXVI §5
/-- The part of the year that sets how often the agent list is updated. -/
inductive ListPeriod where
  /-- From the day after the NBA Finals to the first day of the next Regular Season. -/
  | finalsToRegularSeason
  | restOfYear
  deriving DecidableEq, Repr

-- Art. XXXVI §5: "once every two (2) weeks" or "once every month".
/-- Returns the longest gap, in days, between two list updates. -/
def maximumDaysBetweenListUpdates : ListPeriod → Nat
  | .finalsToRegularSeason => 14
  | .restOfYear => 31

-- Art. XXXVI §6
/-- The business days the Players Association has to deny that an agent is certified. -/
def confirmationResponseBusinessDays : Nat := 3

-- Art. XXXVI §7(b)
/-- The largest fine the Players Association may impose on an agent. -/
def maximumAgentFine : Dollars := 125000

end NbaCba.ArticleXXXVI.PlayerAgents
