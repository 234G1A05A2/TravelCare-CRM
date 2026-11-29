@isTest
private class TravelCareRecoveryServiceTest {

    @isTest
    static void testFlightDelayPolicy() {
        Decimal result = TravelCareRecoveryService.calculate(
            'Flight Delay', 10000
        );
        System.assertEquals(2000, result);
    }

    @isTest
    static void testLostBaggagePolicy() {
        Decimal result = TravelCareRecoveryService.calculate(
            'Lost Baggage', 10000
        );
        System.assertEquals(1500, result);
    }

    @isTest
    static void testMaximumRecoveryLimit() {
        Decimal result = TravelCareRecoveryService.calculate(
            'Flight Delay', 50000
        );
        System.assertEquals(5000, result);
    }

    @isTest
    static void testNegativeAmount() {
        Decimal result = TravelCareRecoveryService.calculate(
            'Flight Delay', -1000
        );
        System.assertEquals(0, result);
    }

    @isTest
    static void testUnsupportedDisruptionType() {
        Boolean exceptionThrown = false;

        try {
            TravelCareRecoveryService.calculate(
                'Flight Cancellation', 10000
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Expected an exception for an unsupported disruption type.'
        );
    }
}