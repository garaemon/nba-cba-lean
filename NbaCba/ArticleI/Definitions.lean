import NbaCba.Core

/-!
# Definitions audit of Art. I §1

This module encodes the 87 items of Art. I §1 as a table. Each row holds the
item letter, the defined terms, the provisions the definition cites, and the
other Art. I items the definition uses. A throwaway scan of `docs/nba_cba.md`
produced the table; each cross-reference and the item lettering were then
checked against `nba_cba.pdf`.

The module checks the table for:

- breaks in the item lettering (a, ..., z, aa, ..., zz, aaa, ...);
- breaks in alphabetical order;
- cross-references whose target does not govern the defined term;
- circular definitions inside Art. I;
- terms that the body uses but that no provision defines;
- terms defined both in Art. I and in another Article.

Findings are recorded in `docs/findings/definitions-and-free-agency-rules.md`.
-/

namespace NbaCba.ArticleI.Definitions

/-! ## The table -/

/-- A pointer to a provision: an Article number and a path such as `["2", "b"]`
for "Section 2(b)". An empty path points at the whole Article. Article 1 is
Art. I itself. -/
structure CrossRef where
  article : Nat
  path : List String
  deriving DecidableEq, Repr

/-- Returns the cross-reference to the given Article and path. -/
def art (article : Nat) (path : List String) : CrossRef := ⟨article, path⟩

/-- One item of Art. I §1. -/
structure DefinitionEntry where
  /-- The item letter, such as "lll". -/
  label : String
  /-- The quoted terms that the item defines, aliases included. -/
  terms : List String
  /-- The provisions that the item cites. -/
  crossRefs : List CrossRef
  /-- The letters of the other Art. I items whose terms the definition uses.
  A "see" item, such as (l) "Contract", is replaced by its target. -/
  uses : List String
  deriving Repr

-- Art. I §1(a)-(z)
/-- Items (a) through (z) of Art. I §1. -/
def entriesAToZ : List DefinitionEntry := [
  ⟨"a", ["2011 CBA"],
    [],
    []⟩,
  ⟨"b", ["2017 CBA"],
    [],
    []⟩,
  ⟨"c", ["Active List"],
    [],
    ["hh", "aaa", "dddd"]⟩,
  ⟨"d", ["Agreement"],
    [],
    []⟩,
  ⟨"e", ["Audit Report", "final Audit Report"],
    [art 7 ["10"]],
    []⟩,
  ⟨"f", ["Average Player Salary"],
    [art 7 ["2", "c", "2", "i"], art 7 ["2", "c", "5"]],
    ["y", "hh", "lll", "nnn", "vvv"]⟩,
  ⟨"g", ["Base Compensation"],
    [],
    ["k"]⟩,
  ⟨"h", ["Basketball Related Income", "BRI"],
    [art 7 ["1", "a"], art 7 ["1", "b"]],
    []⟩,
  ⟨"i", ["Benefits", "Total Benefits"],
    [art 4 []],
    ["y", "hh", "nnn"]⟩,
  ⟨"j", ["Commissioner"],
    [],
    []⟩,
  ⟨"k", ["Compensation"],
    [],
    ["dddd"]⟩,
  ⟨"l", ["Contract"],
    [],
    []⟩,
  ⟨"m", ["Current Base Compensation"],
    [],
    ["g", "n"]⟩,
  ⟨"n", ["Deferred Base Compensation"],
    [],
    ["o"]⟩,
  ⟨"o", ["Deferred Compensation"],
    [art 7 [], art 25 []],
    ["k", "ooo", "dddd"]⟩,
  ⟨"p", ["Designated Veteran Player"],
    [art 2 ["7", "a", "ii"], art 2 ["7", "e"], art 7 ["7", "a"]],
    ["q", "r", "hh"]⟩,
  ⟨"q", ["Designated Veteran Player Contract"],
    [art 7 ["5", "a", "2"]],
    ["p", "hh", "yy", "lll", "mmm", "nnn", "ooo", "dddd", "eeee"]⟩,
  ⟨"r", ["Designated Veteran Player Extension"],
    [art 7 ["5", "a", "3"]],
    ["p", "z", "hh", "lll", "mmm", "nnn", "ooo", "dddd"]⟩,
  ⟨"s", ["Draft", "NBA Draft"],
    [],
    ["fff"]⟩,
  ⟨"t", ["Early Qualifying Veteran Free Agent"],
    [],
    ["hh", "ww", "ooo", "dddd", "hhhh"]⟩,
  ⟨"u", ["Early Termination Option", "ETO"],
    [art 12 []],
    ["dddd"]⟩,
  ⟨"v", ["Effective Season"],
    [],
    ["u", "ooo", "dddd"]⟩,
  ⟨"w", ["Estimated Average Player Salary"],
    [],
    ["f", "nnn"]⟩,
  ⟨"x", ["Exception"],
    [],
    ["hh", "mmm", "uuu"]⟩,
  ⟨"y", ["Expansion Team"],
    [],
    ["d", "hh"]⟩,
  ⟨"z", ["Extension"],
    [],
    ["dddd"]⟩]

