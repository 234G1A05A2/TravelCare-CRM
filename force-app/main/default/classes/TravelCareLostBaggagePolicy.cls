public class TravelCareLostBaggagePolicy
    extends TravelCareBaseRecoveryPolicy {

    public override Decimal calculateRecoveryAmount(
        Decimal baseAmount
    ) {
        Decimal amount = 1500;

        return applyMaximumLimit(amount);
    }

    public override String getPolicyName() {
        return 'Lost Baggage Recovery';
    }
}