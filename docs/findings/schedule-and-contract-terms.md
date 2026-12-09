# Findings: Scheduling, All-Star, Off-Season Events, and Contract Terms

This file covers Art. XX (Scheduling), XXI (NBA All-Star Game), XXIII
(Exhibition Games and Off-Season Games and Events), XXIV (Prohibition of
No-Trade Contracts), XXV (Limitation on Deferred Compensation), XXVI (Team
Rules), XXVII (Right of Set-Off), and XXVIII (Media Rights).

Lean modules:

- `NbaCba/ArticleXX/TrainingCamp.lean` (`NbaCba.ArticleXX.TrainingCamp`)
- `NbaCba/ArticleXX/InSeasonTournament.lean`
  (`NbaCba.ArticleXX.InSeasonTournament`)
- `NbaCba/ArticleXX/DaysOff.lean` (`NbaCba.ArticleXX.DaysOff`)
- `NbaCba/ArticleXXI/AllStar.lean` (`NbaCba.ArticleXXI.AllStar`)
- `NbaCba/ArticleXXIII/OffSeasonEvents.lean`
  (`NbaCba.ArticleXXIII.OffSeasonEvents`)
- `NbaCba/ArticleXXIV/NoTrade.lean` (`NbaCba.ArticleXXIV.NoTrade`)
- `NbaCba/ArticleXXV/DeferredCompensation.lean`
  (`NbaCba.ArticleXXV.DeferredCompensation`)
- `NbaCba/ArticleXXVII/SetOff.lean` (`NbaCba.ArticleXXVII.SetOff`)

Line numbers refer to `docs/nba_cba.md`. The quoted text of SCH-1, SCH-2,
SCH-6, and the Art. XXI prize tables was checked against the PDF.

## Drafting errors

### SCH-1: The IST prize example gives the champion four knockout games

- Kind: inconsistency
- Confidence: high
- Text: Art. XX §4(b)(i)-(iv) (13529-13554): "Eight (8) Teams shall
  participate in the knockout stage"; each game is "single elimination"; the
  rounds are the "IST Quarterfinals", the "IST Semifinals Games", and the
  "IST Finals Game". Art. IV §6(d)(1) (3999-4011): "if a Two-Way Player is on
  the Active or Inactive List of the Team that wins the In-Season Tournament
  for all four (4) of the Team's knockout stage games ... the denominator of
  which is four (4) (i.e., the total number of knockout stage games played by
  the Team)".
- Lean: `prizeExample_knockoutGamesUnreachable`,
  `prizeExample_amountUnaffected`
- Why it matters: An eight-Team single-elimination bracket has three rounds.
  The champion plays exactly three knockout games, and no Team can play four.
  The example's answer, $250,000, is still right, because a half-credit
  fraction is 1/2 for three games as well as four. A reader who uses the
  example to check the denominator rule gets the wrong game count. The error
  sits in Art. IV, but Art. XX §4 is the provision it contradicts.

### SCH-2: Art. XXIII §1(c) cites the UPC for a six-game limit that the UPC does not state

- Kind: inconsistency
- Confidence: high
- Text: Art. XXIII §1(c) (14914-14917): the Hall of Fame game "shall be
  considered as one of the six (6) Exhibition games prior to the Regular
  Season referred to in Paragraph 2 of the Uniform Player Contract."
  Exhibit A ¶2(d) (20247-20248) lists only "Exhibition games scheduled by the
  Team or the League during and prior to any Regular Season". The limit is in
  Art. XX §2(a) (13495-13497): "Exhibition games prior to any Regular Season
  shall not exceed six (6)".
- Lean: `sixGameLimit_citesWrongProvision`
- Why it matters: The cross-reference points at a paragraph with no number.
  The intended target is evidently Art. XX §2(a). The practical effect is
  small, because the Hall of Fame game still counts toward the Art. XX §2(a)
  limit as an Exhibition game.

## Scheduling (Art. XX)

### SCH-3: The IST Quarterfinal pairing breaks when the wildcard outranks a group winner

- Kind: ambiguity
- Confidence: medium
- Text: Art. XX §4(b)(iii) (13542-13548): "in each Conference, (A) the Team
  with the highest winning percentage in group stage games shall host the
  'wildcard' Team, and (B) the Team with the second-highest winning
  percentage in group stage games shall host the Team with the third-highest
  winning percentage in group stage games." §4(b)(i)(1) also selects "The
  Team with the best winning percentage in group stage games" in each group.
