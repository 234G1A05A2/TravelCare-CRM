@isTest
private class TravelCareSecurityTest {

    @isTest
    static void testRunAsUserContext() {

        Contact passenger =
            TravelCareTestDataFactory.createPassenger();

        Booking__c booking =
            TravelCareTestDataFactory.createBooking(passenger.Id);

        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Standard User'
            LIMIT 1
        ];

        User testUser = new User(
            FirstName = 'TravelCare',
            LastName = 'SecurityTester',
            Alias = 'tcsec',
            Email = 'tcsecurity@example.com',
            Username = 'tcsecurity' +
                DateTime.now().getTime() + '@example.com',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );

        insert testUser;

        System.runAs(testUser) {

            System.assertEquals(
                testUser.Id,
                UserInfo.getUserId(),
                'The test should execute as the selected user.'
            );

            System.assertNotEquals(
                null,
                booking.Id,
                'Booking should have been created.'
            );
        }
    }
}