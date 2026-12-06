@RestResource(urlMapping='/travelcare/disruptions/*')
global with sharing class TravelCareDisruptionRestAPI {

    @HttpPost
    global static void createDisruption() {

        RestResponse response = RestContext.response;

        try {
            Map<String, Object> requestData =
                (Map<String, Object>) JSON.deserializeUntyped(
                    RestContext.request.requestBody.toString()
                );

            String bookingReference =
                (String) requestData.get('bookingReference');

            String disruptionType =
                (String) requestData.get('disruptionType');

            String description =
                (String) requestData.get('description');

            String baggageTag =
                (String) requestData.get('baggageTag');

            if (String.isBlank(bookingReference) ||
                String.isBlank(disruptionType) ||
                String.isBlank(description)) {

                response.statusCode = 400;
                response.responseBody = Blob.valueOf(
                    '{"error":"Booking reference, disruption type and description are required."}'
                );
                return;
            }

            if (disruptionType == 'Lost Baggage' &&
                String.isBlank(baggageTag)) {

                response.statusCode = 400;
                response.responseBody = Blob.valueOf(
                    '{"error":"Baggage tag is required for Lost Baggage."}'
                );
                return;
            }

            List<Booking__c> bookings = [
                SELECT Id
                FROM Booking__c
                WHERE Booking_Reference__c = :bookingReference
                LIMIT 1
            ];

            if (bookings.isEmpty()) {
                response.statusCode = 404;
                response.responseBody = Blob.valueOf(
                    '{"error":"Booking not found."}'
                );
                return;
            }

            String recordTypeName =
                disruptionType == 'Lost Baggage'
                ? 'Baggage_Disruption'
                : 'Flight_Disruption';

            Id recordTypeId =
                Schema.SObjectType.Disruption__c
                    .getRecordTypeInfosByDeveloperName()
                    .get(recordTypeName)
                    .getRecordTypeId();

            Disruption__c disruption = new Disruption__c(
                RecordTypeId = recordTypeId,
                Booking__c = bookings[0].Id,
                Disruption_Type__c = disruptionType,
                Description__c = description,
                Baggage_Tag_Number__c = baggageTag,
                Disruption_Date__c = System.now(),
                Disruption_Status__c = 'Reported',
                Severity__c = 'Medium'
            );

            insert disruption;

// Publish Platform Event
TravelCareDisruptionEventPublisher.publishDisruption(
    disruption.Id
);

response.statusCode = 201;

            response.statusCode = 201;
            response.responseBody = Blob.valueOf(
                JSON.serialize(new Map<String, Object>{
                    'message' => 'Disruption created successfully.',
                    'disruptionId' => disruption.Id
                })
            );

        } catch (Exception e) {
            response.statusCode = 500;
            response.responseBody = Blob.valueOf(
                JSON.serialize(new Map<String, String>{
                    'error' => e.getMessage()
                })
            );
        }
    }
}