- Lean: `groupStage_bestRecordNotUnique`, `wildcardRankedSecond_breaksPairing`,
  `wildcardRankedFourth_pairingValid`
- Why it matters: The ranking in (A) and (B) is over all Teams, not only the
  group winners. A wildcard at 3-1 ties any 3-1 group winner. If the
  tiebreaker ranks the wildcard second, (B) makes the wildcard host a game
  while (A) makes it visit another, and one group winner has no game. The
  natural fix ranks only the three group winners in (A) and (B). The CBA also
  gives no tiebreaker for equal winning percentages, which are common after
  four games. §4 lets "the NBA ... determine and supervise the arrangements",
  which can supply a tiebreaker, but a tiebreaker cannot repair the pairing
  of (B). Knockout seeding affects home court and, through the Art. IV
  §6(d)(1) prize pool, player money.

### SCH-4: The In-Season Tournament format fails for any league other than 30 Teams

- Kind: gap
- Confidence: medium
- Text: Art. XX §4(a)(i)-(ii) (13516-13528): "the NBA shall divide the Teams
  in each Conference into three (3) groups of five (5) Teams each", with one
  Team from each of five tiers ("First- through third-highest" through
  "Thirteenth- through fifteenth-highest"). §4(b)(vi): "The twenty-two (22)
  teams that do not participate in the knockout stage". Art. XL §1
  (19828-19838): "The NBA may determine during the term of this Agreement to
  expand the number of Teams".
- Lean: `thirtyTeamLeague_fitsTournament`,
  `expandedConference_cannotFormGroupStage`
- Why it matters: Every count in §4 assumes 15 Teams per Conference. Art. XL
  lets the NBA expand during the term, and Art. XL needs Players Association
  approval only for the expansion draft terms. After an expansion to 32
  Teams, §4(a)(i) cannot be performed, and §4(b)(vi) names the wrong number
  of Teams that receive two extra games. §4(c)(v) keeps the 82-game cap of
  §3 consistent only for this exact bracket.

### SCH-5: A First-Year Player called less than ten days before the Veterans gets no Days Off

- Kind: ambiguity
- Confidence: medium
- Text: Art. XX §1(c) (13396-13410): First-Year Players may report "no
  earlier than ten (10) days prior to the date that Veterans on such Team are
  required to attend. If a Global Games Team requires Veteran Players ... to
  attend training camp earlier than the twenty-fifth day ... and further
  requires First-Year Players to attend training camp on a date that is ten
  (10) days prior to the date that Veterans ... are required to attend, then
  ... each such First-Year Player shall be provided one (1) Day Off for each
  day earlier than the thirty-fifth day".
- Lean: `firstYearCompensation_notMonotone`
- Why it matters: The compensation applies only when the gap is exactly ten
  days. A Team with a game in Asia may call Veterans on day 28. If it calls
  First-Year Players on day 38, they earn three Days Off. If it calls them on
  day 37, which is still two days before day 35, they earn none. The
  measure, "each day earlier than the thirty-fifth day", suggests that the
  drafters meant any report before day 35, not only the ten-day gap.

### SCH-6: It is unclear whether preseason games abroad make a Global Games Team

- Kind: ambiguity
- Confidence: medium
- Text: Art. XX §1(b) (13376-13379): "a Team that is scheduled during a
  particular NBA Season to participate outside North America in one (1) or
  more Exhibition or Regular Season games during the first ten (10) days of
  the Regular Season (each such Team, a 'Global Games Team')".
- Lean: `globalGamesReadings_disagree`
- Why it matters: If "during the first ten (10) days of the Regular Season"
  qualifies both kinds of game, a preseason Exhibition game abroad never
  qualifies. Exhibition games abroad inside the first ten Regular Season days
  are rare. So the word "Exhibition" would do almost no work. If the window
  qualifies only Regular Season games, a Team with a preseason game in Asia
  may open camp on day 28 instead of day 22. The rest of §1 contemplates
  preseason travel abroad: §1(d)(iii) mentions "exhibition games outside of
  the United States or Canada", and §1(e)(i) mentions "international travel
  for pre-season events". The reading decides when Veterans must report and
  how many compensating Days Off they receive.

### SCH-7: A traded player can lawfully receive far fewer than 18 Days Off

- Kind: gap
- Confidence: medium
- Text: Art. XX §9(a) (13662-13664): "Each Team will provide a minimum of
  eighteen (18) Days Off during each Regular Season ... on dates to be
  determined by the Team." §9(d) (13723-13732): "the assignor Team's
  obligation pursuant to Article XX, Section 9(a) shall be deemed satisfied
  ... and the acquiring Team will provide the player a minimum number of Days
  Off ... calculated as if the player had entered into a Rest-of-Season
  Contract".
