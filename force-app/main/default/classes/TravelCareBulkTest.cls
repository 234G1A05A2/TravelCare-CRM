@isTest
private class TravelCareBulkTest {

    @isTest
    static void test200DisruptionsCreate200Cases() {

        // Create one Booking
        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'TC-BULK-200',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 10000
        );

        insert booking;

        // Prepare 200 Disruption records
        List<Disruption__c> disruptions =
            new List<Disruption__c>();

        for (Integer i = 1; i <= 200; i++) {

            Disruption__c d = new Disruption__c(
                Booking__c = booking.Id,
                Disruption_Type__c = 'Flight Delay',
                Disruption_Date__c = System.now(),
                Description__c = 'Bulk test disruption ' + i,
                Disruption_Status__c = 'Reported',
                Severity__c = 'Medium'
            );

            disruptions.add(d);
        }

        Test.startTest();

        // Insert all 200 records in one DML operation
        insert disruptions;

        Test.stopTest();

        // Verify all Disruptions were inserted
        Integer disruptionCount = [
            SELECT COUNT()
            FROM Disruption__c
            WHERE Booking__c = :booking.Id
        ];

        // Verify the trigger created 200 Cases
        Integer caseCount = [
            SELECT COUNT()
            FROM Case
            WHERE Disruption__c IN :disruptions
        ];

        System.assertEquals(
            200,
            disruptionCount,
            'All 200 Disruptions should be inserted.'
        );

        System.assertEquals(
            200,
            caseCount,
            'The trigger should create 200 Cases.'
        );
    }
}