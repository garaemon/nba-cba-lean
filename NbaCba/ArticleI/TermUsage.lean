import NbaCba.ArticleI.Definitions
import NbaCba.ArticleVII.TeamSalary

/-!
# Undefined and doubly defined terms (Art. I §1)

This module checks two things against the Art. I §1 table of
`NbaCba.ArticleI.Definitions`:

- Capitalized terms that the CBA body uses as defined terms but that neither
  Art. I nor any other Article defines.
- Terms that Art. I defines and that another Article defines again.

A throwaway scan of `docs/nba_cba.md` listed capitalized phrases that never
appear in quotation marks. Each candidate was then searched for in all
Articles, because many terms are defined locally. `localDefinitions` lists the
local definitions that the candidates were checked against.

Findings are recorded in `docs/findings/definitions-and-free-agency-rules.md`.
-/

namespace NbaCba.ArticleI.TermUsage

open NbaCba
open NbaCba.ArticleI.Definitions
open NbaCba.ArticleVII.TeamSalary

/-! ## Undefined terms -/

/-- A term defined outside Art. I, with the provision that defines it. -/
structure LocalDefinition where
  term : String
  source : String
  deriving Repr

/-- Local definitions found while checking candidate undefined terms. -/
def localDefinitions : List LocalDefinition := [
  ⟨"10-Day Contract", "Art. II §9"⟩,
  ⟨"Rest-of-Season Contract", "Art. II §10"⟩,
  ⟨"Higher Max Criteria", "Art. II §7(a)(i)"⟩,
  ⟨"Maximum Two-Way Protection Amount", "Art. II §11(c)(ii)"⟩,
  ⟨"Tax Level", "Art. VII §2(a)(4)(ii)"⟩,
  ⟨"Applicable Apron Level", "Art. VII §2(e)"⟩,
  ⟨"Free Agent Amounts", "Art. VII §4(d)"⟩,
  ⟨"Right of First Refusal", "Art. XI §1(d)"⟩,
  ⟨"Starter Criteria", "Art. XI §1(e)(ii)(A)"⟩,
  ⟨"Maximum Qualifying Offer", "Art. XI §4(a)(ii)"⟩,
  ⟨"Offer Sheet", "Art. XI §5(b)"⟩,
  ⟨"First Contract", "Art. XXVII §1(a)"⟩,
  ⟨"Full Waiver Claim", "Art. XXII §11(i)"⟩]

/-- Returns whether Art. I or a listed local definition defines the term. -/
def isDefinedTerm (term : String) : Bool :=
  definitionTable.any (·.terms.contains term) || localDefinitions.any (·.term == term)

-- Art. VII §4(d)(5): "at no time shall a player's Free Agent Amount exceed the
-- Maximum Player Salary applicable to such player". Art. XIII §1(a) also lists
-- "the Maximum Player Salary".
/-- Finding: "Maximum Player Salary" is undefined. Art. I defines only "Maximum
Annual Salary" (gg) and, for the floor, "Minimum Player Salary" (kk). -/
theorem maximumPlayerSalary_is_undefined :
    isDefinedTerm "Maximum Player Salary" = false ∧
      isDefinedTerm "Maximum Annual Salary" = true ∧
      isDefinedTerm "Minimum Player Salary" = true := by
  decide +kernel

-- Art. VII §6(k)(2), §6(k)(3): "the foregoing amounts shall be those as set
-- forth in the Minimum Annual Scale for the Salary Cap Year in which the
-- Contract is signed".
/-- Editorial: "Minimum Annual Scale" is undefined; Art. I §1(jj) defines
"Minimum Annual Salary Scale". -/
theorem minimumAnnualScale_is_undefined :
    isDefinedTerm "Minimum Annual Scale" = false ∧
      isDefinedTerm "Minimum Annual Salary Scale" = true := by
  decide +kernel

/-! ## What the undefined "Maximum Player Salary" changes -/

/-- Readings of "the Maximum Player Salary applicable to such player". -/
inductive MaximumPlayerSalaryReading where
  /-- The Art. II §7(a) tier maximum for the player's Years of Service. -/
  | tierMaximum
  /-- The higher Designated Veteran Player Contract maximum of Art. II §7(a)(ii),
  since only the Prior Team holds the Free Agent Amount. -/
  | designatedVeteranMaximum
  /-- No such amount exists, so the cap does not apply. -/
  | noCap
  deriving DecidableEq, Repr

/-- The 2023-24 Salary Cap, $136,021,000. -/
def salaryCap2023 : Nat := 136_021_000

