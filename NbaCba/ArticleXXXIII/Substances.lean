import NbaCba.Core

/-!
# Prohibited Substances and laboratory levels (Art. XXXIII §4, Exhibits I-2, I-5, I-6)

This module models when a laboratory result is "positive" (Art. XXXIII
§4(d)(i), §4(d)(ii)) or an "atypical finding" (Art. XXXIII §4(i)):

- the Drugs of Abuse of Exhibit I-2 Part A and their Exhibit I-5 levels,
- the SPEDs and Diuretics that Exhibit I-6 lists with a level,
- the Exhibit I-6 single-point calibrator (1.2 times the level), and
- the Exhibit I-6 specific-gravity adjustment.

Concentrations are whole picograms per milliliter, so 1 ng/ml is 1,000 and
1 mcg/ml is 1,000,000. Every level in Exhibits I-5 and I-6 is a whole number
in this unit. Numbers were checked against the PDF (pages 648-649, 658-660).

Findings are recorded in `docs/findings/anti-drug-program.md`.
-/

namespace NbaCba.ArticleXXXIII.Substances

/-- A concentration in whole picograms per milliliter. -/
structure Concentration where
  picogramsPerMl : Nat
  deriving DecidableEq, Repr

/-- Returns `n` nanograms per milliliter. -/
def nanogramsPerMl (n : Nat) : Concentration := ⟨n * 1000⟩

/-- Returns `n` micrograms per milliliter. -/
def microgramsPerMl (n : Nat) : Concentration := ⟨n * 1000000⟩

-- Exhibit I-5, Exhibit I-6
/-- A confirmatory laboratory analysis level. -/
inductive ConfirmatoryLevel where
  | anyDetectableLevel
  | atLevel (level : Concentration)
  deriving DecidableEq, Repr

-- Exhibit I-2 Part A. Each named group of Part A is one constructor.
/-- A Drug of Abuse listed in Exhibit I-2 Part A. -/
inductive DrugOfAbuse where
  | benzodiazepine
  | syntheticCathinone
  | cocaine
  | dimethyltryptamine
  | gammaHydroxybutyrate
  | ketamine
  | lsd
  | methamphetamine
  /-- MDMA, MDA and MDEA. -/
  | mdmaGroup
  | heroin
  | codeine
  | morphine
  | oxycodone
  | hydrocodone
  | methadone
  | hydromorphone
  | fentanyl
  | propoxyphene
  | dextromoramide
  | nicomorphine
  | oxymorphone
  | pethidine
  | phencyclidine
  | psilocin
  | psilocybin
  deriving DecidableEq, Repr

/-- Every Drug of Abuse of Exhibit I-2 Part A, in the Exhibit's order. -/
def allDrugsOfAbuse : List DrugOfAbuse :=
  [.benzodiazepine, .syntheticCathinone, .cocaine, .dimethyltryptamine,
   .gammaHydroxybutyrate, .ketamine, .lsd, .methamphetamine, .mdmaGroup,
   .heroin, .codeine, .morphine, .oxycodone, .hydrocodone, .methadone,
   .hydromorphone, .fentanyl, .propoxyphene, .dextromoramide, .nicomorphine,
   .oxymorphone, .pethidine, .phencyclidine, .psilocin, .psilocybin]

-- Exhibit I-5. The companion conditions for methamphetamine (amphetamine of
-- at least 200 ng/ml) and heroin (opiate metabolites above 2,000 ng/ml) only
-- narrow a positive result, so this model leaves them out.
/-- Returns the Exhibit I-5 level of a Drug of Abuse, or `none` when
Exhibit I-5 states no level for it. -/
def determineExhibitI5Level : DrugOfAbuse → Option ConfirmatoryLevel
  | .benzodiazepine => some (.atLevel (nanogramsPerMl 100))
  | .syntheticCathinone => some .anyDetectableLevel
  | .cocaine => some (.atLevel (nanogramsPerMl 150))
  | .gammaHydroxybutyrate => some (.atLevel (microgramsPerMl 10))
  | .ketamine => some (.atLevel (nanogramsPerMl 100))
  | .lsd => some (.atLevel ⟨200⟩)
  | .methamphetamine => some (.atLevel (nanogramsPerMl 500))
  | .mdmaGroup => some (.atLevel (nanogramsPerMl 500))
  | .heroin => some (.atLevel (nanogramsPerMl 10))
  | .codeine => some (.atLevel (nanogramsPerMl 2000))
  | .morphine => some (.atLevel (nanogramsPerMl 2000))
  | .oxycodone => some (.atLevel (nanogramsPerMl 100))
  | .hydrocodone => some (.atLevel (nanogramsPerMl 300))
  | .methadone => some (.atLevel (nanogramsPerMl 300))
  | .hydromorphone => some (.atLevel (nanogramsPerMl 300))
  | .fentanyl => some (.atLevel ⟨300⟩)
  | .propoxyphene => some (.atLevel (nanogramsPerMl 200))
  | .phencyclidine => some (.atLevel (nanogramsPerMl 25))
  | .dimethyltryptamine => none
  | .dextromoramide => none
  | .nicomorphine => none
  | .oxymorphone => none
  | .pethidine => none
  | .psilocin => none
  | .psilocybin => none

