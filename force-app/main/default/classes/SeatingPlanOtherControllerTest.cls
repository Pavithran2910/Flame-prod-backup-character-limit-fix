@isTest
private class SeatingPlanOtherControllerTest {
    
    @testSetup
    static void setupData() {
        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Contact (Student)
        Contact student = new Contact(
            FirstName = 'Jane',
            LastName = 'Doe',
            Registration_Number__c = 'REG456',
            AccountId = acc.Id
        );
        insert student;

        // Create Program Plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'MBA 2025', Batch__c = '2025');
        insert programPlan;

        // Create Term
        hed__Term__c term = new hed__Term__c(Name = 'Spring 2025', Program_Plan__c = programPlan.Id, hed__Account__c = acc.Id);
        insert term;

        // Create Course
        hed__Course__c course = new hed__Course__c(Name = 'Finance', redu_Transcript_Course_Name__c = 'Finance', hed__Account__c = acc.Id);
        insert course;

        // Create Course Offering
        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            Name = 'Finance-CO',
            hed__Term__c = term.Id,
            hed__Course__c = course.Id
        );
        insert offering;

        // Create Faculty
        Contact faculty = new Contact(FirstName = 'Ada', LastName = 'Lovelace', email ='testemail@gmail.com');
        insert faculty;

        // Create Evaluation Component
        Course_Evaluation_Component__c evaluation = new Course_Evaluation_Component__c(
            Course_Offering__c = offering.Id
        );
        insert evaluation;

        // Create RecordType for Exam Cycle
        RecordType cycleRT = [SELECT Id FROM RecordType WHERE SObjectType = 'Exam_Cycle__c' LIMIT 1];

        // Create Exam Cycle
        Exam_Cycle__c cycle = new Exam_Cycle__c(
            Name = 'Finals',
            RecordTypeId = cycleRT.Id,
            Term__c = term.Id
        );
        insert cycle;

        // Create Exam
        Exam__c exam = new Exam__c(
            Exam_Format__c = 'Written',
            Exam_Date__c = Date.today(),
            Start_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Course_Evaluation_Component__c = evaluation.Id,
            Exam_Cycle__c = cycle.Id,
            Exam_Type__c = 'Retest'
        );
        insert exam;

        // Create Program Enrollment
        hed__Program_Enrollment__c enroll = new hed__Program_Enrollment__c(
            hed__Contact__c = student.Id,
            hed__Program_Plan__c = programPlan.Id
        );
        insert enroll;

        // Create PE Pathway
        rio_ed__PE_Pathway_Status__c pathway = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = enroll.Id,
            rio_ed__Term__c = term.Id,
            rio_ed__Term__r = term
        );
        insert pathway;

        // Create Course Enrollment
        hed__Course_Enrollment__c courseConn = new hed__Course_Enrollment__c(
            hed__Contact__c = student.Id,
            hed__Program_Enrollment__c = enroll.Id,
            rio_ed__PE_Pathway__c = pathway.Id,
            hed__Course_Offering__c = offering.Id,
            rio_ed__Requirement_Met__c = true
        );
        insert courseConn;

        // Create Facility
        hed__Facility__c facility = new hed__Facility__c(Name = 'Room 101',hed__Account__c=acc.Id);
        insert facility;

        // Create Facility Booking
        Facility_Booking__c booking = new Facility_Booking__c(
            FacilityID__c = facility.Id,
            Start_Date_and_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(9, 0, 0, 0)),
            End_Date_and_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(11, 0, 0, 0)),
            Section__c = 'SEC101A'
        );
        insert booking;

        // Insert 20 Exam Connections (more than 18 to test chunking)
        List<Exam_Connections__c> connList = new List<Exam_Connections__c>();
        for (Integer i = 1; i <= 20; i++) {
            connList.add(new Exam_Connections__c(
                Exam_Name__c = exam.Id,
                Course_Connection_ID__c = courseConn.Id,
                Student_Name__c = student.Id,
                Seat_Number__c = i,
                Facility_Booking__c = booking.Id,
                Exam_Type__c = 'Retest'
            ));
        }
        insert connList;
    }
    
    @isTest
    static void testSeatingPlanOtherController() {
        Facility_Booking__c booking = [SELECT Id FROM Facility_Booking__c LIMIT 1];
        hed__Program_Plan__c programPlan = [SELECT Id FROM hed__Program_Plan__c LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('facilityBookingId', booking.Id);
        ApexPages.currentPage().getParameters().put('programPlanId', programPlan.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(booking);
        SeatingPlanOtherController controller = new SeatingPlanOtherController(stdCtrl);
        Test.stopTest();
    }
}