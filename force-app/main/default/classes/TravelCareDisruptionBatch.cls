public with sharing class TravelCareDisruptionBatch
    implements Database.Batchable<SObject> {

    public Database.QueryLocator start(
        Database.BatchableContext context
    ) {
        return Database.getQueryLocator([
            SELECT Id, Disruption_Status__c, Severity__c
            FROM Disruption__c
            WHERE Disruption_Status__c = 'Reported'
            AND Severity__c = 'Critical'
        ]);
    }

    public void execute(
        Database.BatchableContext context,
        List<SObject> scope
    ) {
        List<Disruption__c> disruptions =
            new List<Disruption__c>();

        for (SObject record : scope) {
            Disruption__c disruption = (Disruption__c) record;
            disruption.Disruption_Status__c =
                'Under Investigation';

            disruptions.add(disruption);
        }

        if (!disruptions.isEmpty()) {
            update disruptions;
        }
    }

    public void finish(Database.BatchableContext context) {
        System.debug('TravelCare Disruption Batch Completed');
    }
}