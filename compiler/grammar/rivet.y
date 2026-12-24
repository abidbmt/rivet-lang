/* Rivet's grammar, for bison. It is the formal statement of how Rivet text is
 * read (plan.md, step 3), and `cargo test` checks it two ways
 * (compiler/tests/grammar.rs):
 *
 *   - bison builds it with no conflict (%expect 0). A grammar bison builds
 *     with no conflict has no ambiguity: every text has at most one tree.
 *   - the recognizer bison makes from it must accept exactly the files the
 *     compiler's own parser accepts: every case, example, syntax map file,
 *     language.md sample and generated nesting program.
 *
 * Tokens come from the compiler's lexer (`rivet tokens <file>`), one name a
 * line, so the newline rules (compiler/src/syntax/lexer.rs) are the lexer's:
 * NEWLINE appears only where a line ends a statement.
 */

%define lr.type ielr
%code {
int yylex(void);
void yyerror(const char *msg);
}
%define parse.error verbose
%expect 0

%token NAME NUMBER STRING STR_START STR_MID STR_END NEWLINE
%token LET VAR FN STRUCT ENUM TRAIT IMPL TYPE USE
%token IF ELSE MATCH WHILE LOOP FOR IN BREAK CONTINUE RETURN ON UNTIL
%token AND OR NOT TRUE FALSE NIL AS AS_OPT IS SELF AWAIT TRY CATCH
%token LPAREN RPAREN LBRACKET RBRACKET LBRACE RBRACE
%token COMMA DOT QDOT QUESTION QQ BANG COLON PIPE AT ARROW FATARROW DOTDOT DOTDOTDOT
%token EQ PLUSEQ MINUSEQ STAREQ SLASHEQ SLASHSLASHEQ PERCENTEQ CARETEQ
%token EQEQ NE LT LE GT GE PLUS MINUS STAR SLASH SLASHSLASH PERCENT CARET

%start program

%%

program: body ;

body: %empty | seq | seq NEWLINE ;
seq: stmt | seq NEWLINE stmt ;

block: LBRACE body RBRACE ;

/* ---- Statements ---- */

stmt: attrs decl
    | decl
    | simple
    ;

attrs: attr | attrs attr ;
attr: AT NAME opt_nl
    | AT NAME LPAREN args_opt RPAREN opt_nl
    ;
opt_nl: %empty | NEWLINE ;

/* Words before a declaration, such as `pub`, `server` or `entity`. */
decl: core_decl | mods core_decl | text_decl ;
mods: NAME | mods NAME ;

core_decl: fn_decl | struct_decl | enum_decl | trait_decl | impl_decl
         | type_decl | let_decl | var_decl | use_decl ;

simple: expr
      | block
      | postfix assign_op expr
      | postfix passed
      | postfix UNTIL postfix passed
      | postfix UNTIL postfix
      | AWAIT postfix passed
      | AWAIT postfix UNTIL postfix passed
      | AWAIT postfix UNTIL postfix
      | ON postfix passed
      | ON postfix UNTIL postfix passed
      | loop
      | NAME COLON loop
      ;

loop: WHILE cond block
    | FOR pattern IN expr block
    | LOOP block
    ;

/* A block passed to a call, with its parameters if any. */
passed: block | PIPE cparams_opt PIPE block ;

assign_op: EQ | PLUSEQ | MINUSEQ | STAREQ | SLASHEQ | SLASHSLASHEQ | PERCENTEQ | CARETEQ ;

cond: expr | LET pattern EQ expr ;

/* ---- Declarations ---- */

let_decl: LET pattern EQ expr
        | LET pattern COLON type EQ expr
        | LET pattern EQ postfix block
        | LET pattern COLON type EQ postfix block
        | LET pattern EQ postfix UNTIL postfix
        | LET pattern COLON type EQ postfix UNTIL postfix
        | LET pattern EQ postfix UNTIL postfix block
        | LET pattern COLON type EQ postfix UNTIL postfix block
        ;
var_decl: VAR NAME EQ expr
        | VAR NAME COLON type
        | VAR NAME COLON type EQ expr
        | VAR LPAREN pattern COMMA pats RPAREN EQ expr
        | VAR LPAREN pattern COMMA pats RPAREN COLON type EQ expr
        ;

