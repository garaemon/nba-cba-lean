import NbaCba.Core
import NbaCba.ArticleVII.CapLevels

/-!
# Basketball Related Income

Formalizes the definition of BRI in Art. VII §1(a)-(f) and the expense ratios
of Exhibit D:

- §1(a)(1)-(3): the twenty listed inclusions, the twenty-four listed
  exclusions, and their inclusion percentages.
- §1(a)(1)(xviii): Net Licensing Revenues and Incremental Content Expenses.
- §1(a)(6)(ii), (v): the League category ratios and the 11.1% uniform cap.
- §1(b)(1)-(2): amortization of lump sum payments.
- §1(c)-(e): Projected BRI and Local Expansion Team BRI.

The content expense amortization of §1(a)(6)(vi) lives in
`NbaCba.ArticleVII.BriContentAmortization`.

See `docs/findings/basketball-related-income.md`.
-/

namespace NbaCba.ArticleVII.BasketballRelatedIncome

open NbaCba

/-! ## §1(a)(1)-(2): the listed categories -/

/-- The revenue categories that §1(a)(1)(i)-(xx) lists as included in BRI. -/
-- Art. VII §1(a)(1)(i)-(xx)
inductive IncludedCategory where
  | regularSeasonGate
  | broadcast
  | exhibitionGames
  | playoffGate
  | arenaSalesAndSponsorships
  | fixedArenaSignage
  | luxurySuites
  | arenaNamingRights
  | leagueEntityProceeds
  | premiumSeatLicenses
  | practiceFacilityNamingRights
  | transferredRevenueRights
  | gambling
  | championshipParade
  | arenaToursAndAtms
  | playerPrivilegeTax
  | internationalGamePayments
  | netLicensing
  | arenaPlazaNamingRights
  | specifiedDataValue
  deriving DecidableEq, Repr

/-- The revenue categories that §1(a)(2)(i)-(xxiv) lists as excluded from BRI. -/
-- Art. VII §1(a)(2)(i)-(xxiv)
inductive ExcludedCategory where
  | playerContractAssignment
  | assetSalesAndFinancing
  | expansionAndRelocationFees
  | dues
  | capitalContributions
  | finesAndSuspensionWithholding
  | revenueSharing
  | interestIncome
  | insuranceRecoveries
  | realEstate
  | arenaConstructionValue
  | relocationInducements
  | designatedSharePayments
  | ownerDistributions
  | previouslyExcludedCategories
  | groupLicenseAndThirdPartyRepresentation
  | charitableFundraising
  | otherLeagues
  | teamPhysicalAssets
  | concessionaireConstructionValue
  | businessesOutsideArena
  | operationalGoodsDiscountsWaivedFees
  | dataValue
  | marketingUtilizationClauses
  deriving DecidableEq, Repr

/--
Classifies a revenue item as included or excluded. A sum type makes an item
that is both included and excluded unrepresentable. §1(a)(3)(i)(B) says the
two lists are not exhaustive, so an unlisted item has no classification here.
-/
-- Art. VII §1(a)(1)-(3)
inductive ListedCategory where
  | included (category : IncludedCategory)
  | excluded (category : ExcludedCategory)
  deriving DecidableEq, Repr

/-- All twenty included categories in the order of the text. -/
def allIncludedCategories : List IncludedCategory :=
  [.regularSeasonGate, .broadcast, .exhibitionGames, .playoffGate,
    .arenaSalesAndSponsorships, .fixedArenaSignage, .luxurySuites, .arenaNamingRights,
    .leagueEntityProceeds, .premiumSeatLicenses, .practiceFacilityNamingRights,
    .transferredRevenueRights, .gambling, .championshipParade, .arenaToursAndAtms,
    .playerPrivilegeTax, .internationalGamePayments, .netLicensing,
    .arenaPlazaNamingRights, .specifiedDataValue]

/-- All twenty-four excluded categories in the order of the text. -/
def allExcludedCategories : List ExcludedCategory :=
  [.playerContractAssignment, .assetSalesAndFinancing, .expansionAndRelocationFees, .dues,
    .capitalContributions, .finesAndSuspensionWithholding, .revenueSharing,
    .interestIncome, .insuranceRecoveries, .realEstate, .arenaConstructionValue,
    .relocationInducements, .designatedSharePayments, .ownerDistributions,
    .previouslyExcludedCategories, .groupLicenseAndThirdPartyRepresentation,
    .charitableFundraising, .otherLeagues, .teamPhysicalAssets,
    .concessionaireConstructionValue, .businessesOutsideArena,
    .operationalGoodsDiscountsWaivedFees, .dataValue, .marketingUtilizationClauses]

