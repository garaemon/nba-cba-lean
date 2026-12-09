import NbaCba.Core

/-!
# Education Trust funding and additional player benefits

Formalizes the amounts in Art. IV §5(d) and §6:

- §5(d)(1)-(4): the Education Trust funding caps and their 5% growth.
- §6(b): the High School Basketball Camp funding and its 7.5% growth.
- §6(c): the Player Playoff Pool.
- §6(d): the In-Season Tournament prize amounts, checked against the CBA's
  example and the knockout format of Art. XX §4(b).

The CBA states no rounding for these growth rules; every product here rounds
down to a whole dollar.
-/

namespace NbaCba.ArticleIV.AdditionalBenefits

open NbaCba

/-- Returns the amount after `years` compound increases by `ratio`, each rounded down. -/
def growAnnually (ratio : Ratio) (initial : Dollars) : Nat → Dollars
  | 0 => initial
  | years + 1 => ratio.applyFloor (growAnnually ratio initial years)

/-! ## §5(d): Education Trust funding caps -/

/-- The three Education Trust programs with a funding cap. -/
-- Art. IV §5(d)(1)-(3)
inductive EducationProgram where
  | educationAndCareerCounseling
  | careerTransition
  | healthEducation
  deriving DecidableEq, Repr

/-- Returns the program's 2023-24 funding cap. -/
-- Art. IV §5(d)(1)-(3)
def computeInitialProgramCap : EducationProgram → Dollars
  | .educationAndCareerCounseling => 2_020_339
  | .careerTransition => 893_397
  | .healthEducation => 628_549

/-- Returns the program's funding cap `yearsAfter2023` Salary Cap Years after 2023-24. -/
-- Art. IV §5(d)(4)
def computeProgramCap (program : EducationProgram) (yearsAfter2023 : Nat) : Dollars :=
  growAnnually (Ratio.perMille 1050) (computeInitialProgramCap program) yearsAfter2023

/-! ## §6(b): High School Basketball Camp -/

/-- Returns the camp funding `seasonsAfter2023` Seasons after 2023-24. -/
-- Art. IV §6(b)
def computeCampFunding (seasonsAfter2023 : Nat) : Dollars :=
  growAnnually (Ratio.perMille 1075) 1_595_792 seasonsAfter2023

/-! ## §6(c): Player Playoff Pool -/

/-- The base amount of the Player Playoff Pool, scaled by BRI growth since 2021-22. -/
-- Art. IV §6(c)(i)
def playoffPoolBase : Dollars := 31_014_350

/-- The increase for each Team added above sixteen playoff Teams. -/
-- Art. IV §6(c)(1)
def playoffPoolIncreasePerAddedTeam : Dollars := 615_000

/-- The inputs to one Salary Cap Year's Player Playoff Pool. -/
-- Art. IV §6(c)
structure PlayoffPoolYear where
  priorYearBri : Dollars
  playoffTeams : Nat

/-- Returns the Player Playoff Pool for the year, given the prior year's pool. -/
-- Art. IV §6(c), §6(c)(1)
def computePlayoffPool (bri2021 : Dollars)
    (priorPool : Dollars) (year : PlayoffPoolYear) : Dollars :=
  let scaled : Dollars := ⟨playoffPoolBase.amount * year.priorYearBri.amount / bri2021.amount⟩
  Dollars.max scaled priorPool
    + ⟨playoffPoolIncreasePerAddedTeam.amount * (year.playoffTeams - 16)⟩

/-- Returns the pools of successive years, starting from the pool before the first. -/
-- Art. IV §6(c)
def computePlayoffPools (bri2021 : Dollars)
    (priorPool : Dollars) : List PlayoffPoolYear → List Dollars
  | [] => []
  | year :: laterYears =>
    let pool := computePlayoffPool bri2021 priorPool year
    pool :: computePlayoffPools bri2021 pool laterYears

/--
Finding ADD-1: with flat BRI and eighteen playoff Teams for three years, the
"greater of" floor in §6(c)(ii) carries each year's $1.23 million increase into
the next, so the increase compounds to $3.69 million.
-/
-- Art. IV §6(c)(ii), §6(c)(1)
theorem playoffExpansionIncreaseCompounds :
    computePlayoffPools 100 31_014_350
        [⟨100, 18⟩, ⟨100, 18⟩, ⟨100, 18⟩]
      = [32_244_350, 33_474_350, 34_704_350] := by
  decide

/-! ## §6(d): In-Season Tournament prizes -/

/-- How far a Team went in the IST knockout stage. -/
-- Art. XX §4(b); Art. IV §6(d)(1)
inductive KnockoutFinish where
  | lostQuarterfinal
  | lostSemifinal
  | lostFinal
  | wonFinal
  deriving DecidableEq, Repr

/--
Returns the knockout stage games the Team played. Every knockout game is single
elimination, and the stage has three rounds.
-/
-- Art. XX §4(b)(ii)-(iv)
def countKnockoutGames : KnockoutFinish → Nat
  | .lostQuarterfinal => 1
  | .lostSemifinal => 2
  | .lostFinal => 3
  | .wonFinal => 3

/-- Returns the 2023-24 prize for an IST Player on a Team with the finish. -/
-- Art. IV §6(d)(1)(i)
def computeBasePrize : KnockoutFinish → Dollars
  | .wonFinal => 500_000
  | .lostFinal => 200_000
  | .lostSemifinal => 100_000
  | .lostQuarterfinal => 50_000

/-- The knockout games for which the player was on the Active or Inactive List. -/
-- Art. IV §6(d)(1)
structure KnockoutParticipation where
  gamesUnderStandardContract : Nat
  /-- Games under a Two-Way or 10-Day Contract, which count as one-half each. -/
  gamesUnderTwoWayOrTenDay : Nat

/--
Returns the 2023-24 prize: the base prize times the player's half-weighted games
over the Team's knockout games, rounded down.
-/
-- Art. IV §6(d)(1), proviso
def computeIstPrize (finish : KnockoutFinish) (participation : KnockoutParticipation) : Dollars :=
  let halfGames :=
    2 * participation.gamesUnderStandardContract + participation.gamesUnderTwoWayOrTenDay
  ⟨(computeBasePrize finish).amount * halfGames / (2 * countKnockoutGames finish)⟩

/-- The CBA's example: a Two-Way Player on the winning Team for all its knockout games. -/
def exampleTwoWayWinner : KnockoutParticipation := ⟨0, countKnockoutGames .wonFinal⟩

/--
Finding ADD-2: the IST winner plays three knockout games, not the "four (4)" of
the CBA's example. The example's $250,000 still comes out, because 1.5 of 3 and
2 of 4 are both one half.
-/
-- Art. IV §6(d)(1), example; Art. XX §4(b)
theorem istExampleCountsFourGamesButWinnerPlaysThree :
    countKnockoutGames .wonFinal = 3 ∧
    countKnockoutGames .wonFinal ≠ 4 ∧
    computeIstPrize .wonFinal exampleTwoWayWinner = 250_000 := by
  decide

end NbaCba.ArticleIV.AdditionalBenefits
