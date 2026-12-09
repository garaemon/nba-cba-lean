import NbaCba.Core

/-!
# Required form, limitation on amendments, and allowable amendments

Formalizes Art. II §1-§3 and §5 of the CBA:

- §2(a)-(b): which sources of amendment each kind of Contract may use.
- §3(b): which performance benchmarks a bonus may use.
- §3(d): the payment schedules and the advance limits.
- §3(o): the sixteen-word deletion from UPC Paragraph 13(b).
- §3(r)-(s): Non-Guaranteed, Training Camp Contracts and Exhibit 10.

Money rounds down to a whole dollar wherever the CBA states no rule.
-/

namespace NbaCba.ArticleII.AllowableAmendments

open NbaCba

/-! ## §2: limitation on amendments -/

/-- The subsections of Art. II §3, each naming one kind of allowable UPC amendment. -/
-- Art. II §3(a)-(s)
inductive AllowableAmendment where
  | compensationExhibit1
  | lumpSumBonus
  | extraPromotionalAppearances
  | paymentSchedule
  | minimumSalaryExhibit1A
  | twoWayExhibit1B
  | tradeRestriction
  | tradeConsentWaiver
  | compensationProtection
  | priorInjuryExclusion
  | tradeBonus
  | otherActivities
  | physicalExam
  | paragraph7bSubstitution
  | paragraph13bDeletion
  | terminationAgreement
  | signAndTrade
  | trainingCampNonGuarantee
  | exhibit10
  deriving DecidableEq, Repr

/-- Every §3 subsection, in the order (a) through (s). -/
-- Art. II §3(a)-(s)
def listAllowableAmendments : List AllowableAmendment :=
  [.compensationExhibit1, .lumpSumBonus, .extraPromotionalAppearances, .paymentSchedule,
   .minimumSalaryExhibit1A, .twoWayExhibit1B, .tradeRestriction, .tradeConsentWaiver,
   .compensationProtection, .priorInjuryExclusion, .tradeBonus, .otherActivities,
   .physicalExam, .paragraph7bSubstitution, .paragraph13bDeletion, .terminationAgreement,
   .signAndTrade, .trainingCampNonGuarantee, .exhibit10]

/-- A provision of the CBA that may authorize an amendment to a UPC. -/
-- Art. II §2(a)-(b)
inductive AmendmentSource where
  | section3 (subsection : AllowableAmendment)
  | section6
  | section7d
  | section9
  | section10
  | section11
  | section12
  | articleVIISection7
  | articleXII
  deriving DecidableEq, Repr

/-- The kinds of Contract that §2(b) restricts separately. -/
-- Art. II §2(b)
inductive ContractClass where
  | standard
  | twoWay
  | withExhibit10
  deriving DecidableEq, Repr

/-- Holds when §2(a) lists the source among its exceptions. -/
-- Art. II §2(a)
def isListedInSection2a : AmendmentSource → Bool
  | .section11 => false
  | _ => true

/-- Holds when §2(b)(i) lets a Two-Way Contract use the §3 subsection. -/
-- Art. II §2(b)(i)
def isListedForTwoWay : AllowableAmendment → Bool
  | .twoWayExhibit1B | .compensationProtection | .priorInjuryExclusion
  | .otherActivities | .physicalExam | .paragraph7bSubstitution
  | .paragraph13bDeletion | .terminationAgreement | .trainingCampNonGuarantee => true
  | _ => false

/-- Holds when §2(b)(ii) lets a Contract containing an Exhibit 10 use the §3 subsection. -/
-- Art. II §2(b)(ii)
def isListedForExhibit10 : AllowableAmendment → Bool
  | .minimumSalaryExhibit1A | .tradeConsentWaiver | .priorInjuryExclusion
  | .otherActivities | .physicalExam | .paragraph7bSubstitution
  | .paragraph13bDeletion | .terminationAgreement | .trainingCampNonGuarantee
  | .exhibit10 => true
  | _ => false

