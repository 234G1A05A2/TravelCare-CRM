public class TravelCareTestDataFactory {

    public static Contact createPassenger() {

        Account acc = new Account(
            Name = 'TravelCare Factory Account'
        );
        insert acc;

        Contact passenger = new Contact(
            FirstName = 'Test',
            LastName = 'Passenger',
            Email = 'factorypassenger@example.com',
            AccountId = acc.Id
        );
        insert passenger;

        return passenger;
    }

    public static Booking__c createBooking(Id passengerId) {

        String uniqueReference =
            'TC-' + String.valueOf(DateTime.now().getTime());

        Booking__c booking = new Booking__c(
            Booking_Reference__c = uniqueReference,
            Booking_Date__c = Date.today(),
            Travel_Status__c = 'Confirmed',
            Total_Amount__c = 5000,
            Passenger__c = passengerId
        );
        insert booking;

        return booking;
    }

    public static Flight_Segment__c createFlightSegment(Id bookingId) {

        Flight_Segment__c segment = new Flight_Segment__c(
            Booking__c = bookingId,
            Airline_Name__c = 'Air India',
            Flight_Number__c = 'AI501',
            Departure_Airport__c = 'HYD',
            Arrival_Airport__c = 'DEL',
            Flight_Status__c = 'Scheduled'
        );
        insert segment;

        return segment;
    }

    public static Disruption__c createDisruption(Id bookingId) {

        Disruption__c disruption = new Disruption__c(
            Booking__c = bookingId,
            Disruption_Type__c = 'Flight Delay',
            Disruption_Date__c = System.now(),
            Description__c = 'Test flight delay disruption',
            Disruption_Status__c = 'Reported',
            Severity__c = 'Medium'
        );
        insert disruption;

        return disruption;
    }
}