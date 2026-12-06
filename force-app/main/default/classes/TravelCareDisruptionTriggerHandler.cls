public with sharing class TravelCareDisruptionTriggerHandler {

    private static Boolean isRunning = false;

    public static void afterInsert(
        List<Disruption__c> newDisruptions
    ) {
        if (isRunning || newDisruptions == null ||
            newDisruptions.isEmpty()) {
            return;
        }

        isRunning = true;

        try {
            TravelCareCaseService.createCases(newDisruptions);
        } finally {
            isRunning = false;
        }
    }
}