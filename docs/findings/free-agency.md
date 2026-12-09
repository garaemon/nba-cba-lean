# Findings: player and Free Agent classifications

This file records findings from `NbaCba/ArticleI/FreeAgent.lean`. The module
models a Veteran Free Agent's career as a list of Seasons. Each Season is
either uncovered by a Player Contract or covered, with a list of moves. Each
move has a means (trade, waiver claim, or signing), a timing (during the
Season or in the offseason before it), and the new Team.

## 1. Qualifying and Early Qualifying Veteran Free Agents overlap

Kind: inconsistency.

> (yy) "Qualifying Veteran Free Agent" means a Veteran Free Agent who, prior
> to becoming a Veteran Free Agent, played under one (1) or more Player
> Contracts covering some or all of each of the three (3) preceding Seasons,
> and who either played exclusively with his Prior Team during such three (3)
> Seasons, or [...] changed Teams only (i) by means of trade, (ii) by means of
> assignment via the NBA's waiver procedures during the first of the three (3)
> Seasons, or (iii) by signing with his Prior Team during the first of the
> three (3) Seasons.
> (Art. I §1(yy))

> (t) "Early Qualifying Veteran Free Agent" means a Veteran Free Agent who
> [...] played under one (1) or more Player Contracts covering some or all of
> each of the two (2) preceding Seasons, and who either played exclusively
> with his Prior Team during such two (2) Seasons, or [...] changed Teams only
> (i) by means of trade, (ii) by means of assignment via the NBA's waiver
> procedures, or (iii) by signing with his Prior Team during the first of the
> two (2) Seasons.
> (Art. I §1(t))

> (rr) "Non-Qualifying Veteran Free Agent" means a Veteran Free Agent who is
> not a Qualifying Veteran Free Agent or an Early Qualifying Veteran Free
> Agent. (Art. I §1(rr))

Lean:

- `classes_are_exhaustive`
- `qualifying_and_early_qualifying_overlap`
- `qualifying_implies_early_qualifying_on_sample_careers`
- `free_agent_amount_is_not_unique`

The three classes are exhaustive, because §1(rr) is a complement. They are not
mutually exclusive. Every Qualifying Veteran Free Agent also meets §1(t):

- The last two of his three Seasons are covered.
- His only moves in those two Seasons are trades, which §1(t) permits.

The Lean file proves the overlap for one career and checks the implication on
all 3,375 three-Season careers with at most one move per Season.

The overlap matters because later rules treat the classes as alternatives:

- Art. VII §4(d) includes the player at "one of the following amounts". A
  Qualifying Veteran Free Agent gets 150% or 190% under §4(d)(1), and an
  Early Qualifying Veteran Free Agent gets 130% under §4(d)(2). Both apply.
- Art. VII §6(b)(3)(i) requires an Early Qualifying Veteran Free Agent's new
  Contract to "cover at least two (2) Seasons". Read literally, this binds
  every Qualifying Veteran Free Agent too.
- Art. VII §4(d)(2) lets the Prior Team renounce the Early Qualifying
  exception, after which the player is "deemed a Non-Qualifying Veteran Free
  Agent". A Qualifying Veteran Free Agent would then be deemed Non-Qualifying.

Practice almost certainly reads §1(t) as "not a Qualifying Veteran Free
Agent". The text does not say so.

Confidence: high that the text overlaps; low that it causes a real dispute.

## 2. Waiver claims are timed in §1(yy) but not in §1(t)

Kind: inconsistency.

Quoted text: Art. I §1(t) and §1(yy) above. §1(yy)(ii) limits waiver claims
to "during the first of the three (3) Seasons". §1(t)(ii) has no time limit,
while §1(t)(iii) limits signings to "the first of the two (2) Seasons".

Lean:

- `final_season_waiver_claim_is_early_qualifying_only`
- `final_season_signing_is_non_qualifying`
- `waiver_and_signing_diverge_only_under_early_qualifying`
- `second_season_moves_are_early_qualifying_only`

Two players spend three Seasons with Team A. In the final Season, Team B
acquires each of them:

- Team B claims player 1 off waivers. He is an Early Qualifying Veteran Free
  Agent.
- Team A waives player 2, and Team B signs him after he clears waivers. He is
  a Non-Qualifying Veteran Free Agent.

Both players spent the same time with Team B. §1(yy) treats waiver claims and
signings alike: both count only in the first Season of the period. §1(t)
treats a waiver claim like a trade instead. As a result, a player claimed on
the last day of his final Season gets Early Qualifying rights with a Team he
barely played for. A parallel drafting of §1(t) would say "during the first
of the two (2) Seasons".

The examples show no tenure inversion. A waiver claim in the first, second,
or third Season gives Qualifying, Early Qualifying, and Early Qualifying
status, so a longer tenure never gives a weaker class there. The anomaly is
the waiver/signing asymmetry. This was not checked exhaustively. Art. XI §1(e)(iii)(A) also accepts "an
assignment via the NBA's waiver procedures" with no Season limit, so the §1(t)
wording may be deliberate.

