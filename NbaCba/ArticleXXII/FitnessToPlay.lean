import NbaCba.Core

/-!
# Fitness-to-Play Panels

Formalizes Art. XXII §11(a)-(h) and §10(c)/§11(a) removal notices: the
referral of a player to a Fitness-to-Play Panel as a state machine, the
re-referral waiting period (§11(f)), the Evaluation Period deadline (§11(g)),
and the use of a Panel as the career-ending-injury physician (§11(h), Art. VII
§4(h)(2)).

Deadlines use `DayNumber`, a day count from an arbitrary epoch. The caller
converts calendar dates such as "nine (9) months after such date" or "August 1"
into day numbers, because Core's `Date` has no arithmetic.
-/

namespace NbaCba.ArticleXXII.FitnessToPlay

open NbaCba

/-- A day counted from an arbitrary epoch, so that deadlines are plain arithmetic. -/
structure DayNumber where
  index : Nat
  deriving DecidableEq, Repr

instance : LE DayNumber := ⟨fun left right => left.index ≤ right.index⟩

instance (left right : DayNumber) : Decidable (left ≤ right) :=
  inferInstanceAs (Decidable (left.index ≤ right.index))

/-- Returns the day that falls the given number of days after `day`. -/
def DayNumber.addDays (day : DayNumber) (days : Nat) : DayNumber := ⟨day.index + days⟩

/-- Returns the later of two days. -/
def DayNumber.later (left right : DayNumber) : DayNumber := ⟨Nat.max left.index right.index⟩

-- Art. XXII §11(c)
/-- A party that §11(c) allows to refer a player to a Panel. -/
inductive ReferringParty where
  | nba
  | team (team : TeamId)
  | playersAssociation
  deriving DecidableEq, Repr

-- Art. XXII §11(c), §11(f)
/-- The written physician advice that must precede a referral. -/
inductive PhysicianAdvice where
  /-- §11(c): the player is unfit, or play creates a materially elevated risk. -/
  | unfitness
  /-- §11(f): the circumstances have materially changed since the last report. -/
  | materiallyChangedCircumstances
  deriving DecidableEq, Repr

-- Art. XXII §11(d)(2)
/-- The determination that a Panel reports under §11(d)(1). -/
inductive PanelDetermination where
  | fit
  | notFit
  deriving DecidableEq, Repr

-- Art. XXII §11(f)
/-- The two calendar facts that fix the earliest re-referral day after a not-fit report. -/
structure ReReferralCalendar where
  firstDayOfFollowingSeason : DayNumber
  dayNineMonthsAfterReport : DayNumber
  deriving DecidableEq, Repr

-- Art. XXII §11(c)-(f)
/-- The status of a player with respect to the Fitness-to-Play process. -/
inductive ReferralState where
  | notReferred
  /-- §11(d)(3): referred; the release and covenant not to sue is not yet signed. -/
  | awaitingRelease
  | underReview
  /-- §11(e)(i): found fit; the informed consent agreement is not yet signed. -/
  | awaitingInformedConsent
  /-- §11(e)(ii): deemed medically able and fit to play. -/
  | cleared
  /-- §11(f): found not fit; a new referral may come no earlier than the given day. -/
  | notCleared (earliestReReferral : DayNumber)
  deriving DecidableEq, Repr

-- Art. XXII §11(c)-(f)
/-- An event that moves a player through the Fitness-to-Play process. -/
inductive ReferralEvent where
  | refer (party : ReferringParty) (advice : PhysicianAdvice) (on : DayNumber)
  | signRelease
  | issueReport (determination : PanelDetermination) (calendar : ReReferralCalendar)
  | signInformedConsent
  deriving DecidableEq, Repr

-- Art. XXII §11(f)
/-- Returns the earliest re-referral day: the later of the next Season's start and nine months. -/
def computeEarliestReReferral (calendar : ReReferralCalendar) : DayNumber :=
  calendar.firstDayOfFollowingSeason.later calendar.dayNineMonthsAfterReport

-- Art. XXII §11(c), §11(f)
/--
Returns whether the text lets the given advice support a referral on `day`.

