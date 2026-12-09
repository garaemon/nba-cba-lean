import NbaCba.Core

/-!
# Free agency timing and general rules (Art. XI §1(a)-(d), (f), §2)

This module models when a Free Agent may negotiate and when he may enter into
a Player Contract (Art. XI §1(a)), together with Art. II §15 and the
Moratorium Period of Art. I §1(mm). It also models the tampering penalty cap
(§1(b)), the public-statement bans (§1(c), §1(f)), and the Right of First
Refusal limits (§1(d), §2).

A moment is a count of minutes since 12:00 a.m. eastern time on July 1 of a
base Salary Cap Year (year index 0). Every Salary Cap Year has 365 days here;
leap days change no result below.

Findings are recorded in `docs/findings/definitions-and-free-agency-rules.md`.
-/

namespace NbaCba.ArticleXI.NegotiationTiming

open NbaCba

/-- Minutes since 12:00 a.m. eastern time on July 1 of the base Salary Cap Year. -/
structure Moment where
  minutes : Nat
  deriving DecidableEq, Repr

/-- The number of minutes in a day. -/
def minutesPerDay : Nat := 1440

/-- The number of days in a Salary Cap Year in this model. -/
def daysPerCapYear : Nat := 365

/-- Returns the moment at `minuteOfDay` on day `dayOfCapYear` (0 = July 1) of the
Salary Cap Year with index `capYear`. -/
def computeMoment (capYear dayOfCapYear minuteOfDay : Nat) : Moment :=
  ⟨(capYear * daysPerCapYear + dayOfCapYear) * minutesPerDay + minuteOfDay⟩

-- Art. XI §1(a)(i), (ii): "beginning at 6:00 p.m. eastern time on June 30".
/-- Returns 6:00 p.m. on the June 30 that ends Salary Cap Year `capYear`. -/
def computeJune30Opening (capYear : Nat) : Moment := computeMoment capYear 364 1080

-- Art. I §1(mm): "from 12:01 a.m. eastern time on July 1 of such Salary Cap Year
-- through 12:00 p.m. eastern time on the following July 6".
/-- Returns 12:00 p.m. on July 6 of Salary Cap Year `capYear`, the last moment of
its Moratorium Period. -/
def computeMoratoriumEnd (capYear : Nat) : Moment := computeMoment capYear 5 720

-- Art. XI §1(a)(ii)(2); Art. II §15(b)
/-- Returns 12:01 p.m. on July 1 of Salary Cap Year `capYear`. -/
def computeJuly1Noon (capYear : Nat) : Moment := computeMoment capYear 0 721

/-! ## Which June 30 and which Moratorium Period? -/

-- Art. XI §1(a)(i): "a player who is an Unrestricted Free Agent, or will become
-- an Unrestricted Free Agent on the immediately following July 1, is free at
-- any time beginning at 6:00 p.m. eastern time on June 30 to negotiate, and
-- free at any time after the conclusion of the applicable Moratorium Period to
-- enter into, a Player Contract with any Team".
/-- Readings of "June 30" and "the applicable Moratorium Period" for a player
who already is an Unrestricted Free Agent, such as a waived player or a
Non-Draft Rookie. -/
inductive AnchorReading where
  /-- The first June 30 at or after the moment he became a Free Agent, and the
  Moratorium Period right after it. -/
  | next
  /-- The last June 30 at or before that moment, and the Moratorium Period right
  after it. -/
  | latest
  deriving DecidableEq, Repr

/-- Returns the Salary Cap Year whose closing June 30 anchors the player's
§1(a)(i) times, for a player who became an Unrestricted Free Agent at `since`.
A moment in the base year before its June 30 has no earlier June 30; `.latest`
then returns 0, so examples start in Salary Cap Year 1. -/
def selectAnchorCapYear (reading : AnchorReading) (since : Moment) : Nat :=
  let capYear := since.minutes / (daysPerCapYear * minutesPerDay)
  match reading with
  | .next =>
    if since.minutes ≤ (computeJune30Opening capYear).minutes then capYear else capYear + 1
  | .latest =>
    if (computeJune30Opening capYear).minutes ≤ since.minutes then capYear else capYear - 1

