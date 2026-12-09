import NbaCba.Core

/-!
# Promotional Activities (Art. II §8)

This module models the counted parts of §8: the twelve appearances, their
sub-limits, the sponsor appearance fee, the notice periods, and the
wireless microphone and in-game interview limits.

Findings are recorded in `docs/findings/special-contracts.md`.
-/

namespace NbaCba.ArticleII.Promotional

open NbaCba

/-! ## §8(a)(i), §8(a)(iii): the annual appearance obligation -/

/-- The appearances a player makes in one Salary Cap Year. -/
structure AppearanceTally where
  individualAppearances : Nat
  seasonTicketholderAppearances : Nat
  groupAppearances : Nat
  nbaPropertiesAppearances : Nat
  /-- Live social media Q&A or player-focused content sessions (§8(a)(iii)(B)). -/
  teamContentSessions : Nat
  deriving DecidableEq, Repr

-- Art. II §8(a)(i): seven individual (two for season ticketholders) and five
-- group appearances; at most two of the twelve assigned to NBA Properties.
-- Art. II §8(a)(iii)(B): at most four satisfied by Team content sessions.
/-- Holds when a tally stays within the limits on how appearances may be assigned. -/
def isTallyAssignable (tally : AppearanceTally) : Bool :=
  tally.seasonTicketholderAppearances ≤ tally.individualAppearances
    && tally.nbaPropertiesAppearances ≤ 2
    && tally.teamContentSessions ≤ 4

-- Art. II §8(a)(i)
/-- Holds when the tally satisfies the twelve-appearance obligation. -/
def satisfiesAppearanceObligation (tally : AppearanceTally) : Bool :=
  isTallyAssignable tally
    && 7 ≤ tally.individualAppearances
    && 2 ≤ tally.seasonTicketholderAppearances
    && 5 ≤ tally.groupAppearances

-- Art. II §8(a)(i): $3,500 per sponsor appearance, and $4,500 for each
-- sponsor appearance after the player has made eight appearances that year.
/-- Returns the fee for a sponsor appearance, given the appearances made before it. -/
def computeSponsorAppearanceFee (appearancesBefore : Nat) : Dollars :=
  if 8 ≤ appearancesBefore then 4500 else 3500

/-- Returns the total fees when every appearance of the year is for a sponsor. -/
def sumSponsorFees (appearanceCount : Nat) : Dollars :=
  ⟨((List.range appearanceCount).map
      (fun before => (computeSponsorAppearanceFee before).amount)).sum⟩

/-- Twelve sponsor appearances pay eight at $3,500 and four at $4,500. -/
theorem twelveSponsorAppearances_pay :
    sumSponsorFees 12 = 46000 := by
  decide

/-- The obligation can be met with the maximum NBA Properties and content assignments. -/
theorem obligation_satisfiableWithSubLimits :
    satisfiesAppearanceObligation ⟨7, 2, 5, 2, 4⟩ = true := by
  decide

/-! ## §8(a)(ii)(E): notice -/

-- Art. II §8(a)(ii)(E): written notice at least 14 days ahead, and a
-- reminder 7 days before.
/-- Holds when notice and reminder were given early enough, in days before the appearance. -/
def hasAdequateNotice (noticeDaysAhead reminderDaysAhead : Nat) : Bool :=
  14 ≤ noticeDaysAhead && reminderDaysAhead == 7

/-! ## §8(a)(iv), §8(b)(vii), §8(c), §8(d): other limits -/

-- Art. II §8(a)(iv)
/-- The most fan appreciation activities a player must join per Season. -/
def maximumFanActivitiesPerSeason : Nat := 4

/-- The kinds of game for which §8(b)(vii) limits wireless microphones. -/
inductive MicrophoneGameKind where
  | nationallyTelevised
  | locallyTelevised
  | playoff
  deriving DecidableEq, Repr

-- Art. II §8(b)(vii): one game per month for national and local telecasts,
-- two games per playoff round.
/-- Returns how many games a player must wear a microphone per period without consent. -/
def MicrophoneGameKind.limitPerPeriod : MicrophoneGameKind → Nat
  | .nationallyTelevised => 1
  | .locallyTelevised => 1
  | .playoff => 2

-- Art. II §8(c)
/-- The most in-game bench interviews required per week without consent. -/
def maximumBenchInterviewsPerWeek : Nat := 1

-- Art. II §8(d)
/-- The most minutes of television partner promotion required per Season. -/
def maximumTelevisionPartnerMinutesPerSeason : Nat := 60

end NbaCba.ArticleII.Promotional