-- Art. I §1(aa)-(zz)
/-- Items (aa) through (zz) of Art. I §1. -/
def entriesAAToZZ : List DefinitionEntry := [
  ⟨"aa", ["First Round Pick"],
    [],
    ["s", "hh"]⟩,
  ⟨"bb", ["Free Agent"],
    [],
    ["ggg", "dddd", "gggg", "hhhh"]⟩,
  ⟨"cc", ["Generally Recognized League Honors"],
    [],
    ["hh"]⟩,
  ⟨"dd", ["Inactive List"],
    [],
    ["hh", "aaa", "dddd"]⟩,
  ⟨"ee", ["Incentive Compensation"],
    [art 2 ["3", "b", "ii"], art 2 ["3", "b", "iii"], art 2 ["3", "c"]],
    ["k"]⟩,
  ⟨"ff", ["Likely Bonus"],
    [art 7 ["3", "d"]],
    ["ee", "lll"]⟩,
  ⟨"gg", ["Maximum Annual Salary"],
    [art 2 ["7"]],
    ["z", "lll", "nnn", "dddd", "eeee"]⟩,
  ⟨"hh", ["Member", "Team"],
    [],
    []⟩,
  ⟨"ii", ["Minimum Annual Salary"],
    [art 2 ["6", "a"]],
    ["aaa", "lll", "yyy", "dddd"]⟩,
  ⟨"jj", ["Minimum Annual Salary Scale"],
    [],
    ["lll", "mmm", "nnn"]⟩,
  ⟨"kk", ["Minimum Player Salary"],
    [art 2 ["6", "a"]],
    ["ii", "aaa", "yyy", "dddd"]⟩,
  ⟨"ll", ["Minimum Team Salary"],
    [art 7 ["2", "b"]],
    ["hh", "nnn", "uuu"]⟩,
  ⟨"mm", ["Moratorium Period"],
    [],
    ["nnn"]⟩,
  ⟨"nn", ["negotiate"],
    [],
    ["hh"]⟩,
  ⟨"oo", ["NBAGL"],
    [],
    []⟩,
  ⟨"pp", ["NBAGL Regular Season"],
    [],
    ["oo", "qq"]⟩,
  ⟨"qq", ["NBAGL Season"],
    [],
    ["oo"]⟩,
  ⟨"rr", ["Non-Qualifying Veteran Free Agent"],
    [],
    ["t", "yy", "hhhh"]⟩,
  ⟨"ss", ["Option"],
    [],
    ["hh", "dddd"]⟩,
  ⟨"tt", ["Option Year"],
    [],
    ["ss", "dddd"]⟩,
  ⟨"uu", ["Performance Bonus"],
    [art 2 ["3", "b", "ii"]],
    ["ee"]⟩,
  ⟨"vv", ["Player Contract"],
    [],
    []⟩,
  ⟨"ww", ["Prior Team"],
    [],
    ["t", "hh", "rr", "yy", "dddd"]⟩,
  ⟨"xx", ["Qualifying Offer"],
    [art 11 ["1", "e"]],
    []⟩,
  ⟨"yy", ["Qualifying Veteran Free Agent"],
    [],
    ["hh", "ww", "ooo", "dddd", "hhhh"]⟩,
  ⟨"zz", ["Regular Salary"],
    [art 7 []],
    ["ee", "lll"]⟩]

