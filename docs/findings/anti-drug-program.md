# Findings: Anti-Drug Program (Article XXXIII and Exhibits I-1 to I-7)

This file records findings from these modules:

- `NbaCba/ArticleXXXIII/Substances.lean` models the Drugs of Abuse of
  Exhibit I-2, the confirmatory levels of Exhibits I-5 and I-6, the
  single-point calibrator, the specific-gravity adjustment, and the atypical
  finding of §4(i).
- `NbaCba/ArticleXXXIII/Consequences.lean` maps each testing basis and
  positive finding to the consequences that the text attaches (§4(h), §4(i),
  §5, §6, §11(e), §15(b), §16), and models the §9(b) and §10(c) ladders.
- `NbaCba/ArticleXXXIII/Treatment.lean` models the Stages of the Drugs of
  Abuse Program, the protection for a player who Comes Forward Voluntarily,
  the fines for failing to start a program, and the §11 noncompliance
  ladders.
- `NbaCba/ArticleXXXIII/Reinstatement.lean` models the random testing
  limits, the §6(e) Off-Season fines, the §13(g)(i) Tender, and the §21
  G League rule.

All section references are to Article XXXIII unless stated otherwise.
Concentrations were checked against the PDF (pages 648-649 and 658-660).
Figures marked "illustrative" are not in the CBA.

## 1. Exhibit I-5 has no level for seven listed Drugs of Abuse

Kind: gap.

> Any test conducted pursuant to this Article XXXIII will be considered
> "positive" for a Prohibited Substance under the following circumstances:
> (i) If the test is for a Prohibited Substance other than a SPED or Diuretic
> and it is confirmed by laboratory analysis at the levels set forth in
> Exhibit I-5. (§4(d)(i))

Lean: `drugsOfAbuseWithoutExhibitI5Level`, `psilocybin_isNeverPositive`

Exhibit I-2 Part A lists these Drugs of Abuse, but Exhibit I-5 states no
level for them:

- Dimethyltryptamine (DMT)
- Dextromoramide
- Nicomorphine
- Oxymorphone
- Pethidine
- Psilocin
- Psilocybin

Exhibit I-6 closes the same gap for SPEDs with a catch-all: "All SPEDs and
Diuretics [...] except those listed below, at any detectable level." Exhibit
I-5 has no catch-all. Under §4(d)(i), a test for psilocybin or pethidine can
never be "confirmed [...] at the levels set forth in Exhibit I-5", so it can
never be positive. For a Veteran Player, a positive for these drugs means
dismissal for at least one year under §6(c) and §12(a); under the literal
text, the result has no consequence at all. Only the §5(e) arbitration route
("sufficient evidence [...] of the use") remains.

Confidence: high for the missing levels; medium that the parties intended
these drugs to be testable in random testing.

## 2. A SPED result just above its level is neither positive nor atypical

Kind: gap.

> if the test result for any player reports a SPED or Diuretic at a
> detectable level below the confirmatory laboratory analysis levels set
> forth in Exhibit I-6 (and, for clenbuterol, above 0.2 ng/ml but below
> 1 ng/ml), the result shall be treated as an atypical finding (§4(i))

> A sample will only be reported as positive by the laboratory if the
> estimated concentration of the Prohibited Substance in this Exhibit I-6
> exceeds the relevant single-point calibrator, which will be set at 1.2
> times the substance's confirmatory lab analysis level. (Exhibit I-6)

Lean: `clenbuterol_higherResultEscapesFollowUp`,
`nandrolone_bandBetweenLevelAndCalibrator`

The atypical band ends at the confirmatory level, but a positive starts only
above 1.2 times that level. A result between the two is neither. For
clenbuterol, whose level is 1 ng/ml:

| Concentration | Result | Consequence |
| --- | --- | --- |
| 0.5 ng/ml | atypical | up to four extra tests in six weeks (§4(i)) |
| 1.1 ng/ml | neither | none |
| 1.3 ng/ml | positive | §9(b) ladder |

