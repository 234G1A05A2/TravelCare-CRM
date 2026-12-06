public with sharing class TravelCareDisruptionScheduler
    implements Schedulable {

    public void execute(SchedulableContext context) {

        Database.executeBatch(
            new TravelCareDisruptionBatch(),
            200
        );

        System.debug(
            'TravelCare Disruption Batch scheduled successfully.'
        );
    }
}