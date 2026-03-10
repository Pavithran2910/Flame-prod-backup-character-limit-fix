/*@isTest
public class StudentServiceWindowHandlerTest {
    @isTest
    static void testAfterInsert() {
        // Create test data for Student_Service_Request_Application__c records
        Exam_Cycle__c ec = new Exam_Cycle__c();
        insert ec;
        List<Student_Service_Request_Application__c> windowsList = new List<Student_Service_Request_Application__c>();
        for (Integer i = 0; i < 5; i++) {
            Student_Service_Request_Application__c window = new Student_Service_Request_Application__c(
                Request_Type__c = 'Revaluation'
                //Exam_Cycle__c = ec.Id
            );
            windowsList.add(window);
        }

        Test.startTest();

        // Insert the test data
        //insert windowsList;

        // Call the after insert trigger handler method
        StudentServiceWindowHandler handler = new StudentServiceWindowHandler();
        handler.processAfterInsert();

        Test.stopTest();

        // Verify that the Exam_Cycle__c records were updated
        List<Exam_Cycle__c> updatedExamCycles = [
            SELECT Id, Open_Revaluation_Request__c
            FROM Exam_Cycle__c
            limit 1
        ];

        for (Exam_Cycle__c examCycle : updatedExamCycles) {
            System.assertEquals(true, examCycle.Open_Revaluation_Request__c);
        }
    }

    @isTest
    static void testBeforeDelete() {
        // Create test data for Student_Service_Request_Application__c records
        Exam_Cycle__c ec = new Exam_Cycle__c();
        insert ec;
        List<Student_Service_Request_Application__c> windowsList = new List<Student_Service_Request_Application__c>();
        for (Integer i = 0; i < 5; i++) {
            Student_Service_Request_Application__c window = new Student_Service_Request_Application__c(
                Request_Type__c = 'Answer Sheet',
                Exam_Cycle__c = ec.Id
            );
            windowsList.add(window);
        }

        Test.startTest();

        // Insert the test data
        //insert windowsList;

        // Call the before delete trigger handler method
        StudentServiceWindowHandler handler = new StudentServiceWindowHandler();
        handler.processBeforeDelete();

        Test.stopTest();

        // Verify that the Exam_Cycle__c records were updated
        List<Exam_Cycle__c> updatedExamCycles = [
            SELECT Id, Open_Answer_Sheet_Request__c
            FROM Exam_Cycle__c
            
        ];

        for (Exam_Cycle__c examCycle : updatedExamCycles) {
            System.assertEquals(false, examCycle.Open_Answer_Sheet_Request__c);
        }
    }
}*/

@isTest
public class StudentServiceWindowHandlerTest {
    @testSetup
    static void setupTestData() {
        List<Exam_Cycle__c> examCycles = new List<Exam_Cycle__c>();
        for (Integer i = 0; i < 3; i++) {
            examCycles.add(new Exam_Cycle__c());
        }
        insert examCycles;

        List<Student_Service_Request_Application__c> windowRecords = new List<Student_Service_Request_Application__c>();

        windowRecords.add(new Student_Service_Request_Application__c(
            Request_Type__c = 'Answer Sheet',
            Exam_Cycle__c = examCycles[0].Id
        ));

        windowRecords.add(new Student_Service_Request_Application__c(
            Request_Type__c = 'Revaluation',
            Exam_Cycle__c = examCycles[1].Id
        ));

        windowRecords.add(new Student_Service_Request_Application__c(
            Request_Type__c = 'Re Exam',
            Exam_Cycle__c = examCycles[2].Id
        ));

        insert windowRecords;
    }

    static testMethod void testUpdateWindowCheckOnExamCycle() {
        List<Student_Service_Request_Application__c> windows = [SELECT Id, Request_Type__c, Exam_Cycle__c FROM Student_Service_Request_Application__c];

        Test.startTest();
        StudentServiceWindowHandler.updateWindowCheckOnExamCycle(windows);
        Test.stopTest();

        List<Exam_Cycle__c> updatedExamCycles = [SELECT Id, Open_Answer_Sheet_Request__c, Open_Revaluation_Request__c FROM Exam_Cycle__c];

        for (Student_Service_Request_Application__c window : windows) {
            Exam_Cycle__c examCycle = null;

            for (Exam_Cycle__c ec : updatedExamCycles) {
                if (ec.Id == window.Exam_Cycle__c) {
                    examCycle = ec;
                    break;
                }
            }

            System.assertNotEquals(null, examCycle, 'Exam Cycle should exist.');

            if (window.Request_Type__c == 'Answer Sheet') {
                System.assertEquals(true, examCycle.Open_Answer_Sheet_Request__c, 'Open_Answer_Sheet_Request__c should be true.');
                System.assertEquals(false, examCycle.Open_Revaluation_Request__c, 'Open_Revaluation_Request__c should be false.');
            } else if (window.Request_Type__c == 'Revaluation') {
                System.assertEquals(true, examCycle.Open_Revaluation_Request__c, 'Open_Revaluation_Request__c should be true.');
                System.assertEquals(false, examCycle.Open_Answer_Sheet_Request__c, 'Open_Answer_Sheet_Request__c should be false.');
            } else {
                System.assertEquals(false, examCycle.Open_Answer_Sheet_Request__c, 'Open_Answer_Sheet_Request__c should be false.');
                System.assertEquals(false, examCycle.Open_Revaluation_Request__c, 'Open_Revaluation_Request__c should be false.');
            }
        }
    }

    static testMethod void testRemoveWindowCheckOnExamCycle() {
        List<Exam_Cycle__c> examCycles = new List<Exam_Cycle__c>();
        for (Integer i = 0; i < 3; i++) {
            examCycles.add(new Exam_Cycle__c());
        }
        insert examCycles;
    
        List<Student_Service_Request_Application__c> windows = new List<Student_Service_Request_Application__c>();
    
        windows.add(new Student_Service_Request_Application__c(
            Request_Type__c = 'Answer Sheet',
            Exam_Cycle__c = examCycles[0].Id
        ));
    
        windows.add(new Student_Service_Request_Application__c(
            Request_Type__c = 'Revaluation',
            Exam_Cycle__c = examCycles[1].Id
        ));
        windows.add(new Student_Service_Request_Application__c(
            Request_Type__c = 'Re Exam',
            Exam_Cycle__c = examCycles[2].Id
        ));
    
        insert windows;

        Test.startTest();
        /*StudentServiceWindowHandler handler = new StudentServiceWindowHandler();
        handler.processBeforeDelete();*/
        delete windows;
        Test.stopTest();
    
       
    }    
}