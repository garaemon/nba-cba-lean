import NbaCba.Core

/-!
# Gaming and cannabis company involvement (Art. VI §15(b), §19, §20)

This module models:

- the ownership limits for Gaming Companies (Art. VI §19(b));
- the CBD Product and Marijuana Product definitions (Art. VI §20(a));
- the ownership permissions for cannabis entities (Art. VI §20(b), §20(d));
- the reach of the Marijuana Product definition into Art. VI §15(b).

Findings are recorded in `docs/findings/conduct-term-and-draft.md`.
-/

namespace NbaCba.ArticleVI.GamingAndCannabis

open NbaCba

/-- An ownership interest held by a player. -/
structure OwnershipInterest where
  /-- No management, governance, voting, executive, or operational role. -/
  isPassive : Bool
  /-- The largest beneficial share the player holds in any class of ownership interests. -/
  largestClassShare : Ratio
  /-- Whether the interest is held, and the entity operates, lawfully. -/
  isLawful : Bool
  deriving Repr

/-! ## Gaming Companies (Art. VI §19(b)) -/

-- Art. VI §19(b)(i)(B)
/-- Whether a Gaming Company offers NBA League-related bets, contests, or transactions. -/
inductive GamingExposure where
  | offersNbaLeagueProducts
  | offersNoNbaLeagueProducts
  deriving DecidableEq, Repr

-- Art. VI §19(b)(i)(B): "equal to less than a one percent (1%) beneficial
-- interest" and "less than a fifty percent (50%) beneficial interest".
/-- Returns the exclusive ceiling on the share a player may hold. -/
def computeGamingShareCeiling : GamingExposure → Ratio
  | .offersNbaLeagueProducts => Ratio.percent 1
  | .offersNoNbaLeagueProducts => Ratio.percent 50

-- Art. VI §19(b)(i)
/-- Returns whether a player may hold the interest in a Gaming Company. -/
def mayHoldGamingInterest (exposure : GamingExposure) (interest : OwnershipInterest) : Bool :=
  interest.isPassive && decide (interest.largestClassShare < computeGamingShareCeiling exposure) &&
    interest.isLawful

/-- A passive, lawful 0.9% stake in an NBA-facing sportsbook is allowed; 1% is not. -/
example :
    mayHoldGamingInterest .offersNbaLeagueProducts ⟨true, Ratio.perMille 9, true⟩ = true ∧
    mayHoldGamingInterest .offersNbaLeagueProducts ⟨true, Ratio.percent 1, true⟩ = false := by
  decide

/-! ## Cannabis definitions (Art. VI §20(a)) -/

-- Art. VI §20(a)(i), (ii), (iv)
/-- The ingredients of a product that Art. VI §20(a) tests. -/
structure CannabisProduct where
  /-- THC concentration in hundredths of a percent, so 0.3% is 30. -/
  thcHundredthsOfPercent : Nat
  containsHempCbd : Bool
  containsNonCbdCannabis : Bool
  containsKratom : Bool
  /-- A Prohibited Substance (Exhibit I-2) or a Schedule I or II substance. -/
  containsProhibitedOrScheduled : Bool
  deriving DecidableEq, Repr

-- Art. VI §20(a)(iv): "(A) a non-CBD form of cannabis ... and/or (B) a
-- concentration of THC above 0.3%"; kratom products "shall be Marijuana
-- Products" "For purposes of this Section 20".
/-- Returns whether a product is a Marijuana Product for the purposes of Section 20. -/
def isMarijuanaProduct (product : CannabisProduct) : Bool :=
  product.containsNonCbdCannabis || 30 < product.thcHundredthsOfPercent ||
    product.containsKratom

-- Art. VI §20(a)(i), (ii)
/-- Returns whether a product is a CBD Product. -/
def isCbdProduct (product : CannabisProduct) : Bool :=
  product.containsHempCbd && product.thcHundredthsOfPercent ≤ 30 &&
    !isMarijuanaProduct product && !product.containsProhibitedOrScheduled

/-- No product is both a CBD Product and a Marijuana Product. -/
theorem cbd_and_marijuana_products_are_disjoint (product : CannabisProduct) :
    !(isCbdProduct product && isMarijuanaProduct product) = true := by
  cases product with
  | mk thc cbd nonCbd kratom scheduled =>
    cases cbd <;> cases nonCbd <;> cases kratom <;> cases scheduled <;>
      simp [isCbdProduct, isMarijuanaProduct] <;> omega

/-- A hemp product at exactly 0.3% THC is a CBD Product; at 0.31% it is a Marijuana Product. -/
example :
    isCbdProduct ⟨30, true, false, false, false⟩ = true ∧
    isMarijuanaProduct ⟨31, true, false, false, false⟩ = true := by
  decide

/-! ## Cannabis ownership (Art. VI §20(b), §20(d)) -/