-- Art. I §1(aaa)-(zzz)
/-- Items (aaa) through (zzz) of Art. I §1. -/
def entriesAAAToZZZ : List DefinitionEntry := [
  ⟨"aaa", ["Regular Season"],
    [],
    ["hh", "ooo"]⟩,
  ⟨"bbb", ["Renegotiation", "renegotiate", "renegotiated"],
    [],
    ["lll", "dddd", "eeee"]⟩,
  ⟨"ccc", ["Replacement Player"],
    [],
    ["x", "hh"]⟩,
  ⟨"ddd", ["Required Tender"],
    [art 10 [], art 8 ["1"], art 8 ["2"]],
    ["aa", "hh", "kk", "aaa", "fff", "jjj", "ooo", "ppp", "dddd"]⟩,
  ⟨"eee", ["Restricted Free Agent"],
    [art 11 []],
    ["hh", "hhhh"]⟩,
  ⟨"fff", ["Rookie", "Draft Rookie", "Non-Draft Rookie"],
    [],
    ["s", "hh", "dddd"]⟩,
  ⟨"ggg", ["Rookie Free Agent"],
    [art 8 ["3"], art 10 []],
    ["hh", "fff"]⟩,
  ⟨"hhh", ["Rookie Salary Scale"],
    [art 1 ["1", "iii"]],
    ["iii", "mmm", "nnn"]⟩,
  ⟨"iii", ["Rookie Scale Amounts"],
    [art 1 ["1", "hhh"]],
    ["d", "hhh", "lll", "mmm", "nnn"]⟩,
  ⟨"jjj", ["Rookie Scale Contract"],
    [art 8 ["1"], art 8 ["2"]],
    ["aa", "hh", "dddd"]⟩,
  ⟨"kkk", ["Room"],
    [art 7 ["6", "c"], art 7 ["6", "d"], art 7 ["6", "e"], art 7 ["6", "f"],
     art 7 ["6", "g"], art 7 ["6", "j"]],
    ["x", "hh", "lll", "mmm", "uuu"]⟩,
  ⟨"lll", ["Salary"],
    [art 4 [], art 13 []],
    ["d", "k", "nnn", "ooo", "eeee"]⟩,
  ⟨"mmm", ["Salary Cap"],
    [],
    ["d", "hh", "nnn", "uuu"]⟩,
  ⟨"nnn", ["Salary Cap Year"],
    [],
    []⟩,
  ⟨"ooo", ["Season", "NBA Season"],
    [],
    []⟩,
  ⟨"ppp", ["Second Round Pick"],
    [],
    ["s", "hh"]⟩,
  ⟨"qqq", ["Standard NBA Contract"],
    [],
    ["yyy", "dddd"]⟩,
  ⟨"rrr", ["Standard NBA Contract Conversion Option"],
    [art 2 ["11", "f"]],
    ["hh", "kk", "lll", "nnn", "qqq", "yyy", "dddd"]⟩,
  ⟨"sss", ["Team", "NBA Team"],
    [],
    []⟩,
  ⟨"ttt", ["Team Affiliate", "Team Owner"],
    [art 1 ["1", "ttt", "i"], art 1 ["1", "ttt", "ii"]],
    ["hh"]⟩,
  ⟨"uuu", ["Team Salary"],
    [art 7 []],
    ["hh", "lll", "nnn"]⟩,
  ⟨"vvv", ["Total Salaries"],
    [art 7 ["3", "d"], art 7 ["4", "h"], art 13 [], art 2 ["3", "s", "i"], art 6 ["1"],
     art 41 ["4", "e"], art 7 ["7", "d", "6", "iv"]],
    ["d", "k", "y", "ee", "hh", "lll", "nnn", "uuu", "bbbb"]⟩,
  ⟨"www", ["Total Salaries and Benefits"],
    [],
    ["i", "vvv"]⟩,
  ⟨"xxx", ["Traded Player"],
    [],
    ["hh", "dddd"]⟩,
  ⟨"yyy", ["Two-Way Contract"],
    [art 2 ["11"]],
    ["d", "hh", "qqq", "rrr", "aaaa", "dddd"]⟩,
  ⟨"zzz", ["Two-Way List"],
    [],
    ["d", "oo", "yyy"]⟩]

