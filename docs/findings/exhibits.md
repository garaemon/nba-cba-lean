# Findings: Uniform Player Contract and Exhibits D, E, F, J-1, J-2

This file covers Exhibit A (the Uniform Player Contract, or UPC, with its
Exhibits 1-10), Exhibit D (BRI Expense Ratios, internal consistency only),
Exhibit E (Notice to Veteran Players Concerning Summer Leagues), Exhibit F
(Joint NBA/NBPA Policy on Domestic Violence, Sexual Assault, and Child
Abuse), and Exhibits J-1 and J-2. Exhibits B, C, G, H, and I belong to other
files.

Lean modules (namespace `NbaCba.Exhibits.<Module>`):

- `NbaCba/Exhibits/UniformPlayerContract.lean`: UPC ¶3(a)-(b) and Art. II
  §6(g).
- `NbaCba/Exhibits/UpcTermination.lean`: UPC ¶16 and Art. II §4(a)-(e).
- `NbaCba/Exhibits/ContractExhibits.lean`: UPC Exhibits 2, 6, 9, and 10.
- `NbaCba/Exhibits/DomesticViolencePolicy.lean`: Exhibit F and UPC ¶8.
- `NbaCba/Exhibits/AuditExhibits.lean`: Exhibits D and J-2.

Line numbers refer to `docs/nba_cba.md`. Every quoted passage below was
checked against the PDF; the page of the PDF file is given in brackets.

## Findings

### EXH-1: Exhibit F books its costs as Player Benefits, but Art. IV §6 has no item for them

- Kind: inconsistency
- Confidence: medium-high
- Text:
  - Exhibit F, "Costs" (21785-21793) [PDF p. 640]: "Any and all costs ...
    will be shared equally by the Parties .... The NBPA's share shall be paid
    by the NBA and included in Player Benefits under Article IV, Section 6 of
    the CBA."
  - Art. I §1(i) (552-555) [p. 26]: "'Benefits' ... means the sum of all
    amounts paid or to be paid ... for the specific benefits set forth in
    Article IV."
  - Art. IV §6(a)-(p) (3936-4078): the list of additional benefits. Item (g)
    covers the NBPA share of the Anti-Drug Program, and item (l) covers the
    Fitness-to-Play Panels, the player care survey, and the Wearables
    Committee. No item covers the Domestic Violence Policy.
- Lean: `NbaCba.Exhibits.DomesticViolencePolicy.dvPolicyCost_isDeclaredButNotListed`
- Why it matters: Every other cost-sharing clause names its item: Art.
  XXXIII §2(f) cites "Article IV, Section 6(g)", and Art. XXII §11-§13 cite
  "Article IV, Section 6(l)". Exhibit F cites "Section 6" with no item, and
  no item fits. Under Art. I §1(i), Benefits are the benefits "set forth in
  Article IV", so the NBPA half of the Policy costs (experts, the hotline,
  counseling, and training) does not count toward Total Benefits. Exhibit F
  says it does. Total Benefits enter Total Salaries and Benefits, which
  drives the Designated Share and the escrow. The amounts are small, but the
  two texts give different numbers for the audit.

### EXH-2: Exhibit 6 voids a Contract that Art. II §13(h) makes valid

- Kind: inconsistency
- Confidence: medium
- Text:
  - UPC Exhibit 6 (21369-21378) [p. 623]: "this Contract will be invalid and
    of no force and effect unless the Player passes ... a physical
    examination ... that is (i) conducted within three (3) business days of
    the execution of this Contract, and (ii) the results of which are
    reported by the Team to the Player within six (6) business days".
  - Art. II §13(h)(i)-(ii) (2666-2691) [p. 86]: "If the player does not
    pass the physical examination, the Team shall so notify the player no
    later than the sixth business day"; "The Team's determination that the
    player has passed the physical examination shall be a condition precedent
    to the validity of the Contract."
  - Art. XI §5(f) (12035-12051) [p. 349], for Offer Sheets only: "In the
    event that the New Team fails to timely provide such notice, the player
    shall be deemed to have passed the physical with the New Team."
