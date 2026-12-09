import NbaCba.Core

/-!
# System Arbitrator jurisdiction (Art. XXXII §1, §3(e); Art. XXXI §1, §3, §6(b))

This module models three questions:

- Which forum hears a dispute that arises under a given provision. Art. XXXII
  §1 lists the provisions that go to the System Arbitrator, and Art. XXXI
  §1(b)(i) repeats the same list as a carve-out from the Grievance
  Arbitrator's general jurisdiction.
- Who may start a matter before the System Arbitrator (Art. XXXII §2(a),
  compared with Art. XIII §5(b)(i)).
- Who decides a disagreement over which forum has jurisdiction. Art. XXXII §1
  (second sentence) and §3(e), and Art. XXXI §3(a)(i) and §6(b), each answer
  that question.

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXII.Jurisdiction

open NbaCba

-- Art. XXXII §1; Art. XXXI §1(b)(i)
/-- A provision named in a jurisdiction list: a whole Article or one Section. -/
inductive ListedProvision where
  | wholeArticle (article : Nat)
  /-- `label` is the Section reference as printed, such as `"6(b)"`. -/
  | articleSection (article : Nat) (label : String)
  deriving DecidableEq, Repr

-- Art. XXXII §1: "Articles I, II, VII [...], VIII, X, XI, XII, XIII, XIV, XV,
-- XVI, XXII, Section 14(j)(iii), Article XXIX, Section 6(b), XXXVII, XXXIX,
-- and XL".
/-- How to parse the item "XXII, Section 14(j)(iii)" in the comma list. -/
inductive ArticleXXIIReading where
  /-- Only Art. XXII §14(j)(iii), by analogy with "Article XXIX, Section 6(b)". -/
  | sectionOnly
  /-- All of Art. XXII, followed by a stray Section reference. -/
  | wholeArticle
  deriving DecidableEq, Repr

/-- The Articles that the list names in full, other than Art. XXII. -/
def wholeArticlesListed : List Nat :=
  [1, 2, 7, 8, 10, 11, 12, 13, 14, 15, 16, 37, 39, 40]

-- Art. XXXII §1
/-- Returns the provisions that Art. XXXII §1 sends to the System Arbitrator. -/
def systemArbitratorList (reading : ArticleXXIIReading) : List ListedProvision :=
  let articleXXII := match reading with
    | .sectionOnly => [ListedProvision.articleSection 22 "14(j)(iii)"]
    | .wholeArticle => [ListedProvision.wholeArticle 22]
  wholeArticlesListed.map ListedProvision.wholeArticle ++ articleXXII ++
    [ListedProvision.articleSection 29 "6(b)"]

-- Art. XXXI §1(b)(i). The text repeats the Art. XXXII §1 list word for word.
/-- Returns the provisions that Art. XXXI §1(b)(i) removes from the Grievance Arbitrator. -/
def grievanceCarveOutList (reading : ArticleXXIIReading) : List ListedProvision :=
  systemArbitratorList reading

/-- The two lists agree, so the scopes neither overlap nor leave a gap here. -/
theorem carve_out_matches_system_list (reading : ArticleXXIIReading) :
    grievanceCarveOutList reading = systemArbitratorList reading := rfl

/-- A dispute, identified by the Article and Section under which it arises. -/
structure DisputeOrigin where
  article : Nat
  /-- The Section reference as printed, such as `"13(h)"`. -/
  label : String
  deriving DecidableEq, Repr

/-- The forum that a jurisdiction rule assigns. -/
inductive Forum where
  | systemArbitrator
  | grievanceArbitrator
  deriving DecidableEq, Repr

/-- Returns whether a listed provision covers the dispute. -/
def ListedProvision.covers (provision : ListedProvision) (origin : DisputeOrigin) : Bool :=
  match provision with
  | .wholeArticle article => article == origin.article
  | .articleSection article label => article == origin.article && label == origin.label

