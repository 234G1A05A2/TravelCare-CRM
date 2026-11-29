public interface TravelCareRecoveryPolicy {
    Decimal calculateRecoveryAmount(Decimal baseAmount);
    String getPolicyName();
}