- Lean: `NbaCba.Exhibits.ContractExhibits.silentPass_splitsTheTexts`,
  `silentTeam_hasThreeOutcomes`, `timelyReportedPass_agrees`
- Why it matters: §13(h) requires notice only of a failure. Exhibit 6
  requires a timely report of the results, so a pass that the Team never
  reports leaves the Contract invalid under Exhibit 6 but valid under
  §13(h). If the Team neither decides nor reports, §13(h) leaves the
  Contract unsettled with no end date, while the §13(b) bar on practice
  continues. Exhibit 6 voids it, and only the Offer Sheet text deems a pass.
  The drafters wrote a deemed-pass rule for Offer Sheets, so its absence for
  ordinary Exhibit 6 Contracts is not obviously deliberate. Art. II §14(b)
  reopens a Required Tender or Qualifying Offer only after a "notice to the
  player that he did not pass", so a silent Team also leaves that remedy
  without a trigger. The texts agree when the Team examines and reports a
  pass on time.

### EXH-3: UPC ¶8 relies on a termination provision that Exhibit F does not contain

- Kind: gap
- Confidence: medium
- Text:
  - UPC ¶8 (20515-20526) [p. 593]: "this Contract may be terminated in
    accordance with the express provisions of (i) Article XXXIII ... or (ii)
    the Joint NBA/NBPA Policy on Domestic Violence, Sexual Assault, and Child
    Abuse .... Notwithstanding any terms or provisions of this Contract ...,
    in the event of such termination, all obligations of the Team, including
    obligations to pay Compensation, shall cease, except ... earned
    Compensation".
  - Exhibit F, "Discipline" (21871-21876) [p. 642]: "the Commissioner may
    fine, suspend, or dismiss and disqualify from any further association
    with the NBA and its teams a player who engages in prohibited conduct".
  - Art. XXXIII §12(a) (18555-18562), by contrast: "dismissed and
    disqualified ... and such player's Player Contract shall be rendered null
    and void and of no further force or effect (subject to the provisions of
    Paragraph 8 of the Uniform Player Contract)".
- Lean: `NbaCba.Exhibits.DomesticViolencePolicy.dvDismissal_lacksExpressTermination`
- Why it matters: Exhibit F never mentions the Player Contract, termination,
  or ¶8. A search of Exhibit F for "terminat" finds only "determination".
  ¶8 cuts off protected Compensation only for a termination "in accordance
  with the express provisions" of the Policy. A player dismissed and
  disqualified under Exhibit F with a fully protected Contract could argue
  that no express provision terminated his Contract. Then the ¶8 cutoff
  does not apply, and Art. II §4 protection keeps running. The NBA would
  answer that dismissal implies termination. Art. XXXIII shows how the
  parties say it expressly, and Exhibit F does not.

### EXH-4: Exhibit F sends every challenge to the Grievance Arbitrator; Art. XXXI §14 bars most of them

- Kind: contradiction
- Confidence: medium
- Text:
  - Exhibit F, "Discipline" (21919-21920) [p. 644]: "Challenges to any
    disciplinary action shall be made through the Grievance Arbitration
    process of the CBA."
  - Art. XXXI §14 (16997-17006): "A dispute concerning a fine or suspension
    ... imposed by the Commissioner ... other than for conduct on the
    playing court ... may be heard and resolved by the Grievance Arbitrator
    only if it results in a financial impact on the player of more than
    $50,000."
  - Exhibit F, "Non-Compliance": fines of "$10,000 for each day" and "a
    one-game suspension for the first instance of substantial
    non-compliance".
- Lean: `NbaCba.Exhibits.DomesticViolencePolicy.fiveDayFine_splitsTheForums`,
  `forums_agreeAboveThreshold`
