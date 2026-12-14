import { Logger, OutputStream } from "@rbxts/ez-log";

const logger: Logger = new Logger(OutputStream.RobloxConsole);

export function price(item: string): number {
	if (item === "sword") {
		return 9;
	}
	logger.warn(`no price for ${item}`);
}
