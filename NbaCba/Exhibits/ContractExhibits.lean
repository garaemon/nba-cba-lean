import NbaCba.Core

/-!
# Exhibits to the Uniform Player Contract (Exhibit A, Exhibits 2, 6, 9, 10)

Formalizes:

- Exhibit 2 "Automatic Stretch Provision" and Art. II §4(k), checked against
  the worked example of §4(k).
- Exhibit 6 (physical exam), compared with Art. II §13(h) and with the
  Offer Sheet version of Art. XI §5(f).
- Exhibit 9 (Non-Guaranteed, Training Camp Contract) liability.
- Exhibit 10 Bonus and Conversion Protection Amount bounds of Art. II §3(s).

Findings are recorded in `docs/findings/exhibits.md`.
-/

namespace NbaCba.Exhibits.ContractExhibits

open NbaCba

/-! ## Exhibit 2 and Art. II §4(k): the Automatic Stretch Provision -/

/-- The threshold at or below which protected pay keeps the Contract schedule. -/
-- Exhibit 2 ¶(1); Art. II §4(k)(i)
def stretchThreshold : Dollars := 500000

/-- When the request for waivers is made, relative to the "current season". -/
-- Exhibit 2 ¶(2)(i); Art. II §4(k)(ii)(x): "the period from September 1
-- through June 30"
inductive WaiverWindow where
  | septemberThroughJune
  | julyOrAugust
  deriving DecidableEq, Repr

/-- A waived Contract's protected Base Compensation, one entry per Season left. -/
structure WaivedContract where
  /-- Protected Base Compensation owed for each remaining Season, the first being
  the Season in progress or about to start. -/
  protectedBySeason : List Dollars
  window : WaiverWindow
  deriving Repr

/-- How the protected pay is paid after the waiver. -/
inductive StretchOutcome where
  /-- ¶(1): the whole amount on the Contract's own schedule. -/
  | contractSchedule (total : Dollars)
  /-- ¶(2): current-season pay on schedule, the rest in equal yearly amounts. -/
  | stretched (currentSeason : Dollars) (rest : Dollars) (seasons : Nat)
  deriving DecidableEq, Repr

/-- Returns the sum of a list of amounts. -/
def sumDollars (amounts : List Dollars) : Dollars :=
  ⟨(amounts.map Dollars.amount).foldl (· + ·) 0⟩

/-- Returns the stretch outcome for a waived Contract. -/
-- Exhibit 2 ¶(1)-(2); Art. II §4(k)(i)-(ii)
def computeStretch (contract : WaivedContract) : StretchOutcome :=
  let total := sumDollars contract.protectedBySeason
  if total ≤ stretchThreshold then .contractSchedule total
  else match contract.window, contract.protectedBySeason with
    | .septemberThroughJune, current :: later =>
      .stretched current (sumDollars later) (2 * later.length + 1)
    | _, seasons => .stretched 0 (sumDollars seasons) (2 * seasons.length + 1)

/-- Returns the yearly amount of the stretched part, rounded down. -/
def computeYearlyStretchAmount : StretchOutcome → Dollars
  | .contractSchedule _ => 0
  | .stretched _ rest seasons => ⟨rest.amount / seasons⟩

/-- The four Seasons of the Art. II §4(k) example. -/
def exampleSeasons : List Dollars := [4000000, 4300000, 4700000, 5000000]

/-- The §4(k) example: waived December 1, $14 million over seven Seasons at
$2 million; waived July 30, $18 million over nine Seasons at $2 million. -/
theorem section4kExample_matches :
    computeStretch ⟨exampleSeasons, .septemberThroughJune⟩ =
      .stretched 4000000 14000000 7 ∧
    computeYearlyStretchAmount (computeStretch ⟨exampleSeasons, .septemberThroughJune⟩)
      = 2000000 ∧
    computeStretch ⟨exampleSeasons, .julyOrAugust⟩ = .stretched 0 18000000 9 ∧
    computeYearlyStretchAmount (computeStretch ⟨exampleSeasons, .julyOrAugust⟩)
      = 2000000 := by
  decide

/-! ## Exhibit 6 and Art. II §13(h): the physical examination -/

/-- What the Team tells the player after the examination, and when. -/
inductive TeamReport where
  | noReport
  | reportsPass (businessDay : Nat)
  | reportsFailure (businessDay : Nat)
  deriving DecidableEq, Repr

/-- The facts of one Exhibit 6 examination, in business days after execution. -/
structure PhysicalExam where
  examBusinessDay : Nat
  teamDeterminesPass : Bool
  report : TeamReport
  deriving DecidableEq, Repr

/-- Whether the Contract is valid, invalid, or not yet settled. -/
inductive Validity where
  | valid
  | invalid
  | unsettled
  deriving DecidableEq, Repr

/-- Returns the Contract's validity under the text of Exhibit 6. -/
-- Exhibit 6: "invalid ... unless the Player passes ... a physical examination
-- ... that is (i) conducted within three (3) business days ... and (ii) the
-- results of which are reported by the Team to the Player within six (6)
-- business days"
def evaluateUnderExhibit6 (exam : PhysicalExam) : Validity :=
  match exam.report with
  | .reportsPass day =>
    if exam.examBusinessDay ≤ 3 && exam.teamDeterminesPass && day ≤ 6 then .valid
    else .invalid
  | _ => .invalid