- Why it matters: The Policy's own penalties are mostly below $50,000. Five
  days of non-compliance fines cost $50,000, and a one-game suspension of a
  minimum-salary player costs about $10,000. Exhibit F promises a Grievance
  for "any" disciplinary action, and Art. VI §17 says that discipline under
  the Policy "shall be governed by the terms of the Policy". §14 says the
  Grievance Arbitrator may hear only disputes above $50,000. Neither text
  says "notwithstanding", and Art. XXXVIII has no rule that ranks an Exhibit
  against an Article. `miscellaneous-and-grievances.md` notes that
  off-court Commissioner discipline of $50,000 or less has no arbitral
  forum. That note reads the gap as intended. Exhibit F is a specific
  promise of a forum that the note does not consider.

### EXH-5: Art. II §4(c) and §4(d) omit UPC ¶16(e) from the provisions they override

- Kind: inconsistency
- Confidence: medium (text); low (practical effect)
- Text:
  - Art. II §4(c) and §4(d) (1325-1340, 1362-1374) [pp. 49-50]: "notwithstanding
    the provisions of Paragraphs 7(b), 7(c), 16(a)(iii), 16(b), 16(c),
    16(d), and 16(g) of such Contract, the termination of such Contract by
    the Team shall in no way affect the player's right to receive ... the
    Base Compensation".
  - Art. II §4(a), (b), and (e) list "16(e)".
  - UPC ¶16(e) (20911-20919) [p. 604]: "If this Contract is terminated by
    the Team after the first game of a Regular Season, except in the case
    provided for in subparagraphs (a)(iii) and (b) ..., the Player shall be
    entitled to receive as full payment hereunder a sum of money which ...
    will represent the same proportionate amount of the annual sum ... as the
    number of days of such Regular Season then past bears to the total
    number of days".
- Lean: `NbaCba.Exhibits.UpcTermination.illnessProtection_leaves16eInForce`
- Why it matters: §4(d) protection applies when the Team terminates "pursuant
  to Paragraph 16(a)(iv)" because of an injury or illness. For an illness or
  an off-court injury, ¶16(b) does not apply, so ¶16(e) is the UPC rule. It
  calls a pro-rata sum "full payment". The death and mental disability lists
  override ¶16(e), but the injury lists do not. An arbitrator will likely
  enforce the protection under "shall in no way affect" and Art. II §5(a). The
  omission still gives a Team a textual argument to stop paying a protected
  player who is waived mid-season for an illness.

### EXH-6: UPC ¶16 is silent on a healthy player cut for lack of skill before January 10

- Kind: ambiguity
- Confidence: low-medium
- Text:
  - UPC ¶16(a)(iii)(A)-(B) (20855-20878): the provisos pay only (A) a player
    unfit from a Team injury, for terminations before January 10, and (B)
    any player, for terminations from January 10.
  - UPC ¶16(e) (20911-20919): the pro-rata rule applies "except in the case
    provided for in subparagraphs (a)(iii) and (b)".
  - UPC ¶3(a) (20267-20272) [p. 586]: the default schedule is "twenty-four
    (24) equal semi-monthly payments beginning ... on November 1st".
- Lean: `NbaCba.Exhibits.UpcTermination.decemberLackOfSkillCut_dependsOnReading`,
  `readings_agreeOutsideDecemberWindow`, `decemberCut_gapIs237931`
- Why it matters: If "the case provided for in subparagraph (a)(iii)" means
  every lack-of-skill termination, a healthy non-guaranteed player cut in
  December falls outside ¶16(e). No other paragraph then pays him for the
  days he served. He keeps only the installments already paid. Under the
  24-installment default, pay lags service. A $2.4 million player cut on
  December 1 (day 39 of 174) has received three installments ($300,000).
  ¶16(e) would owe him $537,931. The other reading confines the exception to
  the injury cases that provisos (A) and (B) pay for. That reading is
  supported by Art. II §4(a), which overrides ¶16(e) for lack-of-skill
  protection. The override would be pointless if ¶16(e) never applied to
  ¶16(a)(iii) terminations. No other provision of the CBA prorates pay for a
  waived player (searched: "then past", "days remaining", Art. VII §4(a)).
  This is why the confidence is low-medium.

### EXH-7: ¶3(b) camp pay and the §6(g) Advance can claim the same November 1 installment

