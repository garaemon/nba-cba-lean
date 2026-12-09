import NbaCba.Core

/-!
# Recognition Clause (Art. XXXIV)

This module models the four classes of persons that the Players Association
represents, and checks that they cover every person who is or may become an
NBA player. Art. I §1(fff) defines a "Rookie" as "a person who has never
signed a Player Contract with an NBA Team".

Findings are recorded in `docs/findings/system-arbitration-and-general.md`.
-/

namespace NbaCba.ArticleXXXIV.Recognition

open NbaCba

-- Art. I §1(fff)
/-- A person's NBA employment history. -/
inductive EmploymentHistory where
  | currentlyEmployed
  | formerlyEmployed
  /-- A Rookie: never signed a Player Contract. -/
  | neverEmployed (wasDrafted : Bool)
  deriving DecidableEq, Repr

/-- A person whose membership in the bargaining unit is in question. -/
structure Person where
  history : EmploymentHistory
  seekingNbaEmployment : Bool
  deriving DecidableEq, Repr

-- Art. XXXIV (a)-(d)
/-- Returns whether the person falls in one of the four recognized classes. -/
def isInBargainingUnit (person : Person) : Bool :=
  match person.history with
  | .currentlyEmployed => true
  | .formerlyEmployed => person.seekingNbaEmployment
  | .neverEmployed true => true
  | .neverEmployed false => person.seekingNbaEmployment

-- Art. XXXIV: persons "employed by NBA Teams as professional basketball
-- players and/or who may become so employed".
/-- Returns whether the person is, or is seeking to become, an NBA player. -/
def isPresentOrProspectivePlayer (person : Person) : Bool :=
  person.history == .currentlyEmployed || person.seekingNbaEmployment

/-- The four classes cover every present or prospective player, so the list leaves no gap. -/
theorem recognized_classes_cover_prospective_players (person : Person)
    (prospective : isPresentOrProspectivePlayer person = true) :
    isInBargainingUnit person = true := by
  cases person with
  | mk history seeking =>
    cases history with
    | currentlyEmployed => rfl
    | formerlyEmployed =>
      cases seeking <;> simp_all [isPresentOrProspectivePlayer, isInBargainingUnit]
    | neverEmployed wasDrafted =>
      cases wasDrafted <;> cases seeking <;>
        simp_all [isPresentOrProspectivePlayer, isInBargainingUnit]

end NbaCba.ArticleXXXIV.Recognition