Only a not-fit report starts a waiting period. Nothing in §11 restricts a new
referral of a player whom a Panel has just cleared.
-/
def mayRefer (state : ReferralState) (advice : PhysicianAdvice) (day : DayNumber) : Bool :=
  match state with
  | .notReferred => advice == .unfitness
  | .cleared => advice == .unfitness
  | .notCleared earliest => advice == .materiallyChangedCircumstances && decide (earliest ≤ day)
  | .awaitingRelease | .underReview | .awaitingInformedConsent => false

-- Art. XXII §11(c)-(f)
/-- Returns the next state, or `none` when the text does not allow the event. -/
def step (state : ReferralState) (event : ReferralEvent) : Option ReferralState :=
  match state, event with
  | _, .refer _ advice day =>
      if mayRefer state advice day then some .awaitingRelease else none
  | .awaitingRelease, .signRelease => some .underReview
  | .underReview, .issueReport .fit _ => some .awaitingInformedConsent
  | .underReview, .issueReport .notFit calendar =>
      some (.notCleared (computeEarliestReReferral calendar))
  | .awaitingInformedConsent, .signInformedConsent => some .cleared
  | _, _ => none

-- Art. XXII §11(c), §11(e)(ii)
/-- Returns whether the player may play or practice in the NBA. -/
def isPermittedToPlay : ReferralState → Bool
  | .notReferred | .cleared => true
  | _ => false

/-- Returns the state after a sequence of events, or `none` at the first disallowed event. -/
def runEvents (state : ReferralState) : List ReferralEvent → Option ReferralState
  | [] => some state
  | event :: rest => (step state event).bind fun next => runEvents next rest

/-- Without a signed release, the Panel never reviews the player, so he is never cleared. -/
-- Art. XXII §11(d)(3)
theorem awaitingRelease_acceptsOnlyRelease (event : ReferralEvent) (next : ReferralState)
    (accepted : step .awaitingRelease event = some next) :
    event = .signRelease := by
  cases event with
  | refer party advice day => simp [step, mayRefer] at accepted
  | signRelease => rfl
  | issueReport determination calendar => simp [step] at accepted
  | signInformedConsent => simp [step] at accepted

/-- A sample team, used as the employing Team in the examples below. -/
def employingTeam : TeamId := ⟨1⟩

/-- A sample team that does not employ the player. -/
def rivalTeam : TeamId := ⟨2⟩

/-- Calendar facts for a not-fit report: next Season on day 120, nine months on day 270. -/
def sampleCalendar : ReReferralCalendar := ⟨⟨120⟩, ⟨270⟩⟩

/--
Finding FTP-2: a Team can refer a player on the day the Panel clears him, and the
player is barred again, while a not-fit report blocks re-referral for months.
-/
-- Art. XXII §11(c), §11(e)(ii), §11(f), §11(g)
theorem clearedPlayer_canBeReReferredAtOnce :
    runEvents .notReferred
        [.refer (.team employingTeam) .unfitness ⟨0⟩, .signRelease,
          .issueReport .fit sampleCalendar, .signInformedConsent,
          .refer (.team employingTeam) .unfitness ⟨1⟩]
      = some .awaitingRelease
    ∧ isPermittedToPlay .awaitingRelease = false := by
  decide

/-- The not-fit branch: a re-referral the day after the report is refused. -/
-- Art. XXII §11(f)
theorem notClearedPlayer_cannotBeReReferredEarly :
    runEvents .notReferred
        [.refer (.team employingTeam) .unfitness ⟨0⟩, .signRelease,
          .issueReport .notFit sampleCalendar,
          .refer (.team employingTeam) .materiallyChangedCircumstances ⟨1⟩]
      = none := by
  decide

/-! ## Who may refer: "a Team" -/

-- Art. XXII §11(c)
/-- The two readings of "a Team" in §11(c). -/
inductive TeamStandingReading where
  /-- Literal: any Team that a physician has advised. -/
  | anyTeam
  /-- Narrow: only the Team that holds the player's Contract, if any. -/
  | contractTeamOnly
  deriving DecidableEq, Repr