- Kind: gap
- Confidence: low-medium
- Text:
  - UPC ¶3(b) (20274-20291) [p. 586]: camp pay is "an advance against any
    Compensation owed ... and each of the first two (2) scheduled payments of
    such Compensation shall be reduced by fifty percent (50%) of the amount
    of such advance"; no camp pay is due if the player "has been paid
    $10,000 or more" before his camp report date.
  - Art. II §6(g) (1687-1720) [p. 59]: an Advance up to the lesser of 80% of
    protected Compensation and 7.5% of Base Compensation, paid "prior to
    November 1", "must be deducted in full from the first installment ...
    and, if necessary after reducing in full the first installment, the
    second installment".
- Lean: `NbaCba.Exhibits.UniformPlayerContract.maximumAdvance_exceedsOneInstallment`,
  `maximumAdvance_leavesNoRoomForCampPay`, `largeAdvance_excludesCampPay`
- Why it matters: Under the 24-installment default, one installment is about
  4.2% of Base Compensation, and the §6(g) limit is 7.5%. A maximum Advance
  therefore consumes the whole November 1 installment. If the Team pays the
  Advance after the camp report date, the $10,000 bar does not stop camp
  pay. ¶3(b) then requires a further deduction from the same November 1
  installment, which is already zero. For the Exhibit C rookie minimum
  ($1,017,781), one week of camp pay ($4,500) is enough to break the rules.
  Neither text says which deduction moves to a later installment. §6(g)
  requires the mandated Exhibit 1 language "and only such language", so the
  parties cannot fix the conflict in the Contract.

### EXH-8: Exhibit J-2 dates the Audit Report to the Moratorium Period, not to June 30

- Kind: inconsistency
- Confidence: medium (text); low (practical effect)
- Text:
  - Exhibit J-2 (22668-22671) [p. 671]: "Revenue and expense amounts that
    have been estimated should be reconfirmed ... prior to the issuance of
    the Audit Report on or before the last day of the Moratorium Period."
  - Art. VII §10(a)(3) (10024-10026) [p. 291]: "The final Audit Report shall
    be submitted by the Accountants to the parties by 6:00 p.m. eastern time
    on the last day of the Salary Cap Year under audit."
  - Art. I §1(mm): the Moratorium Period ends at noon on July 6.
- Lean: `NbaCba.Exhibits.AuditExhibits.j2Deadline_neverMatchesSection10`
- Why it matters: J-2 is the letter agreement that fixes the Art. VII §10
  procedures, and it assumes an issuance date that §10(a)(3) no longer uses.
  The nearer reading puts the J-2 date six days after the §10 deadline. If
  the Accountants miss June 30, §10(a)(4) requires an Interim Audit Report,
  which has its own dispute rules (Art. XXXII §9). The J-2 wording looks
  carried over from an earlier agreement.

### EXH-9: A First-Year Player is also a "Veteran", so both ¶3(b) caps name him

- Kind: ambiguity
- Confidence: low
- Text:
  - UPC ¶3(b) (20274-20278) [p. 586]: "up to a maximum of four (4) weeks for
    Veterans and up to a maximum of five (5) weeks for First-Year Players (as
    defined in Article XX, Section 1(c) of the CBA)".
  - Art. I §1(gggg) (914-915): "'Veteran' ... means a person who has signed
    at least one Player Contract".
  - Art. XX §1(c): "'First-Year Player' means a player with zero (0) Years
    of Service who is under Contract to a Team".
- Lean: `NbaCba.Exhibits.UniformPlayerContract.firstYearPlayer_isAlsoVeteran`,
  `everyClaimant_isVeteran`
- Why it matters: Every player who claims ¶3(b) pay has signed the UPC that
  grants it, so every claimant is a Veteran under the Art. I definition. A
  First-Year Player is therefore both, and the caps differ by one week
  ($4,500). Art. XXXIII §1(w) defines "Veteran Player" as the complement of
  "First-Year Player" for that Article only. The specific cap for First-Year
  Players almost certainly controls, so the impact is small.

## Notes without a separate finding

