import NbaCba.Core

/-!
# Option clauses: permitted Options and ETOs

Formalizes Art. XII §1-§3: which Team Options, player Options, and Early
Termination Options (ETOs) a Player Contract may contain, and when a Contract
may be amended to add an ETO. The module also checks the ETO timing rule of
§2(b) against the Art. IX §1 maximum terms.

Art. I §1(ss) defines an Option as a right to extend a Contract beyond its
stated term, and Art. I §1(u) defines an ETO as a player's right to shorten
the stated term.
-/

namespace NbaCba.ArticleXII.OptionClauses

open NbaCba

/-! ## §1 and §2(a): Options -/

/-- The party in whose favor an Option runs. -/
-- Art. I §1(ss)
inductive OptionHolder where
  | team
  | player
  deriving DecidableEq, Repr

/-- The player who negotiates the Option, as §1(i) and §2(a)(i) distinguish players. -/
-- Art. XII §1(i), §2(a)(i)
inductive NegotiatingPlayer where
  | veteran
  | rookieOnRookieScaleContract
  | rookieOnOtherContract
  deriving DecidableEq, Repr

/-- The amounts that §1(iv) and §2(a)(iv) compare between the last stated year and the Option Year. -/
-- Art. XII §1(iv), §2(a)(iv)
structure YearAmounts where
  salaryExcludingIncentives : Dollars
  likelyBonuses : Dollars
  unlikelyBonuses : Dollars
  deriving DecidableEq, Repr

/--
Base Compensation protection in a player's Option Year and the Exhibit 2
language that §2(a) then requires: exactly one of (A) and (B).
-/
-- Art. XII §2(a), (A) and (B)
inductive PlayerOptionYearProtection where
  | unprotected
  /-- Protection survives a Team termination that precedes the exercise. -/
  | protectedWithLanguageA
  /-- A Team termination before the exercise relieves the Team of the Option Year. -/
  | protectedWithLanguageB
  deriving DecidableEq, Repr

/-- Whether the right to exercise is fixed at signing or depends on a negotiated condition. -/
-- Art. XII §3
inductive ExerciseRight where
  | fixedAtSigning
  | contingentOnNegotiatedCondition
  deriving DecidableEq, Repr

/-- The terms of an Option that §1 and §2(a) test. -/
-- Art. XII §1, §2(a)
structure OptionTerms where
  holder : OptionHolder
  negotiatingPlayer : NegotiatingPlayer
  specificallyNegotiated : Bool
  /-- Years the Option adds beyond the stated term. -/
  yearsBeyondStatedTerm : Nat
  exercisableOnlyOnce : Bool
  lastStatedYear : YearAmounts
  optionYear : YearAmounts
  /-- Whether every other term of the Option Year, except the payment schedule, matches the last stated year. -/
  otherTermsUnchanged : Bool
  signedWithSecondRoundPickException : Bool
  exerciseRight : ExerciseRight
  deriving Repr

/-- Holds when each Option Year amount is at least 100% of the matching last-year amount. -/
-- Art. XII §1(iv), §2(a)(iv)
def meetsHundredPercentFloor (lastYear optionYear : YearAmounts) : Prop :=
  lastYear.salaryExcludingIncentives ≤ optionYear.salaryExcludingIncentives ∧
  lastYear.likelyBonuses ≤ optionYear.likelyBonuses ∧
  lastYear.unlikelyBonuses ≤ optionYear.unlikelyBonuses

instance (lastYear optionYear : YearAmounts) :
    Decidable (meetsHundredPercentFloor lastYear optionYear) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/--
Holds when an Option satisfies §1 (Team) or §2(a) (player) and §3.

Rookie Scale Options fall under Art. VIII §1, which §1 excepts, so this
predicate rejects a Team Option negotiated with a Rookie on a Rookie Scale
Contract.
-/
-- Art. XII §1(i)-(v), §2(a)(i)-(v), §3
def isPermittedOption (terms : OptionTerms) : Prop :=
  terms.negotiatingPlayer ≠ .rookieOnRookieScaleContract ∧
  terms.specificallyNegotiated = true ∧
  terms.yearsBeyondStatedTerm ≤ 1 ∧
  terms.exercisableOnlyOnce = true ∧
  meetsHundredPercentFloor terms.lastStatedYear terms.optionYear ∧
  (terms.otherTermsUnchanged = true ∨
    (terms.holder = .team ∧ terms.signedWithSecondRoundPickException = true)) ∧
  terms.exerciseRight = .fixedAtSigning

instance (terms : OptionTerms) : Decidable (isPermittedOption terms) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _))