The clenbuterol parenthetical fixes the upper end at 1 ng/ml, so this band
exists under any reading of "confirmatory laboratory analysis level". A
player with the higher result escapes the targeted testing that a player
with the lower result receives. The same band exists for all 23 substances
that Exhibit I-6 lists with a level. §2(g) bars any challenge to the
calibrator determination, so the gap cannot be fixed by grievance.

Confidence: medium-high.

## 3. §7(a)(iv) protects a voluntary Stage 2 entrant from the Stage 2 suspension

Kind: inconsistency (cross-reference error).

> No penalty of any kind will be imposed on a player as a result of having
> Come Forward Voluntarily for a problem involving the use of a Drug of
> Abuse. The foregoing sentence shall not preclude the imposition of a
> penalty under Section 7(c)(iv) below as a result of the player's entering
> Stage 2 of the Drugs of Abuse Program, or any penalty called for by this
> Article XXXIII as a result of conduct by the player that occurs after he
> has Come Forward Voluntarily. (§7(a)(iv))

> A player in Stage 2 of the Drugs of Abuse Program shall be suspended during
> the period of his in-patient treatment and for at least the first six (6)
> months of his aftercare treatment. (§7(c)(iii))

Lean: `voluntaryStage2Suspension_isMandatedButBarred`

§7(a)(iii) puts a player who completed Stage 1 and Comes Forward Voluntarily
again into Stage 2. The carve-out in §7(a)(iv) is meant to keep the penalty
that follows from "entering Stage 2", and the only such penalty is the
§7(c)(iii) suspension. §7(c)(iv) instead dismisses a Stage 2 player for
later use or a further advance. That conduct comes after he Comes Forward,
so the second clause of the carve-out already covers it. Read literally,
§7(a)(iv) forbids the §7(c)(iii) suspension, which §7(c)(iii) mandates. The
reference should most likely be §7(c)(iii). The stakes are at least six
months of suspension without pay.

Confidence: medium-high.

## 4. §11(b)(ii) points to a fine in §8(c) that does not exist, and its first two clauses overlap

Kind: inconsistency (cross-reference error) and contradiction.

> (1) if the player has not previously been fined $10,000 under Section 8(c)
> above or this Section 11(b)(ii), a fine of $25,000;
> (2) if the player has previously been fined $10,000 under Section 8(c)
> above or $25,000 under this Section 11(b)(ii), a suspension of five (5)
> games; (§11(b)(ii))

Lean: `marijuanaClause1_alwaysAppliesLiterally`, `marijuanaClauses1And2_overlap`,
`marijuanaStartFine_countsOnlyWhenCorrected`,
`syntheticCannabinoidClauses_areExclusive`

There are two defects:

- §8(c) is "Non-Exclusivity" and imposes no fine. The $10,000 fines are in
  §8(a)(iii). §11(b)(ii) itself imposes only $25,000 fines. So the condition
  of clause (1) is always true under the literal text.
- Clause (1) tests "$10,000" fines while clause (2) tests "$10,000 [...] or
  $25,000" fines. After one $25,000 fine, both clauses apply: a second
  $25,000 fine or a five-game suspension. This overlap remains even after
  correcting the reference to §8(a)(iii).

The parallel §11(d)(ii) for synthetic cannabinoids tests the same "$25,000"
fact in both clauses, so its clauses never overlap. Under the literal
reference, a player already fined $10,000 under §8(a)(iii) for not starting
his program gets a $25,000 fine; under the corrected reference, he gets a
five-game suspension.

Confidence: high.

## 5. Several testing bases have no stated consequence

Kind: gap.

> Such testing may be administered at any time, in the discretion of the
> NBA, without prior notice to the player. (§4(i), last sentence; no
> consequence follows)

> If, pursuant to Section 16(a) above, a player (i) tests positive for a Drug
> of Abuse other than a Benzodiazepine; (ii) tests positive pursuant to
> Section 4(d)(iii), (iv), or (v) above; [...] or if, pursuant to
> Section 16(b) above, a player tests positive for a Drug of Abuse other than
> a Benzodiazepine, then [...] the player shall advance two stages (§16(c))