-- Art. I §1(aaaa)-(iiii)
/-- Items (aaaa) through (iiii) of Art. I §1. -/
def entriesAAAAToIIII : List DefinitionEntry := [
  ⟨"aaaa", ["Two-Way Player"],
    [art 2 ["11"]],
    ["yyy"]⟩,
  ⟨"bbbb", ["Two-Way Player Salary"],
    [art 2 ["11", "a"]],
    ["lll", "yyy"]⟩,
  ⟨"cccc", ["Two-Way Player Conversion Option"],
    [art 2 ["3", "s", "ii"], art 2 ["11", "h"]],
    ["hh", "yyy", "dddd"]⟩,
  ⟨"dddd", ["Uniform Player Contract", "Player Contract", "Contract"],
    [art 2 []],
    ["hh"]⟩,
  ⟨"eeee", ["Unlikely Bonus"],
    [art 7 ["3", "d"]],
    ["ee", "lll"]⟩,
  ⟨"ffff", ["Unrestricted Free Agent"],
    [],
    ["bb", "hh"]⟩,
  ⟨"gggg", ["Veteran", "Veteran Player"],
    [],
    ["hh", "dddd"]⟩,
  ⟨"hhhh", ["Veteran Free Agent"],
    [],
    ["dddd", "gggg"]⟩,
  ⟨"iiii", ["Years of Service"],
    [art 11 ["4", "c", "i"], art 4 []],
    ["c", "d", "j", "dd", "hh", "ww", "xx", "aaa", "eee", "nnn", "ooo", "dddd"]⟩]
/-- All 87 items of Art. I §1, in document order. -/
def definitionTable : List DefinitionEntry :=
  entriesAToZ ++ entriesAAToZZ ++ entriesAAAToZZZ ++ entriesAAAAToIIII

/-- Returns the letters of all items in document order. -/
def listLabels : List String := definitionTable.map (·.label)

/-- Every item letter that a definition uses is an item of the table. -/
theorem every_use_points_to_an_item :
    definitionTable.all (fun entry => entry.uses.all listLabels.contains) = true := by
  decide +kernel

/-! ## Lettering -/

-- Art. I §1: the items run (a)-(z), (aa)-(zz), (aaa)-(zzz), (aaaa)-(iiii).
/-- Returns the item letter at a zero-based position: the letter cycles through
the alphabet and doubles, triples, ... on each pass. -/
def computeExpectedLabel (position : Nat) : String :=
  String.ofList (List.replicate (position / 26 + 1) (Char.ofNat ('a'.toNat + position % 26)))

/-- The item letters skip no letter and repeat no letter. -/
theorem labels_follow_the_lettering_sequence :
    listLabels = (List.range 87).map computeExpectedLabel := by
  decide +kernel

/-! ## Alphabetical order -/

/-- Returns whether `left` sorts strictly before `right`, ignoring case. -/
def isBeforeAlphabetically : List Char → List Char → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | leftHead :: leftTail, rightHead :: rightTail =>
    if leftHead.toLower.toNat < rightHead.toLower.toNat then true
    else if leftHead.toLower.toNat == rightHead.toLower.toNat then
      isBeforeAlphabetically leftTail rightTail
    else false

/-- Returns the first term of an item. -/
def selectPrimaryTerm (entry : DefinitionEntry) : String := entry.terms.headD ""

/-- Returns the pairs of adjacent item letters whose primary terms are out of
alphabetical order. -/
def findOrderBreaks : List DefinitionEntry → List (String × String)
  | first :: second :: rest =>
    let tailBreaks := findOrderBreaks (second :: rest)
    if isBeforeAlphabetically (selectPrimaryTerm second).toList
        (selectPrimaryTerm first).toList then
      (first.label, second.label) :: tailBreaks
    else tailBreaks
  | _ => []

/-- Editorial: only (nn) "negotiate" before (oo) "NBAGL", and (bbbb) "Two-Way
Player Salary" before (cccc) "Two-Way Player Conversion Option", break the
alphabetical order. Neither break has legal effect. -/
theorem only_two_alphabetical_order_breaks :
    findOrderBreaks definitionTable = [("nn", "oo"), ("bbbb", "cccc")] := by
  decide +kernel

/-! ## Cross-references -/

/-- A provision that some Art. I item cites, with its heading or subject as it
appears in the CBA, and the Art. I items whose subject the provision governs. -/
structure TargetProvision where
  ref : CrossRef
  subject : String
  governs : List String
  deriving Repr