- Art. II §4(a)-(e) all override UPC ¶16(g). ¶16(g) governs "termination of
  this Contract by the Player", so it never applies to the Team terminations
  that §4 covers. The citation is inert.
- UPC ¶19(iii) releases claims arising from "the testing procedures ... set
  forth in Paragraph 8". ¶8 contains no testing procedure, and Art. XXXIII
  §14(c) forbids a UPC that "provides for the testing of a player". The
  release still reaches the Anti-Drug Program through its next words.
- UPC Exhibit 2 ¶(2)(i) defines "current season" "for purposes of this
  Paragraph 2 only". In a UPC, "Paragraph 2" is "SERVICES". The intended
  referent is item (2) of the Automatic Stretch Provision. Art. II §4(k)
  says "subparagraph (x) and subparagraph (y)" instead.
- UPC ¶6(b) escrows withheld pay only when the player initiates "a timely
  Grievance" that "satisfies Article XXXI, Section 14". Art. XXXI §10
  escrows pay for "a Grievance or an appeal". An appeal under Art. XXXI §9(a)
  is not a Grievance, so the two texts differ for small on-court fines. The
  money is held in either case, so the effect is small.
- Exhibit D gives no ratio for Art. VII §1(a)(1)(ix)(F), "all other sources
  of revenue" (`NbaCba.Exhibits.AuditExhibits.otherSources_haveNoRatio`).
  Art. VII §1(a)(6)(ii)(2) disallows expenses "to the extent they exceed the
  ratio ... for the category of revenues set forth in Exhibit D". For
  category (F), no such ratio exists. The BRI module may also record this.
  Its 11.1% uniform cap matches Art. VII §1(a)(6)(v) (`uniformCap_agrees`).
- Exhibit J-1 is the form for audits "pursuant to this Section 11" (Art. VII
  §11(c)). Its text also covers PwC materials and the Art. VII §10 Audit
  Report. These are the Accountants' audit, for which §11(c) asks only for
  "a similar" agreement. The form works for both purposes, so this is not a
  defect.
- The ¶16(a)(iii)(B) January 10 date reads with the 48-hour waiver period of
  By-Law 5.04 and ¶16(f)(iv), because the Contract "shall terminate" only
  when waivers expire. A Team must request waivers by January 7 to avoid
  full Base Compensation. This is consistent.

## Checks with no defect

- The default schedule of 24 installments runs from November 1 to October 15
  of the next calendar year, past the end of the Salary Cap Year
  (`lastDefaultInstallment_isOctober15`). By April 15, half has been paid
  (`installmentsPaidByApril15_isHalf`). Art. II §3(d)(ii)(y) allows 12 or 36
  installments for Seasons above the minimum. Art. II §13(e) accepts the ¶3
  schedule or 12 installments. Art. XIX §2 checks off dues from "the first
  four (4) payments ... pursuant to Paragraph 3(a)". All agree with ¶3(a).
- Exhibit 2's Automatic Stretch Provision matches Art. II §4(k) word for
  word, apart from the labels. The §4(k) worked example (December 1 waiver:
  $14 million over 7 Seasons; July 30 waiver: $18 million over 9 Seasons)
  matches the model (`section4kExample_matches`).
- Exhibit 1B's conversion language matches the text that Art. II §11(f)
  requires. Exhibit 10's Two-Way Player Conversion Option and Standard NBA
  Contract Conversion Option match Art. II §11(h)(iii). Its bonus conditions
  match Art. II §3(s)(i), and its footnote matches §3(s)(ii). The Maximum
  Exhibit 10 Bonus Amount is exactly $75,000 in 2023-24
  (`maxExhibit10Bonus_2023`). Art. X §4(d), cited by the conversion option,
  exists and concerns Second Round Picks waived after a Required Tender.
- Exhibit 9 cites ¶7(c), ¶16(a)(iii), and ¶16(b), as Art. II §3(r) does. Its
  $15,000 injury payment appears only in the form; §3(r) permits full
  elimination, so the payment is a floor more favorable to the player.
