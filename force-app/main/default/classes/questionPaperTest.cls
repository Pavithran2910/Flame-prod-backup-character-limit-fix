@isTest
private class questionPaperTest {

    @testSetup
    static void setupTestData() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Contact faculty = new Contact(FirstName = 'Test', LastName = 'Faculty',Email='faculty@test.com');
        insert faculty;

        hed__Course__c course = new hed__Course__c(Name = 'Course 101', hed__Account__c = acc.Id);
        insert course;

        hed__Term__c term = new hed__Term__c(Name = 'Spring 2025', hed__Account__c = acc.Id);
        insert term;

        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            Name = 'Course Offering 1',
            hed__Course__c = course.Id,
            hed__Term__c = term.Id,
            hed__Section_ID__c = 'SEC-01'
        );
        insert offering;

        Course_Evaluation_Component__c comp = new Course_Evaluation_Component__c(
            Name = 'Midterm',
            Course_Offering__c = offering.Id,
            Maximum_Marks_for_the_Component__c = 100
        );
        insert comp;

        Exam__c exam = new Exam__c(
            Exam_Date__c = Date.today().addDays(2),
            Start_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(10, 15, 0, 0),
            End_Time__c = Time.newInstance(12, 0, 0, 0),
            Course_Evaluation_Component__c = comp.Id,
            Exam_Format__c = 'Written'
        );
        insert exam;

		Exam__c exam1 = new Exam__c(
            Exam_Date__c = Date.today().addDays(2),
            Start_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(10, 15, 0, 0),
            End_Time__c = Time.newInstance(12, 0, 0, 0),
            Course_Evaluation_Component__c = comp.Id,
            Exam_Format__c = 'Submission'
        );
        insert exam1;
    }

    @isTest
    static void testQuestionPaperConstructor() {
        Exam__c exam = [SELECT Id FROM Exam__c LIMIT 1];

        Test.setCurrentPage(Page.questionPaper);
        ApexPages.currentPage().getParameters().put('id', exam.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(exam);
        questionPaper controller = new questionPaper(stdCtrl);
    }

	@isTest
    static void testQuestionPaperConstructor1() {
        Exam__c exam = [SELECT Id FROM Exam__c WHERE Exam_Format__c = 'Submission' LIMIT 1];

        Test.setCurrentPage(Page.questionPaper);
        ApexPages.currentPage().getParameters().put('id', exam.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(exam);
        questionPaper controller = new questionPaper(stdCtrl);
    }
}