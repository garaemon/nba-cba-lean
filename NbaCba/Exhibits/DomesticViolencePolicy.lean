import NbaCba.Core

/-!
# Joint NBA/NBPA Policy on Domestic Violence, Sexual Assault, and Child Abuse (Exhibit F)

Formalizes the numeric and procedural parts of Exhibit F and its links to
the rest of the CBA:

- the Policy Committee and the fallback selection timeline;
- non-compliance fines and suspensions;
- paid administrative leave and its credit toward a suspension;
- the forum for challenges, compared with Art. XXXI §14;
- the cost sharing, compared with Art. IV §6 and Art. I §1(i);
- termination under UPC ¶8, compared with Art. XXXIII.

Findings are recorded in `docs/findings/exhibits.md`.
-/

namespace NbaCba.Exhibits.DomesticViolencePolicy

open NbaCba

/-! ## Policy Committee -/

/-- The membership of the Policy Committee. -/
-- Exhibit F, "Policy Committee": "two representatives from the NBA and two
-- representatives from the NBPA ... as well as three independent experts"
structure CommitteeMembership where
  nbaRepresentatives : Nat
  nbpaRepresentatives : Nat
  expertRepresentatives : Nat
  deriving DecidableEq, Repr

/-- The membership that Exhibit F fixes. -/
def policyCommittee : CommitteeMembership := ⟨2, 2, 3⟩

/-- Returns the number of votes in a majority of the full Committee. -/
-- Exhibit F: "All decisions of the Policy Committee shall be made by a
-- majority vote"
def computeMajority (membership : CommitteeMembership) : Nat :=
  (membership.nbaRepresentatives + membership.nbpaRepresentatives
    + membership.expertRepresentatives) / 2 + 1

/-- A majority is four of seven: one Party's two representatives cannot
decide alone, but one Party's representatives with the three experts can. -/
theorem majority_needsMoreThanOneParty :
    computeMajority policyCommittee = 4 ∧
    policyCommittee.nbaRepresentatives + policyCommittee.expertRepresentatives
      ≥ computeMajority policyCommittee ∧
    policyCommittee.nbaRepresentatives < computeMajority policyCommittee := by
  decide

/-- The deadlines, in days, of the Expert Representative fallback. -/
-- Exhibit F: "within 60 days of the issuance of this Policy ... Within five
-- days ... exchange lists ... Within five days ... jointly select ... within
-- an additional three-day period ... alternatively striking names"
structure SelectionTimeline where
  agreementWindow : Nat
  listExchange : Nat
  jointSelection : Nat
  striking : Nat
  deriving DecidableEq, Repr

/-- The initial selection timeline of Exhibit F. -/
def initialSelection : SelectionTimeline := ⟨60, 5, 5, 3⟩

/-- Returns the last day on which the fallback can end. -/
def computeLatestAppointmentDay (timeline : SelectionTimeline) : Nat :=
  timeline.agreementWindow + timeline.listExchange + timeline.jointSelection
    + timeline.striking

/-- The striking procedure ends at most 73 days after the Policy issues. -/
theorem initialSelection_endsByDay73 :
    computeLatestAppointmentDay initialSelection = 73 := by
  decide

/-! ## Non-compliance with a Treatment and Accountability Plan -/

/-- One step of the Exhibit F response to ordinary non-compliance. -/
inductive NonComplianceStep where
  /-- The first instance: a warning. -/
  | warning
  /-- Continued for three days after the warning, or a later instance. -/
  | dailyFine (daysOfNonCompliance : Nat)
  deriving DecidableEq, Repr

/-- The per-day fine for non-compliance. -/
-- Exhibit F: "the NBA shall fine the player in the amount of $10,000 for each
-- day that he fails to comply"
def dailyNonComplianceFine : Dollars := 10000

/-- Returns the fine for a step of ordinary non-compliance. -/
def computeNonComplianceFine : NonComplianceStep → Dollars
  | .warning => 0
  | .dailyFine days => ⟨dailyNonComplianceFine.amount * days⟩

/-- Returns the shortest suspension, in games, for an instance of substantial
non-compliance, given the length of the preceding suspension. -/
-- Exhibit F: "a one-game suspension for the first instance ... at least one
-- game longer than his immediately-preceding suspension for each additional
-- instance"
def computeMinimumSuspensionGames : Option Nat → Nat
  | none => 1
  | some precedingGames => precedingGames + 1

/-- Returns the shortest suspension for the instance after `priorInstances`
earlier ones, when every earlier suspension was the shortest allowed. -/
def computeMinimumGamesAfter : Nat → Nat
  | 0 => computeMinimumSuspensionGames none
  | priorInstances + 1 =>
    computeMinimumSuspensionGames (some (computeMinimumGamesAfter priorInstances))

/-- The instance after k earlier ones draws at least k + 1 games. -/
theorem minimumGames_growByOne (priorInstances : Nat) :
    computeMinimumGamesAfter priorInstances = priorInstances + 1 := by
  induction priorInstances with
  | zero => rfl
  | succ count ih => simp [computeMinimumGamesAfter, computeMinimumSuspensionGames, ih]

/-! ## Administrative leave -/

/-- Returns the suspension games left to serve after credit for paid leave. -/
-- Exhibit F: "any period of time the player spent on paid administrative leave
-- will be credited toward the suspension provided that the player remits to
-- the League the applicable portion of salary"
def computeGamesLeftToServe (suspensionGames leaveGames : Nat) (remitsSalary : Bool) : Nat :=
  if remitsSalary then suspensionGames - leaveGames else suspensionGames

/-! ## The forum for a challenge -/