/-- Returns the Contract's validity under Art. II §13(h)(i)-(ii). -/
-- Art. II §13(h)(i): "If the player does not pass the physical examination,
-- the Team shall so notify the player no later than the sixth business day";
-- §13(h)(ii): "The Team's determination that the player has passed ... shall
-- be a condition precedent to the validity of the Contract."
def evaluateUnderSection13h (exam : PhysicalExam) : Validity :=
  if exam.teamDeterminesPass then .valid
  else match exam.report with
    | .reportsFailure day => if day ≤ 6 then .invalid else .unsettled
    | _ => .unsettled

/-- Returns the validity of an Offer Sheet under the Art. XI §5(f) text. -/
-- Art. XI §5(f): "In the event that the New Team fails to timely provide such
-- notice, the player shall be deemed to have passed the physical"
def evaluateOfferSheetExam (exam : PhysicalExam) : Validity :=
  match exam.report with
  | .reportsFailure day => if day ≤ 3 then .invalid else .valid
  | .reportsPass _ => .valid
  | .noReport => .valid

/-- A Team that finds the player healthy but never tells him: §13(h) makes
the Contract valid, Exhibit 6 makes it invalid. -/
theorem silentPass_splitsTheTexts :
    evaluateUnderSection13h ⟨1, true, .noReport⟩ = .valid ∧
    evaluateUnderExhibit6 ⟨1, true, .noReport⟩ = .invalid := by
  decide

/-- A Team that decides nothing and says nothing: the Offer Sheet rule deems
a pass, §13(h) leaves the Contract unsettled with no end date, and Exhibit 6
voids it. -/
theorem silentTeam_hasThreeOutcomes :
    evaluateOfferSheetExam ⟨1, false, .noReport⟩ = .valid ∧
    evaluateUnderSection13h ⟨1, false, .noReport⟩ = .unsettled ∧
    evaluateUnderExhibit6 ⟨1, false, .noReport⟩ = .invalid := by
  decide

/-- When the Team examines on time and reports a pass on time, the texts agree. -/
theorem timelyReportedPass_agrees (examDay reportDay : Nat)
    (hExam : examDay ≤ 3) (hReport : reportDay ≤ 6) :
    evaluateUnderExhibit6 ⟨examDay, true, .reportsPass reportDay⟩ = .valid ∧
    evaluateUnderSection13h ⟨examDay, true, .reportsPass reportDay⟩ = .valid := by
  simp [evaluateUnderExhibit6, evaluateUnderSection13h, hExam, hReport]

/-! ## Exhibit 9: Non-Guaranteed, Training Camp Contracts -/

/-- The fixed payment owed to a player injured playing for the Team. -/
-- Exhibit 9: "the Team's sole liability ... shall be to pay the Player $15,000"
def exhibit9InjuryPayment : Dollars := 15000

/-- Why an Exhibit 9 Contract ended before the first day of the Regular Season. -/
inductive PreseasonExit where
  | healthyRelease
  | injuredPlayingForTeam
  deriving DecidableEq, Repr

/-- Returns the Team's liability beyond ¶3(b) camp pay and any Exhibit 10 Bonus. -/
-- Exhibit 9; Art. II §3(r)
def computeExhibit9Liability : PreseasonExit → Dollars
  | .healthyRelease => 0
  | .injuredPlayingForTeam => exhibit9InjuryPayment

/-! ## Exhibit 10 and Art. II §3(s) -/

/-- The floor of the Exhibit 10 Bonus and the Conversion Protection Amount. -/
-- Art. II §3(s)(i)-(ii): "between $5,000 and the Maximum Exhibit 10 Bonus Amount"
def exhibit10Floor : Dollars := 5000

/-- Returns the Maximum Exhibit 10 Bonus Amount for a Salary Cap Year. -/
-- Art. II §3(s): "$75,000 multiplied by a fraction, the numerator of which is
-- the Salary Cap for the applicable Salary Cap Year and the denominator of
-- which is the Salary Cap for the 2023-24 Salary Cap Year"
def computeMaxExhibit10Bonus (salaryCap salaryCap2023 : Dollars) : Dollars :=
  ⟨75000 * salaryCap.amount / salaryCap2023.amount⟩

/-- The two money terms of an Exhibit 10, when it has a Bonus. -/
-- Exhibit 10 footnote: "Bonus Amount must be equal to the Conversion
-- Protection Amount"
structure Exhibit10WithBonus where
  amount : Dollars
  deriving DecidableEq, Repr

/-- Holds when the Exhibit 10 amount is within the §3(s) bounds. -/
def isWithinExhibit10Bounds (terms : Exhibit10WithBonus) (maxAmount : Dollars) : Bool :=
  decide (exhibit10Floor ≤ terms.amount) && decide (terms.amount ≤ maxAmount)

/-- In 2023-24 the cap ratio is one, so the maximum is exactly $75,000. -/
theorem maxExhibit10Bonus_2023 (salaryCap2023 : Dollars) (hPositive : 0 < salaryCap2023.amount) :
    computeMaxExhibit10Bonus salaryCap2023 salaryCap2023 = 75000 := by
  simp only [computeMaxExhibit10Bonus]
  congr 1
  exact Nat.mul_div_cancel 75000 hPositive

end NbaCba.Exhibits.ContractExhibits