/--
Holds when §2(b) leaves the source open to the class of Contract. §2(b) names
only §3 subsections and §11, so it closes every other source, including
Extensions (Art. VII §7) and options (Art. XII).
-/
-- Art. II §2(b)
def isOpenUnderSection2b : ContractClass → AmendmentSource → Bool
  | .standard, _ => true
  | .twoWay, .section3 subsection => isListedForTwoWay subsection
  | .twoWay, .section11 => true
  | .withExhibit10, .section3 subsection => isListedForExhibit10 subsection
  | .withExhibit10, .section11 => true
  | _, _ => false

/-- §2(b) keeps Extensions and option clauses out of Two-Way and Exhibit 10 Contracts. -/
-- Art. II §2(b), last sentence
theorem section2b_closesExtensionsAndOptions :
    isOpenUnderSection2b .twoWay .articleVIISection7 = false ∧
    isOpenUnderSection2b .twoWay .articleXII = false ∧
    isOpenUnderSection2b .withExhibit10 .articleVIISection7 = false ∧
    isOpenUnderSection2b .withExhibit10 .articleXII = false := by decide

/-- §2(b)(ii) lets an Exhibit 10 Contract carry an Exhibit 9, as the end of §3(s) says. -/
-- Art. II §2(b)(ii); §3(s), last paragraph
theorem exhibit10Contract_mayCarryExhibit9 :
    isOpenUnderSection2b .withExhibit10 (.section3 .trainingCampNonGuarantee) = true ∧
    isOpenUnderSection2b .withExhibit10 (.section3 .exhibit10) = true := by decide

/-! ## §3(d): payment schedules and advances -/

/-- The clauses of Art. II §11(a), by what each one does. -/
-- Art. II §11(a)(i)-(v)
inductive Section11aClause where
  /-- §11(a)(i): a Team may sign a Two-Way Contract. -/
  | twoWayContractEntitlement
  /-- §11(a)(ii): defines the amount of the Two-Way Player Salary. -/
  | twoWayPlayerSalaryAmount
  /-- §11(a)(iii): no bonuses, deferred compensation, or loans. -/
  | noBonusesOrLoans
  /-- §11(a)(iv): the required Exhibit 1B sentence. -/
  | exhibit1BSentence
  /-- §11(a)(v): an amendment that pays an Advance before November 1. -/
  | twoWayAdvance
  deriving DecidableEq, Repr

/-- Holds when the clause authorizes an amendment to the payment schedule. -/
-- Art. II §11(a)(i)-(v)
def authorizesPaymentScheduleAmendment : Section11aClause → Bool
  | .twoWayAdvance => true
  | _ => false

/-- The §11(a) clause that §3(d)(i) cites, "Section 11(a)(ii)". -/
-- Art. II §3(d)(i)
def section3diCitedClause : Section11aClause := .twoWayPlayerSalaryAmount

/--
§3(d)(i) allows, for a Season at or below the Minimum Player Salary, only the
amendment "described in Section 6(g) or Section 11(a)(ii)". §11(a)(ii) sets
the Two-Way Player Salary and describes no amendment. The Two-Way Advance is
§11(a)(v), and §2(a) does not list §11 as a source.
-/
-- Art. II §2(a), §3(d)(i), §11(a)(ii), §11(a)(v)
theorem section3di_citesClauseWithoutAmendment :
    authorizesPaymentScheduleAmendment section3diCitedClause = false ∧
    authorizesPaymentScheduleAmendment .twoWayAdvance = true ∧
    isListedInSection2a .section11 = false := by decide

/-- The payment schedules that §3(d)(ii)(y) allows above the Minimum Player Salary. -/
-- Art. II §3(d)(ii)(y); UPC ¶3(a)
inductive SemiMonthlySchedule where
  | twentyFourPayments
  | twelvePayments
  | thirtySixPayments
  deriving DecidableEq, Repr

/-- Returns the number of semi-monthly payments in the schedule. -/
-- Art. II §3(d)(ii)(y); UPC ¶3(a)
def countPayments : SemiMonthlySchedule → Nat
  | .twentyFourPayments => 24
  | .twelvePayments => 12
  | .thirtySixPayments => 36

