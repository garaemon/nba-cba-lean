# Findings: Player Health and Wellness (Article XXII)

This file covers Art. XXII (docs/nba_cba.md lines 13879-14898) and the
cross-references it makes to Art. II, IV, VI, VII, X, XII, XXXI, XXXII, and
Exhibit A (Uniform Player Contract).

Lean modules (namespace `NbaCba.ArticleXXII.<Module>`):

- `NbaCba/ArticleXXII/FitnessToPlay.lean`: §11(a)-(h), and the removal notice
  of §10(c)(i).
- `NbaCba/ArticleXXII/PartialWaiver.lean`: §11(i).
- `NbaCba/ArticleXXII/MedicalCare.lean`: §1, §4(d)-(g), §7, §10.
- `NbaCba/ArticleXXII/Wearables.lean`: §13.
- `NbaCba/ArticleXXII/DraftCombine.lean`: §14.

Line numbers refer to `docs/nba_cba.md`. The quoted passages of COMB-2,
WEAR-1, and §1(c) were checked against the PDF (pages 405, 422, and 427 of
the file).

## Fitness-to-Play

### FTP-1: "A Team" may refer another Team's player to a Panel

- Kind: ambiguity. Confidence: low to medium.
- Text: Art. XXII §11(c) (line 14221): "If the NBA, a Team, or the Players
  Association has been advised by a physician that a player is medically
  unable ... then the NBA, a Team, or the Players Association may refer the
  player to a Fitness-to-Play Panel ... Once so referred, the player will not
  be permitted to play or practice in the NBA until he is cleared to do so by
  the Panel".
- Lean: `NbaCba.ArticleXXII.FitnessToPlay.rivalTeamReferral_dependsOnReading`
- Why it matters: §11(c) says "a Team", not "the player's Team". §14(h) uses
  the same words for Draft prospects, who belong to no Team, so the broad
  reading is deliberate at least there. Read literally, a Team whose physician
  examined a player in a failed trade (§4(b) gives it his records) can refer
  him and bar him from playing for his own Team until a Panel clears him. The
  text gives the employing Team and the player no way to stop the referral.
  The narrow reading, limited to the Team that holds the Contract, needs words
  that §11(c) does not contain.

### FTP-2: Only a not-fit report starts a waiting period for a new referral

- Kind: gap. Confidence: low to medium.
- Text: Art. XXII §11(f) (line 14274) limits a new referral only "If the
  Fitness-to-Play Panel does not determine that the player is medically able":
  it must wait until "the later of the first day of the Season that begins
  immediately following ... or nine (9) months after such date", and needs
  written advice of "materially changed circumstances". §11(e)(ii): a cleared
  player "shall be deemed at that time medically able and fit to play
  basketball in the NBA and permitted to do so". §11(g): a Team that disagrees
  with the Panel must trade, amend, or waive the player within the Evaluation
  Period.
- Lean: `NbaCba.ArticleXXII.FitnessToPlay.clearedPlayer_canBeReReferredAtOnce`,
  `NbaCba.ArticleXXII.FitnessToPlay.notClearedPlayer_cannotBeReReferredEarly`
- Why it matters: Nothing stops a Team from referring a cleared player again
  the next day under §11(c), on its own physician's advice. The new referral
  bars him from play again, and the Team avoids the §11(g) duty to trade or
  waive him. The text protects a Team-favorable result (not fit) with a
  waiting period and a changed-circumstances test, but gives a
  player-favorable result (fit) no such protection.

### FTP-3: Two Articles name different gatekeepers for a Panel's career-ending finding

- Kind: inconsistency. Confidence: medium.
- Text: Art. VII §4(h)(2) (line 8434): "The determination of whether a player
  has suffered a career-ending injury or illness shall be made by a physician
  selected jointly by the NBA and the Players Association or, upon agreement
  of the NBA and the Players Association, a Fitness-to-Play Panel". Art. XXII
  §11(h) (line 14312): "If a player referred to a Fitness-to-Play Panel
  satisfies the waiting period set forth in Article VII, Section 4(h)(1) ...
  at the time of such referral (or any time thereafter prior to the Panel
  issuing its report), then the Team may request that such Panel ... also
  serve as the physician described in Article VII, Section 4(h)(2)".
