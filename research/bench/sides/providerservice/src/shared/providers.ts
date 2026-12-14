import { ProviderService, ProviderServiceType } from "@rbxts/providerservice";

export const providers = new ProviderService();

providers.createProvider("CoinsService", ProviderServiceType.Server);
providers.createProvider("ShopController", ProviderServiceType.Client);
