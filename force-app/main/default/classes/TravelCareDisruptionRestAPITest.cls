@isTest
private class TravelCareDisruptionRestAPITest {

    @testSetup
    static void createTestData() {

        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'REST-TEST-001',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 10000
        );

        insert booking;
    }

    private static void prepareRequest(String body) {

        RestRequest request = new RestRequest();
        request.requestUri =
            '/services/apexrest/travelcare/disruptions/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(body);

        RestContext.request = request;
        RestContext.response = new RestResponse();
    }

    @isTest
    static void testSuccessfulCreation() {

        prepareRequest(
            '{"bookingReference":"REST-TEST-001",' +
            '"disruptionType":"Lost Baggage",' +
            '"description":"Baggage not received",' +
            '"baggageTag":"REST-BAG-001"}'
        );

        Test.startTest();
        TravelCareDisruptionRestAPI.createDisruption();
        Test.stopTest();

        System.assertEquals(201, RestContext.response.statusCode);

        List<Disruption__c> records = [
            SELECT Id, Disruption_Type__c,
                   Disruption_Status__c, Baggage_Tag_Number__c
            FROM Disruption__c
            WHERE Booking__r.Booking_Reference__c =
                'REST-TEST-001'
        ];

        System.assertEquals(1, records.size());
        System.assertEquals('Lost Baggage',
            records[0].Disruption_Type__c);
        System.assertEquals('Reported',
            records[0].Disruption_Status__c);
    }

    @isTest
    static void testInvalidBooking() {

        prepareRequest(
            '{"bookingReference":"INVALID-001",' +
            '"disruptionType":"Flight Delay",' +
            '"description":"Flight delayed"}'
        );

        Test.startTest();
        TravelCareDisruptionRestAPI.createDisruption();
        Test.stopTest();

        System.assertEquals(404, RestContext.response.statusCode);
    }

    @isTest
    static void testMissingBaggageTag() {

        prepareRequest(
            '{"bookingReference":"REST-TEST-001",' +
            '"disruptionType":"Lost Baggage",' +
            '"description":"Baggage missing"}'
        );

        Test.startTest();
        TravelCareDisruptionRestAPI.createDisruption();
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
    }
}