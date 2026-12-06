public abstract class TravelCareBaseRecoveryPolicy
    implements TravelCareRecoveryPolicy {

    protected TravelCare_Recovery_Policy__mdt policy;

    public TravelCareBaseRecoveryPolicy(
        TravelCare_Recovery_Policy__mdt policy
    ) {
        this.policy = policy;
    }

    protected Decimal applyMaximumLimit(Decimal amount) {

        if (amount == null || amount <= 0) {
            return 0;
        }

        if (
            policy.Maximum_Recovery_Amount__c != null &&
            amount > policy.Maximum_Recovery_Amount__c
        ) {
            return policy.Maximum_Recovery_Amount__c;
        }

        return amount;
    }
}