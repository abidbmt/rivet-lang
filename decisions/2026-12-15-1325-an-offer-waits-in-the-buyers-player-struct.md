2026-12-15  An offer waits in its buyer's player struct, and the client reads it as `Trader.mine.offered`
  before:  struct Offer {
               seller: Player
               buyer: Player
               fruit: Fruit
               count: int
               asked: int
           }

           var offers: [Offer] = []

           pub client var offered = ""

           client remote fn show_offer(text: string) {
               offered = text
           }

           offers.retain(|o| o.buyer != buyer)
           offers.push(Offer(seller: player, buyer: buyer, fruit: fruit, count: count, asked: asked))
           show_offer(buyer, "{player.Name} offers {fruit.name(count)} for {asked} coins")

           let o = offers.find(|o| o.buyer == player) ?? return
  after:   struct Offer {
               seller: Player
               fruit: Fruit
               count: int
               asked: int
           }

           pub player struct Trader {
               offer: Offer? = nil
               offered: string = ""
           }

           let trader = Trader.of(buyer) ?? return
           trader.offer = Offer(seller: player, fruit: fruit, count: count, asked: asked)
           trader.offered = "{player.Name} offers {fruit.name(count)} for {asked} coins"

           let trader = Trader.of(player) ?? return
           let o = trader.offer ?? return

           TextLabel(Text: Trader.mine.offered)
  why:     pain 40: bazaar's and orchard's offer was the last copy of one player's own state that the
           server sent by hand. One offer waits for each buyer, which is what a player struct is, so the
           list, its `find` and `retain`, the remote and the client `var` all go, and an offer to a player
           who leaves goes with them. The offer keeps its seller, a Player, which no client can read, so
           what the buyer sees is a second field set beside it; keeping the list and adding only the
           text field was the other way, two places for one offer.
  undo:    easy: the two games' trading.rivet and screen.rivet
