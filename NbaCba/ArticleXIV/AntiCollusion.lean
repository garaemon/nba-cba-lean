import NbaCba.Core
import NbaCba.ArticleXII.Calendar

/-!
# Anti-collusion provisions

Formalizes the decidable parts of Art. XIV:

- §8: the player's right to terminate and to reinstate his Contract.
- §9-§11: the damages multipliers, the $4 million fines, and how the award
  splits between players, the Players Association, and the Salary Cap.
- §12: when a contribution determination can be appealed.
- §15: the thresholds for the Players Association's termination right.
- §16(b) and §17: discovery on request and the time limit for an action.

See findings INT-1 and INT-2 in `docs/findings/options-and-integrity.md`.
-/

namespace NbaCba.ArticleXIV.AntiCollusion

open NbaCba
open NbaCba.ArticleXII.Calendar

/-! ## §9: damages -/

/-- A Team found to have violated §1, with its earlier violations. -/
-- Art. XIV §9
structure ViolatingTeam where
  earlierViolationsUnderPriorAgreements : Nat
  earlierViolationsDuringTerm : Nat
  deriving DecidableEq, Repr

/-- The tiers of §9(a)-(c). -/
-- Art. XIV §9
inductive Tier where
  | first
  | second
  | thirdOrLater
  deriving DecidableEq, Repr

/-- Readings of the violation counts in §9. -/
inductive CountReading where
  /--
  "for the first time" counts every violation ever; "for the second time
  during the term" and "for at least the third time during the term" count
  only violations during the term.
  -/
  | literal
  /-- Every count covers only violations during the term of this Agreement. -/
  | termOnly
  /-- Every count covers violations under any agreement; the violation itself falls in the term. -/
  | everyAgreement
  deriving DecidableEq, Repr

/-- Returns the tier of a Team, or `none` when no tier describes it. -/
-- Art. XIV §9(a)-(c)
def classifyTier (reading : CountReading) (team : ViolatingTeam) : Option Tier :=
  let termCount := team.earlierViolationsDuringTerm + 1
  let everCount := team.earlierViolationsUnderPriorAgreements + termCount
  match reading with
  | .literal =>
    if everCount = 1 then some .first
    else if termCount = 2 then some .second
    else if 3 ≤ termCount then some .thirdOrLater
    else none
  | .termOnly =>
    if termCount = 1 then some .first
    else if termCount = 2 then some .second
    else some .thirdOrLater
  | .everyAgreement =>
    if everCount = 1 then some .first
    else if everCount = 2 then some .second
    else some .thirdOrLater

/-- The $4,000,000 that §9(c) adds for each Team in the third or a later tier. -/
-- Art. XIV §9(c)
def thirdTierFine : Dollars := ⟨4_000_000⟩

/-- A damages award, split as §10 and §11 require. -/
-- Art. XIV §9-§11
structure DamagesAward where
  /-- Paid to the injured players and included in the Art. VII computations. -/
  compensatory : Dollars
  /-- Paid to the Players Association and excluded from the Art. VII computations. -/
  nonCompensatory : Dollars
  deriving DecidableEq, Repr

/--
Returns the §9 award for the violating Teams, or `none` when some Team fits no
tier, so that no subsection of §9 sets the award.
-/
-- Art. XIV §9(a)-(c), §10, §11
def computeAward (reading : CountReading) (teams : List ViolatingTeam)
    (compensatory : Dollars) : Option DamagesAward :=
  match teams.mapM (classifyTier reading) with
  | none => none
  | some tiers =>
    let thirdTierCount := (tiers.filter (· == .thirdOrLater)).length
    let multiplier := if tiers.all (· == .first) then 2 else 3
    some ⟨compensatory,
      ⟨(multiplier - 1) * compensatory.amount + thirdTierCount * thirdTierFine.amount⟩⟩

/-- A Team with one violation under the 2017 CBA and its first violation during this term. -/
def teamWithPriorAgreementViolation : ViolatingTeam := ⟨1, 0⟩

/--
Finding INT-1: the literal reading puts a Team with one prior-agreement
violation in no tier, so §9 sets no award. The other two readings award two
and three times the compensatory damages.
-/
theorem priorAgreementViolationFallsOutsideEveryTier :
    classifyTier .literal teamWithPriorAgreementViolation = none ∧
      computeAward .literal [teamWithPriorAgreementViolation] ⟨1_000_000⟩ = none ∧
      computeAward .termOnly [teamWithPriorAgreementViolation] ⟨1_000_000⟩ =
        some ⟨⟨1_000_000⟩, ⟨1_000_000⟩⟩ ∧
      computeAward .everyAgreement [teamWithPriorAgreementViolation] ⟨1_000_000⟩ =
        some ⟨⟨1_000_000⟩, ⟨2_000_000⟩⟩ := by
  decide

/-- Under every reading, one third-time Team and one first-time Team owe 3x plus one $4 million fine. -/
theorem thirdTimeTeamAddsOneFine (reading : CountReading) :
    computeAward reading [⟨0, 2⟩, ⟨0, 0⟩] ⟨1_000_000⟩ =
      some ⟨⟨1_000_000⟩, ⟨6_000_000⟩⟩ := by
  cases reading <;> decide

/-! ## §8: termination and reinstatement -/

/-- The facts that time a §8(a) termination. -/
-- Art. XIV §8(a)
structure TerminationFacts where
  /-- The day the System Arbitrator's finding stops being subject to appeal. -/
  findingFinal : Date
  exercise : Date
  /-- The last day of the Season in progress on the exercise day, if any. -/
  ongoingSeasonEnd : Option Date
  deriving DecidableEq, Repr

