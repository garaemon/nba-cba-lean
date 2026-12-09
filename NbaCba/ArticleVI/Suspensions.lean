import NbaCba.Core

/-!
# Game suspensions and pay reductions (Art. VI §1, §6(a), §21(b))

This module models:

- the per-game reduction of Current Base Compensation for a missed game
  (Art. VI §1(a), §1(b));
- the service of a suspension carried by a Free Agent into a Regular Season
  (Art. VI §1(c)), including a suspension carried from the NBAGL
  (Art. VI §21(b));
- the minimum collection for a long NBA suspension (Art. VI §6(a)).

Findings are recorded in `docs/findings/conduct-term-and-draft.md`.
-/

namespace NbaCba.ArticleVI.Suspensions

open NbaCba

/-! ## Per-game reductions (Art. VI §1(a), §1(b)) -/

-- Art. VI §1(a)
/-- Why a player missed games. -/
inductive AbsenceCause where
  /-- §1(a)(i): he failed or refused to render services, or was suspended for that. -/
  | refusalToRender
  /-- §1(a)(ii): he was suspended for proper cause other than a refusal. -/
  | otherProperCause
  deriving DecidableEq, Repr

-- Art. VI §1(a)(i): "1/91.6th"; §1(a)(ii): "1/145th" for fewer than twenty
-- games and "1/110th" for twenty games or more.
/-- Returns the share of Base Compensation that a run of missed games removes. -/
def computeReductionShare (cause : AbsenceCause) (missedGames : Nat) : Ratio :=
  match cause with
  | .refusalToRender => ⟨10 * missedGames, 916, by decide⟩
  | .otherProperCause =>
    if missedGames < 20 then ⟨missedGames, 145, by decide⟩
    else ⟨missedGames, 110, by decide⟩

/-- The whole Base Compensation, as a share. -/
def wholeSalary : Ratio := ⟨1, 1, by decide⟩

-- Art. XX §2(a): at most six Exhibition games before and three during a
-- Regular Season. A Team plays 82 Regular Season games, at most two Play-In
-- games, and at most 28 playoff games (four best-of-seven rounds).
/-- The games a Team plays in one Season, by kind. -/
structure SeasonGames where
  exhibition : Nat
  regularSeason : Nat
  playIn : Nat
  playoff : Nat
  deriving DecidableEq, Repr

/-- Returns the number of games that §1(a) counts as missed when a player misses them all. -/
def countGames (games : SeasonGames) : Nat :=
  games.exhibition + games.regularSeason + games.playIn + games.playoff

/-- A Team that plays four preseason games and loses a six-game first-round series. -/
def firstRoundExit : SeasonGames := ⟨4, 82, 0, 6⟩

/-- The most games a Team can play in one Season. -/
def longestSeason : SeasonGames := ⟨9, 82, 2, 28⟩

/-- A season-long holdout on a first-round playoff Team loses more than his whole Base Compensation. -/
theorem holdout_reduction_exceeds_whole_salary :
    wholeSalary < computeReductionShare .refusalToRender (countGames firstRoundExit) := by
  decide

/-- A suspension over the longest possible Season removes more than the whole Base Compensation. -/
theorem long_suspension_reduction_exceeds_whole_salary :
    wholeSalary < computeReductionShare .otherProperCause (countGames longestSeason) := by
  decide

-- Art. XXXIX §5(b): the Force Majeure reduction caps the count by deeming
-- "five (5) Exhibition games, eighty-two (82) Regular Season games, and 5.6
-- playoff games", so its 1/92.6th share never passes the whole Compensation.
/-- Returns the Force Majeure share, which deems a fixed schedule of 92.6 games. -/
def computeForceMajeureShare (missedGames : Nat) : Ratio :=
  ⟨10 * Nat.min missedGames 92, 926, by decide⟩

/-- The Force Majeure share stays within the whole Compensation for any number of games. -/
theorem force_majeure_share_never_exceeds_whole (missedGames : Nat) :
    computeForceMajeureShare missedGames ≤ wholeSalary := by
  show 10 * Nat.min missedGames 92 * 1 ≤ 1 * 926
  have bounded : Nat.min missedGames 92 ≤ 92 := Nat.min_le_right _ _
  omega

/-! ## Suspensions carried by a Free Agent (Art. VI §1(c)) -/

-- Art. VI §1(c)(i): served "as of the day following the day on which the Team
-- ... has played a number of games ... equal to one and one-half (1.5) times
-- the number of games that remained ... (rounded up to the nearest whole
-- number)".
/-- Returns the number of games the reference Team must play before the suspension is served. -/
def countGamesUntilServed (remainingGames : Nat) : Nat := (3 * remainingGames + 1) / 2

