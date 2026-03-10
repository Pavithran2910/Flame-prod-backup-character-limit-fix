@isTest
private class ExamRecordRecieptControllerTest {

    @testSetup
    static void setup() {
        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Contact (Student)
        Contact student = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            CVUE_Student_Number__c = 'STU12345',
            AccountId = acc.Id
        );
        insert student;

        // Create Term
        hed__Term__c term = new hed__Term__c(Name = '2025 Term', redu_Transcript_Year__c = '2023-2024',hed__Account__c = acc.Id);
        insert term;

        // Create Exam Cycle
        Exam_Cycle__c examCycle = new Exam_Cycle__c(Name = 'Exam Cycle 1', Term__c = term.Id);
        insert examCycle;

        // Create Student Request Window
        Student_Service_Request_Application__c reqWindow = new Student_Service_Request_Application__c(
            Request_Type__c = 'Revaluation',
            Exam_Cycle__c = examCycle.Id
        );
        insert reqWindow;

        // Create Student Service Category
        Student_Service_Category__c category = new Student_Service_Category__c(
            Name = 'Service Category 1',
            Student__c = student.Id
        );
        insert category;

        // Create Application
        hed__Application__c application = new hed__Application__c(
            hed__Application_Type__c = 'Undergraduate',
			hed__Application_Status__c = 'Enrolled'
        );
        insert application;

        // Create Transaction
        Payment_Transaction__c txn = new Payment_Transaction__c(
            Payment_Mode__c = 'Online',
            Amount__c = 1200,
            Transaction_No__c = 'TXN000123',
            Student_Service_Category__c = category.Id,
            Application__c = application.Id
        );
        insert txn;

        // Create Record Receipt
        Record_Receipt__c receipt = new Record_Receipt__c(
            Name = 'Receipt 1',
            Receipt_Number__c = 'RCPT001',
            Transaction__c = txn.Id
        );
        insert receipt;

        // Create Program Enrollment
        hed__Program_Enrollment__c enrollment = new hed__Program_Enrollment__c(
            hed__Account__c = acc.Id,
            hed__Contact__c = student.Id,
            rio_ed__Program_Status__c = 'Current'
        );
        insert enrollment;
    }

    @isTest
    static void testControllerWithValidId() {
        // Fetch the inserted receipt
        Record_Receipt__c insertedReceipt = [SELECT Id FROM Record_Receipt__c LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('ReceiptId', insertedReceipt.Id);
        ExamRecordRecieptController controller = new ExamRecordRecieptController();
        Test.stopTest();
    }

    @isTest
    static void testControllerWithNullId() {
        Test.startTest();
        ApexPages.currentPage().getParameters().remove('ReceiptId');
        ExamRecordRecieptController controller = new ExamRecordRecieptController();
        Test.stopTest();
    }
}