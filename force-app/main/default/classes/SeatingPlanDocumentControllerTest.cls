@isTest
private class SeatingPlanDocumentControllerTest {

    @testSetup
    static void setupTestData() {
        // Account and Program Plan
        Account acc = new Account(Name = 'Test Account');
        insert acc;

		Contact con = new Contact(FirstName = 'Prof', LastName = 'Faculty');
        insert con;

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

        // Program Enrollment
        hed__Program_Enrollment__c enrollment = new hed__Program_Enrollment__c(
            hed__Account__c = acc.Id,
            hed__Program_Plan__c = programPlan.Id
        );
        insert enrollment;

        // Course Connection
        hed__Course_Enrollment__c connection = new hed__Course_Enrollment__c(
            hed__Program_Enrollment__c = enrollment.Id,
            hed__Contact__c = null
        );
        insert connection;

        // Exam Connection
        Exam_Connections__c examConn = new Exam_Connections__c(
            Facility_Booking__c = booking.Id,
            Course_Connection_ID__c = connection.Id,
			Student_Name__c = con.Id
        );
        insert examConn;
    }

    @isTest
    static void testGenerateSeatingPlan() {
        Exam__c exam = [SELECT Id FROM Exam__c LIMIT 1];

        Test.startTest();
        SeatingPlanDocumentController.generateSeatingPlan(exam.Id);
        Test.stopTest();
    }
}