opt server_output = "server.luau"
opt client_output = "client.luau"
opt manual_event_loop = true
opt casing = "PascalCase"

type Snap = struct {
	id: u16,
	position: Vector3,
	health: u8(..100),
	state: u8(..3),
}

event Show = {
	from: Server,
	type: Reliable,
	call: SingleSync,
	data: Snap[]
}

event Cast = {
	from: Client,
	type: Reliable,
	call: SingleSync,
	data: (spell: u8(..2), at: Vector3)
}