/-- The forum that hears a challenge to Commissioner discipline. -/
inductive Forum where
  | grievanceArbitrator
  | noArbitralReview
  deriving DecidableEq, Repr

/-- Returns the forum under Exhibit F. -/
-- Exhibit F, "Discipline": "Challenges to any disciplinary action shall be
-- made through the Grievance Arbitration process of the CBA."
def routeUnderExhibitF (_financialImpact : Dollars) : Forum := .grievanceArbitrator

/-- Returns the forum under Art. XXXI §14 for Commissioner discipline of
conduct off the playing court. -/
-- Art. XXXI §14: "may be heard and resolved by the Grievance Arbitrator only
-- if it results in a financial impact on the player of more than $50,000"
def routeUnderSection14 (financialImpact : Dollars) : Forum :=
  if (50000 : Dollars) < financialImpact then .grievanceArbitrator else .noArbitralReview

/-- Five days of the Policy's own non-compliance fine ($50,000) get a
Grievance under Exhibit F and no hearing under Art. XXXI §14. -/
theorem fiveDayFine_splitsTheForums :
    routeUnderExhibitF (computeNonComplianceFine (.dailyFine 5)) = .grievanceArbitrator ∧
    routeUnderSection14 (computeNonComplianceFine (.dailyFine 5)) = .noArbitralReview := by
  decide

/-- The texts agree for every penalty above $50,000. -/
theorem forums_agreeAboveThreshold (financialImpact : Dollars)
    (hAbove : (50000 : Dollars) < financialImpact) :
    routeUnderExhibitF financialImpact = routeUnderSection14 financialImpact := by
  simp [routeUnderExhibitF, routeUnderSection14, hAbove]

/-! ## Cost sharing and Art. IV §6 -/

/-- The lettered items of Art. IV §6 ("Additional Player Benefits"), (a)-(p). -/
inductive ArticleIVSection6Item where
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p
  deriving DecidableEq, Repr

/-- A program whose NBPA share of costs the NBA pays as Player Benefits. -/
inductive JointProgram where
  /-- Art. XXXIII; Art. IV §6(g). -/
  | antiDrugProgram
  /-- Art. XXII §11; Art. IV §6(l)(1). -/
  | fitnessToPlayPanels
  /-- Exhibit F, "Costs". -/
  | domesticViolencePolicy
  deriving DecidableEq, Repr

/-- Returns the Art. IV §6 item that lists the program's cost, if any. -/
-- Art. IV §6(a)-(p), checked against the PDF; Exhibit F cites only
-- "Article IV, Section 6" with no item.
def findSection6Item : JointProgram → Option ArticleIVSection6Item
  | .antiDrugProgram => some .g
  | .fitnessToPlayPanels => some .l
  | .domesticViolencePolicy => none

/-- Holds when the cost is a "Benefit": an amount for "the specific benefits
set forth in Article IV". -/
-- Art. I §1(i)
def isCountedAsBenefits (program : JointProgram) : Bool :=
  (findSection6Item program).isSome

/-- Holds when the citing text says the NBPA share is "included in Player
Benefits under Article IV, Section 6". -/
-- Exhibit F, "Costs"; Art. XXII §11-§13; Art. XXXIII §2(f)
def isDeclaredPlayerBenefits : JointProgram → Bool
  | _ => true

/-- Exhibit F declares its NBPA share to be Player Benefits, but no item of
Art. IV §6 lists it, so Art. I §1(i) does not count it. -/
theorem dvPolicyCost_isDeclaredButNotListed :
    isDeclaredPlayerBenefits .domesticViolencePolicy = true ∧
    isCountedAsBenefits .domesticViolencePolicy = false ∧
    isCountedAsBenefits .antiDrugProgram = true := by
  decide

/-! ## Termination under UPC ¶8 -/

/-- The two sources whose "express provisions" UPC ¶8 names. -/
-- UPC ¶8: "this Contract may be terminated in accordance with the express
-- provisions of (i) Article XXXIII ... or (ii) the Joint NBA/NBPA Policy"
inductive Paragraph8Source where
  | antiDrugProgram
  | domesticViolencePolicy
  deriving DecidableEq, Repr

/-- The consequences that a source states for its most severe penalty. -/
structure SeverePenalty where
  dismissesAndDisqualifies : Bool
  voidsPlayerContract : Bool
  deriving DecidableEq, Repr

/-- Returns the most severe penalty that the source states. -/
-- Art. XXXIII §12(a): "dismissed and disqualified ... and such player's
-- Player Contract shall be rendered null and void"; Exhibit F, "Discipline":
-- "fine, suspend, or dismiss and disqualify from any further association with
-- the NBA and its teams" (no word on the Player Contract).
def selectSeverePenalty : Paragraph8Source → SeverePenalty
  | .antiDrugProgram => ⟨true, true⟩
  | .domesticViolencePolicy => ⟨true, false⟩

/-- Holds when ¶8's pay cutoff applies: the source expressly ends the Contract. -/
-- UPC ¶8: "in the event of such termination, all obligations of the Team,
-- including obligations to pay Compensation, shall cease"
def triggersParagraph8Cutoff (source : Paragraph8Source) : Bool :=
  (selectSeverePenalty source).voidsPlayerContract

/-- Both sources dismiss and disqualify, but only Art. XXXIII expressly ends
the Contract, so the ¶8 pay cutoff has no Exhibit F provision to attach to. -/
theorem dvDismissal_lacksExpressTermination :
    (selectSeverePenalty .domesticViolencePolicy).dismissesAndDisqualifies = true ∧
    triggersParagraph8Cutoff .domesticViolencePolicy = false ∧
    triggersParagraph8Cutoff .antiDrugProgram = true := by
  decide

end NbaCba.Exhibits.DomesticViolencePolicy
