import NbaCba.Core
import NbaCba.ArticleXII.OptionClauses

/-!
# Certifications

Formalizes the decidable parts of Art. XV §1: which transactions need a
sworn certification, who must swear it, and when.

See finding INT-4 in `docs/findings/options-and-integrity.md`.
-/

namespace NbaCba.ArticleXV.Certifications

open NbaCba
open NbaCba.ArticleXII.OptionClauses

/-- The persons who certify under §1. -/
-- Art. XV §1(a)-(c)
inductive Certifier where
  | teamSignatory
  | player
  | playerAgent
  deriving DecidableEq, Repr

/-- Returns whether a newly signed Player Contract needs a §1(a) certification. -/
-- Art. XV §1(a)
def needsSigningCertification (kind : ContractKind) : Bool :=
  kind != .tenDay

/-- Returns who swears a §1(a) certification; the agent swears only if he negotiated the Contract. -/
-- Art. XV §1(a)(i)-(iii)
def listSigningCertifiers (agentNegotiated : Bool) : List Certifier :=
  [.teamSignatory, .player] ++ (if agentNegotiated then [.playerAgent] else [])

/-- Returns whether a new Contract or amendment, signed this many days after an assignment, needs §1(c) certifications. -/
-- Art. XV §1(c); two years modeled as 730 days
def needsPostAssignmentCertification (daysSinceAssignment : Nat) : Bool :=
  decide (daysSinceAssignment ≤ 730)

/-- The days after execution within which §1(c) certifications are due. -/
-- Art. XV §1(c), last sentence
def postAssignmentCertificationDays : Nat := 60

/-- What follows the current Salary Cap Year of an assigned Contract. -/
-- Art. XV §1(b)
inductive FollowingYear where
  | none
  | statedYear
  /-- The next year is an unexercised Option Year. -/
  | optionYear (holder : OptionHolder)
  /-- The next year is the Effective Season of an ETO. -/
  | etoEffectiveSeason
  deriving DecidableEq, Repr

/-- The readings of "the last Salary Cap Year of the Contract" in §1(b). -/
inductive LastYearReading where
  /-- An unexercised Option Year is not part of the Contract, as Art. I §1(ss) frames an Option. -/
  | statedTermOnly
  /-- An Option Year counts as part of the Contract, as Art. IX §1 counts it. -/
  | optionYearsIncluded
  deriving DecidableEq, Repr

/--
Returns whether an assignment needs §1(b) pre-assignment certifications. An
ETO is the only right "to terminate" modeled here; see INT-4 for the Team's
standing termination right under UPC ¶16.
-/
-- Art. XV §1(b)
def needsPreAssignmentCertification (reading : LastYearReading) : FollowingYear → Bool
  | .none => true
  | .statedYear => false
  | .etoEffectiveSeason => true
  | .optionYear _ =>
    match reading with
    | .statedTermOnly => true
    | .optionYearsIncluded => false

/--
Finding INT-4: the trade of a player in the year before his player Option
Year needs §1(b) certifications under one reading and not the other.
-/
theorem preAssignmentCertificationDependsOnOptionReading :
    needsPreAssignmentCertification .statedTermOnly (.optionYear .player) = true ∧
      needsPreAssignmentCertification .optionYearsIncluded (.optionYear .player) = false := by
  decide

end NbaCba.ArticleXV.Certifications
