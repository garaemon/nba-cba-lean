import NbaCba.Core

/-!
# Fines, mandatory discipline, and the One Penalty rule (Art. VI §2-§10, §18)

This module models:

- the fixed fines for missed practices, appearances, and programs
  (Art. VI §2-§5) and for a public trade demand (Art. VI §18);
- the counseling rules for violent conduct (Art. VI §8(b), §8(c));
- the mandatory suspension after a violent felony conviction (Art. VI §7);
- who may discipline a player for one act under the One Penalty rule
  (Art. VI §10);
- the Art. XXXVII Section that Art. VI §12(b)(iii) cites.

Findings are recorded in `docs/findings/conduct-term-and-draft.md`.
-/

namespace NbaCba.ArticleVI.Discipline

open NbaCba

/-- A penalty that Art. VI fixes or leaves to judgment. -/
inductive Penalty where
  | fine (amount : Dollars)
  | suspension (games : Nat)
  /-- "such discipline as is reasonable under the circumstances". -/
  | reasonableDiscipline
  deriving DecidableEq, Repr

-- Art. VI §2(a)
/-- Returns the discipline for the n-th unexcused missed practice in a Season, counted from 1. -/
def computePracticePenalty (missedPracticeNumber : Nat) : Penalty :=
  match missedPracticeNumber with
  | 1 => .fine 2500
  | 2 => .fine 5000
  | 3 => .fine 7500
  | _ => .reasonableDiscipline

-- Art. VI §3, §4(b), §5(a)-(c)
/-- An obligation whose unexcused miss carries a fixed penalty. -/
inductive RequiredAttendance where
  | promotionalAppearance
  | mandatoryProgram
  | rookieTransitionProgram
  | mediaTraining
  | businessOfBasketball
  | antiGamblingTraining
  deriving DecidableEq, Repr

-- Art. VI §3 ($20,000), §4(b) ($20,000; five games for the Rookie
-- Transition Program), §5(a) ($20,000), §5(b) ($5,000), §5(c) ($100,000)
/-- Returns the fixed penalty for an unexcused miss. -/
def computeAttendancePenalty : RequiredAttendance → Penalty
  | .promotionalAppearance => .fine 20000
  | .mandatoryProgram => .fine 20000
  | .rookieTransitionProgram => .suspension 5
  | .mediaTraining => .fine 20000
  | .businessOfBasketball => .fine 5000
  | .antiGamblingTraining => .fine 100000

-- Art. VI §18
/-- The largest NBA fine for a public trade demand. -/
def maximumTradeDemandFine : Dollars := 150000

-- Art. VI §8(b): "at least five (5) counseling sessions" and "in no event
-- ... more than ten (10) sessions".
/-- Holds when a counselor's session count is within Art. VI §8(b). -/
def IsValidSessionCount (sessions : Nat) : Prop := 5 ≤ sessions ∧ sessions ≤ 10

instance (sessions : Nat) : Decidable (IsValidSessionCount sessions) :=
  inferInstanceAs (Decidable (_ ∧ _))

-- Art. VI §8(c): "$10,000 for each day following such seventy-two (72) hours".
/-- Returns the fine for refusing counseling, given whole days of refusal after the 72 hours. -/
def computeCounselingRefusalFine (daysAfterGracePeriod : Nat) : Dollars :=
  ⟨10000 * daysAfterGracePeriod⟩

/-! ## The One Penalty rule (Art. VI §10) and the violent felony rule (Art. VI §7) -/

-- Art. VI §10(b)
/-- What the NBA did with a Team's discipline for an act within 48 hours of learning of it. -/
inductive NbaResponse where
  /-- No Team discipline exists or is proposed for the act. -/
  | noTeamDiscipline
  /-- The NBA prohibited or rescinded the Team's discipline. -/
  | prohibitedOrRescinded
  /-- The NBA let the Team's discipline take or remain in effect. -/
  | leftInEffect
  deriving DecidableEq, Repr

-- Art. VI §10(c)
/-- The two cases where §10(c) allows both the NBA and the Team to discipline. -/
inductive DoublePenaltyException where
  | none
  /-- §10(c)(i): egregious conduct warranting termination and an NBA suspension. -/
  | egregiousTermination
  /-- §10(c)(ii): failure to report after a trade. -/
  | failureToReportAfterTrade
  deriving DecidableEq, Repr

/-- Returns whether §10 lets the NBA discipline the player for the act. -/
def mayNbaDiscipline (response : NbaResponse) (exception : DoublePenaltyException) : Bool :=
  match exception with
  | .egregiousTermination => true
  | .failureToReportAfterTrade => true
  | .none =>
    match response with
    | .noTeamDiscipline => true
    | .prohibitedOrRescinded => true
    | .leftInEffect => false

-- Art. VI §7: "When a player is convicted of ... a violent felony, he shall
-- immediately be suspended by the NBA for a minimum of ten (10) games."
/-- Returns whether §7 requires an NBA suspension. -/
def mustNbaSuspend (convictedOfViolentFelony : Bool) : Bool := convictedOfViolentFelony

/-- Holds when the NBA can meet every duty and bar that §7 and §10 place on it. -/
def AreNbaDutiesSatisfiable (response : NbaResponse) (exception : DoublePenaltyException)
    (convictedOfViolentFelony : Bool) : Prop :=
  mustNbaSuspend convictedOfViolentFelony = true →
    mayNbaDiscipline response exception = true

instance (response : NbaResponse) (exception : DoublePenaltyException)
    (convicted : Bool) : Decidable (AreNbaDutiesSatisfiable response exception convicted) :=
  inferInstanceAs (Decidable (_ → _))

/-- A Team suspension left in effect, then a violent felony conviction: §7 and §10(b) clash. -/
theorem team_discipline_then_conviction_conflicts :
    ¬ AreNbaDutiesSatisfiable .leftInEffect .none true := by
  decide

/-- The clash arises only when the NBA let the Team's discipline stand. -/
theorem conflict_requires_team_discipline_left_in_effect
    (response : NbaResponse) (exception : DoublePenaltyException) (convicted : Bool) :
    ¬ AreNbaDutiesSatisfiable response exception convicted →
      response = .leftInEffect ∧ exception = .none ∧ convicted = true := by
  cases response <;> cases exception <;> cases convicted <;> decide

/-! ## The uniform carve-out of Art. VI §12(b)(iii) -/

-- Art. XXXVII section headings in the July 2023 CBA.
/-- The Sections of Art. XXXVII. -/
inductive ArticleXXXVIISection where
  | playerActivitiesOnBehalfOfNba
  | additionalContentOpportunities
  | indemnity
  | uniform
  deriving DecidableEq, Repr

/-- Returns the Section of Art. XXXVII with the given number, if it exists. -/
def findArticleXXXVIISection : Nat → Option ArticleXXXVIISection
  | 1 => some .playerActivitiesOnBehalfOfNba
  | 2 => some .additionalContentOpportunities
  | 3 => some .indemnity
  | 4 => some .uniform
  | _ => none

-- Art. VI §12(b)(iii): "Article XXXVII, Section 2 of this Agreement
-- governing player uniforms".
/-- The Section that Art. VI §12(b)(iii) cites is not the Section that governs uniforms. -/
theorem cited_section_does_not_govern_uniforms :
    findArticleXXXVIISection 2 ≠ some .uniform ∧
      findArticleXXXVIISection 4 = some .uniform := by
  decide

end NbaCba.ArticleVI.Discipline
