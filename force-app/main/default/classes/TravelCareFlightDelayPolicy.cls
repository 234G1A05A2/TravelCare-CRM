public class TravelCareFlightDelayPolicy
    extends TravelCareBaseRecoveryPolicy {

    public override Decimal calculateRecoveryAmount(
        Decimal baseAmount
    ) {
        Decimal amount = baseAmount == null
            ? 0
            : baseAmount * 0.20;

        return applyMaximumLimit(amount);
    }

    public override String getPolicyName() {
        return 'Flight Delay Recovery';
    }
}