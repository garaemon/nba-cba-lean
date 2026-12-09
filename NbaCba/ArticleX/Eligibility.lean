import NbaCba.Core

/-!
# Player eligibility for the NBA Draft (Art. X §1, §8(c), §9)

This module models the eligibility requirements of Art. X §1(b), the
two-Draft cap of Art. X §1(a), and Early Entry withdrawals under
Art. X §8(c) and §9(b)(i).

A player's history is a list of consecutive Drafts. For each Draft, a
`DraftFacts` record holds what Art. X §1(b) tests.

Findings are recorded in `docs/findings/conduct-term-and-draft.md`. The
withdrawal finding extends finding 6 of `docs/findings/free-agency.md`.
-/

namespace NbaCba.ArticleX.Eligibility

open NbaCba

-- Art. X §1(b)(ii)(A)-(D): the education-based routes.
/-- The education-based route, if any, that the player has completed by a Draft. -/
inductive EducationRoute where
  /-- No route of §1(b)(ii)(A)-(D) is complete. -/
  | none
  /-- (A) or (B): college graduation or the graduation of his original
  college class, with no remaining intercollegiate eligibility. -/
  | collegeComplete
  /-- (C) or (D): four calendar years since the high school class graduated,
  without enrolling in a four-year college in the United States. -/
  | fourYearsSinceHighSchoolClass
  deriving DecidableEq, Repr

-- Art. X §1(b), §1(c), §1(d)
/-- What Art. X §1(b) tests for one Draft. -/
structure DraftFacts where
  /-- The age the player is or will be during the calendar year of the Draft. -/
  ageInDraftYear : Nat
  /-- §1(c): residence abroad for three years, no U.S. college, no U.S. high school. -/
  isInternationalPlayer : Bool
  /-- §1(b)(i)(B): NBA Seasons elapsed since the high school class graduated. -/
  seasonsSinceHighSchoolClass : Nat
  education : EducationRoute
  /-- §1(b)(ii)(E): signed a non-NBA professional contract and rendered
  services before the preceding January 1. -/
  hasRenderedNonNbaServices : Bool
  /-- §1(b)(ii)(G): a written request received at least 60 days before the Draft. -/
  hasRequestedEarlyEntry : Bool
  deriving DecidableEq, Repr

-- Art. X §1(b)(i)
/-- Returns whether the player meets both requirements of §1(b)(i). -/
def meetsBaseRequirements (facts : DraftFacts) : Bool :=
  19 ≤ facts.ageInDraftYear &&
    (facts.isInternationalPlayer || 1 ≤ facts.seasonsSinceHighSchoolClass)

-- Art. X §1(b)(ii)(F): "is or will be twenty-two (22) years of age", unlike
-- (E), which says "at least twenty-two (22)".
/-- Returns whether the player meets one of the routes of §1(b)(ii), read literally. -/
def meetsOneRoute (facts : DraftFacts) : Bool :=
  facts.education != .none ||
    (22 ≤ facts.ageInDraftYear && facts.hasRenderedNonNbaServices) ||
    (facts.ageInDraftYear == 22 && facts.isInternationalPlayer) ||
    facts.hasRequestedEarlyEntry

/-- Returns whether the player satisfies §1(b)(i) and one route of §1(b)(ii) for a Draft. -/
def satisfiesRequirements (facts : DraftFacts) : Bool :=
  meetsBaseRequirements facts && meetsOneRoute facts

/-- Returns the index of the first Draft whose requirements the player satisfies. -/
def findFirstSatisfiedDraft (history : List DraftFacts) : Option Nat :=
  history.findIdx? satisfiesRequirements

-- Art. X §1(b): "A player shall be eligible for selection in the first NBA
-- Draft with respect to which he has satisfied all applicable requirements".
/-- Returns whether §1(b), read literally, makes the player eligible for the Draft at the index. -/
def isEligibleLiterally (history : List DraftFacts) (draftIndex : Nat) : Bool :=
  findFirstSatisfiedDraft history == some draftIndex

-- Art. X §8(c): "An Early Entry player who is eligible to be selected in the
-- next NBA Draft pursuant to Section 1(b)(ii)(G) above shall be entitled to
-- withdraw from such Draft". "A player shall not be entitled to withdraw from
-- more than two (2) NBA Drafts."
/-- Returns the number of Drafts that the player may withdraw from under §8(c). -/
def countWithdrawableDrafts (history : List DraftFacts) : Nat :=
  ((List.range history.length).filter fun draftIndex =>
    isEligibleLiterally history draftIndex &&
      (history[draftIndex]?.map (·.hasRequestedEarlyEntry)).getD false).length