/--
The ranges that §1(a)(3) cites, "(i) through (xx)" and "(i) through (xxiv)",
match the lengths of the two lists, and neither list repeats a category.
-/
-- Art. VII §1(a)(3)
theorem listRangesMatchSection3 :
    allIncludedCategories.length = 20 ∧ allExcludedCategories.length = 24 ∧
    allIncludedCategories.Nodup ∧ allExcludedCategories.Nodup := by
  decide

/-! ## Inclusion percentages and the BRI sum -/

/--
Returns the percentage of net proceeds that BRI includes. Items (vi), (vii),
(viii), (xi), and (xv) take 50% of gross proceeds net of 50% of Taxes and
expenses, which equals 50% of the net amount. Item (xix) takes 25%.
-/
-- Art. VII §1(a)(1)(i)-(xx)
def computeInclusionPercent : IncludedCategory → Nat
  | .fixedArenaSignage | .luxurySuites | .arenaNamingRights
  | .practiceFacilityNamingRights | .arenaToursAndAtms => 50
  | .arenaPlazaNamingRights => 25
  | _ => 100

/-- One revenue item of a Salary Cap Year with its listed category. -/
-- Art. VII §1(a)(1)
structure RevenueItem where
  category : ListedCategory
  /-- Proceeds net of Taxes and reasonable and customary expenses. -/
  netProceeds : Dollars
  deriving Repr

/-- Returns the amount that one item adds to BRI; excluded items add nothing. -/
-- Art. VII §1(a)(1)-(2)
def computeIncludedAmount (item : RevenueItem) : Dollars :=
  match item.category with
  | .included category => (Ratio.percent (computeInclusionPercent category)).applyFloor
      item.netProceeds
  | .excluded _ => ⟨0⟩

/-- Returns BRI as the sum of the included amounts of the listed items. -/
-- Art. VII §1(a)(1)
def computeListedBri (items : List RevenueItem) : Dollars :=
  items.foldl (fun total item => total + computeIncludedAmount item) ⟨0⟩

/-! ## §1(a)(6)(v): which items net Taxes before the uniform cap -/

/-- How an included category treats Taxes in its own text. -/
inductive TaxTreatment where
  /-- The item is "net of Taxes" separately from its expenses. -/
  | nettedSeparately
  /-- The item nets "expenses (including Taxes)", so Taxes are expenses. -/
  | withinExpenses
  /-- The item does not mention Taxes. -/
  | notMentioned
  deriving DecidableEq, Repr

/-- Returns the Tax treatment that each item of §1(a)(1) states. -/
-- Art. VII §1(a)(1)(i)-(xx)
def computeTaxTreatment : IncludedCategory → TaxTreatment
  | .regularSeasonGate | .exhibitionGames | .playoffGate | .fixedArenaSignage
  | .luxurySuites | .arenaNamingRights | .premiumSeatLicenses
  | .practiceFacilityNamingRights | .gambling | .championshipParade | .netLicensing
  | .arenaPlazaNamingRights => .nettedSeparately
  | .arenaSalesAndSponsorships | .leagueEntityProceeds | .arenaToursAndAtms
  | .specifiedDataValue => .withinExpenses
  | .broadcast | .transferredRevenueRights | .playerPrivilegeTax
  | .internationalGamePayments => .notMentioned

/-- The items whose Taxes come off before the 11.1% cap, in the order §1(a)(6)(v) lists them. -/
-- Art. VII §1(a)(6)(v): "Sections 1(a)(1)(i), (iii), (vi), (vii), (viii), (x), (xi),
-- (xiii), (xiv), (xviii), and (xix)"
def taxesBeforeCapItems : List IncludedCategory :=
  [.regularSeasonGate, .exhibitionGames, .fixedArenaSignage, .luxurySuites,
    .arenaNamingRights, .premiumSeatLicenses, .practiceFacilityNamingRights, .gambling,
    .championshipParade, .netLicensing, .arenaPlazaNamingRights]

