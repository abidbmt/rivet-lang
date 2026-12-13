# Rivet's forms

Every form of Rivet, as short code. Any change to how Rivet code looks changes this file in the same pull request, and the games and tests are rewritten with it. Nothing is stable until the owner says Rivet goes public.

Each form is either **built**, shown as working code, or **planned**, shown as a sample line. The planned sample lines are parser tests, so a new form that clashes with a planned one fails a test.

## Built

None yet. The syntax map (plan.md, step 3) chooses Rivet's forms.

## Planned

None yet. The syntax map lists here every form Rivet will likely need.

## Stand-in forms

The walking skeleton's parser reads these, only so that one program can travel the whole pipe to real Roblox. They are not choices: the syntax map replaces them, and the skeleton and its tests are rewritten with it.

A name for a value, which never changes:

```
let coins = 40
```

Numbers with `+ - * /`, parentheses and minus; strings with `\n \t \\ \"`:

```
let share = -(coins + 2) * 3 / 4
let label = "coins:\t\"gold\""
```

Print one number or string; stop with an error:

```
print(coins + 2)
error("out of coins")
```
