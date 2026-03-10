@isTest
private class SeatingArrangementDownloadBatchTest {

    @testSetup
    static void setupTestData() {
        // Account and Program Plan
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'B.Tech');
        insert programPlan;

        // Course, Term, Course Offering
        hed__Course__c course = new hed__Course__c(Name = 'Course101', hed__Course_ID__c = 'C101', hed__Account__c = acc.Id);
        insert course;

        hed__Term__c term = new hed__Term__c(Name = 'Fall 2025', hed__Account__c = acc.Id);
        insert term;

        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            Name = 'CO-1',
            hed__Course__c = course.Id,
            hed__Term__c = term.Id
        );
        insert offering;

        // Course Evaluation Component
        Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
            Name = 'Component A',
            Course_Offering__c = offering.Id
        );
        insert component;

        // Exam
        Exam__c exam = new Exam__c(
            Exam_Format__c = 'Written',
            Course_Evaluation_Component__c = component.Id
        );
        insert exam;

        // Facility
        hed__Facility__c facility = new hed__Facility__c(Name = 'Room 101', hed__Account__c = acc.Id);
        insert facility;

        // Facility Booking
        Facility_Booking__c booking = new Facility_Booking__c(
            Exam__c = exam.Id,
            Section__c = 'A1',
            FacilityID__c = facility.Id,
			Number_Of_Student_To_Be_Booked__c = 0
        );
        insert booking;
    }

    @isTest
    static void testSeatingArrangementDownloadBatch() {
        Facility_Booking__c booking = [SELECT Id FROM Facility_Booking__c LIMIT 1];
        hed__Program_Plan__c programPlan = [SELECT Id FROM hed__Program_Plan__c LIMIT 1];

        Map<Id, Set<Id>> inputMap = new Map<Id, Set<Id>>();
        inputMap.put(booking.Id, new Set<Id>{programPlan.Id});

        Test.startTest();
        SeatingArrangementDownloadBatch batch = new SeatingArrangementDownloadBatch(inputMap);
        ID batchId = Database.executeBatch(batch, 1);
        Test.stopTest();
    }
}