/-! ## §2(b): ETOs -/

/-- How the Contract that carries an ETO came about, as §2(b) distinguishes. -/
-- Art. XII §2(b)
inductive EtoOrigin where
  /-- The ETO is in the Contract as signed. -/
  | originalContract
  /-- An amendment during the original term, outside any Extension. -/
  | amendmentDuringOriginalTerm
  | veteranExtension
  | rookieScaleExtension
  deriving DecidableEq, Repr

/-- The terms of an ETO that §2(b) and §3 test. -/
-- Art. XII §2(b), §3; Art. I §1(v)
structure EtoTerms where
  origin : EtoOrigin
  exercisableOnlyOnce : Bool
  /-- The one-based Season of the Contract (or of the extended term) that is the Effective Season. -/
  effectiveSeasonNumber : Nat
  exerciseRight : ExerciseRight
  effectiveSeasonFixedAtSigning : Bool
  deriving Repr

/-- Returns whether §2(b) lets an ETO arise in the given way. -/
-- Art. XII §2(b), second to fourth sentences
def allowsEtoFrom : EtoOrigin → Bool
  | .originalContract => true
  | .amendmentDuringOriginalTerm => false
  | .veteranExtension => false
  | .rookieScaleExtension => true

/--
Holds when an ETO satisfies §2(b) and §3. "Takes effect no earlier than the
end of the fourth Season" puts the Effective Season at the fifth Season or
later.
-/
-- Art. XII §2(b), §3
def isPermittedEto (terms : EtoTerms) : Prop :=
  allowsEtoFrom terms.origin = true ∧
  terms.exercisableOnlyOnce = true ∧
  5 ≤ terms.effectiveSeasonNumber ∧
  terms.exerciseRight = .fixedAtSigning ∧
  terms.effectiveSeasonFixedAtSigning = true

instance (terms : EtoTerms) : Decidable (isPermittedEto terms) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _))

/-! ## Cross-check with Art. IX §1 maximum terms -/

/-- The Contract categories with distinct maximum terms in Art. IX §1. -/
-- Art. IX §1
inductive TermCategory where
  | standard
  | qualifyingVeteranWithPriorTeam
  /-- Counted from signing, so it includes the Season of the Rookie Scale Contract then running. -/
  | rookieScaleExtension
  | veteranExtension
  | designatedVeteranExtension
  deriving DecidableEq, Repr

/-- Returns the maximum number of Seasons, Option Years included, that Art. IX §1 allows. -/
-- Art. IX §1
def maximumSeasons : TermCategory → Nat
  | .standard => 4
  | .qualifyingVeteranWithPriorTeam => 5
  | .rookieScaleExtension => 6
  | .veteranExtension => 5
  | .designatedVeteranExtension => 6

/--
Returns the most Seasons in which an ETO's Effective Season can fall: the
Contract's Seasons, or for a Rookie Scale Extension, the Seasons of the
extended term (the six Seasons less the running Rookie Scale Season).
-/
-- Art. IX §1(b), §2; Art. XII §2(b)
def maximumSeasonsCountedForEto : TermCategory → Nat
  | .rookieScaleExtension => maximumSeasons .rookieScaleExtension - 1
  | category => maximumSeasons category

/--
A permitted ETO needs a Contract that can run five Seasons, so a Contract
limited to four Seasons by Art. IX §1 can never hold one. In practice ETOs fit
only Prior Team contracts of Qualifying Veteran Free Agents and Rookie Scale
Extensions; §2(b) bars them in Veteran Extensions.
-/
theorem standardContractCannotHoldPermittedEto (terms : EtoTerms)
    (permitted : isPermittedEto terms) :
    maximumSeasonsCountedForEto .standard < terms.effectiveSeasonNumber := by
  obtain ⟨_, _, atLeastFifth, _, _⟩ := permitted
  simp only [maximumSeasonsCountedForEto, maximumSeasons]
  omega

/-- A Rookie Scale Extension leaves exactly one Season, the fifth of the extended term, for an ETO. -/
theorem rookieScaleExtensionEtoFallsInFifthExtendedSeason (terms : EtoTerms)
    (permitted : isPermittedEto terms)
    (withinTerm : terms.effectiveSeasonNumber ≤ maximumSeasonsCountedForEto .rookieScaleExtension) :
    terms.effectiveSeasonNumber = 5 := by
  obtain ⟨_, _, atLeastFifth, _, _⟩ := permitted
  simp only [maximumSeasonsCountedForEto, maximumSeasons] at withinTerm
  omega

end NbaCba.ArticleXII.OptionClauses
