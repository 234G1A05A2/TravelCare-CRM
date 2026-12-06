public with sharing class TravelCareDisruptionEventPublisher {

    public static void publishDisruption(Id disruptionId) {

        Disruption__c disruption = [
            SELECT Id, Disruption_Type__c,
                   Booking__r.Booking_Reference__c
            FROM Disruption__c
            WHERE Id = :disruptionId
            LIMIT 1
        ];

        TravelCare_Disruption_Event__e eventRecord =
            new TravelCare_Disruption_Event__e(
                Disruption_Record_ID__c =
                    String.valueOf(disruption.Id),

                Booking_Reference__c =
                    disruption.Booking__r.Booking_Reference__c,

                Disruption_Type__c =
                    disruption.Disruption_Type__c,

                Event_Message__c =
                    'New disruption reported: ' +
                    disruption.Disruption_Type__c
            );

        Database.SaveResult result =
            EventBus.publish(eventRecord);

        if (!result.isSuccess()) {
            throw new AuraHandledException(
                'Unable to publish TravelCare disruption event.'
            );
        }
    }
}