import { Service } from "@flamework/core";

@Service()
export class SaleService {
	factor = 1;

	start(factor: number) {
		this.factor = factor;
	}
}
