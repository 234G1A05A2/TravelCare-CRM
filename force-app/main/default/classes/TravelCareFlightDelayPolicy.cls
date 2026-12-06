public class TravelCareFlightDelayPolicy
    extends TravelCareBaseRecoveryPolicy {

    public TravelCareFlightDelayPolicy(
        TravelCare_Recovery_Policy__mdt policy
    ) {
        super(policy);
    }

    public Decimal calculateRecoveryAmount(Decimal baseAmount) {

        if (baseAmount == null || baseAmount <= 0) {
            return 0;
        }

        Decimal percentage =
            policy.Recovery_Percentage__c == null
            ? 0
            : policy.Recovery_Percentage__c;

        Decimal amount = baseAmount * percentage / 100;

        return applyMaximumLimit(amount);
    }

    public String getPolicyName() {
        return 'Flight Delay Recovery';
    }
}