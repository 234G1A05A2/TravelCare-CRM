@isTest
public class TravelCareDashboardControllerTest {

    @isTest
    static void testDashboardCounts() {

        // 1. Create Booking
        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'TEST-TC-001',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 1000
        );
        insert booking;

        // 2. Get Record Types
        Map<String, Schema.RecordTypeInfo> recordTypes =
            Schema.SObjectType.Disruption__c
                .getRecordTypeInfosByDeveloperName();

        Id flightRecordTypeId =
            recordTypes.get('Flight_Disruption').getRecordTypeId();

        Id baggageRecordTypeId =
            recordTypes.get('Baggage_Disruption').getRecordTypeId();

        // 3. Create Disruptions
        List<Disruption__c> disruptions =
            new List<Disruption__c>();

        disruptions.add(new Disruption__c(
            RecordTypeId = flightRecordTypeId,
            Booking__c = booking.Id,
            Disruption_Type__c = 'Missed Connection',
            Disruption_Date__c = System.now(),
            Disruption_Status__c = 'Reported',
            Severity__c = 'High'
        ));

        disruptions.add(new Disruption__c(
            RecordTypeId = baggageRecordTypeId,
            Booking__c = booking.Id,
            Disruption_Type__c = 'Lost Baggage',
            Baggage_Tag_Number__c = 'DASH-BAG-001',
            Disruption_Date__c = System.now(),
            Disruption_Status__c = 'Under Investigation',
            Severity__c = 'Critical'
        ));

        insert disruptions;

        // 4. Test Dashboard Counts
        Test.startTest();

        Integer total =
            TravelCareDashboardController.getTotalDisruptions();

        Integer open =
            TravelCareDashboardController.getOpenDisruptions();

        Test.stopTest();

        System.assertEquals(2, total);
        System.assertEquals(2, open);

        // 5. Resolve First Disruption
        Disruption__c resolvedDisruption = new Disruption__c(
            Id = disruptions[0].Id,
            Disruption_Status__c = 'Resolved',
            Resolution_Notes__c = 'Passenger successfully assisted.',
            Resolution_Date__c = Date.today()
        );

        update resolvedDisruption;

        // 6. Verify Updated Dashboard Count
        Integer updatedOpen =
            TravelCareDashboardController.getOpenDisruptions();

        System.assertEquals(1, updatedOpen);
    }
}