/--
The §1(a)(6)(v) list is exactly the set of items that net Taxes separately,
except playoff gate receipts, which the uniform cap does not reach.
-/
theorem taxesBeforeCapListIsConsistent :
    allIncludedCategories.all (fun category =>
      category == .playoffGate ||
        (taxesBeforeCapItems.contains category
          == (computeTaxTreatment category == .nettedSeparately))) = true := by
  decide

/-! ## Exhibit D -/

/-- The sub-categories of League-related entity proceeds in §1(a)(1)(ix). -/
-- Art. VII §1(a)(1)(ix)(A)-(F)
inductive LeagueCategory where
  | internationalTelevision
  | sponsorships
  | nbaEntertainment
  | allStarGame
  | otherSpecialEvents
  | otherSources
  deriving DecidableEq, Repr

/-- Returns the Exhibit D ratio of expenses to revenues, in percent, if Exhibit D sets one. -/
-- Exhibit D, "League Expenses, Article VII, Section 1(a)(1)(ix)" (PDF p. D-1)
def findExhibitDRatio : LeagueCategory → Option Nat
  | .sponsorships => some 19
  | .nbaEntertainment => some 35
  | .internationalTelevision => some 22
  | .otherSpecialEvents => some 100
  | .allStarGame => none
  | .otherSources => none

/-- The uniform Team and Related Party expense cap, 11.1%. -/
-- Art. VII §1(a)(6)(v); Exhibit D, "Uniform Expense Cap 11.1%"
def uniformExpenseCap : Ratio := Ratio.perMille 111

/-! ## §1(a)(6)(v): per Team or aggregate cap -/

/-- One Team's capped revenues and expenses for a Salary Cap Year, after Taxes. -/
-- Art. VII §1(a)(6)(v)
structure TeamCappedLine where
  cappedRevenues : Dollars
  cappedExpenses : Dollars
  deriving Repr

/-- Returns the expenses allowed against some revenues: at most 11.1% of them. -/
-- Art. VII §1(a)(6)(v)
def computeAllowedExpenses (revenues expenses : Dollars) : Dollars :=
  Dollars.min expenses (uniformExpenseCap.applyFloor revenues)

/-- Returns the capped-category BRI when each Team's expenses are capped separately. -/
-- Art. VII §1(a)(6)(v), per-Team reading
def computeCappedBriPerTeam (teams : List TeamCappedLine) : Dollars :=
  teams.foldl (fun total team =>
    total + (team.cappedRevenues - computeAllowedExpenses team.cappedRevenues
      team.cappedExpenses)) ⟨0⟩

/-- Returns the capped-category BRI when all Teams' expenses are capped together. -/
-- Art. VII §1(a)(6)(v), league-wide reading of "aggregate"
def computeCappedBriAggregate (teams : List TeamCappedLine) : Dollars :=
  let totalRevenues := teams.foldl (fun total team => total + team.cappedRevenues) ⟨0⟩
  let totalExpenses := teams.foldl (fun total team => total + team.cappedExpenses) ⟨0⟩
  totalRevenues - computeAllowedExpenses totalRevenues totalExpenses

/--
For two Teams, the per-Team reading never yields less BRI than the
league-wide reading, because Teams below the cap cannot lend their unused
room to Teams above it.
-/
theorem perTeamReading_neverLowerForTwoTeams (first second : TeamCappedLine) :
    computeCappedBriAggregate [first, second] ≤ computeCappedBriPerTeam [first, second] := by
  obtain ⟨⟨firstRevenues⟩, ⟨firstExpenses⟩⟩ := first
  obtain ⟨⟨secondRevenues⟩, ⟨secondExpenses⟩⟩ := second
  show (0 + firstRevenues + secondRevenues)
      - Nat.min (0 + firstExpenses + secondExpenses)
          ((0 + firstRevenues + secondRevenues) * 111 / 1000)
    ≤ 0 + (firstRevenues - Nat.min firstExpenses (firstRevenues * 111 / 1000))
      + (secondRevenues - Nat.min secondExpenses (secondRevenues * 111 / 1000))
  simp only [Nat.min_def]
  split <;> split <;> split <;> omega

