@isTest
private class TravelCareTestDataFactoryTest {

    @isTest
    static void testCreateTravelCareRecords() {

        Contact passenger =
            TravelCareTestDataFactory.createPassenger();

        Booking__c booking =
            TravelCareTestDataFactory.createBooking(passenger.Id);

        Flight_Segment__c segment =
            TravelCareTestDataFactory.createFlightSegment(booking.Id);

        Disruption__c disruption =
            TravelCareTestDataFactory.createDisruption(booking.Id);

        System.assertNotEquals(null, passenger.Id);
        System.assertNotEquals(null, booking.Id);
        System.assertNotEquals(null, segment.Id);
        System.assertNotEquals(null, disruption.Id);

        System.assertEquals(
            booking.Id,
            segment.Booking__c
        );

        System.assertEquals(
            booking.Id,
            disruption.Booking__c
        );
    }
}