@isTest
private class TravelCareDisruptionBatchTest {

    @testSetup
    static void createTestData() {

        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'BATCH-TEST-001',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 10000
        );
        insert booking;

        Map<String, Schema.RecordTypeInfo> recordTypes =
            Schema.SObjectType.Disruption__c
                .getRecordTypeInfosByDeveloperName();

        Id baggageRecordTypeId =
            recordTypes.get('Baggage_Disruption').getRecordTypeId();

        List<Disruption__c> disruptions =
            new List<Disruption__c>();

        for (Integer i = 0; i < 5; i++) {
            disruptions.add(new Disruption__c(
                RecordTypeId = baggageRecordTypeId,
                Booking__c = booking.Id,
                Disruption_Type__c = 'Lost Baggage',
                Baggage_Tag_Number__c = 'BATCH-BAG-' + i,
                Disruption_Status__c = 'Reported',
                Disruption_Date__c = System.now(),
                Description__c = 'Batch Apex test ' + i
            ));
        }

        insert disruptions;
    }

    @isTest
    static void testBatchExecution() {

        Test.startTest();

        Id jobId = Database.executeBatch(
            new TravelCareDisruptionBatch(),
            200
        );

        Test.stopTest();

        AsyncApexJob job = [
            SELECT Id, Status, NumberOfErrors,
                   JobItemsProcessed, TotalJobItems
            FROM AsyncApexJob
            WHERE Id = :jobId
        ];

        System.assertEquals('Completed', job.Status);
        System.assertEquals(0, job.NumberOfErrors);

        List<Disruption__c> results = [
            SELECT Id, Disruption_Status__c
            FROM Disruption__c
            WHERE Booking__r.Booking_Reference__c =
                'BATCH-TEST-001'
        ];

        System.assertEquals(5, results.size());

        for (Disruption__c d : results) {
            System.assertEquals(
                'Under Investigation',
                d.Disruption_Status__c
            );
        }
    }
}