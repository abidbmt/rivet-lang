// atlas's Time (@rbxts/atlas 1.1.4, surfdev7, MIT): Time.timeZones.utc(), os.time() moved by the
// zone os.date("%z") gives. Imported from its file, not the index, which loads its remotes.
import { Time } from "@rbxts/atlas/out/Time";

export = () => ({
	now: () => Time.timeZones.utc(),
});
