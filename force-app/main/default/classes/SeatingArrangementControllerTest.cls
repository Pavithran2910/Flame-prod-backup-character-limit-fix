@isTest
private class SeatingArrangementControllerTest {

    @testSetup
    static void setup() {
        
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
        Contact faculty = new Contact(FirstName = 'Alan', LastName = 'Turing', email ='testemail@gmail.com');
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

        // Create Exam Connection
        Exam_Connections__c connection = new Exam_Connections__c(
            Exam_Name__c = exam.Id,
            Student_Name__c = student.Id,
            Seat_Number__c = 1
        );
        insert connection;
    }

    @isTest
    static void testSeatingArrangementController() {
        // Get the inserted exam
        Exam__c testExam = [SELECT Id FROM Exam__c LIMIT 1];

        Test.startTest();

        // Set current page and parameter
        PageReference pageRef = Page.seatingArrangement;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', testExam.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(testExam);
        SeatingArrangementController controller = new SeatingArrangementController(stdCtrl);


        Test.stopTest();
    }
}