> If any test conducted pursuant to this Section 11(e) is positive: (w) for a
> Drug of Abuse [...] (for a player in the Drugs of Abuse Program) [...];
> (x) for marijuana and/or alcohol pursuant to Section 4(d)(iii), (iv), or
> (v) above (for a player in the Marijuana and/or Alcohol Treatment Program)
> [...] (§11(e))

Lean: `atypicalFollowUp_hasNoConsequence`, `atypicalFollowUp_spedIsUnpunished`,
`criminalChargeRefusal_hasNoConsequence`,
`directedTest_otherProgramDrugIsUnpunished`, `directedTest_marijuanaIsUnpunished`

Every other testing basis maps its results to a penalty: §4(h) for the
Re-Test, §5(d), §6(b)-(d), §15(b), §16(c)-(e). §9(b) and §10(c) apply only to
tests "pursuant to Section 5 [...], Section 6 [...], or Section 16". These
cases fall outside every mapping:

- §4(i) follow-up tests after an atypical finding. A SPED positive in a
  follow-up test, the very result the testing seeks, starts no ladder.
- A refusal of the §16(b) urine test after a criminal charge. §16(c) covers
  §16(b) only for a Drug of Abuse positive; §16(d) covers only substances.
  §6(d) deems a refusal a Drug of Abuse positive, but only for §6 testing.
- A §11(e) directed test that finds a substance outside the player's own
  program, such as cocaine for a player in the Marijuana and Alcohol
  Treatment Program. §11(b)(iii) covers that case only for a test
  "conducted by the Medical Director"; §11(e) tests are "conducted by the
  NBA".
- Clause (x) of §11(e). It lacks the "or" that clauses (w), (y), and (z)
  have, so it covers only a §4(d)(iii)-(v) result "for marijuana". Exhibit
  I-5 has no marijuana level, so the NBA's own test cannot be positive for
  marijuana under §4(d)(i) either.

For substance findings, the NBA can still request a §5(e) hearing on
"sufficient evidence [...] of the use", which leads to the same penalties
after an arbitration. A refusal is not "use", so the §16(b) refusal has no
route at all. §14(b) makes the Article XXXIII penalties exclusive, so a Team
cannot fill the gap.

Confidence: medium-high for §4(i) and §16(b); medium for §11(e).

## 6. A §6(d) refusal by a First-Year Player meets two different dismissal rules

Kind: ambiguity.

> In the event that a First-Year Player tests positive for a Drug of Abuse
> other than a Benzodiazepine pursuant to this Section 6, he shall
> immediately be dismissed and disqualified [...] for a period of one (1)
> year, [...] and he shall enter Stage 1 of the Drugs of Abuse Program.
> (§6(b)(i))

> In the event that any player tests "positive" pursuant to Section 4(d)(iii),
> (iv), or (v) above in connection with testing conducted pursuant to this
> Section 6, that positive test result shall be considered a positive test
> result for a Drug of Abuse, and the player shall immediately be dismissed
> and disqualified [...] in accordance with the provisions of Section 12(a)
> below. (§6(d))

Lean: `firstYearRefusal_hasTwoDismissals`

§6(d) deems the refusal "a positive test result for a Drug of Abuse". For a
First-Year Player, that meets the condition of §6(b)(i) too. The two rules
differ:

| Rule | Length | Stipend | Reinstatement |
| --- | --- | --- | --- |
| §6(b)(i) | one year | up to 25% of Salary (§6(b)(ii)) | §13(e) applies |
| §12(a) | at least one year | none | §13(e) does not apply |

The text does not say which governs a First-Year Player who refuses a test.

Confidence: low-medium.

## 7. The §9(b) and §11(c)(ii) SPED ladders count different events

Kind: inconsistency.

