# Rows stay in their list's order

A list that went from Ana, Bo, Cy to Cy, Ana, Bo kept its three rows, and kept them where they were: a leaderboard could show 4, 1, 2, 3. A line an `if` made again came back last. Now every child of a `UIListLayout` or `UIGridLayout` stays in the order written, with no change to your code. Rivet gives them their `LayoutOrder`; where you give one yourself, the order is yours. [Lists and choices](../guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,before
struct Score {
    name: string
    coins: int
}

fn board(scores: [Score]) -> Frame {
    Frame() {
        UIListLayout()

        for (i, score) in scores.enumerate() {
            TextLabel(Text: "{i}. {score.name}", LayoutOrder: i)
        }

        TextLabel(Text: "Play a round to get on the board", LayoutOrder: 1_000)
    }
}
```

```rivet,new
struct Score {
    name: string
    coins: int
}

fn board(scores: [Score]) -> Frame {
    Frame() {
        UIListLayout()

        for (i, score) in scores.enumerate() {
            TextLabel(Text: "{i}. {score.name}")
        }

        TextLabel(Text: "Play a round to get on the board")
    }
}
```