fn_decl: FN fn_name generics_opt LPAREN params_opt RPAREN ret_opt until_opt
       | FN fn_name generics_opt LPAREN params_opt RPAREN ret_opt until_opt block
       ;
until_opt: %empty | UNTIL NAME ;
fn_name: NAME | PLUS | MINUS | STAR | SLASH | SLASHSLASH | PERCENT | CARET | LT ;
ret_opt: %empty | ARROW type ;

params_opt: %empty | params | params COMMA ;
params: param | params COMMA param ;
param: SELF
     | NAME
     | NAME COLON type
     | NAME COLON type DOTDOTDOT
     | NAME COLON type EQ expr
     ;

generics_opt: %empty | LBRACKET gparams RBRACKET ;
gparams: gparam | gparams COMMA gparam ;
gparam: NAME | NAME COLON bounds ;
bounds: type | bounds PLUS type ;

struct_decl: STRUCT NAME generics_opt supers_opt LBRACE members_opt RBRACE ;
supers_opt: %empty | COLON bounds ;
members_opt: %empty | members | members sep ;
members: member | members sep member ;
sep: NEWLINE | COMMA ;
member: field
      | attrs field
      | method
      ;
field: NAME COLON type
     | NAME COLON type EQ expr
     | NAME COLON type EQ expr UNTIL postfix
     ;
method: decl_fn | attrs decl_fn ;
decl_fn: fn_decl | mods fn_decl ;

enum_decl: ENUM NAME generics_opt supers_opt LBRACE cases_opt RBRACE ;
cases_opt: %empty | cases | cases sep ;
cases: case | cases sep case ;
case: case_head
    | case_head ARROW goes
    | method
    ;
case_head: NAME | NAME LPAREN case_fields RPAREN ;
goes: NAME | goes PIPE NAME ;
case_fields: case_field | case_fields COMMA case_field ;
case_field: NAME COLON type | type ;

/* `text Say in Spanish { Rare(who) => "..." }`: a game's lines in one
 * language, the last word before `in` their name. */
text_decl: mods NAME IN NAME LBRACE lines_opt RBRACE ;
lines_opt: %empty | lines | lines sep ;
lines: line | lines sep line ;
line: NAME FATARROW simple
    | NAME LPAREN line_values RPAREN FATARROW simple
    ;
line_values: line_value | line_values COMMA line_value ;
line_value: NAME | NAME COLON type ;

trait_decl: TRAIT NAME generics_opt LBRACE methods_opt RBRACE ;
methods_opt: %empty | methods | methods NEWLINE ;
methods: method | methods NEWLINE method ;

impl_decl: IMPL type LBRACE methods_opt RBRACE
         | IMPL type FOR type LBRACE methods_opt RBRACE
         ;

type_decl: TYPE NAME generics_opt EQ type
         | TYPE NAME generics_opt EQ type kids
         | TYPE NAME COLON type
         ;
/* The children an Instance holds by name: `{ Glow: BasePart? }`. */
kids: LBRACE kids_opt RBRACE ;
kids_opt: %empty | kid_list | kid_list sep ;
kid_list: kid | kid_list sep kid ;
kid: NAME COLON type | NAME COLON type kids ;

use_decl: USE path
        | USE path AS NAME
        | USE path DOT LBRACE names RBRACE
        | USE STRING
        | USE STRING AS NAME
        | USE STRING AS NAME LBRACE luau_items_opt RBRACE
        ;
/* What a game uses of a Luau module of the place: functions with no body, and values. */
luau_items_opt: %empty | luau_items | luau_items NEWLINE ;
luau_items: luau_item | luau_items NEWLINE luau_item ;
luau_item: fn_decl | LET NAME COLON type ;
path: NAME | path DOT NAME ;
names: name_list | name_list COMMA ;
name_list: used | name_list COMMA used ;
used: NAME | NAME AS NAME ;

/* ---- Types ---- */

