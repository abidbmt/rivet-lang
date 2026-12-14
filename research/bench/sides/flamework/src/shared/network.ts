import { Networking } from "@flamework/networking";

interface ClientToServerEvents {
	buy(item: string): void;
}

interface ServerToClientEvents {}

export const GlobalEvents = Networking.createEvent<ClientToServerEvents, ServerToClientEvents>();
