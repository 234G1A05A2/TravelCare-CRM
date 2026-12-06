public class TravelCareLostBaggagePolicy
    extends TravelCareBaseRecoveryPolicy {

    public TravelCareLostBaggagePolicy(
        TravelCare_Recovery_Policy__mdt policy
    ) {
        super(policy);
    }

    public Decimal calculateRecoveryAmount(Decimal baseAmount) {

        if (baseAmount == null || baseAmount <= 0) {
            return 0;
        }

        Decimal amount =
            policy.Fixed_Recovery_Amount__c == null
            ? 0
            : policy.Fixed_Recovery_Amount__c;

        return applyMaximumLimit(amount);
    }

    public String getPolicyName() {
        return 'Lost Baggage Recovery';
    }
}