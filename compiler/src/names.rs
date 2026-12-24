//! What each name in the code means, as the checker found it. The language
//! server (`editor/`) colours, completes, finds and renames names from this,
//! so the editor reads the code exactly as the compiler does.
//!
//! Locals and functions keep where they are declared in the typed program
//! (`Local::span`, `Function::span`); structs, enums, fields and cases are
//! declared here.

use crate::source::Span;
use crate::typed::{EnumId, FnId, LocalId, StructId};
use crate::types::TypeId;

/// A thing of the program a name can mean.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Sym {
    Local(LocalId),
    Fn(FnId),
    Struct(StructId),
    Enum(EnumId),
    Field(StructId, u32),
    Case(EnumId, u32),
    /// `T` in `fn first[T]`, by its `Ty::Param`.
    TypeParam(TypeId),
    /// `type PlayerId = int`, by its index among the program's aliases, with
    /// the type it names.
    Alias(u32),
    /// `trait Priced`, by its index among the program's traits.
    Trait(u32),
    /// A method a trait names with no body, by its trait and its place in it.
    TraitFn(u32, u32),
}

/// What a name after a `.` is looked up in: `enemy.health`, `math.floor`,
/// `Goal.Walking`, `Rock.add`, or the name of a value in `Enemy(health: 3)`.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Recv {
    /// A value of this type.
    Ty(TypeId),
    /// One of Luau's or Roblox's libraries: `math`, `task`.
    Library(usize),
    /// A Roblox data type's own functions and values: `Vector3.new`.
    DataType(usize),
    /// `Enum.` alone.
    Enums,
    /// `Enum.Material.`
    RobloxEnum(usize),
    /// A case of a Rivet enum: `Goal.Walking`, `.Walking`, a pattern's case.
    OwnEnum(EnumId),
    /// A struct's own name: `Rock.add`, `Garden.of`.
    Struct(StructId),
    /// The values of one case: `next_swing` in `Hitting(target: string,
    /// next_swing: number)` and in `.Hitting(wall, next_swing: 3)`.
    CaseValue(EnumId, u32),
    /// A client remote's name: `show_round.all`.
    Remote(FnId),
    /// `int.` or `number.`, whose one function is `parse`; whether it is `int`.
    Number(bool),
}

/// What a completion at the cursor wants.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Want {
    Value,
    Type,
}

#[derive(Default, Debug)]
pub struct Names {
    /// Where each struct, enum, field and case is declared, by its name.
    pub defs: Vec<(Span, Sym)>,
    /// Each name that means a local, function, struct, enum or type
    /// parameter. A name may be read more than once by the checker, so a
    /// span can repeat.
    pub uses: Vec<(Span, Sym)>,
    /// Each name after a `.`, each named value of a struct or case, and each
    /// case in a pattern, with what it belongs to.
    pub members: Vec<(Span, Recv)>,
    /// The byte offset a completion asks about, if any.
    pub at: Option<u32>,
    /// The names in scope at `at`, innermost first, when a name is there.
    pub scope: Option<(Want, Vec<(String, Sym)>)>,
    /// The type wanted of the smallest expression `at` is in, if one is, and
    /// where that expression is.
    pub want: Option<(Span, Option<TypeId>)>,
}

impl Names {
    pub fn asks(&self, span: Span) -> bool {
        self.at
            .is_some_and(|a| span.start <= a && a <= span.end && self.scope.is_none())
    }

    /// Notes the type wanted of an expression, when `at` is in it.
    pub fn wanted(&mut self, span: Span, hint: Option<TypeId>) {
        let Some(at) = self.at else {
            return;
        };
        let long = |s: Span| s.end - s.start;
        if span.start <= at
            && at <= span.end
            && self.want.is_none_or(|(s, t)| {
                long(span) < long(s) || (long(span) == long(s) && (hint.is_some() || t.is_none()))
            })
        {
            self.want = Some((span, hint));
        }
    }
}