/* `fn() -> T?` returns a `T?`; an optional function is `(fn() -> T)?`. */
type: opt_type | FN LPAREN types_opt RPAREN ret_opt ;
opt_type: type_atom | opt_type QUESTION ;
type_atom: path
         | path LBRACKET types RBRACKET
         | NAME LPAREN types_opt RPAREN
         | LBRACKET type RBRACKET
         | LBRACKET type COLON type RBRACKET
         | LPAREN RPAREN
         | LPAREN type RPAREN
         | LPAREN type COMMA types RPAREN
         ;
types_opt: %empty | types ;
types: type | types COMMA type ;

/* ---- Patterns ---- */

pattern: NAME
       | NAME LPAREN pat_args RPAREN
       | path DOT NAME
       | path DOT NAME LPAREN pat_args RPAREN
       | LPAREN pattern COMMA pats RPAREN
       | NAME IS type
       | literal_pat
       | literal_pat DOTDOT literal_pat
       ;
pats: pattern | pats COMMA pattern ;
pat_args: pat_arg | pat_args COMMA pat_arg ;
pat_arg: pattern | NAME COLON pattern ;
literal_pat: NUMBER | MINUS NUMBER | STRING | TRUE | FALSE | NIL ;
or_pattern: pattern | or_pattern PIPE pattern ;

/* ---- Expressions, loosest first ---- */

expr: closure | jump | coalesce ;

closure: PIPE cparams_opt PIPE expr
       | PIPE cparams_opt PIPE block
       | PIPE cparams_opt PIPE ARROW type block
       ;
cparams_opt: %empty | cparams | cparams COMMA ;
cparams: cparam | cparams COMMA cparam ;
cparam: NAME | NAME COLON type ;

jump: RETURN | RETURN expr | BREAK | BREAK NAME | CONTINUE | CONTINUE NAME ;

coalesce: or_e | or_e QQ coalesce | or_e QQ jump ;
or_e: and_e | or_e OR and_e ;
and_e: not_e | and_e AND not_e ;
not_e: cmp | NOT not_e ;
cmp: range
   | range EQEQ range | range NE range
   | range LT range | range LE range | range GT range | range GE range
   | range IS type | range IS NOT type
   | range IS DOT NAME | range IS NOT DOT NAME
   ;
range: add | add DOTDOT add ;
add: mul | add PLUS mul | add MINUS mul ;
mul: cast | mul STAR cast | mul SLASH cast | mul SLASHSLASH cast | mul PERCENT cast ;
cast: unary | cast AS type | cast AS_OPT type ;
unary: power | MINUS unary | AWAIT unary | TRY unary | CATCH unary ;
power: postfix | postfix CARET unary ;

postfix: primary
       | postfix LPAREN args_opt RPAREN
       | postfix LBRACKET exprs RBRACKET
       | postfix DOT NAME
       | postfix QDOT NAME
       | postfix BANG
       ;

args_opt: %empty | args | args COMMA ;
args: arg | args COMMA arg ;
arg: expr | expr DOTDOTDOT | NAME COLON expr | NAME COLON expr DOTDOTDOT | UNTIL COLON expr ;

primary: NUMBER | string | TRUE | FALSE | NIL | NAME | SELF
       | LPAREN expr RPAREN
       | LPAREN RPAREN
       | LPAREN expr COMMA exprs_opt RPAREN
       | LBRACKET RBRACKET
       | LBRACKET exprs_opt RBRACKET
       | LBRACKET COLON RBRACKET
       | LBRACKET entries RBRACKET
       | LBRACKET entries COMMA RBRACKET
       | DOT NAME
       | if_expr
       | match_expr
       ;

string: STRING | STR_START interp ;
interp: expr STR_END | expr STR_MID interp ;

exprs_opt: exprs | exprs COMMA ;
exprs: expr | exprs COMMA expr ;
entries: entry | entries COMMA entry ;
entry: expr COLON expr ;

if_expr: IF cond block
       | IF cond block ELSE block
       | IF cond block ELSE if_expr
       ;

match_expr: MATCH expr LBRACE arms_opt RBRACE ;
arms_opt: %empty | arms | arms sep ;
arms: arm | arms sep arm ;
arm: or_pattern FATARROW simple
   | or_pattern IF expr FATARROW simple
   ;