/--
Two Teams with $500 million of capped revenues each: one spends 15%, the other
7%. The per-Team reading disallows $19.5 million; the aggregate reading
disallows nothing.
-/
theorem perTeamAndAggregateReadingsDiffer :
    computeCappedBriPerTeam [⟨⟨500_000_000⟩, ⟨75_000_000⟩⟩, ⟨⟨500_000_000⟩, ⟨35_000_000⟩⟩]
        = ⟨909_500_000⟩ ∧
    computeCappedBriAggregate [⟨⟨500_000_000⟩, ⟨75_000_000⟩⟩, ⟨⟨500_000_000⟩, ⟨35_000_000⟩⟩]
        = ⟨890_000_000⟩ := by
  decide

/-! ## §1(a)(1)(xviii): Net Licensing Revenues -/

/-- Total deductible Team Content Expenses for 2021-22. -/
-- Art. VII §1(a)(1)(xviii): "(i.e., $78,862,052)"
def baselineTeamContentExpenses : Nat := 78_862_052

/-- Returns the baseline grown at 3% per year, compounded, rounded down. -/
-- Art. VII §1(a)(1)(xviii): "growing at a rate of three percent (3%) per Salary Cap
-- Year, compounded"
def computeGrownBaseline (yearsAfter2021 : Nat) : Nat :=
  baselineTeamContentExpenses * 103 ^ yearsAfter2021 / 100 ^ yearsAfter2021

/--
Returns Incremental Content Expenses. The text states a difference and no
floor, so the result is an integer.
-/
-- Art. VII §1(a)(1)(xviii)
def computeIncrementalContentExpenses (teamContentExpenses : Dollars)
    (yearsAfter2021 : Nat) : Int :=
  (teamContentExpenses.amount : Int) - (computeGrownBaseline yearsAfter2021 : Int)

/-- Returns the amount of Net Licensing Revenues included in BRI: the lesser of the two. -/
-- Art. VII §1(a)(1)(xviii)
def computeLicensingInclusion (netLicensingRevenues teamContentExpenses : Dollars)
    (yearsAfter2021 : Nat) : Int :=
  min (netLicensingRevenues.amount : Int)
    (computeIncrementalContentExpenses teamContentExpenses yearsAfter2021)

/-- The worked example: $180 million and $250 million in 2025-26 give $161.24 million. -/
theorem licensingExample_reproduced :
    computeGrownBaseline 4 = 88_759_934 ∧
    computeLicensingInclusion ⟨180_000_000⟩ ⟨250_000_000⟩ 4 = 161_240_066 := by
  decide +kernel

/--
If 2025-26 Team Content Expenses were $80 million, below the grown baseline of
$88.76 million, the literal rule would add a negative amount to BRI.
-/
theorem licensingInclusion_canBeNegative :
    computeLicensingInclusion ⟨180_000_000⟩ ⟨80_000_000⟩ 4 = -8_759_934 := by
  decide +kernel

/-! ## §1(b)(2): the seven-year limit on lump sum amortization -/

/-- The sources of a lump sum payment that the CBA spreads over several years. -/
inductive LumpSumSource where
  /-- §1(a)(1)(vii): luxury suite payments beyond an annual fee. -/
  | luxurySuite
  /-- §1(a)(1)(x): premium seat licenses. -/
  | premiumSeatLicense
  /-- §1(a)(2)(xi)(B)-(C): cash given in exchange for foregone arena revenues. -/
  | arenaValueInLieuOfLease
  /-- §1(a)(2)(xii)(B): cash given to stay or relocate, in lieu of arena revenues. -/
  | relocationValueInLieuOfLease
  /-- §1(b)(1): any other lump sum, such as a telecast signing bonus. -/
  | other
  deriving DecidableEq, Repr

/-- Returns the longest spreading period that the specific provision allows, in years. -/
-- Art. VII §1(a)(1)(vii), (x); §1(a)(2)(xi), (xii); §1(b)(1)
def findSpecificMaximumYears : LumpSumSource → Option Nat
  | .luxurySuite => some 20
  | .premiumSeatLicense => some 20
  | .arenaValueInLieuOfLease => some 20
  | .relocationValueInLieuOfLease => some 15
  | .other => none

/-- Holds when §1(b)(2) allows spreading a lump sum from the source over the years. -/
-- Art. VII §1(b)(2): "Except as otherwise provided in the case of luxury suites and premium
-- seat licenses, in no event shall the amortization period for any lump sum payment exceed
-- seven (7) years."
def generalLimitAllows (source : LumpSumSource) (years : Nat) : Prop :=
  match source with
  | .luxurySuite | .premiumSeatLicense => True
  | _ => years ≤ 7

