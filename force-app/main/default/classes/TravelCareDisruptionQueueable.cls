public with sharing class TravelCareDisruptionQueueable
    implements Queueable {

    public void execute(QueueableContext context) {

        List<Disruption__c> disruptions = [
            SELECT Id, Name, Disruption_Status__c,
                   Severity__c
            FROM Disruption__c
            WHERE Disruption_Status__c = 'Reported'
            LIMIT 100
        ];

        for (Disruption__c disruption : disruptions) {
            if (disruption.Severity__c == 'Critical') {
                disruption.Disruption_Status__c =
                    'Under Investigation';
            }
        }

        if (!disruptions.isEmpty()) {
            update disruptions;
        }
    }
}