%%

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Reads token names from standard input, one a line, as `rivet tokens`
 * prints them. Each program ends with the line EOF, and several can follow
 * each other. For each it prints `accept`, or `reject` and bison's message.
 * It exits 2 on a name it does not know. */

static const char *names[] = {
#define T(n) #n,
    T(NAME) T(NUMBER) T(STRING) T(STR_START) T(STR_MID) T(STR_END) T(NEWLINE)
    T(LET) T(VAR) T(FN) T(STRUCT) T(ENUM) T(TRAIT) T(IMPL) T(TYPE) T(USE)
    T(IF) T(ELSE) T(MATCH) T(WHILE) T(LOOP) T(FOR) T(IN) T(BREAK) T(CONTINUE) T(RETURN) T(ON) T(UNTIL)
    T(AND) T(OR) T(NOT) T(TRUE) T(FALSE) T(NIL) T(AS) T(AS_OPT) T(IS) T(SELF) T(AWAIT) T(TRY) T(CATCH)
    T(LPAREN) T(RPAREN) T(LBRACKET) T(RBRACKET) T(LBRACE) T(RBRACE)
    T(COMMA) T(DOT) T(QDOT) T(QUESTION) T(QQ) T(BANG) T(COLON) T(PIPE) T(AT) T(ARROW) T(FATARROW) T(DOTDOT) T(DOTDOTDOT)
    T(EQ) T(PLUSEQ) T(MINUSEQ) T(STAREQ) T(SLASHEQ) T(SLASHSLASHEQ) T(PERCENTEQ) T(CARETEQ)
    T(EQEQ) T(NE) T(LT) T(LE) T(GT) T(GE) T(PLUS) T(MINUS) T(STAR) T(SLASH) T(SLASHSLASH) T(PERCENT) T(CARET)
#undef T
};

/* The names by a hash of their letters, so a token is found in a step or
 * two: the grammar test reads tens of millions. */
#define SLOTS 512
static int slots[SLOTS];

static unsigned hash(const char *s) {
    unsigned h = 2166136261u;
    for (; *s; s++) h = (h ^ (unsigned char)*s) * 16777619u;
    return h;
}

static void index_names(void) {
    for (int k = 0; k < SLOTS; k++) slots[k] = -1;
    for (size_t i = 0; i < sizeof names / sizeof *names; i++) {
        unsigned k = hash(names[i]) % SLOTS;
        while (slots[k] >= 0) k = (k + 1) % SLOTS;
        slots[k] = (int)i;
    }
}

static int lookup(const char *s) {
    for (unsigned k = hash(s) % SLOTS; slots[k] >= 0; k = (k + 1) % SLOTS)
        if (strcmp(s, names[slots[k]]) == 0) return slots[k];
    return -1;
}

static int token_no = 0;   /* tokens read in this program */
static int at_end = 0;     /* this program's EOF has been read */
static int input_done = 0; /* standard input has ended */
static char message[256];

int yylex(void) {
    char buf[64];
    if (!fgets(buf, sizeof buf, stdin)) {
        input_done = 1;
        at_end = 1;
        return 0;
    }
    buf[strcspn(buf, "\r\n")] = 0;
    if (strcmp(buf, "EOF") == 0) {
        at_end = 1;
        return 0;
    }
    token_no++;
    int i = lookup(buf);
    if (i >= 0) return NAME + i;
    fprintf(stderr, "unknown token name `%s`\n", buf);
    exit(2);
}

void yyerror(const char *msg) {
    snprintf(message, sizeof message, "token %d: %s", token_no, msg);
}

int main(void) {
    index_names();
    for (;;) {
        int c = getchar();
        if (c == EOF) return 0;
        ungetc(c, stdin);
        token_no = 0;
        at_end = 0;
        message[0] = 0;
        int failed = yyparse();
        /* After a rejection, skip the rest of the program. */
        char buf[64];
        while (!at_end && fgets(buf, sizeof buf, stdin)) {
            buf[strcspn(buf, "\r\n")] = 0;
            if (strcmp(buf, "EOF") == 0) at_end = 1;
        }
        if (failed) printf("reject %s\n", message);
        else printf("accept\n");
        if (input_done) return 0;
    }
}