- Lean: `NbaCba.ArticleXXII.FitnessToPlay.careerEndingGatekeepers_disagree`
- Why it matters: The determination removes the player's Salary from Team
  Salary under Art. VII §4(h), which is worth millions of dollars of cap room.
  Art. XXII says a Team request is enough, once the waiting period is met.
  Art. VII says NBA-NBPA agreement is required, and has no waiting-period
  condition on the Panel. Neither provision says "notwithstanding" the other,
  and Art. XXXVIII §2 has no rule for conflicts between Articles. If the NBPA
  refuses to agree after a Team request, the two texts give opposite answers.

## Wearables

### WEAR-1: §13(f) prohibits the devices that §13(e) and §13(g) let the Committee approve

- Kind: contradiction. Confidence: medium.
- Text: Art. XXII §13(e) (line 14567): "No Team may request a player to use
  any Wearable unless such device is one of the devices currently in use as
  set forth in Section 13(f) below or the device and the Team's cybersecurity
  standards have been approved by the Committee". §13(f) lists ten systems
  "(collectively, the 'Approved Wearables')" and says (line 14577): "Use of
  any wearable that is not among the Approved Wearables is prohibited."
  §13(g): "A Team may request a player to use in practice ... a Wearable that
  has been approved by the Committee." §13(h): "A player will have full
  access to all data collected on him from approved Wearables."
- Lean: `NbaCba.ArticleXXII.Wearables.committeeApprovedDevice_permittedAndProhibited`,
  `NbaCba.ArticleXXII.Wearables.listedDevice_needsNoExplanation`
- Why it matters: "Approved Wearables" is a defined term for a closed list.
  A device that the Committee approves under §13(c) after signing is
  "approved" for §13(e) and §13(g), but is not "among the Approved Wearables",
  so §13(f) prohibits its use. The lowercase "approved" in §13(g) and §13(h)
  causes a second problem. If it means "approved by the Committee", the
  listed devices that the Committee has not reviewed fall outside the
  written-explanation duty in §13(g) and the player's data-access right in
  §13(h).

### WEAR-2: The Wearables Committee has no voting rule

- Kind: gap. Confidence: low.
- Text: Art. XXII §13(b) (line 14540): "The Wearables Committee shall consist
  of three (3) representatives appointed by the NBA and three (3)
  representatives appointed by the Players Association." §13(c) makes it
  "responsible for ... reviewing all requests ... to approve a wearable
  device". Compare §11(a): "Each Panel will operate by majority vote".
- Lean: `NbaCba.ArticleXXII.Wearables.committeeOutcome_dependsOnRule`
- Why it matters: Committee approval decides which devices a Team may ask
  players to wear (§13(e)) and which listed devices Teams must stop using
  (§13(f)). With all NBA members and one NBPA member in favor, a
  majority-of-members rule approves the device, and a majority-of-each-side
  rule does not. A 3-3 split has no tie-breaker under any rule. The parties
  may run the Committee by consensus in practice, but the text does not say
  so.

## Draft Combine

### COMB-1: The median of an even number of rankings is not defined

- Kind: ambiguity. Confidence: medium.
- Text: Art. XXII §14(g)(i) requires "no fewer than (a) two (2) publications
  ... and (b) two (2) individuals". §14(g)(iv) (line 14731): "A composite
  ranking shall be determined by taking, for each player, the median ranking
  of each such publication's publicly-available ranking and each such Combine
  Player Ranker's individual ranking". The first tie-breaker in §14(g)(v)
  also takes a median of the publications, two by default.
- Lean: `NbaCba.ArticleXXII.DraftCombine.medianReading_flipsOrder`
- Why it matters: The minimum panel has four sources, an even number. Take a
  prospect ranked 1, 1, 16, 16 (after the §14(g)(iii) cap) and one ranked
  8, 8, 8, 8. With the average of the middle two values, the second prospect
  ranks higher (8 against 8.5). With the lower middle value, the first ranks
  higher (1 against 8). The ranking sets which Teams see the prospect's
  Combine medical information (picks 1-10, 1-15, 1-25, or all Teams), so the
  reading changes Teams' access to a player's medical data.

### COMB-2: §14(g)(v) calls the median ranking a "sum"

- Kind: inconsistency (drafting error). Confidence: high for the text, low
  for the effect.