- Lean: `tradedPlayer_canGetOneThirdOfDaysOff`
- Why it matters: The assignor's obligation is deemed satisfied whatever it
  gave, and §9(a) lets each Team pick the dates. A Team that planned most
  Days Off for late in the season can trade a player with 55 days left
  having given none. The acquiring Team then owes 6 (18 x 55 / 174, rounded).
  The player gets 6 Days Off instead of 18. §9(d) also deems only the §9(a)
  obligation satisfied. A player who signed after the opener has a §9(c)
  obligation, and §9(d) does not say that the assignor's §9(c) obligation is
  deemed satisfied.

### SCH-8: The Days Off proration has no rule for an exact half

- Kind: ambiguity
- Confidence: low
- Text: Art. XX §9(c) (13703-13709): "a minimum number of Days Off ...
  rounded up or down to the nearest whole Day Off, calculated by multiplying
  18 by a fraction". §5(b) (13595-13600): the Regular Season "shall equal
  approximately one hundred seventy-four (174)" days.
- Lean: `exactHalf_unreachable_season174`, `exactHalf_reachable_season176`
- Why it matters: For a season of exactly 174 days, no Contract lands on an
  exact half. A 176-day season, which "approximately" allows, gives 4.5 Days
  Off to a Contract that covers 44 days. The text does not say whether that
  is 4 or 5. The stake is one Day Off.

### SCH-9: The inter-squad scrimmage rule cannot apply with a 16-Team playoff

- Kind: inconsistency
- Confidence: high (low impact)
- Text: Art. XXIII §2 (14921-14927): "any Team that qualifies for the
  playoffs but is not required to participate in the first round thereof may
  ... require its players to participate in one inter-squad game or
  scrimmage". Art. XXIX §8(a)-(b) (15950-15954): "The number of Teams
  participating in the playoffs shall equal sixteen (16)", and "Each round of
  the playoffs shall be played in a best-of-seven-games format".
- Lean: `interSquadScrimmage_unreachable`
- Why it matters: With 16 Teams, every playoff Team plays the first round, so
  no Team meets the condition. Play-In Games are separate from the playoffs
  (Art. XXIX §2(e), §8(c)), so a Team that skips the Play-In does not skip a
  "first round". The rule revives only if the NBA uses its Art. XXIX §8(a)
  right to enlarge the field to a size that needs byes.

## Contract terms (Art. XXIV, XXV, XXVII)

### CT-1: A set-off amount can exceed the year's liability, and §5(a) spreads all of it

- Kind: ambiguity
- Confidence: medium
- Text: Art. XXVII §1(a), Step 3 (15289-15295): "the reduction in the First
  Team's liability for unearned Base Compensation in respect of the relevant
  Salary Cap Year shall equal fifty percent (50%) of such amount." §5(a)
  (15374-15384): "The set-off amount in respect of each remaining Salary Cap
  Year ... shall be allocated such that each of the player's stretched
  protected Compensation payments ... are reduced on an equal basis over the
  applicable stretch period". Example (Z) speaks of the player's "aggregate
  then-remaining protected Compensation".
- Lean: `stretchedSetOff_exceedsYearLiability`, `exampleX_matches`,
  `examplesYZ_match`
- Why it matters: Step 3 has no cap. Take example (Y), but let Subsequent
  Team B pay $10 million for 2025-26. The Step 3 amount is $4,099,115, while
  the First Contract owes only $3 million for 2025-26. Without a stretch,
  the liability for that year simply drops to zero. With a stretch, §5(a)
  spreads "the set-off amount" over a pool that also holds 2024-25 money. If
  the whole amount is spread, the four remaining payments total $220,885. If
  the amount is capped at the year's liability, they total $1,320,000. The
  difference, $1,099,115, is pay that the First Contract owed for 2024-25.
  The examples use amounts below the yearly liability, so they do not
  decide the question.

### CT-2: "Years of Service for the Team" is undefined for a split Season

- Kind: ambiguity
- Confidence: medium
- Text: Art. XXIV §2(b) (15212-15219): "A Player Contract entered into by a
  player who has eight (8) or more Years of Service in the NBA and who has
  rendered four (4) or more Years of Service for the Team entering into such
  Contract may contain a prohibition or limitation of such Team's right to
  trade". Art. I §1(iiii) (919-923) credits a Year of Service to a player
  "for each year that he is on an NBA Active List or Inactive List for one (1)
  or more days", with no Team attached.
