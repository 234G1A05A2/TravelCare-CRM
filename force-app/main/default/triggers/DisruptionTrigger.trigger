trigger DisruptionTrigger on Disruption__c (after insert) {
    if (Trigger.isAfter && Trigger.isInsert) {
        TravelCare_Trigger_Control__mdt control =
            TravelCare_Trigger_Control__mdt.getInstance(
                'Disruption_Case_Automation'
            );

        if (control != null && control.Active__c) {
            TravelCareDisruptionTriggerHandler.afterInsert(Trigger.new);
        }
    }
}