/-- Returns whether §1(a)(i) lets the player negotiate at `now`. -/
def mayNegotiateUnderClauseI (reading : AnchorReading) (since now : Moment) : Bool :=
  decide ((computeJune30Opening (selectAnchorCapYear reading since)).minutes ≤ now.minutes)

/-- Returns whether §1(a)(i) lets the player enter into a Player Contract at
`now`: the Moratorium Period after the anchoring June 30 has concluded. -/
def mayEnterUnderClauseI (reading : AnchorReading) (since now : Moment) : Bool :=
  decide ((computeMoratoriumEnd (selectAnchorCapYear reading since + 1)).minutes < now.minutes)

-- Art. XI §1(a)(iv): "a Non-Draft Rookie is free to negotiate a Player Contract
-- with any Team beginning immediately following the conclusion of the NBA Draft
-- for which he was first eligible and was not selected".
/-- Returns whether §1(a)(iv) lets a Non-Draft Rookie negotiate at `now`. -/
def mayNegotiateUnderClauseIV (draftEnd now : Moment) : Bool :=
  decide (draftEnd.minutes ≤ now.minutes)

/-- A player waived on February 10 of Salary Cap Year 1 (day 224). -/
def waiverMoment : Moment := computeMoment 1 224 0

/-- March 1 of the same Salary Cap Year (day 243). -/
def march1 : Moment := computeMoment 1 243 0

/-- Finding: under the `next` reading, a player waived in February may neither
negotiate nor sign until the summer. Under the `latest` reading he may do
both at once. -/
theorem waived_player_depends_on_reading :
    mayNegotiateUnderClauseI .next waiverMoment march1 = false ∧
      mayEnterUnderClauseI .next waiverMoment march1 = false ∧
      mayNegotiateUnderClauseI .latest waiverMoment march1 = true ∧
      mayEnterUnderClauseI .latest waiverMoment march1 = true := by
  decide

/-- The end of a Draft held on June 22 (day 356) of Salary Cap Year 1, at 11:00
p.m. A Non-Draft Rookie of that Draft is an Unrestricted Free Agent from then. -/
def draftEnd : Moment := computeMoment 1 356 1380

/-- Finding: under the `latest` reading, §1(a)(i) already lets a Non-Draft
Rookie negotiate at every moment that §1(a)(iv) does, so §1(a)(iv) adds
nothing. -/
theorem latest_reading_makes_clause_iv_redundant (now : Moment) :
    mayNegotiateUnderClauseIV draftEnd now = true →
      mayNegotiateUnderClauseI .latest draftEnd now = true := by
  simp [mayNegotiateUnderClauseIV, mayNegotiateUnderClauseI, selectAnchorCapYear,
    draftEnd, computeMoment, computeJune30Opening, daysPerCapYear, minutesPerDay]
  omega

/-- June 25 of Salary Cap Year 1, before the next Moratorium Period. -/
def june25 : Moment := computeMoment 1 359 600

/-- Finding: the readings disagree on whether a Non-Draft Rookie may sign on
June 25, three days after his Draft and before the July Moratorium Period. -/
theorem nonDraftRookie_june_signing_depends_on_reading :
    mayEnterUnderClauseI .latest draftEnd june25 = true ∧
      mayEnterUnderClauseI .next draftEnd june25 = false := by
  decide

/-- For a player whose contract expires, both readings agree, because he is not
yet a Free Agent at any June 30 before his own. -/
theorem expiring_contract_readings_agree :
    selectAnchorCapYear .next (computeJune30Opening 1) =
      selectAnchorCapYear .latest (computeJune30Opening 1) := by
  decide

/-! ## Restricted Free Agents and Art. II §15 -/