instance (source : LumpSumSource) (years : Nat) : Decidable (generalLimitAllows source years) := by
  unfold generalLimitAllows
  split <;> infer_instance

/-- Holds when the specific provision allows spreading a lump sum over the years. -/
def specificRuleAllows (source : LumpSumSource) (years : Nat) : Prop :=
  match findSpecificMaximumYears source with
  | some maximumYears => years ≤ maximumYears
  | none => True

instance (source : LumpSumSource) (years : Nat) : Decidable (specificRuleAllows source years) := by
  unfold specificRuleAllows
  split <;> infer_instance

/-- §1(a)(2)(xi) requires a 20-year allocation that §1(b)(2) forbids. -/
theorem arenaAllocation_conflictsWithSevenYearLimit :
    specificRuleAllows .arenaValueInLieuOfLease 20 ∧
    ¬ generalLimitAllows .arenaValueInLieuOfLease 20 ∧
    specificRuleAllows .relocationValueInLieuOfLease 15 ∧
    ¬ generalLimitAllows .relocationValueInLieuOfLease 15 := by
  decide

/-- Returns the BRI included in the first `yearsInTerm` years of an even spread. -/
def computeIncludedWithinTerm (payment : Dollars) (spreadYears yearsInTerm : Nat) : Dollars :=
  ⟨payment.amount * Nat.min spreadYears yearsInTerm / spreadYears⟩

/--
A $100 million cash payment received in 2025-26 has five Salary Cap Years left
in the term (2025-26 through 2029-30). A 20-year spread puts $25 million of it
in BRI during the term; a 7-year spread puts $71.4 million.
-/
theorem arenaAllocation_termImpact :
    computeIncludedWithinTerm ⟨100_000_000⟩ 20 5 = ⟨25_000_000⟩ ∧
    computeIncludedWithinTerm ⟨100_000_000⟩ 7 5 = ⟨71_428_571⟩ := by
  decide

/-! ## §1(c)-(e): Projected BRI and the Expansion Teams -/

/-- One Expansion Team's revenues in one of its first two Salary Cap Years. -/
-- Art. VII §1(a)(1), §1(d)
structure ExpansionTeamRevenues where
  /-- Its share of national broadcast and other League-wide revenues. -/
  leagueWideShare : Dollars
  /-- Its local revenues that would be BRI for an established Team. -/
  localRevenues : Dollars
  deriving Repr

