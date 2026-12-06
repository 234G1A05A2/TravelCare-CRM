public with sharing class TravelCareLWCController {

    @AuraEnabled(cacheable=true)
    public static List<Disruption__c> getRecentDisruptions() {

        List<Disruption__c> disruptions = [
            SELECT Id,
                   Name,
                   Disruption_Type__c,
                   Disruption_Status__c,
                   Severity__c,
                   Disruption_Date__c
            FROM Disruption__c
            ORDER BY CreatedDate DESC
            LIMIT 10
        ];

        return disruptions;
    }
}