- Text: Art. XXII §14(g)(v) (line 14735): "Each player whose Combine Player
  Ranking equals one of the ten (10) lowest numbers (i.e., where 1 is the
  lowest possible sum that can be generated via the Top-10 Formula ...)".
  §14(g)(iv) defines the Combine Player Ranking as a median.
- Lean: none; the problem is textual.
- Why it matters: A sum of four rankings is at least 4, so "1 is the lowest
  possible sum" is false for a sum. The phrase fits only the median. A reader
  could take "sum" as evidence that the formula aggregates by sum, which
  the third tie-breaker ("the lower total sum") actually does. The wording
  looks like a leftover from an earlier sum-based draft.

### COMB-3: "One of the ten lowest numbers" can admit more than ten players

- Kind: ambiguity. Confidence: low.
- Text: Art. XXII §14(g)(v): "Each player whose Combine Player Ranking equals
  one of the ten (10) lowest numbers ... shall be considered a top-10 player
  ... If two (2) or more players ranked first through tenth have the same
  Combine Player Ranking, then the median ranking of the publicly-available
  rankings ... shall be used to determine each such player's ranking".
- Lean: `NbaCba.ArticleXXII.DraftCombine.tiedRankings_admitTwentyPlayers`
- Why it matters: Medians tie often, because the §14(g)(iii) cap gives many
  players a 16. If "the ten lowest numbers" means ten distinct values, every
  tie inside them adds a player, and the example in the Lean file yields
  twenty "top-10 players". The tie-breaker orders the tied players but does
  not say that it removes anyone, and it covers only players "ranked first
  through tenth", not a tie across tenth and eleventh. The access tiers in
  §14(g) use positions ("ranked seventh through tenth"), which supports the
  position reading, but the first sentence does not say so.

## Notes (checked, not findings)

- §11(i)(vi)(A) example: the $6M claim satisfies every bound of §11(i)(ii),
  and the shares $2,857,142 and $3,142,857 round to the printed $2.86M and
  $3.14M (`workedExample_matchesRule`).
- §11(i)(ii): the unprotected-amount floor keeps the waiving Team's total at
  or below the protected total (`waivingTeamTotal_atMostProtected`). A
  Contract at the Minimum Player Salary in every Remaining Protected Year
  admits no Partial Waiver Claim (`minimumContract_hasNoValidClaim`). That
  outcome is harmless, because a discount below the minimum would be invalid
  anyway.
- §11(i)(vii)(B) has no rounding rule. In the example's second year, floor
  division makes the two adjusted obligations total $1 more than the
  protected amount (`subsequentWaiverExample_overshootsByOneDollar`).
- §11(g): a report issued on June 1 ends the Evaluation Period on July 31,
  one day earlier than a report issued on May 31
  (`evaluationDeadline_stepsBackAfterMay31`). The 60-day period always ends
  before the trade deadline for reports issued before the August 1 window
  (`evaluationDeadline_beforeTradeDeadline`), which shows the window's
  purpose.
- §10(c)(i) and §11(a): a removal notice served "by December 1 of any year"
  takes effect immediately, so the only blocked days are December 2-31
  (`removalNotice_blockedOnlyLateDecember`). This makes the jointly appointed
  Panel physician removable by either party for most of the year. The text
  is clear, so it is not recorded as a finding.
- §11(d)(3): a player who refuses to sign the release is never reviewed, so
  he is never cleared (`awaitingRelease_acceptsOnlyRelease`). This looks
  deliberate.
- §1(c) accepts "Advanced Life Support" for strength and conditioning
  coaches, where §1(a) and §1(b) accept "Advanced Cardiac Life Support"
  (PDF page 405 confirms). Read literally, an ACLS-only strength coach does
  not qualify. UPC Paragraph 7(h)(iii) applies the same standards to
  Third-Party Trainers. The effect is small, so it is not recorded as a
  finding.
- §8(b) says the NBA authorization "in accordance with Paragraph 7(i) of the
  UPC each player is required to sign annually". UPC 7(i) (line 20509)
  requires authorizations "as may be requested by the NBA" and says nothing
  about an annual signing. An annual request satisfies both texts.
- §14(l)(i) numbers its second item "(2)" but has no "(1)" (PDF page 430).
  This is cosmetic.

### Cross-references checked

All of the following exist and say what Art. XXII claims:

- Art. II §3(p) (line 1133): amendment to terminate a Contract.
- Art. IV §6(l) (line 4060): the NBPA's half of the costs of Fitness-to-Play,
  the player care survey, and the Wearables Committee.