-- Each subject below was read from the cited provision in the CBA text.
/-- The cited provisions of Articles II, IV, VI, and VIII through XLI. -/
def targetsOutsideArticleVII : List TargetProvision := [
  ⟨art 1 ["1", "iii"], "Rookie Scale Amounts", ["hhh"]⟩,
  ⟨art 1 ["1", "hhh"], "Rookie Salary Scale", ["iii"]⟩,
  ⟨art 1 ["1", "ttt", "i"], "Team Owner", ["ttt"]⟩,
  ⟨art 1 ["1", "ttt", "ii"], "controlled or related persons of a Team", ["ttt"]⟩,
  ⟨art 2 [], "Uniform Player Contract", ["dddd"]⟩,
  ⟨art 2 ["3", "b", "ii"], "performance bonuses", ["ee", "uu"]⟩,
  ⟨art 2 ["3", "b", "iii"], "physical condition and academic bonuses", ["ee"]⟩,
  ⟨art 2 ["3", "c"], "pay for extra promotional appearances", ["ee"]⟩,
  ⟨art 2 ["3", "s", "i"], "Exhibit 10 Bonus", ["vvv"]⟩,
  ⟨art 2 ["3", "s", "ii"], "Exhibit 10 conversion to a Two-Way Contract", ["cccc"]⟩,
  ⟨art 2 ["6", "a"], "Minimum Annual Salary Scale applies", ["ii", "kk"]⟩,
  ⟨art 2 ["7"], "Maximum Annual Salary", ["gg"]⟩,
  ⟨art 2 ["7", "a", "ii"], "7-9 Years of Service tier; Designated Veteran Player Contract",
    ["p"]⟩,
  ⟨art 2 ["7", "e"], "Designated Veteran Player Extension Salary", ["p"]⟩,
  ⟨art 2 ["11"], "Two-Way Contracts", ["yyy", "aaaa"]⟩,
  ⟨art 2 ["11", "a"], "Two-Way Player Salary", ["bbbb"]⟩,
  ⟨art 2 ["11", "f"], "Standard NBA Contract Conversion Option", ["rrr"]⟩,
  ⟨art 2 ["11", "h"], "Exhibit 10", ["cccc"]⟩,
  ⟨art 4 [], "Benefits", ["i", "lll", "iiii"]⟩,
  ⟨art 6 ["1"], "Compensation reductions for suspensions", ["vvv"]⟩,
  ⟨art 8 ["1"], "Rookie Scale Contracts for First Round Picks", ["ddd", "jjj"]⟩,
  ⟨art 8 ["2"], "Rookie Contracts for Later-Signed First Round Picks", ["ddd", "jjj"]⟩,
  ⟨art 8 ["3"], "Loss of Draft Rights", ["ggg"]⟩,
  ⟨art 10 [], "Player Eligibility and NBA Draft", ["ddd", "ggg"]⟩,
  ⟨art 11 [], "Free Agency", ["eee"]⟩,
  ⟨art 11 ["1", "e"], "Qualifying Offer", ["xx"]⟩,
  ⟨art 11 ["4", "c", "i"], "Qualifying Offer acceptance date, at most March 1", ["iiii"]⟩,
  ⟨art 12 [], "Option Clauses", ["u"]⟩,
  ⟨art 13 [], "Circumvention", ["lll", "vvv"]⟩,
  ⟨art 25 [], "Limitation on Deferred Compensation", ["o"]⟩,
  ⟨art 41 ["4", "e"], "NBAGL Conduct and Discipline", ["vvv"]⟩]

