public class TravelCareRecoveryService {

    public class UnsupportedDisruptionTypeException
        extends Exception {}

    public static Decimal calculate(
        String disruptionType,
        Decimal baseAmount
    ) {

        if (String.isBlank(disruptionType)) {
            throw new UnsupportedDisruptionTypeException(
                'Disruption type is required.'
            );
        }

        TravelCare_Recovery_Policy__mdt selectedPolicy;

        for (
            TravelCare_Recovery_Policy__mdt item :
            TravelCare_Recovery_Policy__mdt.getAll().values()
        ) {
            if (
                item.Disruption_Type__c == disruptionType &&
                item.Active__c == true
            ) {
                selectedPolicy = item;
                break;
            }
        }

        if (selectedPolicy == null) {
            throw new UnsupportedDisruptionTypeException(
                'No active recovery policy available for: ' +
                disruptionType
            );
        }

        TravelCareRecoveryPolicy policy;

        if (disruptionType == 'Flight Delay') {

            policy = new TravelCareFlightDelayPolicy(
                selectedPolicy
            );

        } else if (disruptionType == 'Lost Baggage') {

            policy = new TravelCareLostBaggagePolicy(
                selectedPolicy
            );

        } else {

            throw new UnsupportedDisruptionTypeException(
                'Unsupported disruption type: ' + disruptionType
            );
        }

        return policy.calculateRecoveryAmount(baseAmount);
    }
}