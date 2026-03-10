@isTest
private class SeatingPlanControllerTest {
    
    @isTest
    static void testMethod1() {

        // Create Account (Student)
        Account acc = new Account(Name = 'John Account');
        insert acc;

        // Create Contact (Student)
        Contact student = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Registration_Number__c = 'REG123',
            AccountId = acc.Id
        );
        insert student;
        
        // Create Program Plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'B.Tech CS');
        insert programPlan;

        // Create Term
        hed__Term__c term = new hed__Term__c(Name = 'Fall 2024', Program_Plan__c = programPlan.Id,hed__Account__c=acc.Id);
        insert term;

        // Create Course
        hed__Course__c course = new hed__Course__c(Name = 'Maths', redu_Transcript_Course_Name__c = 'Mathematics',hed__Account__c=acc.Id);
        insert course;

        // Create Course Offering
        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            Name = 'Maths-CO',
            hed__Term__c = term.Id,
            hed__Course__c = course.Id
        );
        insert offering;

        // Create Faculty
        Contact faculty = new Contact(FirstName = 'Alan', LastName = 'Turing',  email ='testemail@gmail.com');
        insert faculty;

        // Create Evaluation Component
        Course_Evaluation_Component__c evaluation = new Course_Evaluation_Component__c(
            Course_Offering__c = offering.Id
        );
        insert evaluation;

        // Create Exam Cycle RecordType
        RecordType cycleRT = [SELECT Id, Name FROM RecordType WHERE SObjectType = 'Exam_Cycle__c' LIMIT 1];

        // Create Exam Cycle
        Exam_Cycle__c cycle = new Exam_Cycle__c(
            Name = 'Midterm',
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
            Exam_Type__c = 'Regular'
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
            rio_ed__Term__c = term.Id
        );
        insert pathway;

        // Create Course Connection
        hed__Course_Enrollment__c courseConn = new hed__Course_Enrollment__c(
            hed__Contact__c = student.Id,
            hed__Program_Enrollment__c = enroll.Id,
            rio_ed__PE_Pathway__c = pathway.Id,
            hed__Course_Offering__c = offering.Id,
            rio_ed__Requirement_Met__c = true
        );
        insert courseConn;

        // Create Facility
        	hed__Facility__c facility = new hed__Facility__c(Name = 'Room A',hed__Account__c=acc.Id);
        insert facility;

        // Create Facility Booking
        Facility_Booking__c booking = new Facility_Booking__c(
            FacilityID__c = facility.Id,
            Start_Date_and_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(9, 0, 0, 0)),
            End_Date_and_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(11, 0, 0, 0)),
            Section__c = 'A101'
        );
        insert booking;

        // Create Exam Connection
        List<Exam_Connections__c> connList = new List<Exam_Connections__c>();
        for (Integer i = 1; i <= 20; i++) {
            connList.add(new Exam_Connections__c(
                Exam_Name__c = exam.Id,
                Course_Connection_ID__c = courseConn.Id,
                Student_Name__c = student.Id,
                Seat_Number__c = i,
                Facility_Booking__c = booking.Id,
                Exam_Type__c = 'Regular'
            ));
        }
        insert connList;

        insert new Exam_Connections__c(
            Exam_Name__c = exam.Id,
            Course_Connection_ID__c = courseConn.Id,
            Student_Name__c = student.Id,
            Seat_Number__c = 1,
            Facility_Booking__c = booking.Id,
            Exam_Type__c = 'Retest'
        );
        
        booking.Section__c = '101A';
        update booking;



        Test.startTest();
        ApexPages.currentPage().getParameters().put('facilityBookingId', booking.Id);
		ApexPages.currentPage().getParameters().put('programPlanId', programPlan.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Facility_Booking__c(Id = booking.Id));
        SeatingPlanController controller = new SeatingPlanController(stdCtrl);
        Test.stopTest();
    }
}