-- Art. XXXII §1 "(except as otherwise specifically provided by Article VII,
-- Section 3(d)(5))"; Art. VII §3(d)(5) sends Expert challenges to the
-- Grievance Arbitrator when no Expert is agreed.
/-- Returns the forum for a dispute under the given parse of the list. -/
def assignForum (reading : ArticleXXIIReading) (origin : DisputeOrigin) : Forum :=
  if origin.article == 7 && origin.label == "3(d)(5)" then .grievanceArbitrator
  else if (systemArbitratorList reading).any (·.covers origin) then .systemArbitrator
  else .grievanceArbitrator

-- Art. XXII §13(h): wearables-data violations are heard "under the procedures
-- set forth in Article XXXI" by "the Grievance Arbitrator".
/-- A wearables-data dispute under Art. XXII §13(h). -/
def wearablesDispute : DisputeOrigin := ⟨22, "13(h)"⟩

/-- Reading the list as naming all of Art. XXII contradicts Art. XXII §13(h). -/
theorem whole_article_reading_contradicts_wearables_clause :
    assignForum .wholeArticle wearablesDispute = .systemArbitrator := by decide

/-- The section-only reading agrees with Art. XXII §13(h), so context resolves the parse. -/
theorem section_reading_agrees_with_wearables_clause :
    assignForum .sectionOnly wearablesDispute = .grievanceArbitrator := by decide

/-- The Draft Combine confidentiality dispute goes to the System Arbitrator under both parses. -/
theorem combine_confidentiality_goes_to_system_arbitrator (reading : ArticleXXIIReading) :
    assignForum reading ⟨22, "14(j)(iii)"⟩ = .systemArbitrator := by
  cases reading <;> decide

/-! ## Who may start a System Arbitration -/

/-- A party that might bring a matter before the System Arbitrator. -/
inductive Initiator where
  | nba
  | playersAssociation
  | player
  | team
  | retiredPlayer
  deriving DecidableEq, Repr

/-- The kind of matter brought before the System Arbitrator. -/
inductive SystemMatter where
  | ordinary
  /-- Art. XIV §5: an anti-collusion action. -/
  | antiCollusionAction
  /-- Art. XXIX §6(b): an Award Eligibility Grievance. -/
  | awardEligibilityGrievance
  /-- Art. XIII §5(b)(i): an appeal from the business valuation expert's
  decision on a transaction with a retired player. -/
  | retiredPlayerValuationAppeal
  deriving DecidableEq, Repr

-- Art. XXXII §2(a): "Subject to Article XIV, Section 5 and Article XXIX,
-- Section 6(b), System Arbitrations may be initiated [...] only by the NBA or
-- the Players Association."
/-- Returns whether Art. XXXII §2(a) lets the party start the matter. -/
def mayInitiateUnderSectionTwo (matter : SystemMatter) (initiator : Initiator) : Bool :=
  match initiator, matter with
  | .nba, _ => true
  | .playersAssociation, _ => true
  | .player, .antiCollusionAction => true
  | .player, .awardEligibilityGrievance => true
  | _, _ => false

-- Art. XIII §5(b)(i): the expert hears "the retired player, the Team and/or
-- Team Affiliate, the Players Association, and the NBA", and "any of the
-- parties may file an appeal with the System Arbitrator".
/-- Returns whether Art. XIII §5(b)(i) lets the party appeal to the System Arbitrator. -/
def mayAppealValuationUnderArticleXIII : Initiator → Bool
  | .player => false
  | _ => true

/-- A Team that loses before the business valuation expert may appeal under
Art. XIII §5, but Art. XXXII §2(a) lets only the NBA or the Players
Association start a System Arbitration and names no Art. XIII exception. -/
theorem team_valuation_appeal_conflicts_with_section_two :
    mayAppealValuationUnderArticleXIII .team = true ∧
      mayInitiateUnderSectionTwo .retiredPlayerValuationAppeal .team = false := by decide

/-! ## Who decides a jurisdiction disagreement -/