- Exhibit 3 cites ¶7(c), ¶16(a)(iii), and ¶16(b), as Art. II §3(j) does.
  §3(j) switches Exhibit 3 off from February 1, after the ¶16(a)(iii)(B)
  date of January 10. The two dates do not conflict.
- Exhibit F: the Policy Committee majority is four of seven
  (`majority_needsMoreThanOneParty`). The fallback selection of Expert
  Representatives ends by day 73 (`initialSelection_endsByDay73`).
  Suspensions for repeated substantial non-compliance grow by at least one
  game (`minimumGames_growByOne`). The $10,000 daily fine matches Art. VI
  §8(c). The citation of Art. VI §11(a) for non-cooperation exists. Art. VI
  §8(a)-(b) and §11(a) defer to the Policy, as Art. VI §17 does.
- Exhibit E: Art. XXIII §4(b) requires it for "each player who is under
  contract with a Team for the following Season". A player who has signed a
  Contract is a Veteran under Art. I §1(gggg), so the title "Notice to
  Veteran Players" fits. No UPC paragraph lists summer league among the ¶2
  services, so statement 1 of Exhibit E is accurate.

### UPC cross-references checked

Each of the following exists and says what the citing text claims:

- UPC to CBA: ¶2(e) Art. XXI; ¶2(h) Art. XLI; ¶3(b) Art. XX §1(c); ¶6(a)
  Art. VI and Art. XLI; ¶6(b) Art. XXXI §10 and §14; ¶7(c) Art. XXII §10;
  ¶7(h)(iii) Art. XXII §1; ¶7(i) Art. XXII and XXXIII; ¶8 Art. XXXIII; ¶10(d)
  and ¶5(d) Art. 35 of the NBA Constitution; ¶13(a) Art. XXVIII; ¶13(c)
  Art. XXXVII §1(b); ¶13(d) Art. II §8 ($3,500, with the $4,500 rate of
  §8(a)(i) reached through "subject to"); ¶13(e) Art. XXXVII §2(b)(ii);
  ¶14(d) and ¶14(g) Art. XXVIII; ¶14(e)(iv) Art. XXVIII §3(d)(y); ¶14(g)
  Art. XXVIII §3(f); ¶17 Art. XXXI; Exhibit 6 Art. II §13(h); Exhibit 10 Art.
  X §4(d).