/-- Returns whether a measured concentration reaches a confirmatory level. -/
def reachesLevel (measured : Concentration) : ConfirmatoryLevel → Bool
  | .anyDetectableLevel => 0 < measured.picogramsPerMl
  | .atLevel level => level.picogramsPerMl ≤ measured.picogramsPerMl

-- Art. XXXIII §4(d)(i): "confirmed by laboratory analysis at the levels set
-- forth in Exhibit I-5".
/-- Returns whether a test for a Drug of Abuse is positive under §4(d)(i). -/
def isPositiveForDrugOfAbuse (drug : DrugOfAbuse) (measured : Concentration) : Bool :=
  match determineExhibitI5Level drug with
  | none => false
  | some level => reachesLevel measured level

/-- Exhibit I-5 states no level for seven Drugs of Abuse of Exhibit I-2. -/
theorem drugsOfAbuseWithoutExhibitI5Level :
    allDrugsOfAbuse.filter (fun drug => (determineExhibitI5Level drug).isNone) =
      [.dimethyltryptamine, .dextromoramide, .nicomorphine, .oxymorphone,
       .pethidine, .psilocin, .psilocybin] := by
  decide

/-- Under §4(d)(i) read literally, no test for psilocybin is ever positive,
however high the concentration. -/
theorem psilocybin_isNeverPositive (measured : Concentration) :
    isPositiveForDrugOfAbuse .psilocybin measured = false := rfl

/-- A cocaine metabolite level of 150 ng/ml is positive. -/
example : isPositiveForDrugOfAbuse .cocaine (nanogramsPerMl 150) = true := by decide

-- Exhibit I-2 Parts C and D, Exhibit I-6. Each substance that Exhibit I-6
-- lists with a level is one constructor; every other SPED or Diuretic falls
-- under the "any detectable level" rule.
/-- A SPED or Diuretic, as Exhibit I-6 distinguishes them. -/
inductive SpedOrDiuretic where
  | acetazolamide
  | amphetamines
  | bumetanide
  | clenbuterol
  | clostebol
  | dehydrochloromethyltestosterone
  | ephedrine
  | furosemide
  | gw1516
  | gw0742
  | hydrochlorothiazide
  | methylephedrine
  | nandrolone
  | norpseudoephedrine
  | phenylpropanolamine
  | pseudoephedrine
  | sarmS22
  | sarmLgd4033
  | torasemide
  | trenbolone
  | triamterene
  | zeranol
  | zilpaterol
  | otherSped
  | otherDiuretic
  deriving DecidableEq, Repr

-- Exhibit I-6
/-- Returns the Exhibit I-6 confirmatory laboratory analysis level. -/
def determineExhibitI6Level : SpedOrDiuretic → ConfirmatoryLevel
  | .acetazolamide => .atLevel (nanogramsPerMl 20)
  | .amphetamines => .atLevel (nanogramsPerMl 500)
  | .bumetanide => .atLevel (nanogramsPerMl 20)
  | .clenbuterol => .atLevel (nanogramsPerMl 1)
  | .clostebol => .atLevel ⟨500⟩
  | .dehydrochloromethyltestosterone => .atLevel ⟨20⟩
  | .ephedrine => .atLevel (microgramsPerMl 10)
  | .furosemide => .atLevel (nanogramsPerMl 20)
  | .gw1516 => .atLevel ⟨50⟩
  | .gw0742 => .atLevel ⟨50⟩
  | .hydrochlorothiazide => .atLevel (nanogramsPerMl 20)
  | .methylephedrine => .atLevel (microgramsPerMl 10)
  | .nandrolone => .atLevel (nanogramsPerMl 2)
  | .norpseudoephedrine => .atLevel (microgramsPerMl 5)
  | .phenylpropanolamine => .atLevel (microgramsPerMl 25)
  | .pseudoephedrine => .atLevel (microgramsPerMl 150)
  | .sarmS22 => .atLevel ⟨50⟩
  | .sarmLgd4033 => .atLevel ⟨50⟩
  | .torasemide => .atLevel (nanogramsPerMl 20)
  | .trenbolone => .atLevel ⟨500⟩
  | .triamterene => .atLevel (nanogramsPerMl 20)
  | .zeranol => .atLevel (nanogramsPerMl 5)
  | .zilpaterol => .atLevel (nanogramsPerMl 5)
  | .otherSped => .anyDetectableLevel
  | .otherDiuretic => .anyDetectableLevel