- Lean: `noTradeEligibility_dependsOnReading`
- Why it matters: A Season split between two Teams by a trade may count for
  both Teams, or only for the Team that finished it. Take a player with three
  full Seasons for Team A who is traded away in February of his fourth Season
  and returns to Team A as a free agent with 8 Years of Service. He can
  receive a no-trade clause under the first reading but not under the
  second. Art. II §7(a)(ii) (1749-1755) handles the same question for the
  Designated Veteran Player rules with an explicit trade proviso. Art. XXIV
  has none.

### CT-3: The 25% deferral limit counts bonuses that are never earned

- Kind: ambiguity
- Confidence: low
- Text: Art. XXV §1 (15225-15227): "No Uniform Player Contract may provide
  for Deferred Compensation for any Season that exceeds twenty-five percent
  (25%) of the player's Compensation for such Season." Art. I §1(k)
  (557-561): "'Compensation' means the compensation that is or could be
  earned".
- Lean: `deferralLimit_dependsOnMeasure`
- Why it matters: If the denominator includes bonuses that "could be
  earned", a Contract can add an unlikely incentive of 20% of Salary, the
  Art. II §12(a)(i) maximum, and defer 27.5% of Base Compensation. Measured
  on what the player actually earns, the same Season defers more than 25%.
  The text tests what the Contract "provide[s] for", which favors the
  could-be-earned reading, but it never says whether a Contract that fails
  after the fact violates §1. Deferred Compensation is rare, so the stake is
  small.

## Checks that passed

- Art. XX §3, §4(b)(vi), §4(c)(v): every Team ends the knockout period with
  two games that count toward the 82-game cap
  (`knockoutPeriod_equalizesSection3Counts`). The IST finalists play 83
  games, and the IST Finals Game is excluded from §3, so the cap holds
  (`finalists_playEightyThreeGames`).
- Art. XX §4(c): the excluded provisions exist and all count games or use
  game totals: Art. II §11(b)(ii)-(iii) (Two-Way Active List limits),
  §12(b) (signing bonus refund), §13(j) (bonus benchmarks); Art. IV §1(b) and
  §3(a)(7) (Two-Way 50% tests); Art. XI §1(e)(ii) and (iv) (Qualifying Offer
  starter criteria).
- Art. XX §1(a), §2(a)-(b): a Team that opens camp 22 days before the opener
  still has 19 days for six Exhibition games
  (`preseasonWindow_fitsSixExhibitions`). The Two-a-Day Period fits its
  window (`twoADayPeriod_fitsWindow`).
- Art. XXI §2(c): the three prize tables match the PDF and never pay a lower
  place more (`skillsAwards_nonIncreasing`).
- Art. XXVII §5(c): examples (X), (Y), and (Z) match the model, including the
  Art. II §4(k)(ii)(y) stretch lengths of three and five Seasons
  (`exampleX_matches`, `examplesYZ_match`).
- Cross-references that exist and say what is claimed: Art. XX §5(b) to
  Art. XXXIX §5 (force majeure); Art. XX §9(a) to Art. XXI §4; Art. XXIII
  §4(b) to Exhibit E; Art. XXIII §4(c) to Art. III §2 (meal allowance);
  Art. XXIV §2(a) to Art. VII §8(e) (sign-and-trade); Art. XXVII §4 to Art. II
  §3(p); Art. XXVII §5 to Art. II §4(k) and Art. VII §7(d)(6); Art. XXVIII §2
  and §3 to UPC ¶14(e) and ¶14(f).

## Considered and dropped

- Art. XXI §1(f) withholds "the All-Star award due to him under Section
  2(a)" from an excused player, but §2(a) pays "For their participation".
  Reading §2(a) as paying the team the player was named to resolves the
  amount (`excusedAllStar_losesAwardOnlyByPlayingBothGames`).
- Art. XXIV §2(a)(iv) lets an Extension add a trade bonus only to a Contract
  that had none when signed, so a Contract whose bonus was already paid
  cannot add a new one. §2(a)(vi), "In no event shall a trade bonus in a
  Contract be payable more than once", explains this as intended.
- Art. XXVII Step 2 subtracts "the Minimum Annual Salary applicable to a
  player with one (1) Year of Service", and Exhibit C has two columns for
  that row. This is MIN-1 in `salary-limits.md`; the Year 1 column is the
  natural reading for a hypothetical player.