-- Art. XXII §11(c)
/-- Returns whether a party has standing to refer a player under the chosen reading. -/
def hasReferralStanding (reading : TeamStandingReading) (contractTeam : Option TeamId)
    (party : ReferringParty) : Bool :=
  match party, reading with
  | .nba, _ | .playersAssociation, _ => true
  | .team _, .anyTeam => true
  | .team team, .contractTeamOnly =>
      match contractTeam with
      | none => true
      | some holder => holder == team

/--
Finding FTP-1: under the literal reading a rival Team has standing to refer
another Team's player, and the referral bars him from playing.
-/
-- Art. XXII §11(c), §14(h)
theorem rivalTeamReferral_dependsOnReading :
    hasReferralStanding .anyTeam (some employingTeam) (.team rivalTeam) = true
    ∧ hasReferralStanding .contractTeamOnly (some employingTeam) (.team rivalTeam) = false
    ∧ (step .notReferred (.refer (.team rivalTeam) .unfitness ⟨0⟩)).map isPermittedToPlay
      = some false := by
  decide

/-! ## §11(g): the Evaluation Period -/

-- Art. XXII §11(g)
/-- The calendar facts that fix the end of the Evaluation Period for one report. -/
structure EvaluationCalendar where
  reportIssued : DayNumber
  tradeDeadline : DayNumber
  /-- The May 31 that ends the Season of the trade deadline. -/
  mayThirtyFirst : DayNumber
  /-- The August 1 that follows that May 31. -/
  followingAugustFirst : DayNumber
  deriving DecidableEq, Repr

-- Art. XXII §11(g)
/-- Returns the last day of the Evaluation Period. -/
def computeEvaluationDeadline (calendar : EvaluationCalendar) : DayNumber :=
  let windowStart := calendar.tradeDeadline.index - 60
  if windowStart ≤ calendar.reportIssued.index
      ∧ calendar.reportIssued.index ≤ calendar.mayThirtyFirst.index then
    calendar.followingAugustFirst
  else
    calendar.reportIssued.addDays 60

/--
Outside the August 1 window, the 60-day period ends before the trade deadline
when the report precedes the window, so the Team can still trade the player.
-/
-- Art. XXII §11(g)
theorem evaluationDeadline_beforeTradeDeadline (calendar : EvaluationCalendar)
    (deadlineLate : 60 ≤ calendar.tradeDeadline.index)
    (reportBeforeWindow : calendar.reportIssued.index < calendar.tradeDeadline.index - 60) :
    (computeEvaluationDeadline calendar).index < calendar.tradeDeadline.index := by
  have notInWindow : ¬(calendar.tradeDeadline.index - 60 ≤ calendar.reportIssued.index
      ∧ calendar.reportIssued.index ≤ calendar.mayThirtyFirst.index) := by omega
  simp only [computeEvaluationDeadline, notInWindow, ↓reduceIte, DayNumber.addDays]
  omega

/--
A report issued on June 1 gives the Team one day less than a report issued on
May 31 (2024 day-of-year numbers: May 31 = 152, July 31 = 213, August 1 = 214).
The text is consistent; the step at the window's end is recorded as a note.
-/
-- Art. XXII §11(g)
theorem evaluationDeadline_stepsBackAfterMay31 :
    computeEvaluationDeadline ⟨⟨152⟩, ⟨39⟩, ⟨152⟩, ⟨214⟩⟩ = ⟨214⟩
    ∧ computeEvaluationDeadline ⟨⟨153⟩, ⟨39⟩, ⟨152⟩, ⟨214⟩⟩ = ⟨213⟩ := by
  decide

/-! ## §11(h) and Art. VII §4(h)(2): the Panel as career-ending physician -/

-- Art. XXII §11(h); Art. VII §4(h)(1)-(2)
/-- The facts that decide whether a Panel's report also settles the career-ending question. -/
structure CareerEndingRequest where
  teamRequested : Bool
  nbaAndPlayersAssociationAgreed : Bool
  /-- Art. VII §4(h)(1) waiting period met at referral or before the report. -/
  waitingPeriodMetBeforeReport : Bool
  deriving DecidableEq, Repr

