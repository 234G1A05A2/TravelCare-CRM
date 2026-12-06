trigger TravelCareDisruptionEventTrigger
    on TravelCare_Disruption_Event__e (after insert) {

    List<Task> followUpTasks = new List<Task>();

    for (TravelCare_Disruption_Event__e eventRecord : Trigger.new) {

        if (String.isBlank(eventRecord.Disruption_Record_ID__c)) {
            continue;
        }

        Id disruptionId =
            Id.valueOf(eventRecord.Disruption_Record_ID__c);

        Task followUp = new Task(
            Subject = 'Review Passenger Disruption Event',
            Status = 'Not Started',
            Priority = 'Normal',
            WhatId = disruptionId,
            ActivityDate = Date.today()
        );

        followUpTasks.add(followUp);
    }

    if (!followUpTasks.isEmpty()) {
        insert followUpTasks;
    }
}