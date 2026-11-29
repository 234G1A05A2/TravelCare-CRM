public with sharing class TravelCareDashboardController {

    public static Integer getTotalDisruptions() {
        return [SELECT COUNT() FROM Disruption__c];
    }

    public static Integer getOpenDisruptions() {
        return [
            SELECT COUNT()
            FROM Disruption__c
            WHERE Disruption_Status__c != 'Resolved'
            AND Disruption_Status__c != 'Closed'
        ];
    }
}