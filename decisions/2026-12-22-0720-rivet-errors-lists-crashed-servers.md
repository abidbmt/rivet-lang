2026-12-22  `rivet errors` lists the servers that crashed, from each server's status, with the crash dump when the key can read it
  before:  $ rivet errors my-game
           place 126266032320624, version 12: 1 error on 4 servers, 3 play sessions

           main.rivet:14: the server stops
             1 time on the server, last at 2026-12-15T10:40:05Z
  after:   $ rivet errors my-game
           place 126266032320624, version 12: 1 error on 4 servers, 3 play sessions, 1 crash

           the server ran out of memory after 26 h 3 min
             at 2026-12-15T17:43:00+00:00, engine 0.751.0.7511598, job 3f2c…
             crash dump 9b1e…

           main.rivet:14: the server stops
             1 time on the server, last at 2026-12-15T10:40:05Z

           -- with a key that lacks the scope, the dump line goes, and one line ends the report:
           Crash dumps were not read: the Open Cloud key lacks `universe.crash-dump:read` (add it
           on Creator Hub, under the key's Access Permissions), so crashed servers show without
           their dumps.
  why:     pain 55: a crashed server writes no error, so `rivet errors` said nothing about it.
           The daily watch (2026-12-22) found Open Cloud's crash dumps,
           `GET /gameserver-datamodel-dumps/v1/crash-dumps` (Experimental, scope
           `universe.crash-dump:read`): place version, engine version, uptime, time, no server.
           Our key answers 403 "Scope not authorized." Reading the same page again found a
           second way that needs no new scope: the game servers list `rivet errors` already
           reads gives each server a `status`, and `crashed` and `out_of_memory` are two of its
           ten values. So the servers are the crashes, read on every key, and a dump is added to
           the server it ends nearest, within five minutes, since a dump names no server; a dump
           no listed server takes is a crash of its own. Crashes come before the errors, newest
           first: a crash ends every player's game, an error one thread.
           Each other end Roblox names (`shut_down`, `restarted`, `roblox_restarted`,
           `developer_restarted`, `moderated`) was asked for and is no crash. Any answer of the
           dumps but 200 is one line at the end and the report goes on, since the endpoint is
           Experimental and the scope new. The dump's own contents (`GET …/{dump_id}`, "the full
           JSON crash dump") are not read: no dump of ours exists to see their shape.
           Checked on real Roblox, place 126266032320624, 2026-12-22: version 37's three servers
           (`restarted`) and version 7's (`shut_down`) are no crashes, version 7's two errors as
           before, and the 403 is the one line. No server of ours has crashed, so a crash is
           shown only by `compiler/tests/cloud.rs`, from fields as Roblox wrote them.
  undo:    easy: `crashes` and `crash_dumps` in compiler/src/publish.rs, and their call in `errors`