- Art. VI §4 (line 4496): Rookie Transition Program and Team Awareness
  Meetings.
- Art. VII §4(h)(1)-(2) (line 8411): the long-term injury exclusion. See
  FTP-3.
- Art. X §1(b)(ii)(G) (line 11038): the Early Entry deadline, 60 days before
  the Draft. §14(g) calls it a deadline "established by the NBA", but the
  CBA fixes it.
- Art. X §9 (line 11368): ineligibility for missing the Combine.
- Art. XII §2(a)(A)-(B) (line 12465): Option Year protection language.
- Art. XXXI: the Grievance Arbitrator for §13(h).
- Art. XXXII §1 (line 17056): lists "XXII, Section 14(j)(iii)" in the
  System Arbitrator's jurisdiction.
- UPC Paragraphs 7(h), 7(i), and 16 (lines 20443, 20509, 20836).

## Coverage

Article XXII has fourteen Sections. It has no "Joint Medical Committee".
The joint bodies are the Fitness-to-Play Panels (§11), the Second Opinion List
(§10), and the Wearables Committee (§13).

- §1 Team health professionals: partially formalized
  (`MedicalCare.isQualifiedPhysicianHire`, `hasHeadStaffExperience`,
  `LifeSupportCertification`). Not modeled: the minimum staff counts and the
  NBA's game-coverage rules, which are counts without a decision to check.
- §2 One surgeon: not formalized. "So far as practicable" has no decidable
  content.
- §3 NBA Physicians Association: not formalized. It is a participation
  right with no procedure.
- §4 Disclosure of medical information: partially formalized
  (`MedicalCare.computePermittedFirstStatement`,
  `medicalRecordsTargetBusinessHours`). Not modeled: the recipient lists of
  §4(a)-(c), which are permission lists without conditions.
- §5 Vaccination education: not formalized. It is an annual duty to publish
  materials.
- §6 Selection of Health Care Providers: not formalized. The sponsorship
  limit is a judgment ("based primarily on").
- §7 Health and performance screenings: formalized
  (`MedicalCare.isWithinBiomechanicsCap`). The consultation and agreement
  duties are procedural.
- §8 Electronic medical records: not formalized. It sets one deadline (end
  of the 2023-24 Season) and consent duties with no state to check.
- §9 Concussion, cardiac, and emergency policies: not formalized. It only
  requires consultation before policy updates.
- §10 Second opinion: formalized (`MedicalCare.hasPaidSecondOpinionTrigger`,
  `mustTeamPayForSecondOpinion`, `mayRemoveForLateReport`;
  `FitnessToPlay.isServedByDecemberFirst` for §10(c)(i)). Not modeled:
  §10(f) "unreasonable period of time".
- §11 Fitness-to-Play: formalized. §11(a)-(f) are in `FitnessToPlay`
  (`ReferralState`, `step`, `mayRefer`, `hasReferralStanding`,
  `isQualifiedMember`, `mayRemoveMember`). §11(g) is
  `computeEvaluationDeadline`, and §11(h) is the career-ending functions.
  §11(i) is in `PartialWaiver`: `isValidPartialWaiverClaim`,
  `allocateClaimingObligation`, `allocateWaivingObligation`,
  `computeRequiredRoom`, and `reduceForSubsequentWaiver`. Not modeled:
  §11(i)(iv) waiver priority (By-Laws), §11(i)(vi)(C) trade valuation,
  §11(i)(vii)(C) Triggered protection, and §11(j) cost sharing.
- §12 Player care survey: not formalized. It is a survey duty and cost
  sharing.
- §13 Wearables: formalized (`Wearables.mayTeamRequest`,
  `isUseProhibitedBySection13f`, `isDeviceApproved`,
  `isAuthorizedWearableDataFine`). Not modeled: the purpose limits on data
  use in §13(h)-(i), which are judgments.
- §14 Draft Combine: partially formalized (`DraftCombine.computeDoubledRanking`,
  `countTopTenPlayers`, `hasCombineMedicalAccess`, `computeMakeUpDeadline`,
  `isAuthorizedConfidentialityFine`). Not modeled: the list of Combine
  Components, the excuse rules of §14(b)-(c) ("as reasonably determined"),
  the window for finalizing the top-10 list, and §14(k)-(l) logistics.
