@isTest
private class TravelCareAdvancedSOQLTest {

    @testSetup
    static void createTestData() {

        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'SOQL-TEST-001',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 10000
        );
        insert booking;

        Map<String, Schema.RecordTypeInfo> recordTypes =
            Schema.SObjectType.Disruption__c
                .getRecordTypeInfosByDeveloperName();

        Id flightRecordTypeId =
            recordTypes.get('Flight_Disruption').getRecordTypeId();

        Id baggageRecordTypeId =
            recordTypes.get('Baggage_Disruption').getRecordTypeId();

        List<Disruption__c> disruptions =
            new List<Disruption__c>();

        disruptions.add(new Disruption__c(
            RecordTypeId = flightRecordTypeId,
            Booking__c = booking.Id,
            Disruption_Type__c = 'Flight Delay',
            Disruption_Status__c = 'Reported',
            Severity__c = 'Medium',
            Disruption_Date__c = System.now(),
            Description__c = 'Test flight delay'
        ));

        disruptions.add(new Disruption__c(
            RecordTypeId = baggageRecordTypeId,
            Booking__c = booking.Id,
            Disruption_Type__c = 'Lost Baggage',
            Baggage_Tag_Number__c = 'TC-BAG-1001',
            Disruption_Status__c = 'Reported',
            Severity__c = 'Critical',
            Disruption_Date__c = System.now(),
            Description__c = 'Test lost baggage'
        ));

        insert disruptions;
    }

    @isTest
    static void testParentChildRelationshipQuery() {

        Test.startTest();

        List<Booking__c> bookings =
            TravelCareAdvancedSOQL.getBookingsWithDisruptions();

        Test.stopTest();

        System.assertEquals(1, bookings.size());
        System.assertEquals(2, bookings[0].Disruptions__r.size());
    }

    @isTest
    static void testAggregateQuery() {

        Test.startTest();

        List<AggregateResult> results =
            TravelCareAdvancedSOQL.getDisruptionCounts();

        Test.stopTest();

        System.assertEquals(2, results.size());
    }

    @isTest
    static void testBindVariableQuery() {

        Test.startTest();

        List<Disruption__c> results =
            TravelCareAdvancedSOQL.getDisruptionsByStatus('Reported');

        Test.stopTest();

        System.assertEquals(2, results.size());
    }
}