/-- Returns whether the player exercised within thirty days of the final finding. -/
-- Art. XIV §8(a), second sentence
def isTimelyExercise (facts : TerminationFacts) : Bool :=
  let finalDay := (toDayNumber facts.findingFinal).value
  let exerciseDay := (toDayNumber facts.exercise).value
  decide (finalDay ≤ exerciseDay ∧ exerciseDay ≤ finalDay + 30)

/-- Returns the date the termination takes effect: the exercise, or the end of a Season in progress. -/
-- Art. XIV §8(a), first sentence
def computeEffectiveDate (facts : TerminationFacts) : Date :=
  facts.ongoingSeasonEnd.getD facts.exercise

/-- Returns whether a would-be Restricted Free Agent can still reinstate on the effective date. -/
-- Art. XIV §8(a), fourth sentence ("up until September 15 of that year")
def hasReinstatementWindow (facts : TerminationFacts) : Bool :=
  let effective := computeEffectiveDate facts
  decide ((toDayNumber effective).value ≤ (toDayNumber ⟨effective.year, 9, 15⟩).value)

/-- A finding that becomes final on August 25, 2027, with exercise on September 20, before training camp. -/
def lateSummerTermination : TerminationFacts := ⟨⟨2027, 8, 25⟩, ⟨2027, 9, 20⟩, none⟩

/--
Finding INT-2: a timely exercise between September 16 and the start of
training camp takes effect at once, after the September 15 reinstatement
deadline, so the player can never reinstate. By §8(b) he then loses damages
for the rest of the Contract.
-/
theorem lateSummerTerminationCannotBeReinstated :
    isTimelyExercise lateSummerTermination = true ∧
      hasReinstatementWindow lateSummerTermination = false := by
  decide

/-- An exercise during the Season takes effect at its end in June and leaves the window open. -/
theorem inSeasonTerminationCanBeReinstated :
    hasReinstatementWindow ⟨⟨2027, 1, 10⟩, ⟨2027, 1, 20⟩, some ⟨2027, 6, 15⟩⟩ = true := by
  decide

/-! ## §12: appeals of contribution determinations -/

/-- Returns whether the Players Association may appeal a contribution determination. -/
-- Art. XIV §12
def isContributionAppealable (liableTeamCount : Nat) (allocatesEqually : Bool) : Bool :=
  !(decide (liableTeamCount < 4) && allocatesEqually)

/-! ## §15: the Players Association's termination right -/

/-- The findings of §1 violations for one Season. -/
-- Art. XIV §15(a), §15(b)
structure SeasonFindings where
  teams : List TeamId
  injuredPlayers : List PlayerId
  deriving DecidableEq, Repr

/-- Returns whether one Season's findings involve five Teams and injure five players. -/
-- Art. XIV §15(a)
def meetsSingleSeasonThreshold (findings : SeasonFindings) : Bool :=
  decide (5 ≤ findings.teams.eraseDups.length ∧ 5 ≤ findings.injuredPlayers.eraseDups.length)

/--
Returns whether two consecutive Seasons' findings involve seven Teams and
injure seven players, counting a player injured in both Seasons once per Season.
-/
-- Art. XIV §15(b)
def meetsTwoSeasonThreshold (first second : SeasonFindings) : Bool :=
  decide (7 ≤ (first.teams ++ second.teams).eraseDups.length ∧
    7 ≤ first.injuredPlayers.eraseDups.length + second.injuredPlayers.eraseDups.length)

/-- Returns whether a Players Association proceeding meets §15(c): ten or more violating Teams. -/
-- Art. XIV §15(c)
def meetsTenTeamThreshold (violatingTeams : List TeamId) (economicInjury : Bool)
    (broughtByPlayersAssociation announcedAtOutset : Bool) : Bool :=
  decide (10 ≤ violatingTeams.eraseDups.length) && economicInjury &&
    broughtByPlayersAssociation && announcedAtOutset

/-- Four players injured in both of two Seasons by seven Teams meet §15(b) but not §15(a). -/
theorem fourPlayersInjuredTwiceMeetTwoSeasonThreshold :
    let players : List PlayerId := [⟨1⟩, ⟨2⟩, ⟨3⟩, ⟨4⟩]
    let first : SeasonFindings := ⟨[⟨1⟩, ⟨2⟩, ⟨3⟩, ⟨4⟩], players⟩
    let second : SeasonFindings := ⟨[⟨5⟩, ⟨6⟩, ⟨7⟩], players⟩
    meetsTwoSeasonThreshold first second = true ∧
      meetsSingleSeasonThreshold first = false ∧ meetsSingleSeasonThreshold second = false := by
  decide

/-! ## §16(b) and §17 -/

/-- The number of Art. XIV proceedings in which each party may obtain discovery on request. -/
-- Art. XIV §16(b)
def discoveryOnRequestProceedings : Nat := 3

/-- Returns the last day to bring a §1 action: ninety days after the later of the two trigger days. -/
-- Art. XIV §17
def computeFilingDeadline (claimKnownOrShouldHaveBeenKnown seasonStart : Date) : DayNumber :=
  let knowledgeDay := (toDayNumber claimKnownOrShouldHaveBeenKnown).value
  let seasonDay := (toDayNumber seasonStart).value
  ⟨Nat.max knowledgeDay seasonDay + 90⟩

end NbaCba.ArticleXIV.AntiCollusion
