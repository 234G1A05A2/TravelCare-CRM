@isTest
private class TravelCareCaseServiceTest {

    @isTest
    static void testCaseCreationWithPassenger() {

        // Create passenger
        Contact passenger = new Contact(
            FirstName = 'Rahul',
            LastName = 'Sharma',
            Email = 'rahul.test@example.com'
        );
        insert passenger;

        // Create booking linked to passenger
        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'TC-TEST-003',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 1000,
            Passenger__c = passenger.Id
        );
        insert booking;

        // Create disruption
        Disruption__c disruption = new Disruption__c(
            Booking__c = booking.Id,
            Disruption_Type__c = 'Missed Connection',
            Disruption_Date__c = System.now(),
            Disruption_Status__c = 'Reported',
            Severity__c = 'Critical',
            Description__c = 'Missed connecting flight'
        );

        Test.startTest();

        insert disruption;

        // Try creating the same Case again
        TravelCareCaseService.createCases(
            new List<Disruption__c>{ disruption }
        );

        Test.stopTest();

        // Verify Case creation and passenger association
        List<Case> createdCases = [
            SELECT Id, ContactId, Priority, Disruption__c
            FROM Case
            WHERE Disruption__c = :disruption.Id
        ];

        System.assertEquals(
            1,
            createdCases.size(),
            'Only one Case should be created'
        );

        System.assertEquals(
            passenger.Id,
            createdCases[0].ContactId,
            'Case should be linked to the correct passenger'
        );

        System.assertEquals(
            'High',
            createdCases[0].Priority
        );
    }
}