/-- One Season's Base Compensation and the part protected for lack of skill and injury or illness. -/
-- Art. II §3(d)(z), §6(g), §11(a)(v)
structure AdvanceBasis where
  baseCompensation : Dollars
  protectedAmount : Dollars
  protectedWithinBase : protectedAmount.amount ≤ baseCompensation.amount

/-- Returns the Maximum Advance Amount for a Season above the Minimum Player Salary. -/
-- Art. II §3(d)(z)
def computeMaximumAdvanceAmount (basis : AdvanceBasis) : Dollars :=
  Dollars.min (Ratio.percent 80 |>.applyFloor basis.protectedAmount)
    (Ratio.percent 50 |>.applyFloor basis.baseCompensation)

/-- Returns the most of a Season's advance that may be paid before October 1. -/
-- Art. II §3(d)(z), proviso
def computePreOctoberAdvanceLimit (basis : AdvanceBasis) : Dollars :=
  Ratio.percent 25 |>.applyFloor basis.baseCompensation

/-- Returns the Minimum Player Salary Advance Limit. -/
-- Art. II §6(g)
def computeMinimumSalaryAdvanceLimit (basis : AdvanceBasis) : Dollars :=
  Dollars.min (Ratio.percent 80 |>.applyFloor basis.protectedAmount)
    (Ratio.perMille 75 |>.applyFloor basis.baseCompensation)

/-- The Maximum Advance Amount never exceeds half of the Base Compensation. -/
-- Art. II §3(d)(z)
theorem maximumAdvance_atMostHalfBase (basis : AdvanceBasis) :
    (computeMaximumAdvanceAmount basis).amount ≤ basis.baseCompensation.amount * 50 / 100 := by
  simp only [computeMaximumAdvanceAmount, Dollars.min, Ratio.applyFloor, Ratio.percent]
  exact Nat.min_le_right _ _

/-! ## §3(b): performance benchmarks -/

/-- The kinds of benchmark a lump sum performance bonus may name. -/
-- Art. II §3(b)(ii), §12(d); UPC ¶3(c)
inductive PerformanceBenchmark where
  /-- A fixed threshold on an official NBA statistic, such as free-throw percentage above 80%. -/
  | officialStatisticThreshold
  | generallyRecognizedLeagueHonor
  /-- Improvement over the player's previous Season. -/
  | improvementOverPriorSeason
  | unofficialStatistic
  | particularRegularSeasonGameOrSeries
  | standingAtInterimDate
  | finalStanding
  | playoffSeries
  | rosterDateOrGamesDressed
  deriving DecidableEq, Repr

/-- Holds when a §3(b)(ii) bonus may rest on the benchmark. -/
-- Art. II §3(b)(ii), §12(d); UPC ¶3(c)
def isPerformanceBenchmarkPermitted : PerformanceBenchmark → Bool
  | .officialStatisticThreshold | .generallyRecognizedLeagueHonor
  | .finalStanding | .playoffSeries => true
  | .improvementOverPriorSeason | .unofficialStatistic
  | .particularRegularSeasonGameOrSeries | .standingAtInterimDate
  | .rosterDateOrGamesDressed => false

/-- The §3(b) example: a free-throw threshold is allowed, an improvement over last Season is not. -/
-- Art. II §3(b), example
theorem freeThrowExample_matches :
    isPerformanceBenchmarkPermitted .officialStatisticThreshold = true ∧
    isPerformanceBenchmarkPermitted .improvementOverPriorSeason = false := by decide

/-! ## §3(o): deletion from UPC Paragraph 13(b) -/

/-- The first sentence of UPC Paragraph 13(b), as printed on PDF page A-13. -/
-- UPC ¶13(b)
def paragraph13bFirstSentence : String :=
  "The Player agrees that, during any year of this Contract, he will not make public " ++
  "appearances, participate in radio or television programs, permit his picture to be " ++
  "taken, write or sponsor newspaper or magazine articles, or sponsor commercial products " ++
  "without the written consent of the Team, which shall not be withheld except in the " ++
  "reasonable interests of the Team or the NBA."