/-- Returns whether §1(c)(i) treats the suspension as served once the Team has played the games. -/
def isServedUnderClauseOne (remainingGames teamGamesPlayed : Nat) : Bool :=
  countGamesUntilServed remainingGames ≤ teamGamesPlayed

-- Art. VI §1(c), last sentence: on signing, the games served "shall equal
-- two-thirds (2/3) of the number of games played by his prior Team ...
-- (rounded to the nearest whole number)". Two thirds of a whole number never
-- ends in one half, so rounding has no tie.
/-- Returns the games credited when the player signs, under the clarifying sentence. -/
def countGamesCreditedOnSigning (teamGamesPlayed : Nat) : Nat := (4 * teamGamesPlayed + 3) / 6

/-- Returns the games still to serve with the new Team after signing. -/
def countGamesLeftAfterSigning (remainingGames teamGamesPlayed : Nat) : Nat :=
  remainingGames - countGamesCreditedOnSigning teamGamesPlayed

/-- Signing one game before §1(c)(i) completes an odd-length suspension completes it at once. -/
theorem signing_one_game_early_completes_odd_suspension (remainingGames : Nat)
    (isOdd : remainingGames % 2 = 1) :
    let teamGamesPlayed := countGamesUntilServed remainingGames - 1
    isServedUnderClauseOne remainingGames teamGamesPlayed = false ∧
      countGamesLeftAfterSigning remainingGames teamGamesPlayed = 0 := by
  simp only [isServedUnderClauseOne, countGamesLeftAfterSigning,
    countGamesCreditedOnSigning, decide_eq_false_iff_not, Nat.not_le]
  unfold countGamesUntilServed
  omega

/-- A one-game suspension: an unsigned player waits for two Team games, a signing player for one. -/
example :
    isServedUnderClauseOne 1 1 = false ∧ countGamesLeftAfterSigning 1 1 = 0 := by
  decide

/-- The clarifying sentence never credits more games than remained. -/
theorem signing_credit_never_overshoots (remainingGames teamGamesPlayed : Nat)
    (notYetServed : teamGamesPlayed < countGamesUntilServed remainingGames) :
    countGamesCreditedOnSigning teamGamesPlayed ≤ remainingGames := by
  unfold countGamesCreditedOnSigning
  unfold countGamesUntilServed at notYetServed
  omega

-- Art. VI §1(c)(i) and §21(b)
/-- Where a suspension that a Free Agent carries into a Regular Season came from. -/
inductive SuspensionOrigin where
  /-- Imposed by the NBA while the player was under Contract with the Team. -/
  | nbaUnderContract (team : TeamId)
  /-- Imposed by the NBA while the player was a Free Agent; the Team is the
  last Team he was under Contract with. -/
  | nbaAsFreeAgent (lastTeam : TeamId)
  /-- §21(b): imposed by the NBAGL. The Team is "the NBA team, if any, with
  which the player first signs a Player Contract following imposition". -/
  | nbagl (firstSigningTeam : Option TeamId)
  deriving DecidableEq, Repr

/-- Returns the Team whose games §1(c)(i) counts, if the text fixes one. -/
def findReferenceTeam : SuspensionOrigin → Option TeamId
  | .nbaUnderContract team => some team
  | .nbaAsFreeAgent lastTeam => some lastTeam
  | .nbagl firstSigningTeam => firstSigningTeam

/-- Until an NBAGL-suspended Free Agent signs, §1(c)(i) has no Team to count games for. -/
example : findReferenceTeam (.nbagl none) = none := rfl

/-! ## Minimum collection (Art. VI §6(a)) -/

-- Art. VI §6(a): "with respect to any suspension imposed on a player by the
-- NBA of five (5) games or more, the NBA shall be required to collect a
-- suspension-related Compensation amount equal to at least five (5) games".
/-- Returns the minimum number of suspension games whose pay the NBA must collect. -/
def countMinimumCollectedGames (suspensionGames : Nat) : Nat :=
  if 5 ≤ suspensionGames then 5 else 0

/-- The minimum collection never exceeds the suspension. -/
theorem minimum_collection_within_suspension (suspensionGames : Nat) :
    countMinimumCollectedGames suspensionGames ≤ suspensionGames := by
  unfold countMinimumCollectedGames
  split <;> omega

end NbaCba.ArticleVI.Suspensions