- A no-trade clause stops binding after a consented trade, because §2(b)
  permits a limit only on "such Team's right" (`noTradeClause_lapsesAfterTrade`).
  Art. VII §8(b) states the opposite for the statutory consent right, but the
  two rights differ, so this is not a contradiction.

## Coverage

Art. XX (Scheduling):

- §1 Training Camp: partially formalized in `TrainingCamp` (report days,
  Global Games Team, compensating Days Off, Two-a-Day window). Not
  formalized: §1(a) day-one activities, §1(d) camps abroad (notice,
  disapproval, no two successive Seasons), §1(e)(ii)-(iii) permitted extra
  activities.
- §2 Exhibition Games: partially formalized (`maximumPreseasonExhibitionGames`,
  `countPreseasonExhibitionDays`). The in-season limit of three and the
  All-Star blackout days are not modeled.
- §3 Regular Season Games: formalized (`InSeasonTournament`).
- §4 In-Season Tournament: formalized for §4(a)-(c) (`InSeasonTournament`).
  Not formalized: §4(b)(v) roster eligibility for the IST Finals Game, §4(d)
  honors, §4(e) Players Association event (procedural).
- §5 Location and Scheduling: not formalized. "Approximately 174" days is
  not decidable, and §5(c) is procedure for the draft schedule.
- §6 Holidays: not formalized; time-of-day conditions with consent
  exceptions and no counting content.
- §7 All-Star: not formalized; a single scheduling prohibition.
- §8 Travel: not formalized; a best-efforts obligation.
- §9 Days Off: formalized for §9(a), §9(c), §9(d) (`DaysOff`); §9(b) only
  for the landing-hour threshold (`computeLatestLandingHour`). §9(e) is a
  negotiation trigger and is not modeled.

Art. XXI (NBA All-Star Game):

- §1 Participation: partially formalized (`isSkillsParticipationRequired`,
  `computeSelectedPlayerAward` for §1(f)). §1(a)-(b), (d), (e) are duties and
  medical procedure.
- §2 Awards: formalized (`AllStar`).
- §3 Player Guests, §4 Days Off, §5 new Skills Competitions, §6 Committee:
  not formalized; entitlements and consent procedures with no arithmetic.

Art. XXIII (Exhibition Games and Off-Season Games and Events):

- §1 Exhibition Games: §1(c) formalized as a cross-reference check; §1(a)-(b)
  are supervision duties.
- §2 Inter-squad Scrimmage: formalized (`interSquadScrimmage_unreachable`).
- §3 Off-Season Basketball Events: partially formalized (date window of
  §3(a)(i)(1)). The approval requirements of §3(a)(ii)-(iii) and §3(b)-(f)
  are procedural.
- §4 Summer Leagues: formalized for §4(a) and §4(d)
  (`isSummerLeagueRosterAllowed`, `summerLeague_endsBySeptember1`); §4(b)-(c)
  are notice and expense rules.

Art. XXIV (Prohibition of No-Trade Contracts):

- §1 General Limitation: formalized (`doesNoTradeClauseBind`).
- §2 Exceptions: formalized for §2(a)(i)-(iii), (vi) and §2(b) (`NoTrade`).
  §2(a)(iv)-(v) (adding a bonus at an Extension, the replacement Exhibit 4)
  are not modeled beyond the dropped finding above.

Art. XXV (Limitation on Deferred Compensation):

- §1 General Limitation: formalized (`DeferredCompensation`).
- §2 Attribution: not formalized; a drafting requirement.

Art. XXVI (Team Rules): not formalized. §1-§3 are procedural (written,
reasonable rules; notice; a 30-day grievance window) with no decidable
content beyond the deadline.

Art. XXVII (Right of Set-Off):

- §1 Set-off Calculation: formalized for §1(a) and §1(b) (`SetOff`). §1(c)
  recoupment is procedural.
- §2 Successive Terminations: not formalized; an ordering rule with no
  arithmetic in the text.
- §3 Deferred Compensation discount: not formalized; it needs an external
  prime rate.
- §4 Waiver of Set-off Right: cross-reference checked only.
- §5 Stretched Protected Salary: formalized (`allocateOverStretch`, the
  example theorems, CT-1).

Art. XXVIII (Media Rights): not formalized. §1-§4 are grants, covenants,
and definitions of endorsement with no numeric content. The 15-day cure
period of §3(f) is the only number. Its cross-references to UPC ¶14(e) and
¶14(f) were checked.
