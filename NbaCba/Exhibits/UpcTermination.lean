import NbaCba.Core

/-!
# Uniform Player Contract: termination by the Team (Exhibit A ¶16)

Formalizes which ¶16 payment rule governs a Team's termination, and which UPC
paragraphs the Compensation protection of Art. II §4(a)-(e) overrides.

Findings are recorded in `docs/findings/exhibits.md`.
-/

namespace NbaCba.Exhibits.UpcTermination

open NbaCba

/-- The four grounds on which ¶16(a) lets the Team terminate. -/
-- UPC ¶16(a)(i)-(iv)
inductive TerminationGround where
  /-- ¶16(a)(i): citizenship, moral character, condition, training rules. -/
  | conduct
  /-- ¶16(a)(ii): a significant and inexcusable physical attack. -/
  | physicalAttack
  /-- ¶16(a)(iii): insufficient skill or competitive ability. -/
  | lackOfSkill
  /-- ¶16(a)(iv): failure to render services, or another material breach. -/
  | failureToRender
  deriving DecidableEq, Repr

/-- The player's fitness at the time of termination. -/
-- UPC ¶16(a)(iii)(A), ¶16(b)
inductive Fitness where
  | fit
  /-- Unfit as the result of an injury resulting directly from playing for the Team. -/
  | unfitFromTeamInjury
  /-- Unfit for any other reason, such as an illness or an off-court injury. -/
  | unfitFromOtherCause
  deriving DecidableEq, Repr

/-- When the termination falls, measured against the dates that ¶16 uses. -/
-- UPC ¶16(a)(iii)(A)-(B), ¶16(d), ¶16(e)
inductive TerminationTiming where
  | duringTrainingCamp
  | afterFirstGameBeforeJanuary10
  | fromJanuary10ThroughSeasonEnd
  deriving DecidableEq, Repr

/-- The payment rule that ¶16 assigns to a termination. -/
inductive SeasonPayRule where
  /-- ¶16(a)(iii)(B) and ¶16(b): full Base Compensation for the Season. -/
  | fullBaseCompensation
  /-- ¶16(a)(iii)(A): Base Compensation until fit, not beyond the Season. -/
  | baseCompensationWhileUnfit
  /-- ¶16(e): pay that tops up to the fraction of Regular Season days past. -/
  | proRataDaysPast
  /-- ¶16(d): camp pay, board, lodging, and travel home. -/
  | campPayAndExpenses
  /-- No paragraph of ¶16 states what the Team owes. -/
  | noParagraph16Rule
  deriving DecidableEq, Repr

-- UPC ¶16(e): "If this Contract is terminated by the Team after the first
-- game of a Regular Season, except in the case provided for in subparagraphs
-- (a)(iii) and (b) of this paragraph 16".
/-- Two readings of the ¶16(e) exception for subparagraph (a)(iii). -/
inductive ExceptionReading where
  /-- The exception covers every lack-of-skill termination. -/
  | everyLackOfSkillTermination
  /-- The exception covers only the injury cases that provisos (A) and (B) pay for. -/
  | onlyProvisoCases
  deriving DecidableEq, Repr

/-- Returns the ¶16 rule for a lack-of-skill termination after camp. -/
-- UPC ¶16(a)(iii)(A)-(B), ¶16(e)
def selectLackOfSkillRule (reading : ExceptionReading) (fitness : Fitness) :
    TerminationTiming → SeasonPayRule
  | .duringTrainingCamp =>
    if fitness == .unfitFromTeamInjury then .baseCompensationWhileUnfit
    else .campPayAndExpenses
  | .fromJanuary10ThroughSeasonEnd => .fullBaseCompensation
  | .afterFirstGameBeforeJanuary10 =>
    if fitness == .unfitFromTeamInjury then .baseCompensationWhileUnfit
    else match reading with
      | .everyLackOfSkillTermination => .noParagraph16Rule
      | .onlyProvisoCases => .proRataDaysPast

/-- Returns the ¶16 payment rule for a termination by the Team. -/
-- UPC ¶16(a)-(e)
def selectPayRule (reading : ExceptionReading) (ground : TerminationGround)
    (fitness : Fitness) (timing : TerminationTiming) : SeasonPayRule :=
  match ground with
  | .lackOfSkill => selectLackOfSkillRule reading fitness timing
  | .failureToRender =>
    if fitness == .unfitFromTeamInjury then .fullBaseCompensation
    else match timing with
      | .duringTrainingCamp => .campPayAndExpenses
      | _ => .proRataDaysPast
  | .conduct | .physicalAttack =>
    match timing with
    | .duringTrainingCamp => .campPayAndExpenses
    | _ => .proRataDaysPast

/-- A healthy player cut for lack of skill in December has no ¶16 payment rule
under one reading, and the ¶16(e) proration under the other. -/
theorem decemberLackOfSkillCut_dependsOnReading :
    selectPayRule .everyLackOfSkillTermination .lackOfSkill .fit
        .afterFirstGameBeforeJanuary10 = .noParagraph16Rule ∧
    selectPayRule .onlyProvisoCases .lackOfSkill .fit
        .afterFirstGameBeforeJanuary10 = .proRataDaysPast := by
  decide

