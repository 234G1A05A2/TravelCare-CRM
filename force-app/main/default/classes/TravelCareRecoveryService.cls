public class TravelCareRecoveryService {

    public class UnsupportedDisruptionTypeException
        extends Exception {}

    public static Decimal calculate(
        String disruptionType,
        Decimal baseAmount
    ) {
        TravelCareRecoveryPolicy policy;

        if (disruptionType == 'Flight Delay') {
            policy = new TravelCareFlightDelayPolicy();
        }
        else if (disruptionType == 'Lost Baggage') {
            policy = new TravelCareLostBaggagePolicy();
        }
        else {
            throw new UnsupportedDisruptionTypeException(
                'No recovery policy available for: ' +
                disruptionType
            );
        }

        return policy.calculateRecoveryAmount(baseAmount);
    }
}