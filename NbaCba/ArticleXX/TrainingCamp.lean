import NbaCba.Core

/-!
# Training camp and preseason (Art. XX §1, §2)

Formalizes the training camp report days of Art. XX §1(a)-(c), the Day Off
compensation for Global Games Teams, the Two-a-Day Period of §1(e)(i), and
the preseason Exhibition game limits of §2.

Report days are counted backwards from the first game of the Regular
Season, so a larger count means an earlier date. "The earlier of" two report
days is therefore the larger count.
-/

namespace NbaCba.ArticleXX.TrainingCamp

open NbaCba

/-- A whole number of days before the first game of the Regular Season. -/
-- Art. XX §1(a)
structure DaysBeforeOpener where
  count : Nat
  deriving DecidableEq, Repr

/-- The day before the opener on which Veterans of an ordinary Team may first be required to report. -/
-- Art. XX §1(a)
def veteranDefaultReportDay : DaysBeforeOpener := ⟨22⟩

/-- The report day before which a Global Games Team owes Veterans compensating Days Off. -/
-- Art. XX §1(b), last sentence
def veteranCompensationThreshold : DaysBeforeOpener := ⟨25⟩

/-- The report day before which a Global Games Team owes First-Year Players compensating Days Off. -/
-- Art. XX §1(c), second sentence
def firstYearCompensationThreshold : DaysBeforeOpener := ⟨35⟩

/-- The regions outside North America that §1(b) distinguishes. -/
-- Art. XX §1(b)(i)-(iii)
inductive GlobalRegion where
  | southAmerica
  | europe
  | africaAsiaOrOceania
  deriving DecidableEq, Repr

/-- Returns the earliest Veteran report day that a game in the region allows. -/
-- Art. XX §1(b)(i)-(iii)
def computeRegionReportDay : GlobalRegion → DaysBeforeOpener
  | .southAmerica => ⟨26⟩
  | .europe => ⟨27⟩
  | .africaAsiaOrOceania => ⟨28⟩

/-- Whether a game abroad is an Exhibition game or a Regular Season game. -/
-- Art. XX §1(b)
inductive ForeignGameKind where
  | exhibition
  | regularSeason
  deriving DecidableEq, Repr

/-- When a game abroad is played relative to the Regular Season. -/
-- Art. XX §1(b)
inductive ForeignGameTiming where
  | beforeRegularSeason
  | withinFirstTenDaysOfRegularSeason
  | laterInRegularSeason
  deriving DecidableEq, Repr

/-- A game that a Team is scheduled to play outside North America. -/
-- Art. XX §1(b)
structure ForeignGame where
  kind : ForeignGameKind
  timing : ForeignGameTiming
  region : GlobalRegion
  deriving DecidableEq, Repr

/--
The two readings of "one (1) or more Exhibition or Regular Season games
during the first ten (10) days of the Regular Season".
-/
-- Art. XX §1(b)
inductive GlobalGamesReading where
  /-- The ten-day window qualifies both kinds of game. -/
  | windowCoversBothKinds
  /-- The ten-day window qualifies only Regular Season games, so preseason games abroad count. -/
  | windowCoversRegularSeasonOnly
  deriving DecidableEq, Repr

/-- Returns whether a game abroad makes the Team a Global Games Team under a reading. -/
-- Art. XX §1(b)
def isGlobalGame (reading : GlobalGamesReading) (game : ForeignGame) : Bool :=
  match reading, game.kind, game.timing with
  | _, _, .withinFirstTenDaysOfRegularSeason => true
  | .windowCoversRegularSeasonOnly, .exhibition, .beforeRegularSeason => true
  | _, _, _ => false

/-- Returns the earliest day on which Veterans may be required to report. -/
-- Art. XX §1(a), §1(b)
def computeVeteranReportDay (reading : GlobalGamesReading) (foreignGames : List ForeignGame) :
    DaysBeforeOpener :=
  let qualifyingGames := foreignGames.filter (isGlobalGame reading)
  ⟨qualifyingGames.foldl
    (fun earliest game => Nat.max earliest (computeRegionReportDay game.region).count)
    veteranDefaultReportDay.count⟩

