@isTest
private class TravelCareLWCControllerTest {

    @isTest
    static void testGetRecentDisruptions() {

        Contact passenger =
            TravelCareTestDataFactory.createPassenger();

        Booking__c booking =
            TravelCareTestDataFactory.createBooking(passenger.Id);

        Disruption__c disruption =
            TravelCareTestDataFactory.createDisruption(booking.Id);

        Test.startTest();

        List<Disruption__c> results =
            TravelCareLWCController.getRecentDisruptions();

        Test.stopTest();

        System.assert(
            results.size() > 0,
            'Recent disruptions should be returned.'
        );

        System.assertEquals(
            disruption.Id,
            results[0].Id
        );
    }
}