> For the first such violation, the player shall be suspended for twenty-five
> (25) games [...]; for the second such violation, the player shall be
> suspended for fifty-five (55) games [...]; and for the third such
> violation, the player shall be immediately dismissed (§9(b))

> (1) if the player has not previously been suspended for twenty-five (25)
> games under Section 9(b) above or this Section 11(c)(ii), a suspension of
> twenty-five (25) games; (2) if the player has previously been suspended for
> twenty-five (25) games [...], a suspension of fifty-five (55) games; or
> (3) if the player has been previously suspended for fifty-five (55) games
> [...], the player shall be immediately dismissed (§11(c)(ii))

Lean: `reducedFirstSuspension_laddersDisagree`,
`noncomplianceSuspension_laddersDisagree`

§9(b) counts violations from §5, §6, and §16 tests. §11(c)(ii) counts
suspensions of exactly 25 or 55 games under either section. §11(c)(ii)(B)
covers any "positive test for a SPED that is not clinically expected", so a
random positive during treatment can meet both. The ladders then disagree:

- After a first suspension that the Grievance Arbitrator reduced to 10 games
  under §9(c) and §20, the next positive costs 55 games under §9(b) but 25
  games under §11(c)(ii). The §11(c)(ii) ladder restarts because no
  25-game suspension exists.
- After a 25-game §9(b) suspension and a 55-game §11(c)(ii) suspension, the
  next random positive is only the "second such violation" under §9(b) (55
  games), but it means dismissal under §11(c)(ii).

The text does not say which ladder governs a positive that meets both.
§11(c)(ii) clauses (2) and (3) also overlap literally, since a player
suspended 55 games was earlier suspended 25 games. The model applies the
most severe clause.

Confidence: medium.

## 8. A Benzodiazepine violator enters the Drugs of Abuse Program in no Stage

Kind: gap.

> For the first such violation, the player shall be suspended for twenty-five
> (25) games and required to enter the SPED Program (or the Drugs of Abuse
> Program if the positive test or the use or possession is for a
> Benzodiazepine) (§9(b)(A))

> any player who in the professional judgment of the Medical Director, after
> entering Stage 1 or Stage 2 of the Drugs of Abuse Program, fails to comply
> with his treatment program [...] shall suffer the following penalties
> (§11(a)(ii))

Lean: `benzodiazepineEntrant_escapesNoncomplianceLadder`

Every other route into the Drugs of Abuse Program names a Stage: §6(b)(i),
§7(a)(ii), §7(a)(iii), §11(b)(iii), §11(d)(iii), and §16(c). §9(b) does not.
The noncompliance rules of §11(a)(i) and §11(a)(ii) apply only "after
entering Stage 1 or Stage 2". So a Benzodiazepine violator who ignores his
treatment or tests positive again in treatment faces no §11(a) penalty.
Other Stage-based rules are also undefined for him: the bars on Coming
Forward Voluntarily in §7(a)(i)(C) and (D), and the "advance two stages"
rule of §16(c).

Confidence: medium.

## 9. §13(g)(i) uses "Required Tender", which only a Draft Rookie can receive

Kind: inconsistency (drafting error).

> If the previous Team makes such a Tender, it shall, for a period of one (1)
> year from the date of the Tender, be the only NBA Team with which the
> player may negotiate and sign a Player Contract. [...] If the previous Team
> fails to make a Required Tender, the player shall become an Unrestricted
> Free Agent. (§13(g)(i))

> "Required Tender" means an offer of a Uniform Player Contract to a Draft
> Rookie (Art. I §1(ddd))

Lean: `veteranTender_givesConflictingStatuses`

§1(v) of Article XXXIII defines a plain "Tender" for this Article, and
§13(f)(i), the First-Year Player twin, says "If the previous Team fails to
make a Tender". A reinstated Veteran Player is not a Draft Rookie, so no
offer to him can be a Required Tender. Read literally, every reinstated
Veteran Player becomes an Unrestricted Free Agent, even when the previous
Team tendered him, which contradicts the exclusive negotiating right in the
same paragraph.

