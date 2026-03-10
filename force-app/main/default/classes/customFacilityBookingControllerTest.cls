@isTest
private class customFacilityBookingControllerTest {
    
    @testSetup
    static void setupData() {

		Account acc = new Account(Name='test');
		insert acc;

        // Create Facility
        hed__Facility__c facility = new hed__Facility__c(
            Name = 'Test Facility',
            hed__Capacity__c = 100,
			hed__Account__c = acc.Id
        );
        insert facility;

        // Create Course
        hed__Course__c course = new hed__Course__c(Name = 'Test Course',hed__Account__c=acc.Id);
        insert course;

        // Create Term
        hed__Term__c term = new hed__Term__c(Name = 'Spring Term',hed__Account__c=acc.Id);
        insert term;

        // Create Course Offering with Section ID
        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            Name = 'Course Offering 1',
            hed__Course__c = course.Id,
            hed__Term__c = term.Id,
            hed__Section_ID__c = 'SEC123'
        );
        insert offering;

        // Create Contact
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Student');
        insert contact;

        // Create Course Connection
        hed__Course_Enrollment__c courseConnection = new hed__Course_Enrollment__c(
            hed__Contact__c = contact.Id,
            hed__Course_Offering__c = offering.Id,
            rio_ed__Requirement_Met__c = true
        );
        insert courseConnection;

        // Create Exam
        Exam__c exam = new Exam__c(
            Start_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            Exam_Date__c = Date.today(),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Mode_of_Exam__c = 'Online'
        );
        insert exam;

        // Create Exam Connection
        Exam_Connections__c examConn = new Exam_Connections__c(
            Exam_Name__c = exam.Id,
            Course_Connection_ID__c = courseConnection.Id,
            Eligibility_Status__c = 'Eligible',
			Student_Name__c = contact.Id
        );
        insert examConn;

        // Create another Exam Connection (ineligible)
        Exam_Connections__c examConn2 = new Exam_Connections__c(
            Exam_Name__c = exam.Id,
            Course_Connection_ID__c = courseConnection.Id,
            Eligibility__c = 'Eligible',
            Student_Name__c = contact.Id
        );
        insert examConn2;

        // Create Facility Booking
        Facility_Booking__c booking = new Facility_Booking__c(
            FacilityID__c = facility.Id,
            Number_Of_Student_To_Be_Booked__c = 30,
            Inter_Candidate_Spacing__c = 2.0,
            Start_Date_and_Time__c = DateTime.now().addMinutes(-30),
            End_Date_and_Time__c = DateTime.now().addHours(2)
        );
        insert booking;
    }

    @isTest
    static void testGetExamDetail() {
        Exam__c exam = [SELECT Id FROM Exam__c LIMIT 1];
        customFacilityBookingController.ExamDetail detail = customFacilityBookingController.getExamDetail(exam.Id);
    }

    @isTest
    static void testGetFacilityAvailableSeats() {
        hed__Facility__c facility = [SELECT Id FROM hed__Facility__c LIMIT 1];
        Facility_Booking__c booking = [SELECT Start_Date_and_Time__c, End_Date_and_Time__c FROM Facility_Booking__c LIMIT 1];
        Double seats = customFacilityBookingController.getFacilityAvailableSeats(booking.Start_Date_and_Time__c, booking.End_Date_and_Time__c, facility.Id);
    }

    @isTest
    static void testGetSectionalPendingExaminee() {
        Exam__c exam = [SELECT Id FROM Exam__c LIMIT 1];
        customFacilityBookingController.getSectionalPendingExamiee(exam.Id, 'SEC123');
    }
}