/-- Returns the cap on the Free Agent Amount under a reading, for a player with
seven to nine Years of Service who meets the Higher Max Criteria. -/
def selectMaximum : MaximumPlayerSalaryReading → Dollars
  | .tierMaximum => ⟨salaryCap2023 * 30 / 100⟩
  | .designatedVeteranMaximum => ⟨salaryCap2023 * 35 / 100⟩
  | .noCap => ⟨1_000_000_000⟩

/-- Illustrative bounds for a player paid well above every minimum. -/
def boundsUnder (reading : MaximumPlayerSalaryReading) : FreeAgentBounds :=
  ⟨⟨11_000_000⟩, ⟨2_000_000⟩, ⟨2_000_000⟩, selectMaximum reading⟩

/-- A Qualifying Veteran Free Agent with 8 Years of Service, a $32 million
prior Salary, and the Higher Max Criteria (a Designated Veteran Player
Contract candidate) has a $48 million 150% Free Agent Amount before the cap.
The three readings give three different Team Salary charges. -/
theorem maximumPlayerSalary_reading_changes_cap_hold :
    computeFreeAgentAmount .qualifying ⟨32_000_000⟩ (boundsUnder .tierMaximum) =
        ⟨40_806_300⟩ ∧
      computeFreeAgentAmount .qualifying ⟨32_000_000⟩
          (boundsUnder .designatedVeteranMaximum) = ⟨47_607_350⟩ ∧
      computeFreeAgentAmount .qualifying ⟨32_000_000⟩ (boundsUnder .noCap) =
        ⟨48_000_000⟩ := by
  decide

/-! ## Terms defined twice -/

/-- How a second definition of an Art. I term relates to Art. I. -/
inductive DuplicateVerdict where
  /-- The second definition says the same thing as Art. I. -/
  | sameMeaning
  /-- The second definition differs, but its text limits it to its own Article
  or Section. -/
  | scopedOverride
  deriving DecidableEq, Repr

/-- A term that Art. I defines and that another provision defines again. -/
structure DuplicateDefinition where
  term : String
  articleILabel : String
  source : String
  verdict : DuplicateVerdict
  deriving Repr

-- Art. IV §2: "the term 'Compensation' shall have the meaning set forth in the
-- 401(k) Plan and not Article I". Art. XXXIII §1: "As used in this
-- Article XXXIII".
/-- Every second definition of an Art. I term found by the scan. -/
def duplicateDefinitions : List DuplicateDefinition := [
  ⟨"Basketball Related Income", "h", "Art. VII §1(a)(1)", .sameMeaning⟩,
  ⟨"Compensation", "k", "Art. IV §2", .scopedOverride⟩,
  ⟨"NBAGL", "oo", "Art. VII §1(a)", .sameMeaning⟩,
  ⟨"Qualifying Offer", "xx", "Art. XI §1(e)(i)", .sameMeaning⟩,
  ⟨"Standard NBA Contract", "qqq", "Art. II §11(f)", .sameMeaning⟩,
  ⟨"Standard NBA Contract Conversion Option", "rrr", "Art. II §11(f)", .sameMeaning⟩,
  ⟨"Two-Way Contract", "yyy", "Art. II §11(a)(i)", .sameMeaning⟩,
  ⟨"Two-Way Player", "aaaa", "Art. II §11(a)(i)", .sameMeaning⟩,
  ⟨"Two-Way Player Conversion Option", "cccc", "Art. II §11(h)", .sameMeaning⟩,
  ⟨"Veteran Player", "gggg", "Art. XXXIII §1(w)", .scopedOverride⟩]

/-- Every duplicated term is indeed an Art. I term of the named item. -/
theorem duplicates_name_article_one_items :
    duplicateDefinitions.all (fun duplicate =>
      definitionTable.any fun entry =>
        entry.label == duplicate.articleILabel && entry.terms.contains duplicate.term) =
      true := by
  decide +kernel

-- Art. I §1(gggg): a Veteran "has signed at least one Player Contract".
/-- Returns whether a person is a Veteran under Art. I. -/
def isArticleIVeteran (playerContractsSigned : Nat) : Bool := 1 ≤ playerContractsSigned

-- Art. XXXIII §1(w): "any player who is not a First-Year Player".
/-- Returns whether a player is a Veteran Player under Art. XXXIII. -/
def isArticleXXXIIIVeteran (isFirstYearPlayer : Bool) : Bool := !isFirstYearPlayer

/-- The two meanings of "Veteran Player" differ for a rookie under his first
Contract. Art. XXXIII limits its meaning to that Article, so no conflict
arises. -/
theorem veteranPlayer_meanings_differ_for_first_year_player :
    isArticleIVeteran 1 = true ∧ isArticleXXXIIIVeteran true = false := by
  decide

end NbaCba.ArticleI.TermUsage