-- Art. XXXII §1 (second sentence), §3(e); Art. XXXI §6(b)
/-- The kind of jurisdiction question in dispute. -/
inductive JurisdictionQuestion where
  /-- Whether the System Arbitrator, the Grievance Arbitrator, or another
  arbitrator hears the dispute. -/
  | whichArbitrator
  /-- Whether an arbitrator, as opposed to the Commissioner, hears the dispute. -/
  | arbitratorOrCommissioner
  deriving DecidableEq, Repr

/-- A body that the Agreement empowers to answer a jurisdiction question. -/
inductive Decider where
  | systemArbitrator
  | grievanceArbitrator
  | federalCourt
  deriving DecidableEq, Repr

/-- The setting in which a jurisdiction question arises. -/
structure JurisdictionDispute where
  question : JurisdictionQuestion
  /-- Art. XXXII §1 gives the System Arbitrator this power only "in the event
  of a disagreement between the NBA and the Players Association". -/
  leagueAndUnionDisagree : Bool
  /-- The dispute was filed as a Grievance under Art. XXXI §2. -/
  filedAsGrievance : Bool
  /-- The NBA and the Players Association agree to let an arbitrator decide
  substantive arbitrability (Art. XXXI §6(b), Art. XXXII §3(e)). -/
  partiesConsentToArbitralDecision : Bool
  deriving DecidableEq, Repr

-- Art. XXXII §1 (second sentence) and §3(e). §3(e) classifies the
-- which-arbitrator question as substantive arbitrability, because it must
-- carve the §1 power out of the bar on substantive arbitrability.
/-- Returns the deciders that Art. XXXII empowers. -/
def decidersUnderArticleXXXII (dispute : JurisdictionDispute) : List Decider :=
  match dispute.question with
  | .whichArbitrator =>
    if dispute.leagueAndUnionDisagree then [.systemArbitrator] else []
  | .arbitratorOrCommissioner =>
    if dispute.partiesConsentToArbitralDecision then [.systemArbitrator]
    else [.federalCourt]

-- Art. XXXI §3(a)(i): a party may move to dismiss a Grievance "because the
-- Grievance Arbitrator does not have jurisdiction to hear the matter under
-- Section 1". Art. XXXI §6(b): absent agreement, "Questions of substantive
-- arbitrability [...] shall be determined in a judicial proceeding".
/-- Returns the deciders that Art. XXXI empowers. -/
def decidersUnderArticleXXXI (dispute : JurisdictionDispute) : List Decider :=
  let motionDecider := if dispute.filedAsGrievance then [Decider.grievanceArbitrator] else []
  let substantiveDecider :=
    if dispute.partiesConsentToArbitralDecision then [] else [Decider.federalCourt]
  motionDecider ++ substantiveDecider

/-- Returns every body that some provision empowers to decide the question. -/
def allDeciders (dispute : JurisdictionDispute) : List Decider :=
  decidersUnderArticleXXXII dispute ++ decidersUnderArticleXXXI dispute

/-- A Grievance in which the NBA and the Players Association disagree on
whether it belongs to the System Arbitrator. -/
def contestedGrievance : JurisdictionDispute where
  question := .whichArbitrator
  leagueAndUnionDisagree := true
  filedAsGrievance := true
  partiesConsentToArbitralDecision := false

/-- Three bodies each hold a textual claim to decide the same jurisdiction question,
although Art. XXXII §1 calls the System Arbitrator's power "exclusive". -/
theorem three_bodies_claim_which_arbitrator_question :
    allDeciders contestedGrievance =
      [.systemArbitrator, .grievanceArbitrator, .federalCourt] := by decide

/-- The arbitrator-versus-Commissioner question has a single decider when no consent exists. -/
theorem commissioner_question_goes_only_to_court :
    (allDeciders { contestedGrievance with
      question := .arbitratorOrCommissioner, filedAsGrievance := false }).eraseDups =
      [.federalCourt] := by decide

end NbaCba.ArticleXXXII.Jurisdiction