/-- A preseason game abroad, such as an October Exhibition game in Asia. -/
def preseasonGameInAsia : ForeignGame :=
  ⟨.exhibition, .beforeRegularSeason, .africaAsiaOrOceania⟩

/--
A Team whose only game abroad is a preseason Exhibition game may open camp
28 days before the opener under one reading and only 22 days under the other.
-/
-- Art. XX §1(a), §1(b)
theorem globalGamesReadings_disagree :
    computeVeteranReportDay .windowCoversBothKinds [preseasonGameInAsia] = ⟨22⟩ ∧
    computeVeteranReportDay .windowCoversRegularSeasonOnly [preseasonGameInAsia] = ⟨28⟩ := by
  decide

/-- Returns the Days Off a Global Games Team owes a Veteran who reported on the given day. -/
-- Art. XX §1(b), last sentence
def computeVeteranCompensatingDaysOff (veteranReportDay : DaysBeforeOpener) : Nat :=
  veteranReportDay.count - veteranCompensationThreshold.count

/-- Holds when a First-Year Player's report day is no more than ten days before the Veterans'. -/
-- Art. XX §1(c), first sentence
def isFirstYearReportDayAllowed (veteranReportDay firstYearReportDay : DaysBeforeOpener) : Prop :=
  firstYearReportDay.count ≤ veteranReportDay.count + 10

instance (veteranReportDay firstYearReportDay : DaysBeforeOpener) :
    Decidable (isFirstYearReportDayAllowed veteranReportDay firstYearReportDay) :=
  inferInstanceAs (Decidable (_ ≤ _))

/--
Returns the Days Off owed to a First-Year Player under the literal text: only
when Veterans report before the 25th day and the First-Year Player reports
exactly ten days before them.
-/
-- Art. XX §1(c), second sentence
def computeFirstYearCompensatingDaysOffLiterally
    (veteranReportDay firstYearReportDay : DaysBeforeOpener) : Nat :=
  if veteranCompensationThreshold.count < veteranReportDay.count ∧
      firstYearReportDay.count = veteranReportDay.count + 10 then
    firstYearReportDay.count - firstYearCompensationThreshold.count
  else
    0

/--
A Team with a game in Asia may call Veterans on day 28 and First-Year Players
on day 37 or 38. Day 38 earns three Days Off, but the earlier-than-day-35
report on day 37 earns none, because it is not "ten (10) days prior".
-/
-- Art. XX §1(c)
theorem firstYearCompensation_notMonotone :
    isFirstYearReportDayAllowed ⟨28⟩ ⟨37⟩ ∧
    computeFirstYearCompensatingDaysOffLiterally ⟨28⟩ ⟨37⟩ = 0 ∧
    computeFirstYearCompensatingDaysOffLiterally ⟨28⟩ ⟨38⟩ = 3 ∧
    computeVeteranCompensatingDaysOff ⟨28⟩ = 3 := by
  decide

/-- The Two-a-Day Period lies within camp days 2 through 14, which hold 13 calendar days. -/
-- Art. XX §1(e)(i)
def countTwoADayWindowDays : Nat := 14 - 2 + 1

/-- The six-day Two-a-Day Period always fits in its 13-day window. -/
-- Art. XX §1(e)(i)
theorem twoADayPeriod_fitsWindow : 6 ≤ countTwoADayWindowDays := by decide

/-- The most preseason Exhibition games a Team may play. -/
-- Art. XX §2(a)
def maximumPreseasonExhibitionGames : Nat := 6

/--
Counts the days from a camp start through the fourth day before the opener;
§2(b) bars Exhibition games on the three days before the first game.
-/
-- Art. XX §1(a), §2(b)
def countPreseasonExhibitionDays (campStart : DaysBeforeOpener) : Nat :=
  campStart.count - 3

/-- A Team that opens camp on the latest permitted day still has room for six Exhibition games. -/
-- Art. XX §1(a), §2(a)-(b)
theorem preseasonWindow_fitsSixExhibitions :
    maximumPreseasonExhibitionGames ≤ countPreseasonExhibitionDays veteranDefaultReportDay := by
  decide

end NbaCba.ArticleXX.TrainingCamp