/-- Splits characters at single spaces; `current` holds the reversed characters of the open word. -/
def splitWordsFrom : List Char → List Char → List String
  | [], current => [String.ofList current.reverse]
  | ' ' :: rest, current => String.ofList current.reverse :: splitWordsFrom rest []
  | character :: rest, current => splitWordsFrom rest (character :: current)

/-- Returns the words of a sentence, split at single spaces. -/
-- `String.splitOn` does not reduce in the kernel, so `decide` needs this structural version.
def splitWords (sentence : String) : List String := splitWordsFrom sentence.toList []

/--
The last sixteen words of the sentence are exactly the reasonableness clause,
so §3(o)(ii) leaves "without the written consent of the Team" standing.
-/
-- Art. II §3(o)(ii); UPC ¶13(b)
theorem section3o_deletesReasonablenessClause :
    (splitWords paragraph13bFirstSentence).drop
        ((splitWords paragraph13bFirstSentence).length - 16) =
      ["which", "shall", "not", "be", "withheld", "except", "in", "the", "reasonable",
       "interests", "of", "the", "Team", "or", "the", "NBA."] := by decide +kernel

/-! ## §3(r)-(s): training camp contracts and Exhibit 10 -/

/-- The Salary a one-Season training camp Contract provides. -/
-- Art. II §3(r)(i), §3(s)
inductive CampSalary where
  | minimumPlayerSalary
  | twoWayPlayerSalary
  | above (amount : Dollars)
  deriving DecidableEq, Repr

/--
The money terms of an Exhibit 10. §3(s)(ii) requires a Conversion Protection
Amount equal to the bonus whenever an Exhibit 10 Bonus exists, so a bonus
without equal protection cannot be written.
-/
-- Art. II §3(s)(i)-(ii)
inductive Exhibit10Money where
  | conversionOnly
  | conversionProtectionOnly (protection : Dollars)
  | bonusWithEqualProtection (bonus : Dollars)
  deriving DecidableEq, Repr

/-- The terms of a training camp Contract that §3(r) and §3(s) test. -/
-- Art. II §3(r)(i), §3(s)
structure CampContract where
  seasons : Nat
  salary : CampSalary
  /-- Any bonus other than an Exhibit 10 Bonus. -/
  hasOtherBonus : Bool
  /-- Protection agreed in an Exhibit 2 under §3(i). -/
  hasExhibit2Protection : Bool
  exhibit10 : Option Exhibit10Money
  deriving DecidableEq, Repr

/-- Returns the Exhibit 10 Bonus, if the Contract has one. -/
-- Art. II §3(s)(i)
def findExhibit10Bonus (contract : CampContract) : Option Dollars :=
  match contract.exhibit10 with
  | some (.bonusWithEqualProtection bonus) => some bonus
  | _ => none

/-- Holds when the Contract provides any bonus, the Exhibit 10 Bonus included. -/
-- Art. II §3(r)(i)
def providesAnyBonus (contract : CampContract) : Bool :=
  contract.hasOtherBonus || (findExhibit10Bonus contract).isSome

/-- Returns the Maximum Exhibit 10 Bonus Amount, rounded down to a whole dollar. -/
-- Art. II §3(s), "Maximum Exhibit 10 Bonus Amount"
def computeMaximumExhibit10Bonus (salaryCap2023 salaryCap : Dollars) : Dollars :=
  ⟨75_000 * salaryCap.amount / salaryCap2023.amount⟩

/-- Holds when an Exhibit 10 amount lies between $5,000 and the maximum. -/
-- Art. II §3(s)(i)-(ii)
def isExhibit10AmountInRange (maximum amount : Dollars) : Bool :=
  decide (5_000 ≤ amount.amount ∧ amount.amount ≤ maximum.amount)

