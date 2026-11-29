public abstract class TravelCareBaseRecoveryPolicy
    implements TravelCareRecoveryPolicy {

    protected Decimal maximumRecoveryAmount = 5000;

    public abstract Decimal calculateRecoveryAmount(
        Decimal baseAmount
    );

    public abstract String getPolicyName();

    protected Decimal applyMaximumLimit(Decimal amount) {
        if (amount == null || amount < 0) {
            return 0;
        }

        return amount > maximumRecoveryAmount
            ? maximumRecoveryAmount
            : amount;
    }
}