-- Art. XI §1(a)(ii)(2): "free beginning at 12:01 p.m. eastern time on the first
-- day of the Moratorium Period to enter into an Offer Sheet". Art. II
-- §15(b)(i): "Beginning at 12:01 p.m. eastern time on the first day of the
-- Moratorium Period, (i) a player and a Team may enter into an Offer Sheet".
/-- Returns the first moment a Restricted Free Agent may sign an Offer Sheet
under Art. XI §1(a)(ii)(2). -/
def computeOfferSheetStartByArticleXI (capYear : Nat) : Moment := computeJuly1Noon capYear

/-- Returns the first moment Art. II §15(b)(i) permits an Offer Sheet. -/
def computeOfferSheetStartByArticleII (capYear : Nat) : Moment :=
  computeMoment capYear 0 721

/-- Art. XI §1(a)(ii)(2) and Art. II §15(b)(i) open the Offer Sheet window at the
same moment. -/
theorem offer_sheet_windows_agree (capYear : Nat) :
    computeOfferSheetStartByArticleXI capYear = computeOfferSheetStartByArticleII capYear :=
  rfl

/-- The negotiation window of §1(a)(i) and (ii) opens before the Moratorium
Period, and entry opens only after it. -/
theorem negotiation_opens_before_entry (capYear : Nat) :
    (computeJune30Opening capYear).minutes < (computeMoratoriumEnd (capYear + 1)).minutes := by
  simp [computeJune30Opening, computeMoratoriumEnd, computeMoment, daysPerCapYear,
    minutesPerDay]
  omega

/-! ## Penalties and statements (§1(b), §1(c), §1(f)) -/

-- Art. XI §1(b)(i): "impose a fine up to $2,000,000 on any Team found to have
-- committed such violation".
/-- Returns whether a fine on a Team for a §1(a) timing violation is within the
Commissioner's §1(b)(i) authority. -/
def isPermittedTimingFine (fine : Dollars) : Bool := decide (fine.amount ≤ 2_000_000)

/-- Who makes a public statement. -/
inductive Speaker where
  | player
  | team
  deriving DecidableEq, Repr

-- Art. XI §1(c): the ban on announcing agreements "shall not apply to players
-- with respect to the Moratorium Period of the 2023-24 Salary Cap Year".
/-- Returns whether §1(c) bars the speaker from announcing an agreement during
the Moratorium Period of the given Salary Cap Year. -/
def isAnnouncementBarred (speaker : Speaker) (capYear : SalaryCapYear) : Bool :=
  match speaker with
  | .team => true
  | .player => capYear.startYear != 2023

/-- The 2023-24 carve-out frees players only; Teams stayed bound. -/
theorem carveOut_covers_players_only :
    isAnnouncementBarred .player ⟨2023⟩ = false ∧
      isAnnouncementBarred .team ⟨2023⟩ = true ∧
      isAnnouncementBarred .player ⟨2024⟩ = true := by
  decide

/-! ## Right of First Refusal (§1(d), §2) -/

/-- The kinds of Free Agent that §1(d) distinguishes. -/
inductive FreeAgentKind where
  | restricted
  | unrestricted
  deriving DecidableEq, Repr

-- Art. XI §1(d): "No right of first refusal ... shall be applicable to any Free
-- Agent other than a Restricted Free Agent." §2(a) bars individually-negotiated
-- ones in a Player Contract.
/-- Returns whether a Right of First Refusal may apply to the Free Agent. -/
def mayCarryRightOfFirstRefusal (kind : FreeAgentKind) (isIndividuallyNegotiated : Bool) :
    Bool :=
  kind == .restricted && !isIndividuallyNegotiated

/-- Only the league-wide Restricted Free Agent right survives §1(d) and §2(a). -/
theorem only_restricted_league_right_survives :
    mayCarryRightOfFirstRefusal .restricted false = true ∧
      mayCarryRightOfFirstRefusal .restricted true = false ∧
      mayCarryRightOfFirstRefusal .unrestricted false = false := by
  decide

end NbaCba.ArticleXI.NegotiationTiming