/-- A U.S. college freshman who declares as an Early Entry player each year. -/
def declaringFreshman (yearsInCollege : Nat) : DraftFacts :=
  { ageInDraftYear := 19 + yearsInCollege
    isInternationalPlayer := false
    seasonsSinceHighSchoolClass := 1 + yearsInCollege
    education := .none
    hasRenderedNonNbaServices := false
    hasRequestedEarlyEntry := true }

/-- A player who declares in three consecutive years. -/
def threeDeclarations : List DraftFacts :=
  [declaringFreshman 0, declaringFreshman 1, declaringFreshman 2]

/-- After a withdrawal from his first Draft, a re-declaring player is not eligible under §1(b). -/
theorem redeclared_player_is_not_eligible_literally :
    isEligibleLiterally threeDeclarations 0 = true ∧
    isEligibleLiterally threeDeclarations 1 = false ∧
    isEligibleLiterally threeDeclarations 2 = false := by
  decide

/-- At most one index of a duplicate-free list equals a fixed optional index. -/
theorem filter_matching_index_has_at_most_one (target : Option Nat)
    (extraTest : Nat → Bool) (indices : List Nat) (nodup : indices.Nodup) :
    (indices.filter fun draftIndex => (target == some draftIndex) && extraTest draftIndex).length
      ≤ 1 := by
  induction indices with
  | nil => simp
  | cons head tail ih =>
    have tailNodup := (List.nodup_cons.mp nodup).2
    have headFresh := (List.nodup_cons.mp nodup).1
    by_cases headMatches : target = some head
    · subst headMatches
      have tailEmpty : (tail.filter fun draftIndex =>
          (some head == some draftIndex) && extraTest draftIndex) = [] := by
        apply List.filter_eq_nil_iff.mpr
        intro other otherMem
        have different : head ≠ other := fun same => headFresh (same ▸ otherMem)
        simp [different]
      rw [List.filter_cons]
      split
      · simp only [List.length_cons, tailEmpty, List.length_nil]
        omega
      · simp only [tailEmpty, List.length_nil]
        omega
    · have notHead : (target == some head) = false := by simpa using headMatches
      rw [List.filter_cons]
      simp only [notHead, Bool.false_and]
      exact ih tailNodup

/-- Under the literal §1(b), no history allows more than one §8(c) withdrawal. -/
theorem literal_reading_allows_at_most_one_withdrawal (history : List DraftFacts) :
    countWithdrawableDrafts history ≤ 1 := by
  unfold countWithdrawableDrafts isEligibleLiterally
  exact filter_matching_index_has_at_most_one (findFirstSatisfiedDraft history)
    (fun draftIndex =>
      (history[draftIndex]?.map (fun facts => facts.hasRequestedEarlyEntry)).getD false)
    (List.range history.length) List.nodup_range

/-- §8(c)'s cap of two withdrawals is unreachable under the literal §1(b). -/
theorem second_withdrawal_is_unreachable :
    countWithdrawableDrafts threeDeclarations = 1 := by
  decide

/-! ## Age 22 for international players (Art. X §1(b)(ii)(F)) -/

/-- An international player in his 22 and 23 seasons, with no other route. -/
def internationalAtAge (age : Nat) : DraftFacts :=
  { ageInDraftYear := age
    isInternationalPlayer := true
    seasonsSinceHighSchoolClass := 0
    education := .none
    hasRenderedNonNbaServices := false
    hasRequestedEarlyEntry := false }

/-- Clause (F) is met at age 22 but not at 23, unlike clause (E)'s "at least". -/
theorem international_route_requires_exactly_twenty_two :
    satisfiesRequirements (internationalAtAge 22) = true ∧
    satisfiesRequirements (internationalAtAge 23) = false := by
  decide

/-- The gap in (F) is harmless here: the Draft at 22 is the first one he satisfies anyway. -/
theorem international_player_is_eligible_at_twenty_two :
    isEligibleLiterally [internationalAtAge 21, internationalAtAge 22, internationalAtAge 23] 1
      = true := by
  decide

end NbaCba.ArticleX.Eligibility