/--
Returns the Expansion Team's contribution to BRI in its first two years: only
its League-wide share, because §1(a)(1) leaves out its own revenues.
-/
-- Art. VII §1(a)(1): "all NBA Teams other than Expansion Teams during their first two (2)
-- Salary Cap Years (but including the Expansion Teams' shares of ... League-wide revenues"
def computeBriContribution (team : ExpansionTeamRevenues) : Dollars :=
  team.leagueWideShare

/-- Returns Local Expansion Team BRI read literally: the Team's BRI less its League-wide share. -/
-- Art. VII §1(d)
def computeLocalExpansionBriLiteral (team : ExpansionTeamRevenues) : Dollars :=
  computeBriContribution team - team.leagueWideShare

/-- Returns Local Expansion Team BRI as intended: the local revenues. -/
-- Art. VII §1(d), intended reading
def computeLocalExpansionBriIntended (team : ExpansionTeamRevenues) : Dollars :=
  team.localRevenues

/-- Read literally, §1(d) is zero for every Expansion Team. -/
theorem localExpansionBriLiteral_isZero (team : ExpansionTeamRevenues) :
    computeLocalExpansionBriLiteral team = ⟨0⟩ := by
  show (⟨team.leagueWideShare.amount - team.leagueWideShare.amount⟩ : Dollars) = ⟨0⟩
  rw [Nat.sub_self]

/-- Inputs to the §2(a)(2) expansion alternative. -/
-- Art. VII §2(a)(2)
structure ExpansionCapInputs where
  projectedBri : Dollars
  projectedLocalExpansionBri : Dollars
  projectedBenefitsWithoutExpansion : Dollars
  projectedBenefitsWithExpansion : Dollars
  establishedTeams : Nat
  expansionTeams : Nat
  establishedTeamsPositive : 0 < establishedTeams
  benefitsGrow : projectedBenefitsWithoutExpansion ≤ projectedBenefitsWithExpansion

/-- Returns the §2(a)(2) Salary Cap, which counts the Expansion Teams. -/
-- Art. VII §2(a)(2)
def computeExpansionAlternativeCap (inputs : ExpansionCapInputs) : Dollars :=
  ⟨((inputs.projectedBri.amount + inputs.projectedLocalExpansionBri.amount) * 4474 / 10000
      - inputs.projectedBenefitsWithExpansion.amount)
    / (inputs.establishedTeams + inputs.expansionTeams)⟩

/-- Returns the §2(a)(1) Salary Cap for the same Salary Cap Year. -/
-- Art. VII §2(a)(1)
def computeRegularCap (inputs : ExpansionCapInputs) : Dollars :=
  CapLevels.computeSalaryCap ⟨inputs.projectedBri, inputs.projectedBenefitsWithoutExpansion,
    inputs.establishedTeams, inputs.establishedTeamsPositive⟩

/--
With the literal Local Expansion Team BRI of zero, the §2(a)(2) alternative
never exceeds the §2(a)(1) Salary Cap, so §2(a)(2) never applies.
-/
theorem literalReading_makesExpansionAlternativeDead (inputs : ExpansionCapInputs)
    (literalZero : inputs.projectedLocalExpansionBri = ⟨0⟩) :
    (computeExpansionAlternativeCap inputs).amount ≤ (computeRegularCap inputs).amount := by
  have benefitsGrow := inputs.benefitsGrow
  simp only [computeExpansionAlternativeCap, computeRegularCap, CapLevels.computeSalaryCap,
    literalZero, Nat.add_zero, Dollars.le_iff_amount] at *
  exact Nat.div_le_div (by omega) (by omega) (by have := inputs.establishedTeamsPositive; omega)

/--
Returns the default Projected BRI of §1(c)(1) for non-national sources: the
preceding year's BRI plus 4.5%.
-/
-- Art. VII §1(c)(1)
def computeDefaultProjectedBri (precedingBri : Dollars) : Dollars :=
  ⟨precedingBri.amount * 1045 / 1000⟩

/--
In the third Salary Cap Year of two Expansion Teams, §2(a)(1) divides by all
32 Teams. The default Projected BRI still rests on the preceding year's BRI,
which left out both Teams' $300 million of local revenues. With $11 billion of
preceding BRI and $500 million of Projected Benefits, the default yields a
Salary Cap $8.77 million lower than a projection that counts those revenues.
-/
theorem thirdExpansionYear_capUnderstated :
    CapLevels.computeSalaryCap
        ⟨computeDefaultProjectedBri ⟨11_000_000_000⟩, ⟨500_000_000⟩, 32, by decide⟩
      = ⟨145_089_468⟩ ∧
    CapLevels.computeSalaryCap
        ⟨computeDefaultProjectedBri ⟨11_600_000_000⟩, ⟨500_000_000⟩, 32, by decide⟩
      = ⟨153_855_712⟩ := by
  decide

/-! ## Worked examples elsewhere in §1(a) -/

/--
Returns the increase in Excluded Complimentary Tickets when the sold ratio,
in tenths of a percent, falls below 80%.
-/
-- Art. VII §1(a)(1)(i)
def computeExcludedTicketIncrease (soldPerMille : Nat) : Nat :=
  (800 - soldPerMille) * 2_100_000 / 1000

/-- The worked example: a 79% ratio adds 21,000 tickets. -/
theorem excludedTicketExample_reproduced : computeExcludedTicketIncrease 790 = 21_000 := by
  decide

/-- Returns the fine for the given violation, counting the first as 1. -/
-- Art. VII §1(a)(10): "$3 million for its first violation ... and an additional
-- $1.5 million for each additional violation"
def computeWithholdingFine (violationNumber : Nat) : Dollars :=
  ⟨3_000_000 + 1_500_000 * (violationNumber - 1)⟩

/-- The worked example: $3 million, $4.5 million, and $6 million. -/
theorem withholdingFineExample_reproduced :
    computeWithholdingFine 1 = ⟨3_000_000⟩ ∧ computeWithholdingFine 2 = ⟨4_500_000⟩ ∧
    computeWithholdingFine 3 = ⟨6_000_000⟩ := by
  decide

end NbaCba.ArticleVII.BasketballRelatedIncome
