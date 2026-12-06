public with sharing class TravelCareCaseService {

    public static void createCases(List<Disruption__c> disruptions) {

        // Step 1: Collect Disruption IDs
        Set<Id> disruptionIds = new Set<Id>();

        for (Disruption__c d : disruptions) {
            if (d.Id != null) {
                disruptionIds.add(d.Id);
            }
        }

        if (disruptionIds.isEmpty()) {
            return;
        }

        // Step 2: Find existing Cases
        Set<Id> existingDisruptionIds = new Set<Id>();

        for (Case c : [
            SELECT Id, Disruption__c
            FROM Case
            WHERE Disruption__c IN :disruptionIds
        ]) {
            existingDisruptionIds.add(c.Disruption__c);
        }

        // Step 3: Retrieve Disruption and Passenger details
        Map<Id, Disruption__c> disruptionMap =
            new Map<Id, Disruption__c>([
                SELECT Id,
                       Booking__c,
                       Booking__r.Passenger__c,
                       Disruption_Type__c,
                       Severity__c,
                       Description__c
                FROM Disruption__c
                WHERE Id IN :disruptionIds
            ]);

        // Step 4: Find the TravelCare Support Queue
        Id supportQueueId;

        List<Group> supportQueues = [
            SELECT Id
            FROM Group
            WHERE Type = 'Queue'
            AND DeveloperName = 'TravelCare_Support_Team'
            LIMIT 1
        ];

        if (!supportQueues.isEmpty()) {
            supportQueueId = supportQueues[0].Id;
        }

        // Step 5: Prepare new Cases
        List<Case> casesToInsert = new List<Case>();

        for (Disruption__c d : disruptionMap.values()) {

            // Prevent duplicate Cases
            if (existingDisruptionIds.contains(d.Id)) {
                continue;
            }

            String casePriority = 'Normal';

            // Determine Case priority
            if (d.Severity__c == 'Critical' ||
                d.Severity__c == 'High') {

                casePriority = 'High';

            } else if (d.Severity__c == 'Low') {

                casePriority = 'Low';
            }

            Case newCase = new Case();

            newCase.Subject =
                d.Disruption_Type__c +
                ' - Passenger Assistance';

            newCase.Status = 'New';
            newCase.Origin = 'Web';
            newCase.Priority = casePriority;
            newCase.Description = d.Description__c;

            // Link Case to Disruption
            newCase.Disruption__c = d.Id;

            // Link Case to Passenger
            newCase.ContactId =
                d.Booking__r.Passenger__c;

            // Assign High priority Cases to Support Queue
            if (casePriority == 'High' &&
                supportQueueId != null) {

                newCase.OwnerId = supportQueueId;
            }

            casesToInsert.add(newCase);

            // Prevent duplicates within this execution
            existingDisruptionIds.add(d.Id);
        }

        // Step 6: Insert Cases
        // Step 6: Insert Cases
if (!casesToInsert.isEmpty()) {
    try {
        insert casesToInsert;
    } catch (DmlException e) {
        System.debug(
            LoggingLevel.ERROR,
            'TravelCare Case Creation Failed: ' + e.getMessage()
        );
        throw e;
    }
}
    }
}