import NbaCba.Core

/-!
# Length of Player Contracts (Art. IX)

This module models the maximum term of a Player Contract or Extension
(Art. IX §1) and the way Seasons are counted from the signing date
(Art. IX §2, which repeats Art. VII §9(a)(1)).

A term is the number of Seasons that the instrument covers, counted from the
date of signing. It is the Seasons counted at signing (the current or the
just-completed Season, when §2 counts one) plus the Seasons that start after
the signing.

Findings are recorded in `docs/findings/conduct-term-and-draft.md`. This
module yields no finding; its theorems record the cross-checks that pass.
-/

namespace NbaCba.ArticleIX.ContractLength

open NbaCba

-- Art. IX §1
/-- The categories of Player Contract and Extension that Art. IX §1 limits differently. -/
inductive TermCategory where
  /-- Any Player Contract not listed below: the four-Season default. -/
  | general
  /-- §1(a): a Player Contract between a Qualifying Veteran Free Agent and his Prior Team. -/
  | qualifyingVeteranWithPriorTeam
  /-- §1(b): an Extension of a Rookie Scale Contract. -/
  | rookieScaleExtension
  /-- §1(c): a Veteran Extension under Art. VII §7(a), other than a Designated
  Veteran Player Extension. -/
  | veteranExtension
  /-- §1(d): a Designated Veteran Player Extension. -/
  | designatedVeteranExtension
  deriving DecidableEq, Repr

-- Art. IX §1: "up to but no more than" versus "must cover".
/-- A bound on the number of Seasons covered from the signing date. -/
inductive TermLimit where
  | atMost (seasons : Nat)
  | exactly (seasons : Nat)
  deriving DecidableEq, Repr

-- Art. IX §1
/-- Returns the term limit that Art. IX §1 sets for a category. -/
def computeTermLimit : TermCategory → TermLimit
  | .general => .atMost 4
  | .qualifyingVeteranWithPriorTeam => .atMost 5
  | .rookieScaleExtension => .atMost 6
  | .veteranExtension => .atMost 5
  | .designatedVeteranExtension => .exactly 6

/-- Returns whether a term in Seasons meets a limit. -/
def meetsLimit (limit : TermLimit) (seasons : Nat) : Bool :=
  match limit with
  | .atMost bound => seasons ≤ bound
  | .exactly bound => seasons == bound

-- Art. IX §2; Art. VII §9(a)(1)
/-- Whether the instrument is a new Player Contract or an Extension. -/
inductive Instrument where
  | contract
  | extension
  deriving DecidableEq, Repr

-- Art. I §1(ooo): a Season runs from training camp through the NBA Finals.
/-- Where in the year the instrument is signed. -/
inductive SigningMoment where
  /-- From July 1 until the next Season begins. -/
  | beforeSeason
  /-- After the Season began and before it ended. -/
  | duringSeason
  /-- After the Season ended and on or before the following June 30. -/
  | afterSeasonThroughJuneThirty
  deriving DecidableEq, Repr

-- Art. IX §2
/-- Returns the number of current or just-completed Seasons that §2 counts at signing. -/
def countSeasonsAtSigning : Instrument → SigningMoment → Nat
  | _, .beforeSeason => 0
  | _, .duringSeason => 1
  | .extension, .afterSeasonThroughJuneThirty => 1
  | .contract, .afterSeasonThroughJuneThirty => 0

/-- Returns the term counted under §2: Seasons counted at signing plus later Seasons. -/
def countTerm (instrument : Instrument) (moment : SigningMoment)
    (laterSeasons : Nat) : Nat :=
  countSeasonsAtSigning instrument moment + laterSeasons

/-- Returns whether Art. IX permits the term. -/
def isTermPermitted (category : TermCategory) (instrument : Instrument)
    (moment : SigningMoment) (laterSeasons : Nat) : Bool :=
  meetsLimit (computeTermLimit category) (countTerm instrument moment laterSeasons)

/-- An Extension of a Contract whose original term ends with the current Season. -/
structure FinalYearExtension where
  moment : SigningMoment
  newSeasons : Nat
  deriving DecidableEq, Repr

/-- Returns the Seasons of the original term that start after the signing.

