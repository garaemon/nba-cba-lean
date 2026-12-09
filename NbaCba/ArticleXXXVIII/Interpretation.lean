import NbaCba.Core

/-!
# Integration and interpretation (Art. XXXVIII)

This module models which sources a party or decision maker may refer to in
a proceeding that concerns the interpretation or enforcement of the
Agreement (Art. XXXVIII §1, §2(b), §2(c)). It then lists provisions of the
Agreement whose application turns on NBA G League (NBAGL) rules, policies,
or player contracts, and checks each against the bar.

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXVIII.Interpretation

open NbaCba

-- Art. XXXVIII §1, §2(b), §2(c)
/-- A source that a party might cite in an arbitral or judicial proceeding. -/
inductive ReferenceSource where
  | thisAgreementOrExhibits
  | contemporaneousLetterAgreement
  /-- Drafts, proposals, and conversations from the negotiations (§1). -/
  | negotiatingHistory
  /-- WNBA Agreements and decisions interpreting them (§2(b)(i), (v)). -/
  | wnbaAgreement
  /-- NBAGL Agreements, including employment agreements between the NBAGL
  and its players (§2(b)(ii)). -/
  | nbaglAgreement
  /-- "any practice or policy of [...] the NBAGL" (§2(c)). -/
  | nbaglPracticeOrPolicy
  deriving DecidableEq, Repr

-- Art. XXXVIII §1: negotiations "shall [not] be referred to in any
-- proceeding"; §2(c): "make no reference to any of the [...] NBAGL
-- Agreements [...] or to any practice or policy of [...] the NBAGL [...] in
-- any arbitral, judicial, administrative, or other proceeding".
/-- Returns whether a party may refer to the source in a proceeding. -/
def mayReferTo : ReferenceSource → Bool
  | .thisAgreementOrExhibits => true
  | .contemporaneousLetterAgreement => true
  | .negotiatingHistory => false
  | .wnbaAgreement => false
  | .nbaglAgreement => false
  | .nbaglPracticeOrPolicy => false

/-- A provision of the Agreement whose application turns on an NBAGL source. -/
inductive NbaglDependentProvision where
  /-- Art. II §3(s)(i): the Exhibit 10 Bonus requires signing "prior to the
  deadline set by the NBAGL for NBAGL teams to designate affiliate players". -/
  | exhibit10DesignationDeadline
  /-- Art. II §3(s)(i): the bonus is lost if the player leaves the NBAGL,
  "e.g., by buying out his contract with the NBAGL". -/
  | exhibit10NbaglContractBuyout
  /-- Art. II §3(s): the Designating Team pays the bonus "In the event that
  NBAGL rules permit" it to designate the player. -/
  | designatingTeamLiability
  /-- Art. VI §21: NBA discipline "for violations of NBAGL rules pertaining
  to gambling". -/
  | formerNbaglGamblingDiscipline
  /-- Art. XLI §4(d): travel accommodations equal to those provided
  "pursuant to applicable NBAGL policies". -/
  | assignmentTravelAccommodations
  /-- Art. XLI §4(e)(i)-(ii): the player must comply with "all rules and
  policies of the NBAGL" and may be fined for violating them. -/
  | assignmentConductDiscipline
  deriving DecidableEq, Repr

/-- Returns the NBAGL source that a decision maker must consult to apply the provision. -/
def sourceNeededToApply : NbaglDependentProvision → ReferenceSource
  | .exhibit10NbaglContractBuyout => .nbaglAgreement
  | _ => .nbaglPracticeOrPolicy

/-- All provisions in the list. -/
def allNbaglDependentProvisions : List NbaglDependentProvision :=
  [.exhibit10DesignationDeadline, .exhibit10NbaglContractBuyout,
    .designatingTeamLiability, .formerNbaglGamblingDiscipline,
    .assignmentTravelAccommodations, .assignmentConductDiscipline]

/-- Every listed provision needs a source that Art. XXXVIII §2(c) forbids
anyone to mention in a proceeding to enforce that provision. -/
theorem every_nbagl_dependent_provision_needs_a_barred_source :
    allNbaglDependentProvisions.all (fun provision =>
      !mayReferTo (sourceNeededToApply provision)) = true := by decide

end NbaCba.ArticleXXXVIII.Interpretation
