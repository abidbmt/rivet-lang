# Game 17: Gavel

An auction hall where every screen shows the same lot, bid and clock. Bid with the buttons, against the other collectors and Old Marrow, who bids up to what the curio is worth to him. The lot, the sales and the board are `synced var`s: the server sets them, and every client reads them with no remote written.

## beside: A lot every screen shows
rivet: auction.rivet "pub synced var lot = Lot()" to "pub synced var board"

Three lines. Rivet makes a remote for each, sends the value after a change, sends it to each newcomer, and on the client keeps the copy and redraws every label that reads it. By hand, each value needs its remote, a send on join, a client handler, and the labels updated from it.

```luau
-- ReplicatedStorage/Auction.luau, shared by both sides
local Auction = {}
Auction.LotChanged = Instance.new("RemoteEvent")
Auction.LotChanged.Name = "LotChanged"
Auction.LotChanged.Parent = script

-- ...and SalesChanged, BoardChanged the same way
return Auction

-- ServerScriptService/Auction.server.luau
local lot = { number = 0, curio = "Teacup", stage = "Waiting", bid = 0, leader = nil, seconds = 0 }
local sales = {}
local board = {}

Players.PlayerAdded:Connect(function(player)
	Auction.LotChanged:FireClient(player, lot)
	Auction.SalesChanged:FireClient(player, sales)
	Auction.BoardChanged:FireClient(player, board)
end)

-- StarterPlayerScripts/Screen.client.luau
local lot = { number = 0, curio = "Teacup", stage = "Waiting", bid = 0, leader = nil, seconds = 0 }
local sales, board = {}, {}

Auction.LotChanged.OnClientEvent:Connect(function(value)
	if type(value) ~= "table" then
		return
	end

	lot = value
	headline.Text = headlineText()
	bidLabel.Text = bidText()
	clock.Text = clockText()

	for _, button in bidButtons do
		updateBidButton(button)
	end
end)

Auction.SalesChanged.OnClientEvent:Connect(function(value)
	sales = value
	redrawSales()
end)

Auction.BoardChanged.OnClientEvent:Connect(function(value)
	board = value
	redrawBoard()
end)
```

## beside: A bid that changes it
rivet: auction.rivet "fn place(name"

A synced value is set like any other. Each change marks it, and it goes out once, at the end of the frame, only if it differs from what was sent. By hand, every place that changes the lot has to remember to send it, and two changes in a row send twice unless the sends are gathered.

```luau
local lotDirty = false

local function sendLot()
	if lotDirty then
		return
	end

	lotDirty = true

	task.defer(function()
		lotDirty = false
		Auction.LotChanged:FireAllClients(lot)
	end)
end

local function place(name: string, price: number)
	lot.bid = price
	lot.leader = name

	if lot.seconds < LAST_CALL then
		lot.seconds = LAST_CALL
	end

	sendLot() -- forgotten here, and the screens show the old bid
end
```

## slip: A client that sets the lot itself
screen.rivet: `bid(raise)` → `lot.bid += raise`

In Luau the client's copy changes, its own screen shows the bid, and nobody else sees it until the server's next send puts it back.

## slip: A stage the headline forgets
screen.rivet: `Unsold => "No sale: the {curio_name(lot.curio)} goes back"` → ``

In Luau an `if` chain over the stage's name falls through, and the headline goes blank when a lot goes unsold.

## slip: A list of sales with no type
auction.rivet: `pub synced var sales: [Sale] = []` → `pub synced var sales = []`

In Luau the table holds anything, and a sale missing its price shows `nil` on every screen.