/-- The two readings agree everywhere except for a healthy lack-of-skill
termination after the first game and before January 10. -/
theorem readings_agreeOutsideDecemberWindow (ground : TerminationGround)
    (fitness : Fitness) (timing : TerminationTiming)
    (hOutside : ¬ (ground = .lackOfSkill ∧ fitness ≠ .unfitFromTeamInjury ∧
      timing = .afterFirstGameBeforeJanuary10)) :
    selectPayRule .everyLackOfSkillTermination ground fitness timing =
      selectPayRule .onlyProvisoCases ground fitness timing := by
  cases ground <;> cases fitness <;> cases timing <;> simp_all [selectPayRule,
    selectLackOfSkillRule]

/-! ## The amount at stake in the December window -/

/-- The approximate Regular Season length of Art. XX §5(b), in days. -/
def regularSeasonDays : Nat := 174

/-- Returns the ¶16(e) total for the Season: annual pay times the fraction
of Regular Season days past, rounded down. -/
-- UPC ¶16(e)
def computeProRataTotal (annualCompensation : Dollars) (daysPast : Nat) : Dollars :=
  ⟨annualCompensation.amount * daysPast / regularSeasonDays⟩

/-- Returns what the player has received under the 24-installment schedule. -/
-- UPC ¶3(a)
def computeReceived (annualCompensation : Dollars) (installmentsPaid : Nat) : Dollars :=
  ⟨annualCompensation.amount / 24 * installmentsPaid⟩

/--
Returns the Season total a healthy player keeps after a lack-of-skill cut in
the December window. Only the two rules reachable there are meaningful:
¶16(e) and the absence of any ¶16 rule, which leaves the installments
already received.
-/
def computeSeasonTotal (rule : SeasonPayRule) (annualCompensation : Dollars)
    (daysPast installmentsPaid : Nat) : Dollars :=
  match rule with
  | .proRataDaysPast => Dollars.max (computeProRataTotal annualCompensation daysPast)
      (computeReceived annualCompensation installmentsPaid)
  | _ => computeReceived annualCompensation installmentsPaid

/-- A $2.4 million non-guaranteed player cut for lack of skill on day 39 of
the Regular Season (December 1) has received three installments ($300,000).
Under ¶16(e) he is owed $537,931 for the Season; without it, $300,000. -/
theorem decemberCut_gapIs237931 :
    computeSeasonTotal (selectPayRule .onlyProvisoCases .lackOfSkill .fit
        .afterFirstGameBeforeJanuary10) 2400000 39 3 = 537931 ∧
    computeSeasonTotal (selectPayRule .everyLackOfSkillTermination .lackOfSkill .fit
        .afterFirstGameBeforeJanuary10) 2400000 39 3 = 300000 := by
  decide

/-! ## Art. II §4: the UPC paragraphs that protection overrides -/

/-- The UPC paragraphs that Art. II §4(a)-(e) list after "notwithstanding". -/
inductive UpcProvision where
  | p7b
  | p7c
  | p16a3
  | p16b
  | p16c
  | p16d
  | p16e
  | p16g
  deriving DecidableEq, Repr

/-- The five categories of Compensation protection. -/
-- Art. II §3(i), §4(a)-(e)
inductive ProtectionCategory where
  | lackOfSkill
  | death
  | basketballRelatedInjury
  | injuryOrIllness
  | mentalDisability
  deriving DecidableEq, Repr

/-- Returns the UPC paragraphs that the category's protection overrides. -/
-- Art. II §4(a)-(e), checked against PDF pages 48-51.
def listOverriddenProvisions : ProtectionCategory → List UpcProvision
  | .lackOfSkill => [.p16a3, .p16d, .p16e, .p16g]
  | .death => [.p16a3, .p16b, .p16c, .p16d, .p16e, .p16g]
  | .basketballRelatedInjury => [.p7b, .p7c, .p16a3, .p16b, .p16c, .p16d, .p16g]
  | .injuryOrIllness => [.p7b, .p7c, .p16a3, .p16b, .p16c, .p16d, .p16g]
  | .mentalDisability => [.p16a3, .p16b, .p16c, .p16d, .p16e, .p16g]

/-- Returns the ground on which Art. II §4 says the Team terminates. -/
-- Art. II §4(a): "pursuant to Paragraph 16(a)(iii)"; §4(b)-(e): "pursuant to
-- Paragraph 16(a)(iv)"
def selectProtectedGround : ProtectionCategory → TerminationGround
  | .lackOfSkill => .lackOfSkill
  | _ => .failureToRender

/-- Injury-or-illness protection does not override ¶16(e), yet ¶16(e) is the
rule for a ¶16(a)(iv) termination of a player made unfit by an illness, while
the death and mental disability categories do list ¶16(e). -/
theorem illnessProtection_leaves16eInForce (reading : ExceptionReading) :
    UpcProvision.p16e ∉ listOverriddenProvisions .injuryOrIllness ∧
    selectPayRule reading (selectProtectedGround .injuryOrIllness)
      .unfitFromOtherCause .afterFirstGameBeforeJanuary10 = .proRataDaysPast ∧
    UpcProvision.p16e ∈ listOverriddenProvisions .death ∧
    UpcProvision.p16e ∈ listOverriddenProvisions .mentalDisability := by
  cases reading <;> decide

end NbaCba.Exhibits.UpcTermination