-- Art. XXII §11(h)
/-- Returns whether §11(h) lets the Panel act as the Art. VII §4(h)(2) physician. -/
def isPanelCareerEndingPhysicianUnderXXII (request : CareerEndingRequest) : Bool :=
  request.teamRequested && request.waitingPeriodMetBeforeReport

-- Art. VII §4(h)(2)
/-- Returns whether Art. VII §4(h)(2) lets the Panel make the career-ending determination. -/
def isPanelCareerEndingPhysicianUnderVII (request : CareerEndingRequest) : Bool :=
  request.nbaAndPlayersAssociationAgreed

/--
Finding FTP-3: the two Articles name different gatekeepers. A Team request alone
satisfies Art. XXII §11(h) but not Art. VII §4(h)(2), and NBA-NBPA agreement
alone satisfies Art. VII §4(h)(2) but not Art. XXII §11(h).
-/
-- Art. XXII §11(h); Art. VII §4(h)(2)
theorem careerEndingGatekeepers_disagree :
    isPanelCareerEndingPhysicianUnderXXII ⟨true, false, true⟩ = true
    ∧ isPanelCareerEndingPhysicianUnderVII ⟨true, false, true⟩ = false
    ∧ isPanelCareerEndingPhysicianUnderXXII ⟨false, true, false⟩ = false
    ∧ isPanelCareerEndingPhysicianUnderVII ⟨false, true, false⟩ = true := by
  decide

/-! ## §11(a): Panel composition -/

-- Art. XXII §11(a)
/-- Who appointed a Panel member. -/
inductive Appointer where
  | nba
  | playersAssociation
  /-- Appointed by agreement of the NBA and Players Association appointees. -/
  | jointPhysicians
  deriving DecidableEq, Repr

-- Art. XXII §11(a)
/-- A Panel member, with the qualifications that §11(a)(i)-(iii) require. -/
structure PanelMember where
  appointer : Appointer
  boardCertifiedAndFellowshipTrained : Bool
  specialistInPanelSubject : Bool
  yearsPostFellowshipExperience : Nat
  deriving DecidableEq, Repr

-- Art. XXII §11(a)
/-- Returns whether a member meets §11(a)(i)-(iii). -/
def isQualifiedMember (member : PanelMember) : Bool :=
  member.boardCertifiedAndFellowshipTrained && member.specialistInPanelSubject
    && decide (10 ≤ member.yearsPostFellowshipExperience)

-- Art. XXII §11(a)
/-- Returns whether a party may remove the member: never the other party's appointee. -/
def mayRemoveMember (remover : ReferringParty) (member : PanelMember) : Bool :=
  match remover, member.appointer with
  | .nba, .playersAssociation => false
  | .playersAssociation, .nba => false
  | .team _, _ => false
  | _, _ => true

-- Art. XXII §10(c)(i), §11(a)
/-- Returns whether a removal notice dated (month, day) is served "by December 1". -/
def isServedByDecemberFirst (month day : Nat) : Bool :=
  month < 12 || (month == 12 && day ≤ 1)

/--
"By December 1 of any year" with immediate effect blocks only notices served on
December 2-31, so either party can remove the jointly-appointed physician at
almost any time.
-/
-- Art. XXII §10(c)(i), §11(a)
theorem removalNotice_blockedOnlyLateDecember (month day : Nat)
    (validMonth : 1 ≤ month ∧ month ≤ 12) :
    isServedByDecemberFirst month day = false ↔ month = 12 ∧ 2 ≤ day := by
  unfold isServedByDecemberFirst
  constructor
  · intro notServed
    simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Bool.and_eq_false_iff,
      beq_eq_false_iff_ne] at notServed
    omega
  · intro late
    simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Bool.and_eq_false_iff,
      beq_eq_false_iff_ne]
    omega

end NbaCba.ArticleXXII.FitnessToPlay
