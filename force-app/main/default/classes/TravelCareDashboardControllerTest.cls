@isTest
public class TravelCareDashboardControllerTest {

    @isTest
    static void testDashboardCounts() {

        // Create a sample booking
        Booking__c booking = new Booking__c(
            Booking_Reference__c = 'TEST-TC-001',
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 1000
        );

        insert booking;

        // Create two disruptions
        List<Disruption__c> disruptions =
            new List<Disruption__c>();

        disruptions.add(new Disruption__c(
            Booking__c = booking.Id,
            Disruption_Type__c = 'Missed Connection',
            Disruption_Date__c = System.now(),
            Disruption_Status__c = 'Reported',
            Severity__c = 'Critical'
        ));

        disruptions.add(new Disruption__c(
            Booking__c = booking.Id,
            Disruption_Type__c = 'Lost Baggage',
            Disruption_Date__c = System.now(),
            Disruption_Status__c = 'Under Investigation',
            Severity__c = 'High'
        ));

        insert disruptions;

        Test.startTest();

        Integer total =
            TravelCareDashboardController.getTotalDisruptions();

        Integer open =
            TravelCareDashboardController.getOpenDisruptions();

        Test.stopTest();

        System.assertEquals(2, total);
        System.assertEquals(2, open);

        // Resolve one disruption
        Disruption__c resolvedDisruption = new Disruption__c(
    Id = disruptions[0].Id,
    Disruption_Status__c = 'Resolved'
);

update resolvedDisruption;
        Integer updatedOpen =
            TravelCareDashboardController.getOpenDisruptions();

        System.assertEquals(1, updatedOpen);
    }
}