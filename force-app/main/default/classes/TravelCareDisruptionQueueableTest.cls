@isTest
private class TravelCareDisruptionQueueableTest {

    @testSetup
    static void createTestData() {

        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'QUEUE-TEST-001',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 10000
        );
        insert booking;

        Map<String, Schema.RecordTypeInfo> recordTypes =
            Schema.SObjectType.Disruption__c
                .getRecordTypeInfosByDeveloperName();

        List<Disruption__c> disruptions =
            new List<Disruption__c>{

                new Disruption__c(
                    RecordTypeId = recordTypes
                        .get('Baggage_Disruption').getRecordTypeId(),
                    Booking__c = booking.Id,
                    Disruption_Type__c = 'Lost Baggage',
                    Baggage_Tag_Number__c = 'TC-QUEUE-001',
                    Disruption_Status__c = 'Reported',
                    Disruption_Date__c = System.now(),
                    Description__c = 'Queueable critical test'
                ),

                new Disruption__c(
                    RecordTypeId = recordTypes
                        .get('Flight_Disruption').getRecordTypeId(),
                    Booking__c = booking.Id,
                    Disruption_Type__c = 'Flight Delay',
                    Disruption_Status__c = 'Reported',
                    Disruption_Date__c = System.now(),
                    Description__c = 'Queueable medium test'
                )
            };

        insert disruptions;
    }

    @isTest
    static void testQueueableExecution() {

        List<Disruption__c> testRecords = [
            SELECT Id, Disruption_Type__c,
                   Severity__c, Disruption_Status__c
            FROM Disruption__c
            WHERE Booking__r.Booking_Reference__c =
                'QUEUE-TEST-001'
        ];

        System.assertEquals(2, testRecords.size());

        Id criticalId;
        Id mediumId;

        for (Disruption__c d : testRecords) {
            if (d.Disruption_Type__c == 'Lost Baggage') {
                criticalId = d.Id;
            } else if (d.Disruption_Type__c == 'Flight Delay') {
                mediumId = d.Id;
            }
        }

        System.assertNotEquals(null, criticalId);
        System.assertNotEquals(null, mediumId);

        Test.startTest();

        Id jobId = System.enqueueJob(
            new TravelCareDisruptionQueueable()
        );

        Test.stopTest();

        Map<Id, Disruption__c> results = new Map<Id, Disruption__c>([
            SELECT Id, Severity__c, Disruption_Status__c
            FROM Disruption__c
            WHERE Id IN :new Set<Id>{criticalId, mediumId}
        ]);

        System.assertEquals(2, results.size());

        System.assertEquals(
            'Critical',
            results.get(criticalId).Severity__c
        );

        System.assertEquals(
            'Under Investigation',
            results.get(criticalId).Disruption_Status__c
        );

        System.assertEquals(
            'Reported',
            results.get(mediumId).Disruption_Status__c
        );
    }
}