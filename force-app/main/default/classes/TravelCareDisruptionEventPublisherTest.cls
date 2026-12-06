@isTest
private class TravelCareDisruptionEventPublisherTest {

    @isTest
    static void testEventSubscriberCreatesTask() {

        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'EVENT-TEST-002',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 10000
        );
        insert booking;

        Id rtId = Schema.SObjectType.Disruption__c
            .getRecordTypeInfosByDeveloperName()
            .get('Baggage_Disruption')
            .getRecordTypeId();

        Disruption__c disruption = new Disruption__c(
            RecordTypeId = rtId,
            Booking__c = booking.Id,
            Disruption_Type__c = 'Lost Baggage',
            Baggage_Tag_Number__c = 'EVENT-BAG-002',
            Disruption_Status__c = 'Reported',
            Disruption_Date__c = System.now(),
            Description__c = 'Testing event subscriber'
        );
        insert disruption;

        TravelCare_Disruption_Event__e eventRecord =
            new TravelCare_Disruption_Event__e(
                Disruption_Record_ID__c = String.valueOf(disruption.Id),
                Booking_Reference__c = 'EVENT-TEST-002',
                Disruption_Type__c = 'Lost Baggage',
                Event_Message__c = 'Testing platform event'
            );

        Test.startTest();

        Database.SaveResult publishResult =
            EventBus.publish(eventRecord);

        System.assertEquals(
            true,
            publishResult.isSuccess(),
            'Platform Event should publish successfully.'
        );

        Test.stopTest();

        List<Task> tasks = [
            SELECT Id, Subject, Status, Priority, WhatId
            FROM Task
            WHERE WhatId = :disruption.Id
            AND Subject = 'Review Passenger Disruption Event'
        ];

        System.assertEquals(
            1,
            tasks.size(),
            'Subscriber should create one follow-up Task.'
        );

        System.assertEquals('Not Started', tasks[0].Status);
        System.assertEquals('Normal', tasks[0].Priority);
    }
}