Confidence: high that this is a drafting error; low that anyone would
enforce the literal reading.

## 10. §9(b) names no penalty for a fourth violation

Kind: gap.

> (C) for the third such violation, the player shall be immediately
> dismissed and disqualified [...] (§9(b))

> (D) For any subsequent violation, the player shall be suspended for five
> (5) games longer than his immediately-preceding suspension (§10(c))

Lean: `spedLadder_fourthViolationHasNoPenalty`

§13(a) lets a dismissed player apply for reinstatement after one year. A
player reinstated after a third SPED violation who tests positive again has
a fourth violation, and §9(b) states no penalty for it. §13(d) makes a
second dismissal permanent, but it presupposes a dismissal under §12(a),
which only §9(b)(C) would supply. §10(c)(D) shows that the drafters covered
"any subsequent violation" where they meant to. §13(c) lets the parties
condition reinstatement on further terms, which can fill the gap case by
case.

Confidence: low-medium.

## 11. The §10(c)(D) suspension depends on which suspensions count

Kind: ambiguity.

> For any subsequent violation, the player shall be suspended for five (5)
> games longer than his immediately-preceding suspension for violating the
> Synthetic Cannabinoid Program (§10(c)(D))

> if the player has previously been suspended for five (5) or more games
> under Section 10(c) above or this Section 11(d)(ii), a suspension that is
> at least five (5) games longer than his immediately-preceding suspension
> (§11(d)(ii)(3))

Lean: `syntheticCannabinoid_fourthViolationDependsOnReading`,
`syntheticCannabinoidLadder_isMonotone`

A §11(d)(ii) suspension punishes noncompliance with the Synthetic
Cannabinoid Program, so it is arguably a "suspension for violating the
Synthetic Cannabinoid Program". Take a 5-game suspension for a third
violation, then a §11(d)(ii)(3) suspension of the minimum 10 games. A fourth
§10(c) violation then costs 10 games if only §10(c) suspensions count, and
15 games if all count. §11(d)(ii)(3) names both sections explicitly; §10(c)
does not. With only §10(c) suspensions counted, the ladder is total and never
gets milder.

Confidence: low-medium.

## 12. §21 does not say which "maximum" Program suspension caps a G League suspension

Kind: ambiguity.

> shall continue to serve the suspension in the NBA for the lesser of: (i)
> the number of games remaining on the suspension imposed under the NBAGL
> anti-drug program when the player signs the Player Contract, or (ii) the
> difference between the maximum number of games for which the player could
> have been suspended under the Program for the same violation and the
> number of games of the suspension already served by the player in the
> NBAGL. (§21)

Lean: `gLeagueSuspension_dependsOnReading`,
`gLeagueSuspension_thirdViolationHasNoMaximum`

The Program penalty for a SPED violation depends on the violation count: 25
games, 55 games, or dismissal. "The maximum number of games [...] for the
same violation" can mean the §9(b) penalty for this player's count, or the
longest suspension on the ladder. Take an illustrative 30-game G League
suspension for a first SPED violation, with 5 games served. The player
serves 20 NBA games under the first reading and 25 under the second. When
the Program penalty is dismissal, no "number of games" exists under the
first reading. The text also does not say whether the G League violation
counts toward the §9(b) count.

Confidence: low-medium.

## Checked without a finding

- §9(b), §10(c), and §11(d)(ii) escalate monotonically within themselves.
- §4(b) and Exhibits I-3 and I-4 agree on game-day timing: urine before the
  shoot-around or game, blood after the game.
- §5(c) and Exhibit I-1 agree on four tests in six weeks.
- The Exhibit I-6 specific-gravity adjustment equals the identity at SG
  1.018 (`adjustmentFormula_isIdentityAtThreshold`), so the cut-off adds no
  jump.
- §15(c) sets WADA decision limits for HGH while Exhibit I-6 says "any
  detectable level". The specific HGH rule reasonably governs how the
  synthetic form is "detected", so this is not recorded as a finding.