Confidence: high that the texts differ; medium that the difference is
unintended.

## 3. Offseason moves happen during no Season

Kind: ambiguity.

> (ooo) "Season" or "NBA Season" means the period beginning on the first day
> of NBA training camp and ending immediately after the last game of the NBA
> Finals. (Art. I §1(ooo))

Lean: `offseason_waiver_claim_loses_qualifying_status`

§1(yy)(ii) and (iii), and §1(t)(iii), accept moves only "during the first of
the [...] Seasons". Waiver claims and signings often happen in July through
September, outside every Season. In the model:

- A waiver claim during the Finals of the first Season keeps Qualifying
  status.
- The same claim a few days later, in the offseason, loses it.

The text also leaves open whether "during such period" includes the
offseasons between the Seasons of the period. The model includes them.

Confidence: medium.

## 4. A renounced Veteran Free Agent has no consistent status

Kind: contradiction.

> If a Team renounces a Veteran Free Agent, the player will no longer qualify
> as a Qualifying Veteran Free Agent, Early Qualifying Veteran Free Agent, or
> Non-Qualifying Veteran Free Agent, as the case may be [...]
> (Art. VII §4(g)(1))

> (hhhh) "Veteran Free Agent" means a Veteran who completed his Player
> Contract (other than a 10-Day Contract) by rendering the playing services
> called for thereunder. (Art. I §1(hhhh))

Lean: `renounced_veteran_free_agent_has_no_consistent_status`

Renunciation does not undo the completion of a Contract, so the renounced
player stays a Veteran Free Agent under §1(hhhh). §1(rr) then makes him a
Non-Qualifying Veteran Free Agent, because he is neither of the other two.
Art. VII §4(g)(1) says he is not. No assignment of statuses satisfies both
rules. The intended reading is likely "loses his status with respect to the
renouncing Team", but the definitions do not say so.

Confidence: medium. The "as the case may be" phrase hints that the drafters
meant only the class the player had, which still contradicts §1(rr) for a
former Qualifying Veteran Free Agent.

## 5. The Prior Team definition is circular

Kind: ambiguity.

> (ww) "Prior Team" means the Team for which a player was last under Contract
> prior to becoming a Qualifying Veteran Free Agent, Early Qualifying Veteran
> Free Agent, or a Non-Qualifying Veteran Free Agent. (Art. I §1(ww))

Lean: `classification_depends_on_prior_team_reading`

§1(t) and §1(yy) use the Prior Team, and §1(ww) uses the moment the player
becomes one of those classes. The cycle resolves only because §1(rr) makes
the classes exhaustive, so the moment equals the moment he becomes a Veteran
Free Agent. The model takes that reading. The Lean example shows that a
different Prior Team flips the classification of the same career. The
circularity also leaves the Prior Team undefined for players outside the
three classes, such as a renounced player under finding 4.

Confidence: low. The intended meaning is clear.

## 6. An Early Entry withdrawal makes a player a Non-Draft Rookie

Kind: inconsistency.

> (i) "Draft Rookie" means a Rookie who is selected in the NBA Draft.
> (ii) "Non-Draft Rookie" means a Rookie who is not selected in the NBA Draft
> for which he is first eligible. (Art. I §1(fff))

> (ggg) "Rookie Free Agent" means: [...] or (ii) a Non-Draft Rookie.
> (Art. I §1(ggg))

> An Early Entry player who is eligible to be selected in the next NBA Draft
> pursuant to Section 1(b)(ii)(G) above shall be entitled to withdraw from
> such Draft [...] (Art. X §8(c))

Lean:

- `early_entry_withdrawal_makes_rookie_free_agent`
- `draft_and_non_draft_rookie_overlap`

Art. X §8(c) calls a withdrawing Early Entry player "eligible" for that
Draft, so that Draft is the one "for which he is first eligible". He is not
selected, so he is a Non-Draft Rookie and a Rookie Free Agent, and
Art. XI §1(a)(iv) frees him to negotiate with any Team. This holds even
though he returned to college.

If a Team selects him in a later Draft, he is both a Draft Rookie and a
Non-Draft Rookie. As a Draft Rookie, he is subject to the drafting Team's
exclusive rights under Art. X §4(a). As a Non-Draft Rookie, he is a Rookie
Free Agent.

Confidence: medium. The text needs "first eligible" to exclude Drafts from
which the player withdrew.

## Checked without a finding

- Rookie and Veteran (Art. I §1(fff), §1(gggg)) partition all persons: one
  has never signed a Player Contract, the other has signed at least one.
- Art. XI §1(d) and Art. I §1(eee), §1(ffff) agree: only a Restricted Free
  Agent is subject to a Right of First Refusal.
- Art. XI §3 consistently removes a player who withholds services from the
  Veteran Free Agent definition of §1(hhhh).
