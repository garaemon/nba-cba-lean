import NbaCba.Core

/-!
# The circular Designated Veteran Player definitions (Art. I §1(p)-(r))

Art. I §1(p) makes a player a Designated Veteran Player once he has entered
into a Designated Veteran Player Contract or Extension. Art. I §1(q) and
§1(r) define those instruments as ones signed with the Team's Designated
Veteran Player. Read literally, a player can become a Designated Veteran
Player only through an instrument that requires him to be one already.

This module replays a player's signings in order under the literal reading and
under the eligibility reading of Art. II §7(a)(ii) and §7(c)(ii), which state
who "shall be eligible to enter into" each instrument.

Findings are recorded in `docs/findings/definitions-and-free-agency-rules.md`.
-/

namespace NbaCba.ArticleI.DesignatedVeteran

/-- Whether a signing is a new Contract or an Extension. -/
inductive InstrumentKind where
  | contract
  | extension
  deriving DecidableEq, Repr

/-- One signing between a player and a Team, reduced to what §1(p)-(r) test. -/
structure Signing where
  kind : InstrumentKind
  /-- Seasons covered: by the Contract, or by the Extension from its signing. -/
  seasons : Nat
  /-- First-year Salary as tenths of a percent of the Salary Cap (350 = 35%). -/
  capShareTenths : Nat
  /-- Whether the player is a Qualifying Veteran Free Agent of this Team. -/
  isQualifyingVeteranFreeAgent : Bool
  /-- Whether the player meets the Art. II §7(a)(ii) or §7(c)(ii) conditions:
  Years of Service, staying with his first Team, and the Higher Max Criteria. -/
  meetsArticleIIConditions : Bool
  deriving DecidableEq, Repr

-- Art. I §1(q): "a Contract entered into between a Team and its Designated
-- Veteran Player who is a Qualifying Veteran Free Agent that covers five (5)
-- Seasons and provides for Salary ... above thirty percent (30%) but not
-- greater than thirty-five percent (35%)".
/-- Returns whether the signing has the shape of a Designated Veteran Player
Contract, leaving aside who the player is. -/
def hasContractShape (signing : Signing) : Bool :=
  signing.kind == .contract && signing.isQualifyingVeteranFreeAgent &&
    signing.seasons == 5 && 300 < signing.capShareTenths && signing.capShareTenths ≤ 350

-- Art. I §1(r): "covers six (6) Seasons from the date the Extension is signed
-- and provides for Salary ... equal to thirty percent (30%) or thirty-five
-- percent (35%) (or such other percentage between 30% and 35%)".
/-- Returns whether the signing has the shape of a Designated Veteran Player
Extension, leaving aside who the player is. -/
def hasExtensionShape (signing : Signing) : Bool :=
  signing.kind == .extension && signing.seasons == 6 &&
    300 ≤ signing.capShareTenths && signing.capShareTenths ≤ 350

/-- Who counts as the Team's "Designated Veteran Player" at a signing. -/
inductive DesignationReading where
  /-- Art. I §1(p) literally: a player who has already entered into a
  Designated Veteran Player Contract or Extension. -/
  | literal
  /-- A player who meets the Art. II §7 eligibility conditions. -/
  | eligibility
  deriving DecidableEq, Repr

/-- Returns whether the signing is a Designated Veteran Player Contract or
Extension, given whether the player was already designated before it. -/
def isDesignatedInstrument (reading : DesignationReading) (alreadyDesignated : Bool)
    (signing : Signing) : Bool :=
  let isDesignatedPlayer :=
    match reading with
    | .literal => alreadyDesignated
    | .eligibility => signing.meetsArticleIIConditions
  isDesignatedPlayer && (hasContractShape signing || hasExtensionShape signing)

/-- Classifies each signing of a career in order. A player becomes designated
after his first designated instrument (Art. I §1(p)). -/
def classifySignings (reading : DesignationReading) :
    Bool → List Signing → List Bool
  | _, [] => []
  | alreadyDesignated, signing :: rest =>
    let isDesignated := isDesignatedInstrument reading alreadyDesignated signing
    isDesignated :: classifySignings reading (alreadyDesignated || isDesignated) rest

/-- Finding: under the literal reading, no signing in any career is ever a
Designated Veteran Player Contract or Extension. -/
theorem literal_reading_designates_nothing (history : List Signing) :
    classifySignings .literal false history = history.map fun _ => false := by
  induction history with
  | nil => rfl
  | cons signing rest ih =>
    simp [classifySignings, isDesignatedInstrument, ih]

/-- A five-Season, 35% Contract with a qualifying eight-year player. -/
def supermaxContract : Signing := ⟨.contract, 5, 350, true, true⟩

/-- The eligibility reading designates the standard "supermax" Contract that
the literal reading cannot. -/
theorem eligibility_reading_designates_supermax :
    classifySignings .eligibility false [supermaxContract] = [true] ∧
      classifySignings .literal false [supermaxContract] = [false] := by
  decide

/-- The §1(q) and §1(r) Salary floors differ: a 30% five-Season Contract is not
a Designated Veteran Player Contract, but a 30% six-Season Extension is a
Designated Veteran Player Extension. -/
theorem thirty_percent_floor_differs :
    hasContractShape ⟨.contract, 5, 300, true, true⟩ = false ∧
      hasExtensionShape ⟨.extension, 6, 300, true, true⟩ = true := by
  decide

end NbaCba.ArticleI.DesignatedVeteran