- Art. I §1(ooo) starts a Season on the first day of training camp, and
  §1(n) ends the Off-Season the day before training camp. With the §6(a)
  rule for the last day of a Season, the two periods partition the year.
- Every Exhibit I-6 substance with a level appears in Exhibit I-2 Part C or D.

## Coverage

Each Section of Article XXXIII and each Exhibit I-n is listed below with its
status.

| Part | Status | Where, or what is left |
| --- | --- | --- |
| §1 Definitions | partially formalized | `PlayerClass`, `TreatmentProgram`, `TestingPeriod`; §1(c) Come Forward Voluntarily only through `EntryRoute` |
| §2 Administration | not formalized | appointments and cost sharing; no penalty or threshold |
| §3 Confidentiality | not formalized | disclosure duties; §3(h) notice timing left out |
| §4 Testing | partially formalized | §4(d)(i)-(ii) and §4(i) in `Substances`; §4(h) and §4(i) in `listConsequences`; §4(f) "B" sample timelines left out |
| §5 Reasonable Cause | partially formalized | §5(c)-(d) in `listConsequences`; §5(e) hearing route only discussed |
| §6 Random Testing | formalized | `maxRandomUrineTests`, `listRandomUrineConsequences`, `computeDailyMissedTestFine`; §6(a) league-wide totals left out |
| §7 Drugs of Abuse Program | partially formalized | `determineEntryStage`, `isExceptedFromVoluntaryProtection`; §7(b)(ii) day limits left out |
| §8 Marijuana and Alcohol | partially formalized | `computeStartFines`; referral process left out |
| §9 SPED Program | formalized | `computeStartFines`, `determineSpedLadderPenalty` |
| §10 Synthetic Cannabinoid Program | formalized | `determineSyntheticCannabinoidPenalty`, `computeStartFines`; voluntary entry only discussed |
| §11 Noncompliance | partially formalized | §11(a)(ii), §11(b)(ii), §11(c)(ii), §11(d)(ii)(1)-(2), §11(e) in `Treatment` and `listDirectedConsequences`; daily $5,000 fines left out |
| §12 Dismissal | partially formalized | `Consequence.dismissal`; the one-year minimum is not modeled as time |
| §13 Reinstatement | partially formalized | §13(g)(i) in `listReinstatedVeteranStatuses`; §13(b) conditions, §13(f), and salary limits left out |
| §14 Exclusivity | not formalized | used as an argument in findings 5 and 10 |
| §15 HGH Blood Testing | partially formalized | `maxRandomHghTests`, `TestBasis.randomHgh`; §15(c) decision limits not modeled |
| §16 Additional Bases | formalized | `TestBasis.outsideTreatment`, `criminalCharge`, `tamperingDevice` in `listConsequences`; §16(a) frequency limits left out |
| §17 Additional Substances | not formalized | committee procedure |
| §18 Prescriptions | not formalized | notification procedure |
| §19 Longitudinal Profile | not formalized | laboratory discretion; no threshold |
| §20 No Significant Fault | partially formalized | used for the reduced suspension in finding 7 |
| §21 G League | formalized | `computeNbaGamesToServe`, `determineSpedProgramMaximum` |
| Exhibit I-1 | not formalized | a form; its four-tests-in-six-weeks text was checked against §5(c) |
| Exhibit I-2 | partially formalized | Part A in `DrugOfAbuse`; Parts C and D only as far as Exhibit I-6 lists them |
| Exhibit I-3 | not formalized | collection procedure; game-day timing checked against §4(b) |
| Exhibit I-4 | not formalized | collection procedure; game-day timing checked against §4(b) |
| Exhibit I-5 | formalized | `determineExhibitI5Level`; the methamphetamine and heroin companion conditions left out |
| Exhibit I-6 | formalized | `determineExhibitI6Level`, `isPositiveForSpedOrDiuretic`, `adjustForSpecificGravity` |
| Exhibit I-7 | not formalized | laboratory procedure with no numeric rule besides three negative tests |