/-- The cited provisions of Article VII, plus the provisions that actually set
the Minimum Team Salary. -/
def targetsInArticleVII : List TargetProvision := [
  ⟨art 7 [], "BRI, Salary Cap, Minimum Team Salary, Tax Level, Apron Levels",
    ["o", "zz", "uuu"]⟩,
  ⟨art 7 ["1", "a"], "Basketball Related Income", ["h"]⟩,
  ⟨art 7 ["1", "b"], "Accounting Methods/Lump Sum Payments", ["h"]⟩,
  ⟨art 7 ["2", "a", "4", "i"], "Minimum Team Salary equal to 90% of the Salary Cap",
    ["ll"]⟩,
  ⟨art 7 ["2", "b"], "Operation of Salary Cap", ["mmm", "kkk"]⟩,
  ⟨art 7 ["2", "c"], "Operation of Minimum Team Salary", ["ll"]⟩,
  ⟨art 7 ["2", "c", "2", "i"], "Minimum Team Salary shortfall payment", ["f"]⟩,
  ⟨art 7 ["2", "c", "5"], "Minimum Team Salary year-end payment", ["f"]⟩,
  ⟨art 7 ["3", "d"], "Incentive Compensation", ["ff", "eeee", "vvv"]⟩,
  ⟨art 7 ["4", "h"], "Long-Term Injuries", ["vvv"]⟩,
  ⟨art 7 ["5", "a", "2"], "8% raises with the Prior Team", ["q"]⟩,
  ⟨art 7 ["5", "a", "3"], "Raises in Extensions", ["r"]⟩,
  ⟨art 7 ["6", "c"], "Disabled Player Exception", ["kkk"]⟩,
  ⟨art 7 ["6", "d"], "Bi-annual Exception", ["kkk"]⟩,
  ⟨art 7 ["6", "e"], "Non-Taxpayer Mid-Level Salary Exception", ["kkk"]⟩,
  ⟨art 7 ["6", "f"], "Taxpayer Mid-Level Salary Exception", ["kkk"]⟩,
  ⟨art 7 ["6", "g"], "Mid-Level Salary Exception for Room Teams", ["kkk"]⟩,
  ⟨art 7 ["6", "j"], "Traded Player Exception", ["kkk"]⟩,
  ⟨art 7 ["7", "a"], "Veteran Extensions", ["p"]⟩,
  ⟨art 7 ["7", "d", "6", "iv"], "Stretched Salary in Total Salaries", ["vvv"]⟩,
  ⟨art 7 ["10"], "Accounting Procedures", ["e"]⟩]

/-- All provisions that Art. I §1 cites. -/
def targetProvisions : List TargetProvision := targetsOutsideArticleVII ++ targetsInArticleVII

/-- Returns whether some cited provision exists at `ref` and governs the item. -/
def isSupportedReference (label : String) (ref : CrossRef) : Bool :=
  targetProvisions.any fun target => target.ref == ref && target.governs.contains label

/-- Returns every (item letter, cross-reference) pair whose target does not govern
the item. -/
def findUnsupportedReferences : List (String × CrossRef) :=
  definitionTable.flatMap fun entry =>
    (entry.crossRefs.filter fun ref => !isSupportedReference entry.label ref).map
      fun ref => (entry.label, ref)

-- Art. I §1(ll): "'Minimum Team Salary' means the minimum Team Salary a Team must
-- have for a Salary Cap Year as determined in accordance with Article VII,
-- Section 2(b)."
/-- Finding: of the 63 cross-references in Art. I §1, only (ll) points to a
provision that does not govern its term. Art. VII §2(b) is "Operation of Salary
Cap". The Minimum Team Salary is set in §2(a)(4)(i) and enforced in §2(c). -/
theorem only_minimum_team_salary_reference_misses :
    findUnsupportedReferences = [("ll", art 7 ["2", "b"])] := by
  decide +kernel

/-- Counts the cross-references in Art. I §1. -/
theorem article_one_has_63_cross_references :
    (definitionTable.flatMap (·.crossRefs)).length = 63 := by
  decide +kernel

-- Art. I §1(kkk): "Article VII, Sections 6(c), (d), (e), (f), (g), and (j)
-- (Disabled Player Exception, Bi-annual Exception, Non-Taxpayer Mid-Level
-- Salary Exception, Taxpayer Mid-Level Salary Exception, Mid-Level Salary
-- Exception for Room Teams, and Traded Player Exception)".
/-- The Exception names that (kkk) lists in parentheses, in order. -/
def roomExceptionNames : List String :=
  ["Disabled Player Exception", "Bi-annual Exception",
   "Non-Taxpayer Mid-Level Salary Exception", "Taxpayer Mid-Level Salary Exception",
   "Mid-Level Salary Exception for Room Teams", "Traded Player Exception"]

/-- The names that (kkk) attaches to its six letters match the headings of
Art. VII §6(c)-(g) and (j), in the same order. -/
theorem room_exception_names_match_headings :
    ((entriesAAAToZZZ.find? (·.label == "kkk")).map fun entry =>
      entry.crossRefs.map fun ref =>
        ((targetProvisions.find? (·.ref == ref)).map (·.subject)).getD "") =
      some roomExceptionNames := by
  decide +kernel

