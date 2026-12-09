import NbaCba.Core

/-!
# Interim Audit Report disputes (Art. XXXII §9)

This module models three parts of Art. XXXII §9:

- the 30-day bar on claims a party knew of or should have known of
  (§9(b)(iv), §9(c)), and its exception for unknown claims (§9(c)(i));
- the routing of Disputed Adjustments by the aggregate amount at stake
  (§9(e)-(h));
- the fee shifting for a losing party in the $10-15 million band (§9(g)).

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXII.InterimAudit

open NbaCba

/-! ## The 30-day bar and its awareness exception -/

/-- What a party knew about a claim during the 30 days after an Interim Audit Report. -/
structure Awareness where
  wasAware : Bool
  reasonablyShouldHaveBeenAware : Bool
  deriving DecidableEq, Repr

-- Art. XXXII §9(b)(iv): "all other disputes [...] of which the parties were
-- aware or reasonably should have been aware".
/-- Returns whether the claim falls within the 30-day filing requirement of §9(b)(iv). -/
def isSubjectToThirtyDayBar (awareness : Awareness) : Bool :=
  awareness.wasAware || awareness.reasonablyShouldHaveBeenAware

/-- How to read the exception in §9(c)(i). -/
inductive ExceptionReading where
  /-- "was not aware or reasonably should not have been aware", as printed. -/
  | literalDisjunction
  /-- "was not aware and reasonably should not have been aware", the complement
  of §9(b)(iv). -/
  | complementOfBar
  deriving DecidableEq, Repr

-- Art. XXXII §9(c)(i): a late claim survives "as to which such party was not
-- aware or reasonably should not have been aware".
/-- Returns whether §9(c)(i) saves a claim filed after the 30 days. -/
def isSavedByException (reading : ExceptionReading) (awareness : Awareness) : Bool :=
  match reading with
  | .literalDisjunction => !awareness.wasAware || !awareness.reasonablyShouldHaveBeenAware
  | .complementOfBar => !awareness.wasAware && !awareness.reasonablyShouldHaveBeenAware

-- Art. XXXII §9(c): failure to file within 30 days "shall forever bar" the
-- claim, unless an exception applies.
/-- Returns whether a claim filed after the 30 days is forever barred. -/
def isForeverBarred (reading : ExceptionReading) (awareness : Awareness) : Bool :=
  isSubjectToThirtyDayBar awareness && !isSavedByException reading awareness

/-- A party that was not aware of a claim, but reasonably should have been. -/
def constructiveKnowledgeOnly : Awareness := ⟨false, true⟩

/-- Under the printed text, the claim is both inside the bar and inside the exception. -/
theorem constructive_knowledge_is_in_bar_and_exception :
    isSubjectToThirtyDayBar constructiveKnowledgeOnly = true ∧
      isSavedByException .literalDisjunction constructiveKnowledgeOnly = true := by decide

/-- Under the printed text, only a party with both actual and constructive
knowledge is barred, so the "reasonably should have been aware" standard of
§9(b)(iv) never bars a claim on its own. -/
theorem literal_bar_requires_actual_knowledge (awareness : Awareness) :
    isForeverBarred .literalDisjunction awareness = true ↔
      awareness.wasAware = true ∧ awareness.reasonablyShouldHaveBeenAware = true := by
  cases awareness with
  | mk wasAware should => cases wasAware <;> cases should <;> decide

/-- Under the complement reading, constructive knowledge alone bars the claim. -/
theorem complement_reading_bars_constructive_knowledge :
    isForeverBarred .complementOfBar constructiveKnowledgeOnly = true := by decide

/-- Under the complement reading, the bar and the exception never overlap. -/
theorem complement_reading_partitions (awareness : Awareness) :
    isSubjectToThirtyDayBar awareness = !isSavedByException .complementOfBar awareness := by
  cases awareness with
  | mk wasAware should => cases wasAware <;> cases should <;> decide

/-! ## Routing of Disputed Adjustments -/

-- Art. XXXII §9(e)-(h)
/-- What a dispute over an Interim Audit Report concerns. -/
inductive AuditDisputeKind where
  /-- The amount, as opposed to the includability, of revenues or expenses
  (a "Disputed Adjustment" under §9(e)). -/
  | amountOnly
  /-- A Disputed Adjustment that involves "the interpretation, validity, or
  application of this Agreement". -/
  | amountInvolvingInterpretation
  /-- Includability and every other dispute (§9(h)). -/
  | other
  deriving DecidableEq, Repr

/-- The body that resolves an audit dispute and whether its decision may be appealed. -/
inductive AuditForum where
  | accountantsFinal
  | systemArbitratorFinal
  | systemArbitratorAppealable
  deriving DecidableEq, Repr

-- Art. XXXII §9(e): "less than $10 million" goes to the Accountants;
-- §9(f): "$10 million or more but less than $15 million" goes to the System
-- Arbitrator with no appeal; §9(h): all other disputes may be appealed.
/-- Returns the forum for an audit dispute, given the aggregate amount adverse
to the party asserting it for one Season. -/
def routeAuditDispute (kind : AuditDisputeKind) (adverseAggregate : Dollars) : AuditForum :=
  match kind with
  | .amountOnly =>
    if adverseAggregate < (10000000 : Dollars) then .accountantsFinal
    else if adverseAggregate < (15000000 : Dollars) then .systemArbitratorFinal
    else .systemArbitratorAppealable
  | .amountInvolvingInterpretation => .systemArbitratorAppealable
  | .other => .systemArbitratorAppealable

/-- The band boundaries have no gap and no overlap at $10 million and $15 million. -/
theorem audit_bands_are_contiguous :
    routeAuditDispute .amountOnly 9999999 = .accountantsFinal ∧
    routeAuditDispute .amountOnly 10000000 = .systemArbitratorFinal ∧
    routeAuditDispute .amountOnly 14999999 = .systemArbitratorFinal ∧
    routeAuditDispute .amountOnly 15000000 = .systemArbitratorAppealable := by decide

/-! ## Fee shifting in the $10-15 million band -/

/-- The result for the party that asserted a Disputed Adjustment. -/
inductive AssertingPartyResult where
  | prevailed
  | didNotPrevail
  /-- The System Arbitrator awarded an amount between the two positions. -/
  | partiallyPrevailed
  deriving DecidableEq, Repr

/-- How the fees of a §9(f) proceeding are borne. -/
inductive FeeAllocation where
  /-- Section 4: costs shared, each side bears its own lawyers. -/
  | sharedUnderSectionFour
  /-- The losing asserting party pays the arbitrator and the other side's costs. -/
  | loserPaysAll
  deriving DecidableEq, Repr

-- Art. XXXII §9(g): "if the party asserting such dispute does not prevail
-- before the System Arbitrator, then that party shall pay all of the fees
-- [...]". The text gives no rule for partial success.
/-- Returns the fee allocation in the $10-15 million band, if the text fixes one. -/
def allocateBandFees (result : AssertingPartyResult) : Option FeeAllocation :=
  match result with
  | .prevailed => some .sharedUnderSectionFour
  | .didNotPrevail => some .loserPaysAll
  | .partiallyPrevailed => none

/-- An award between the parties' positions leaves the fee rule undetermined. -/
theorem partial_success_has_no_fee_rule :
    allocateBandFees .partiallyPrevailed = none := rfl

end NbaCba.ArticleXXXII.InterimAudit
