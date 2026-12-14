-- Written by NetRay Compiler 0.2.1 (AstaWasTaken/NetRay-Compile, MIT) from snapshot.idl: sh generate.sh
--!strict
--!native
--!optimize 2
-- Name: Types
-- Purpose: Generated Luau types for NetRay schema
-- Generated-by: NetRay-Compiler

export type TypeBranding = "Off" | "On"
export type ActiveTypeBranding = "Off"
export type Brand<T, B> = T & { __brand: B }
export type u8 = number
export type i8 = number
export type u16 = number
export type i16 = number
export type u32 = number
export type i32 = number
export type f16 = number
export type f32 = number
export type f64 = number

export type Connection = {
    Connected: boolean,
    Disconnect: (self: Connection) -> (),
}

export type EventSender1<T> = {
    Fire: (T) -> boolean,
}
export type EventReceiver1<T> = {
    On: ((T) -> ()) -> Connection,
}
export type EventDuplex1<T> = EventSender1<T> & EventReceiver1<T>

export type NetStats = {
    GetReliableDropped: () -> number,
    GetUnreliableDropped: () -> number,
    GetReliableQueueSize: () -> number,
    GetUnreliableQueueSize: () -> number,
}

export type Snap = {
    id: u16,
    position: Vector3,
    health: u8,
    state: u8,
}

export type Net_Show_reliable_Args = () -> { Snap }
export type Net_Show_reliable_TupleHandler = ({ Snap }) -> ()
export type Net_Show_reliable_ClientEventCallback = (data: { Snap }) -> ()
export type Net_Show_reliable_ServerEventCallback = (player: Player, data: { Snap }) -> ()
export type Net_Show_reliable_ClientApi = {
    On: (Net_Show_reliable_ClientEventCallback) -> Connection,
}
export type Net_Show_reliable_ServerApi = {
    Fire: (Player, { Snap }) -> boolean,
    FireAll: ({ Snap }) -> boolean,
    FireList: ({ Player }, { Snap }) -> boolean,
    FireExcept: (Player, { Snap }) -> boolean,
}

export type Net_Cast_reliable_Args = () -> (u8, Vector3)
export type Net_Cast_reliable_TupleHandler = (u8, Vector3) -> ()
export type Net_Cast_reliable_ClientEventCallback = (v1: u8, v2: Vector3) -> ()
export type Net_Cast_reliable_ServerEventCallback = (player: Player, v1: u8, v2: Vector3) -> ()
export type Net_Cast_reliable_ClientApi = {
    Fire: (u8, Vector3) -> boolean,
}
export type Net_Cast_reliable_ServerApi = {
    On: (Net_Cast_reliable_ServerEventCallback) -> Connection,
}

export type NetClient = {
Show: Net_Show_reliable_ClientApi,
Cast: Net_Cast_reliable_ClientApi,
StepReplication: () -> (),
Stats: NetStats,
}

export type NetServer = {
Show: Net_Show_reliable_ServerApi,
Cast: Net_Cast_reliable_ServerApi,
StepReplication: () -> (),
Stats: NetStats,
}

export type Net = NetClient | NetServer

local Types = {
    u8 = (0 :: any) :: u8,
    i8 = (0 :: any) :: i8,
    u16 = (0 :: any) :: u16,
    i16 = (0 :: any) :: i16,
    u32 = (0 :: any) :: u32,
    i32 = (0 :: any) :: i32,
    f16 = (0 :: any) :: f16,
    f32 = (0 :: any) :: f32,
    f64 = (0 :: any) :: f64,
    Connection = ({ Connected = true, Disconnect = function(_self) end } :: any) :: Connection,
    NetStats = ({ GetReliableDropped = function() return 0 end, GetUnreliableDropped = function() return 0 end, GetReliableQueueSize = function() return 0 end, GetUnreliableQueueSize = function() return 0 end } :: any) :: NetStats,
    Snap = ({} :: any) :: Snap,
    Net_Show_reliable_ClientEventCallback = ((function(...) end) :: any) :: Net_Show_reliable_ClientEventCallback,
    Net_Show_reliable_ServerEventCallback = ((function(...) end) :: any) :: Net_Show_reliable_ServerEventCallback,
    Net_Show_reliable_ClientApi = ({} :: any) :: Net_Show_reliable_ClientApi,
    Net_Show_reliable_ServerApi = ({} :: any) :: Net_Show_reliable_ServerApi,
    Net_Cast_reliable_ClientEventCallback = ((function(...) end) :: any) :: Net_Cast_reliable_ClientEventCallback,
    Net_Cast_reliable_ServerEventCallback = ((function(...) end) :: any) :: Net_Cast_reliable_ServerEventCallback,
    Net_Cast_reliable_ClientApi = ({} :: any) :: Net_Cast_reliable_ClientApi,
    Net_Cast_reliable_ServerApi = ({} :: any) :: Net_Cast_reliable_ServerApi,
    NetClient = ({} :: any) :: NetClient,
    NetServer = ({} :: any) :: NetServer,
    Net = ({} :: any) :: Net,
}

return table.freeze(Types)