/-! ## Circular definitions -/

/-- Returns the item letters that the given item's definition uses. -/
def findUses (label : String) : List String :=
  ((definitionTable.find? (·.label == label)).map (·.uses)).getD []

/-- Returns the items reachable from `frontier` in at most `fuel` steps along the
uses relation, accumulating into `visited`. -/
def collectReachable : Nat → List String → List String → List String
  | 0, _, visited => visited
  | _ + 1, [], visited => visited
  | fuel + 1, next :: frontier, visited =>
    if visited.contains next then collectReachable fuel frontier visited
    else collectReachable fuel (frontier ++ findUses next) (next :: visited)

/-- Returns whether the item's definition depends, directly or through other
items, on the item itself. -/
def isOnCycle (label : String) : Bool :=
  (collectReachable 400 (findUses label) []).contains label

/-- Returns the items that lie on a cycle of the uses relation. -/
def findCircularItems : List String := listLabels.filter isOnCycle

/-- Nineteen items lie on cycles. They form six groups:

- (p), (q), (r): the Designated Veteran Player terms.
- (t), (rr), (ww), (yy): the Prior Team and the Veteran Free Agent classes.
- (s), (fff): the Draft and the Draft Rookie.
- (hhh), (iii): the Rookie Salary Scale and the Rookie Scale Amounts.
- (lll), (eeee): Salary and Unlikely Bonus.
- (ii), (kk), (qqq), (rrr), (yyy), (aaaa): the minimum salary, Two-Way, and
  Standard NBA Contract terms. -/
theorem circular_items :
    findCircularItems =
      ["p", "q", "r", "s", "t", "ii", "kk", "rr", "ww", "yy", "fff", "hhh", "iii",
       "lll", "qqq", "rrr", "yyy", "aaaa", "eeee"] := by
  decide +kernel

/-- What breaks a cycle of definitions, if anything does. -/
inductive CycleGrounding where
  /-- Another provision decides membership without using the cycle. -/
  | externalRule (ref : CrossRef)
  /-- The recursion runs over Salary Cap Years from a fixed base year. -/
  | recursionOnYears
  /-- The cycle runs through a sub-term only. The item's main term does not use
  the cycle, as (fff) "Rookie" does not use the Draft. -/
  | subTermOnly
  /-- Nothing breaks the cycle; an existing finding already covers it. -/
  | reportedElsewhere
  /-- Nothing in the Agreement breaks the cycle. -/
  | ungrounded
  deriving DecidableEq, Repr

/-- One cycle group and what grounds it. -/
structure CycleVerdict where
  labels : List String
  grounding : CycleGrounding
  deriving Repr

-- Art. VII §3(d) classifies each bonus as likely or unlikely from the prior
-- Season's results. Art. II §11(a)(i) defines a Two-Way Contract by its Salary
-- and services. (iii)(i) fixes the 2023-24 amounts from Exhibit B. The Prior
-- Team cycle is finding 5 of `docs/findings/free-agency.md`.
/-- The verdict for each cycle group, after reading the provisions cited. -/
def cycleVerdicts : List CycleVerdict := [
  ⟨["p", "q", "r"], .ungrounded⟩,
  ⟨["t", "rr", "ww", "yy"], .reportedElsewhere⟩,
  ⟨["s", "fff"], .subTermOnly⟩,
  ⟨["hhh", "iii"], .recursionOnYears⟩,
  ⟨["lll", "eeee"], .externalRule (art 7 ["3", "d"])⟩,
  ⟨["ii", "kk", "qqq", "rrr", "yyy", "aaaa"], .externalRule (art 2 ["11", "a", "i"])⟩]

/-- The verdicts cover exactly the circular items. -/
theorem cycle_verdicts_cover_circular_items :
    (cycleVerdicts.flatMap (·.labels)).all findCircularItems.contains = true ∧
      findCircularItems.all (cycleVerdicts.flatMap (·.labels)).contains = true := by
  decide +kernel

/-- Finding: only the Designated Veteran Player cycle is new and ungrounded. -/
theorem only_designated_veteran_cycle_is_ungrounded :
    (cycleVerdicts.filter (·.grounding == .ungrounded)).map (·.labels) =
      [["p", "q", "r"]] := by
  decide +kernel

end NbaCba.ArticleI.Definitions