- CBA to UPC: Art. II §3(b) to ¶3(c); §3(c) to ¶13; §3(d) to ¶3(a); §3(j)
  and §3(r) to ¶7(c), ¶16(a)(iii), ¶16(b); §3(l) and §4 to ¶12 and Exhibit
  5; §3(n) to ¶7(b) and Exhibit 7; §3(o) to ¶13(b) (the last sixteen words of
  its first sentence are exactly the clause "which shall not be withheld
  except in the reasonable interests of the Team or the NBA"); §3(p) to ¶16; §4(a)-(e) to ¶7(d)-(i) and ¶16 (see EXH-5);
  §9(f) to ¶16; §13(g) to ¶16(a)(iii); §13(h) to Exhibit 6; Art. III §1 to
  ¶10; Art. III §2 to ¶4; Art. VI §1 to ¶9 and ¶16; Art. VI §10(c) to ¶10(d);
  Art. XIX §2 to ¶3(a); Art. XXII §8(b) and §10 to ¶7; Art. XXVIII §2-§3
  to ¶14(e)-(f); Art. XXXI §1, §8, §11(c), §12, §13 to ¶7, ¶9, ¶11, ¶15,
  ¶16; Art. XXXIII to ¶8; Art. XLI §4(e)(vi), §4(f)(ii), §5(a) to ¶5,
  ¶7, ¶16(a)(ii)-(iii), ¶16(b)-(c).
- Already recorded elsewhere, not repeated: Art. XXIII §1(c) cites ¶2 for a
  six-game limit (SCH-2 in `schedule-and-contract-terms.md`); Art. XXXVII
  §3 "Group License" (`system-arbitration-and-general.md`); Art. XXII §8(b)
  "annually" (`health-and-wellness.md`).

## Coverage

### Uniform Player Contract paragraphs

| Paragraph | Status | Notes |
| --- | --- | --- |
| ¶1 Term | Not formalized | A blank term from September 1; no rule to check. |
| ¶2 Services | Not formalized | A list; cross-references checked (SCH-2 covers ¶2(d)). |
| ¶3(a) Payment schedule | Formalized | `computeDefaultInstallment`, `locateInstallment`, `countInstallmentsPaidBy`. |
| ¶3(b) Camp pay | Formalized | `weeklyCampPay`, `selectMaxCampWeeks`; EXH-7, EXH-9. |
| ¶3(c) Bonus prohibition | Not formalized | Qualitative; Art. II §3(b) and §12 are owned by other modules. |
| ¶4 Expenses | Not formalized | Defers to Art. III; cross-reference checked. |
| ¶5 Conduct | Not formalized | Duties and Art. 35 powers; cross-references checked. |
| ¶6 Withholding | Partially formalized | Escrow difference noted; amounts come from Art. VI. |
| ¶7 Health | Not formalized | Duties; ¶7(h) and ¶7(i) are covered in `health-and-wellness.md`. |
| ¶8 Prohibited Substances/DV | Formalized | `triggersParagraph8Cutoff`; EXH-3. |
| ¶9 Unique Skills | Not formalized | An equitable-relief clause. |
| ¶10 Assignment | Not formalized | Notice windows (1 hour, 48 hours, 1 week) have no counterpart to check. |
| ¶11 Validity and Filing | Not formalized | 48-hour filing and 10/15-day disapproval windows; no conflicting text found. |
| ¶12 Prohibited Activities | Not formalized | A list; matches the Exhibit 2 standard conditions word for word. |
| ¶13 Promotional Activities | Not formalized | Cross-references checked. |
| ¶14 Group License | Not formalized | Definitions; owned by Art. XXVIII checks. |
| ¶15 Team Default | Not formalized | 5-day and 10-day cure periods; no conflict found. |
| ¶16(a)-(e) Termination | Formalized | `selectPayRule`, `computeProRataTotal`; EXH-5, EXH-6. |
| ¶16(f) Waiver procedure | Not formalized | Read with By-Laws 5.01-5.07. |
| ¶16(g) Player termination | Partially formalized | Listed in `UpcProvision`; inert citation noted. |
| ¶17-¶20 | Not formalized | Disputes, membership, release, entire agreement; ¶19 note above. |
| Art. 35 and By-Laws excerpts | Not formalized | Attachments; the $100,000 fine caps are League rules. |

### UPC Exhibits

| Exhibit | Status | Notes |
| --- | --- | --- |
| 1, 1A | Not formalized | Blank forms; ¶3(a) and Art. II §6(g) cover the schedule. |
| 1B | Checked | Text equals Art. II §11(f). |
| 2 | Formalized | `computeStretch`, `section4kExample_matches`. |
| 3 | Checked | Cites the same paragraphs as Art. II §3(j). |
| 4, 5, 8 | Not formalized | Blank forms with no numbers beyond Art. XXIV and §3(q). |
| 6 | Formalized | `evaluateUnderExhibit6`, `evaluateUnderSection13h`; EXH-2. |
| 7 | Not formalized | A substitute ¶7(b) with a one-week review cycle; no conflict found. |
| 9 | Formalized | `computeExhibit9Liability`. |
| 10 | Partially formalized | Bounds and maximum; text compared with Art. II §3(s), §11(h). |

### Other Exhibits

| Exhibit | Status | Notes |
| --- | --- | --- |
| D BRI Expense Ratios | Formalized (internal consistency) | `findLeagueExpenseRatio`, `uniformCap_agrees`. |
| E Summer Leagues notice | Not formalized | Three statements and a signature; checked against Art. XXIII §4. |
| F Domestic Violence Policy | Formalized | Committee, timelines, fines, suspensions, leave credit, forum, costs; EXH-1, EXH-3, EXH-4. |
| J-1 Confidentiality form | Not formalized | A covenant with a 30-day return period; scope noted. |
| J-2 Accounting procedures | Partially formalized | Audit date only; EXH-8. The rest is audit practice. |
