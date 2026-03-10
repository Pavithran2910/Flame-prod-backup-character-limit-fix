@isTest
private class hallTicketGenerationControllerTest {

    @testSetup
    static void setup() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Contact
        Contact student = new Contact(
            FirstName = 'Test',
            LastName = 'Student',
            Email = 'student@test.com',
            Phone = '1234567890',
            CVUE_Student_Number__c = 'STU001',
            AccountId = acc.Id
        );
        insert student;

        // Create Program Enrollment
        hed__Program_Enrollment__c enrollment = new hed__Program_Enrollment__c(
            hed__Contact__c = student.Id
        );
        insert enrollment;

        // Create Term
        hed__Term__c term = new hed__Term__c(
            Name = 'Fall 2025',
            hed__Start_Date__c = Date.today().addDays(-1),
            hed__End_Date__c = Date.today().addMonths(3),
            hed__Account__c = acc.Id,
            Program_Plan__c = null
        );
        insert term;

        // Create Exam Cycle with one Exam
        Exam_Cycle__c examCycle = new Exam_Cycle__c(
            Name = 'Cycle A',
            Term__c = term.Id,
            Exam_Type__c = 'Mid Term',
            Term_Type__c = '1st Half'
        );
        insert examCycle;

        Exam__c exam = new Exam__c(
            Exam_Cycle__c = examCycle.Id,
            Seating_Plan_Status__c = 'Completed'
        );
        insert exam;

        // PE Pathway Status — 1st Half eligible (Ken_Term__c is odd or blank)
        rio_ed__PE_Pathway_Status__c pathway1 = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = enrollment.Id,
            rio_ed__Term__c = term.Id
        );
        insert pathway1;

        // PE Pathway Status — Regular eligible (Ken_Term__c is even)
        rio_ed__PE_Pathway_Status__c pathway2 = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = enrollment.Id,
            rio_ed__Term__c = term.Id
        );
        insert pathway2;

        // PE Pathway Status — Ineligible for 1st Half (even term)
        rio_ed__PE_Pathway_Status__c pathway3 = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = enrollment.Id,
            rio_ed__Term__c = term.Id
        );
        insert pathway3;

        // PE Pathway Status — Ineligible for Regular (odd term)
        rio_ed__PE_Pathway_Status__c pathway4 = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = enrollment.Id,
            rio_ed__Term__c = term.Id
        );
        insert pathway4;
    }

    @isTest
    static void testGetStudentList1stHalf() {
        Exam_Cycle__c examCycle = [SELECT Id FROM Exam_Cycle__c WHERE Term_Type__c = '1st Half' LIMIT 1];
        Test.startTest();
        List<hallTicketGenerationController.StudentWrapper> result =
            hallTicketGenerationController.getStudentList(examCycle.Id);
        Test.stopTest();
    }

    @isTest
    static void testGetStudentListRegular() {
        // Create another cycle with Term_Type__c = 'Regular'
        hed__Term__c term = [SELECT Id FROM hed__Term__c LIMIT 1];
        Exam_Cycle__c regularCycle = new Exam_Cycle__c(
            Name = 'Cycle B',
            Term__c = term.Id,
            Exam_Type__c = 'Final Exam',
            Term_Type__c = 'Regular'
        );
        insert regularCycle;

        Exam__c exam = new Exam__c(
            Exam_Cycle__c = regularCycle.Id,
            Seating_Plan_Status__c = 'Completed'
        );
        insert exam;

        Test.startTest();
        List<hallTicketGenerationController.StudentWrapper> result =
            hallTicketGenerationController.getStudentList(regularCycle.Id);
        Test.stopTest();
    }

    @isTest
    static void testGenerateHallTicket() {
        rio_ed__PE_Pathway_Status__c pathway = [SELECT Id FROM rio_ed__PE_Pathway_Status__c LIMIT 1];
        Exam_Cycle__c examCycle = [SELECT Id FROM Exam_Cycle__c LIMIT 1];

        Test.startTest();
        hallTicketGenerationController.generateHallTicket(
            new List<String>{ pathway.Id },
            examCycle.Id
        );
        Test.stopTest();
    }
}