/-- A specific gravity in thousandths, so 1.018 is `1018`. -/
structure SpecificGravity where
  thousandths : Nat
  deriving DecidableEq, Repr

-- Exhibit I-6: "adj. concentration = ((1.020 - 1)/(SG_Sample_Max - 1)) *
-- est. concentration", with SG_Sample_Max = SG_Sample + 0.002, for SG above
-- 1.018. The Exhibit states no rounding; this model rounds down.
/-- Returns the concentration after the Exhibit I-6 specific-gravity adjustment. -/
def adjustForSpecificGravity (gravity : SpecificGravity) (estimated : Concentration) :
    Concentration :=
  if 1018 < gravity.thousandths then
    ⟨estimated.picogramsPerMl * 20 / (gravity.thousandths + 2 - 1000)⟩
  else
    estimated

/-- The adjustment formula equals the identity at SG 1.018, so the cut-off
does not make the adjusted concentration jump. -/
theorem adjustmentFormula_isIdentityAtThreshold (estimated : Concentration) :
    estimated.picogramsPerMl * 20 / (1018 + 2 - 1000) = estimated.picogramsPerMl := by
  simp

-- Exhibit I-6: "A sample will only be reported as positive by the laboratory
-- if the estimated concentration [...] exceeds the relevant single-point
-- calibrator, which will be set at 1.2 times the substance's confirmatory lab
-- analysis level."
/-- Returns whether a SPED or Diuretic result is positive under §4(d)(ii). -/
def isPositiveForSpedOrDiuretic (substance : SpedOrDiuretic) (gravity : SpecificGravity)
    (estimated : Concentration) : Bool :=
  let adjusted := adjustForSpecificGravity gravity estimated
  match determineExhibitI6Level substance with
  | .anyDetectableLevel => 0 < adjusted.picogramsPerMl
  | .atLevel level => level.picogramsPerMl * 6 < adjusted.picogramsPerMl * 5

-- Art. XXXIII §4(i): "a detectable level below the confirmatory laboratory
-- analysis levels set forth in Exhibit I-6 (and, for clenbuterol, above
-- 0.2 ng/ml but below 1 ng/ml)".
/-- Returns whether a SPED or Diuretic result is an atypical finding. -/
def isAtypicalFinding (substance : SpedOrDiuretic) (measured : Concentration) : Bool :=
  let detectable := 0 < measured.picogramsPerMl
  match determineExhibitI6Level substance, substance with
  | .anyDetectableLevel, _ => false
  | .atLevel _, .clenbuterol =>
    200 < measured.picogramsPerMl && measured.picogramsPerMl < 1000
  | .atLevel level, _ => detectable && measured.picogramsPerMl < level.picogramsPerMl

/-- The outcome of one SPED or Diuretic laboratory result. -/
inductive SpedResult where
  | positive
  | atypical
  /-- Neither positive nor atypical: the Program attaches no consequence. -/
  | noFinding
  deriving DecidableEq, Repr

/-- Classifies a SPED or Diuretic result under §4(d)(ii), §4(i), and Exhibit I-6. -/
def classifySpedResult (substance : SpedOrDiuretic) (gravity : SpecificGravity)
    (measured : Concentration) : SpedResult :=
  if isPositiveForSpedOrDiuretic substance gravity measured then .positive
  else if isAtypicalFinding substance measured then .atypical
  else .noFinding

/-- A specific gravity that needs no adjustment. -/
def normalGravity : SpecificGravity := ⟨1010⟩

/-- Clenbuterol at 0.5 ng/ml is atypical and triggers follow-up testing, but
clenbuterol at 1.1 ng/ml is neither atypical nor positive. Only above
1.2 ng/ml is the result positive. -/
theorem clenbuterol_higherResultEscapesFollowUp :
    classifySpedResult .clenbuterol normalGravity ⟨500⟩ = .atypical ∧
    classifySpedResult .clenbuterol normalGravity ⟨1100⟩ = .noFinding ∧
    classifySpedResult .clenbuterol normalGravity ⟨1300⟩ = .positive := by
  decide

/-- The same band between the level and 1.2 times the level exists for every
listed substance; nandrolone at 2.2 ng/ml is an example. -/
theorem nandrolone_bandBetweenLevelAndCalibrator :
    classifySpedResult .nandrolone normalGravity ⟨1900⟩ = .atypical ∧
    classifySpedResult .nandrolone normalGravity ⟨2200⟩ = .noFinding := by
  decide

end NbaCba.ArticleXXXIII.Substances
