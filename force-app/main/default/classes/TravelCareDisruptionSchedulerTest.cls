@isTest
private class TravelCareDisruptionSchedulerTest {

    @isTest
    static void testScheduledExecution() {

        String cronExpression = '0 0 0 1 1 ? 2099';

        Test.startTest();

        String jobId = System.schedule(
            'TravelCare Scheduler Test',
            cronExpression,
            new TravelCareDisruptionScheduler()
        );

        Test.stopTest();

        System.assertNotEquals(
            null,
            jobId,
            'Scheduler should return a job ID.'
        );

        CronTrigger scheduledJob = [
            SELECT Id, CronExpression
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(
            cronExpression,
            scheduledJob.CronExpression
        );
    }
}