Before the Season, the final Season of the original term is still ahead.
During or after it, the final Season is the one that §2 counts at signing. -/
def countRemainingOriginalSeasons : SigningMoment → Nat
  | .beforeSeason => 1
  | .duringSeason => 0
  | .afterSeasonThroughJuneThirty => 0

/-- Returns the counted term of a final-year Extension. -/
def countFinalYearExtensionTerm (extension : FinalYearExtension) : Nat :=
  countTerm .extension extension.moment
    (countRemainingOriginalSeasons extension.moment + extension.newSeasons)

/-- A final-year Veteran Extension adds at most four new Seasons, whenever it is signed.

§2's June rule counts the just-completed Season, so a June signing gives the
same number of new Seasons as a signing during the Season or in the summer. -/
theorem veteran_extension_adds_at_most_four_new_seasons
    (extension : FinalYearExtension) :
    meetsLimit (computeTermLimit .veteranExtension)
        (countFinalYearExtensionTerm extension) = true ↔
      extension.newSeasons ≤ 4 := by
  cases extension with
  | mk moment newSeasons =>
    cases moment <;>
      simp [meetsLimit, computeTermLimit, countFinalYearExtensionTerm, countTerm,
        countSeasonsAtSigning, countRemainingOriginalSeasons] <;> omega

-- Art. VII §7(b)(1): the window opens on the last day of the Moratorium
-- Period, so a Rookie Scale Extension is signed before the fourth Season or
-- during it.
/-- A Rookie Scale Extension signed before the fourth Season may add up to five new Seasons. -/
theorem rookie_scale_extension_adds_up_to_five_new_seasons (newSeasons : Nat) :
    isTermPermitted .rookieScaleExtension .extension .beforeSeason (1 + newSeasons)
      = true ↔ newSeasons ≤ 5 := by
  simp [isTermPermitted, meetsLimit, computeTermLimit, countTerm,
    countSeasonsAtSigning]
  omega

-- Art. II §7(g): a 5th Year Eligible Player's Rookie Scale Extension above
-- 25% of the Cap "must be for at least four (4) Seasons (excluding any Option
-- Year) and ... excluding the last Season covered by the player's Rookie
-- Scale Contract".
/-- Art. II §7(g)'s four-Season minimum fits inside Art. IX §1(b)'s six-Season maximum. -/
theorem higher_max_rookie_extension_minimum_fits_maximum :
    isTermPermitted .rookieScaleExtension .extension .beforeSeason (1 + 4) = true ∧
    isTermPermitted .rookieScaleExtension .extension .duringSeason 4 = true := by
  decide

-- Art. I §1(r): a Designated Veteran Player Extension "covers six (6)
-- Seasons from the date the Extension is signed". Art. VII §7(a)(1) allows
-- signing only in the off-season, before the final Season of the contract.
/-- Art. I §1(r) and Art. IX §1(d) agree: an off-season DVPE adds exactly five new Seasons. -/
theorem designated_veteran_extension_adds_exactly_five_new_seasons
    (newSeasons : Nat) :
    isTermPermitted .designatedVeteranExtension .extension .beforeSeason
      (1 + newSeasons) = true ↔ newSeasons = 5 := by
  simp [isTermPermitted, meetsLimit, computeTermLimit, countTerm,
    countSeasonsAtSigning]
  omega

-- Art. VII §8(e)(2)(iii): an extend-and-trade Extension signed on or after the
-- first day of 2024-25 "may [not] cover more than four (4) Seasons from the
-- date the Extension is signed".
/-- The extend-and-trade limit is shorter than §1(c), as Art. IX §1's opening proviso allows. -/
theorem extend_and_trade_limit_is_stricter (term : Nat) :
    term ≤ 4 →
      meetsLimit (computeTermLimit .veteranExtension) term = true := by
  intro withinTradeLimit
  simp [meetsLimit, computeTermLimit]
  omega

/-- A Contract signed after the Season ends but before June 30 counts no current Season. -/
example : countSeasonsAtSigning .contract .afterSeasonThroughJuneThirty = 0 := rfl

end NbaCba.ArticleIX.ContractLength