-- Art. VI §20(a)(iii)
/-- An entity, reduced to what Art. VI §20(b) tests. -/
structure CannabisEntity where
  products : List CannabisProduct
  /-- An affiliate sells Marijuana Products under the same or a substantially similar brand. -/
  hasSameBrandMarijuanaAffiliate : Bool
  deriving DecidableEq, Repr

/-- Returns whether the entity itself produces or sells a CBD Product. -/
def sellsCbdProducts (entity : CannabisEntity) : Bool :=
  entity.products.any isCbdProduct

/-- Returns whether the entity itself sells a product with a Prohibited or Schedule I or II substance. -/
def sellsProhibitedOrScheduled (entity : CannabisEntity) : Bool :=
  entity.products.any (·.containsProhibitedOrScheduled)

-- Art. VI §20(a)(iii)
/-- Returns whether the entity is a Marijuana Company. -/
def isMarijuanaCompany (entity : CannabisEntity) : Bool :=
  entity.products.any isMarijuanaProduct ||
    (sellsCbdProducts entity && entity.hasSameBrandMarijuanaAffiliate)

-- Art. VI §20(b)(i): "a direct or indirect ownership interest (whether
-- controlling or non-controlling) in an entity that produces or sells CBD
-- Products, provided that (A) such entity does not also produce or sell ...
-- any Prohibited Substance or any other Schedule I or II substance".
/-- Returns whether §20(b)(i) permits the interest. -/
def isPermittedUnderCbdClause (entity : CannabisEntity) (interest : OwnershipInterest) : Bool :=
  sellsCbdProducts entity && !sellsProhibitedOrScheduled entity && interest.isLawful

-- Art. VI §20(b)(ii)
/-- Returns whether §20(b)(ii) permits the interest. -/
def isPermittedUnderMarijuanaClause (entity : CannabisEntity)
    (interest : OwnershipInterest) : Bool :=
  isMarijuanaCompany entity && interest.isPassive &&
    decide (interest.largestClassShare < Ratio.percent 50) && interest.isLawful

-- Art. VI §20(d): what is "not expressly permitted by this Section 20" is prohibited.
/-- Returns whether the interest is permitted under the literal reading of §20(b). -/
def isPermittedLiterally (entity : CannabisEntity) (interest : OwnershipInterest) : Bool :=
  isPermittedUnderCbdClause entity interest || isPermittedUnderMarijuanaClause entity interest

-- §20(c)(i)(A) excludes "a Marijuana Company" from the CBD endorsement
-- permission; this reading carries that exclusion into §20(b)(i).
/-- Returns whether the interest is permitted when §20(b)(ii) alone governs Marijuana Companies. -/
def isPermittedWithMarijuanaCompaniesExcluded (entity : CannabisEntity)
    (interest : OwnershipInterest) : Bool :=
  if isMarijuanaCompany entity then isPermittedUnderMarijuanaClause entity interest
  else isPermittedUnderCbdClause entity interest

/-- A CBD-only brand whose affiliate sells same-brand THC products. -/
def affiliateBrandCompany : CannabisEntity :=
  { products := [⟨0, true, false, false, false⟩]
    hasSameBrandMarijuanaAffiliate := true }

/-- A controlling, active 60% stake. -/
def controllingStake : OwnershipInterest := ⟨false, Ratio.percent 60, true⟩

/-- The literal §20(b)(i) permits a controlling stake in a Marijuana Company that §20(b)(ii) forbids. -/
theorem controlling_stake_in_affiliate_marijuana_company_is_contested :
    isMarijuanaCompany affiliateBrandCompany = true ∧
    isPermittedLiterally affiliateBrandCompany controllingStake = true ∧
    isPermittedWithMarijuanaCompaniesExcluded affiliateBrandCompany controllingStake = false := by
  decide

/-! ## Marijuana Products at team facilities (Art. VI §15(b)) -/

-- Art. VI §15(b) bans "any Marijuana Product (defined below)" at team
-- facilities. §20(a) defines terms "As used in this Section 20", and the
-- kratom sentence applies "For purposes of this Section 20".
/-- Returns whether a product is a Marijuana Product when the kratom sentence stays inside §20. -/
def isMarijuanaProductOutsideSection20 (product : CannabisProduct) : Bool :=
  product.containsNonCbdCannabis || 30 < product.thcHundredthsOfPercent

/-- A kratom product is a Marijuana Product under §20 but may fall outside §15(b). -/
theorem kratom_product_depends_on_definition_scope :
    let kratomProduct : CannabisProduct := ⟨0, false, false, true, false⟩
    isMarijuanaProduct kratomProduct = true ∧
      isMarijuanaProductOutsideSection20 kratomProduct = false := by
  decide

end NbaCba.ArticleVI.GamingAndCannabis
