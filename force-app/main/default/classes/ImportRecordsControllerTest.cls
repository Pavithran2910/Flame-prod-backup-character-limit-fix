@isTest
private class ImportRecordsControllerTest {

    @testSetup
    static void setup() {
        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Contact (Student)
        Contact student = new Contact(
            FirstName = 'Test',
            LastName = 'Student',
            AccountId = acc.Id,
            Email = 'student@test.com'
        );
        insert student;

        // Create Course
        hed__Course__c course = new hed__Course__c(Name = 'Test Course',hed__Account__c=acc.Id);
        insert course;

        // Create Term
        hed__Term__c term = new hed__Term__c(Name = 'Test Term',hed__Account__c = acc.Id);
        insert term;

        // Create Course Offering
        hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
            Name = 'Test Offering',
            hed__Course__c = course.Id,
            hed__Term__c = term.Id
        );
        insert courseOffering;

        // Create Exam
        Exam__c exam = new Exam__c(
            Course_Offering__c = courseOffering.Id,
            Start_Date__c = Date.today()
        );
        insert exam;

        // Create Facility
        hed__Facility__c facility = new hed__Facility__c(Name = 'Test Facility', hed__Account__c =acc.Id);
        insert facility;

        // Create Exam Connection
        Exam_Connections__c examConn = new Exam_Connections__c(
            Student_Name__c = student.Id,
            Exam_Name__c = exam.Id
        );
        insert examConn;
    }

    @isTest
    static void testInsertRecords() {
        // Get exam and facility
        Exam__c exam = [SELECT Id FROM Exam__c LIMIT 1];
        hed__Facility__c facility = [SELECT Id FROM hed__Facility__c LIMIT 1];

        // Create seating plan data
        ImportRecordsController.SeatingPlan sp = new ImportRecordsController.SeatingPlan();
        sp.cvueNumber = 'ROLL001';
        sp.seatNumber = '12';
        sp.studentName = 'Test Student';
        sp.courseCode = 'CSE101';
        sp.examId = exam.Id;
        sp.facilityId = facility.Id;
        sp.startDateTime = DateTime.now().addDays(1);
        sp.endDateTime = DateTime.now().addDays(1).addHours(2);

        List<ImportRecordsController.SeatingPlan> seatingList = new List<ImportRecordsController.SeatingPlan>{ sp };
        String jsonString = JSON.serialize(seatingList);

        Test.startTest();
        ImportRecordsController.insertRecords(jsonString);
        Test.stopTest();
    }
}