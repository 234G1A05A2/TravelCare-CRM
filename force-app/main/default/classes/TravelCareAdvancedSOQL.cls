public with sharing class TravelCareAdvancedSOQL {

    // 1. Parent-to-child relationship query
    public static List<Booking__c> getBookingsWithDisruptions() {

        return [
            SELECT Id, Name, Booking_Reference__c,
                (SELECT Id, Name, Disruption_Type__c,
                        Severity__c, Disruption_Status__c
                 FROM Disruptions__r)
            FROM Booking__c
        ];
    }

    // 2. Aggregate query
    public static List<AggregateResult> getDisruptionCounts() {

        return [
            SELECT Disruption_Type__c, COUNT(Id) totalCount
            FROM Disruption__c
            GROUP BY Disruption_Type__c
        ];
    }

    // 3. Bind variable
    public static List<Disruption__c> getDisruptionsByStatus(
        String selectedStatus
    ) {

        return [
            SELECT Id, Name, Disruption_Type__c,
                   Severity__c, Disruption_Status__c
            FROM Disruption__c
            WHERE Disruption_Status__c = :selectedStatus
        ];
    }
}