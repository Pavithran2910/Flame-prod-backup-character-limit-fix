@isTest
private class examinationHallTicketTest {
    
    @testSetup
    static void setupData() {
        // Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Program Plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
            Name = 'Test Program Plan',
            hed__Account__c = acc.Id,
            hed__Start_Date__c = Date.today().addDays(-180),
            hed__End_Date__c = Date.today().addDays(180)
        );
        insert programPlan;

        // Term
        hed__Term__c term = new hed__Term__c(
            Name = 'Term 1',
            Program_Plan__c = programPlan.Id,
			hed__Account__c = acc.Id
        );
        insert term;

        // Course
        hed__Course__c course = new hed__Course__c(
            Name = 'Test Course',
            redu_Transcript_Course_Name__c = 'Transcript Course Name',
			hed__Account__c = acc.Id
        );
        insert course;

        // Course Offering
        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            hed__Course__c = course.Id,
            hed__Term__c = term.Id
        );
        insert offering;

        // Course Evaluation Component
        Course_Evaluation_Component__c evalComp = new Course_Evaluation_Component__c(
            Course_Offering__c = offering.Id
        );
        insert evalComp;

        // Exam Cycle
        Exam_Cycle__c examCycle = new Exam_Cycle__c(
            Name = 'Cycle 1',
            Start_Date__c = Date.today().addDays(-2),
            End_Date__c = Date.today().addDays(2)
        );
        insert examCycle;

        // Exam
        Exam__c exam = new Exam__c(
            Is_Published__c = true,
            Exam_Date__c = Date.today(),
            Start_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(12, 0, 0, 0),
            Mode_of_Exam__c = 'Online',
            Exam_Format__c = 'Written',
            Exam_Name__c = 'Final Exam',
            Course_Evaluation_Component__c = evalComp.Id,
            Exam_Cycle__c = examCycle.Id
        );
        insert exam;

        // Facility
        hed__Facility__c facility = new hed__Facility__c(Name = 'Main Hall', hed__Account__c = acc.Id);
        insert facility;

        // Facility Booking
        Facility_Booking__c booking = new Facility_Booking__c(
            Exam__c = exam.Id,
            FacilityID__c = facility.Id,
            Start_Date_and_Time__c = DateTime.now(),
            End_Date_and_Time__c = DateTime.now().addHours(3),
			Number_Of_Student_To_Be_Booked__c = 0
        );
        insert booking;

        // Contact
        Contact student = new Contact(
            FirstName = 'Test',
            LastName = 'Student',
            CVUE_Student_Number__c = 'CVUE12345',
            Contact_Photo_Url__c = 'https://photo.url',
            Email = 'student@test.com'
        );
        insert student;

        // Program Enrollment
        hed__Program_Enrollment__c enrollment = new hed__Program_Enrollment__c(
            hed__Contact__c = student.Id,
            hed__Account__c = acc.Id,
            hed__Program_Plan__c = programPlan.Id
        );
        insert enrollment;

        // Course Connection
        hed__Course_Enrollment__c connection = new hed__Course_Enrollment__c(
            hed__Contact__c = student.Id,
            hed__Course_Offering__c = offering.Id,
            hed__Program_Enrollment__c = enrollment.Id,
            rio_ed__Requirement_Met__c = true
        );
        insert connection;

        // Exam Connection
        Exam_Connections__c examConn = new Exam_Connections__c(
            Student_Name__c = student.Id,
            Eligibility_Status__c = 'Eligible',
            Exam_Name__c = exam.Id,
            Course_Connection_ID__c = connection.Id,
            Facility_Booking__c = booking.Id
        );
        insert examConn;

        // Pathway Status
        rio_ed__PE_Pathway_Status__c status = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = enrollment.Id,
            rio_ed__My_Term__c = 1
        );
        insert status;
    }

    @isTest
    static void testControllerWithValidData() {
        Contact student = [SELECT Id FROM Contact LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', student.Id);
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(student);
        examinationHallTicket controller = new examinationHallTicket(stdCtrl);

		controller.con = [SELECT Id FROM Contact WHERE Id = :student.Id LIMIT 1];
        controller.progEnroll = [SELECT Id FROM hed__Program_Enrollment__c WHERE hed__Contact__c = :student.Id LIMIT 1];
        controller.examConn = [SELECT Id, Exam_Name__r.Start_Time__c, Exam_Name__r.Exam_Date__c FROM Exam_Connections__c WHERE Student_Name__c = :student.Id LIMIT 1];
        controller.ex = controller.examConn.Exam_Name__r;
        controller.timeValue = String.valueOf(controller.ex.Start_Time__c);
        controller.dateValue = String.valueOf(controller.ex.Exam_Date__c);
        controller.cycle = 'Test';
        controller.term = 'Test';

        Test.stopTest();
    }
}