/-- Holds when the Exhibit 10 money terms satisfy the ranges of §3(s). -/
-- Art. II §3(s)(i)-(ii)
def isExhibit10MoneyValid (maximum : Dollars) : Exhibit10Money → Bool
  | .conversionOnly => true
  | .conversionProtectionOnly protection => isExhibit10AmountInRange maximum protection
  | .bonusWithEqualProtection bonus => isExhibit10AmountInRange maximum bonus

/-- Holds when the Contract meets the one-Season, minimum-salary rule for Exhibit 10 Contracts. -/
-- Art. II §3(s), "No Team may [...] (b)"
def satisfiesExhibit10Rule (maximum : Dollars) (contract : CampContract) : Bool :=
  match contract.exhibit10 with
  | none => false
  | some money =>
    contract.seasons == 1 && contract.salary == .minimumPlayerSalary &&
      !contract.hasOtherBonus && !contract.hasExhibit2Protection &&
      isExhibit10MoneyValid maximum money

/-- Holds when the Contract is a Non-Guaranteed, Training Camp Contract under §3(r)(i). -/
-- Art. II §3(r)(i)
def satisfiesSection3rCondition (contract : CampContract) : Bool :=
  contract.seasons == 1 &&
    (contract.salary == .minimumPlayerSalary || contract.salary == .twoWayPlayerSalary) &&
    !providesAnyBonus contract && !contract.hasExhibit2Protection

/-- The 2023-24 Salary Cap (Art. VII §2(a)). -/
def salaryCap2023 : Dollars := 136_021_000

/-- A one-Season minimum Contract with the largest 2023-24 Exhibit 10 Bonus. -/
def typicalExhibit10CampContract : CampContract where
  seasons := 1
  salary := .minimumPlayerSalary
  hasOtherBonus := false
  hasExhibit2Protection := false
  exhibit10 := some (.bonusWithEqualProtection 75_000)

/--
The usual camp Contract meets every Exhibit 10 rule, yet it fails §3(r)(i)
because the Exhibit 10 Bonus is a bonus. So the Exhibit 9 that the last
paragraph of §3(s) allows alongside it is not "specifically permitted".
-/
-- Art. II §2(c), §3(r)(i), §3(s)
theorem exhibit9WithExhibit10Bonus_failsSection3r :
    satisfiesExhibit10Rule (computeMaximumExhibit10Bonus salaryCap2023 salaryCap2023)
        typicalExhibit10CampContract = true ∧
      satisfiesSection3rCondition typicalExhibit10CampContract = false := by decide

/-- Without an Exhibit 10 Bonus the same Contract qualifies under §3(r)(i). -/
-- Art. II §3(r)(i), §3(s)
theorem exhibit9WithoutBonus_satisfiesSection3r :
    satisfiesSection3rCondition { typicalExhibit10CampContract with exhibit10 := some .conversionOnly }
      = true := by decide

/-- The 2023-24 maximum is $75,000, and the 2024-25 Cap of $140,588,000 gives a non-whole amount. -/
-- Art. II §3(s), "Maximum Exhibit 10 Bonus Amount"
theorem maximumExhibit10Bonus_values :
    computeMaximumExhibit10Bonus salaryCap2023 salaryCap2023 = 75_000 ∧
      computeMaximumExhibit10Bonus salaryCap2023 140_588_000 = 77_518 ∧
      (75_000 * 140_588_000) % 136_021_000 ≠ 0 := by decide

/-- Returns the bonus that an Acquired Exhibit 10 is deemed to include. -/
-- Art. II §3(s)(i), "Acquired Exhibit 10"
def deemAcquiredExhibit10 : Exhibit10Money → Exhibit10Money
  | .conversionProtectionOnly protection => .bonusWithEqualProtection protection
  | money => money

/-- An Acquired Exhibit 10 stays valid: the deemed bonus equals a protection already in range. -/
-- Art. II §3(s)(i)-(ii)
theorem acquiredExhibit10_staysValid (maximum : Dollars) (money : Exhibit10Money) :
    isExhibit10MoneyValid maximum (deemAcquiredExhibit10 money) =
      isExhibit10MoneyValid maximum money := by
  cases money <;> rfl

end NbaCba.ArticleII.AllowableAmendments
