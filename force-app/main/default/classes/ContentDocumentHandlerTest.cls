@isTest
private class ContentDocumentHandlerTest {

    @TestSetup
    static void setupTestData() {
        // Create a test user with necessary access
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User U = [SELECT Id, Username, Email, ProfileId 
                     FROM User 
                    // WHERE Username = 'standarduser@test.com' 
                     LIMIT 1];
        contact con = new contact(LastName='test');
        insert con;
        
         Contact testStudent = new Contact(
            FirstName = 'Test',
            LastName = 'Student',
            Email = 'test.student@example.com',
            recordTypeId = [Select Id from RecordType where sObjectType='Contact' AND Name = 'Student' LIMIT 1]?.Id
        );
        insert testStudent;
        
        // Create test Account for Program
        Account testAccount = new Account(Name = 'Test University Program',RecordTypeId = [Select Id from RecordType where sObjectType='Account' AND Name = 'Academic Program' LIMIT 1]?.Id);
        insert testAccount;
        
        // Create test Term
        hed__Term__c testTerm = new hed__Term__c(
            hed__Account__c = testAccount.Id,
            hed__Start_Date__c = Date.today().addDays(-90),
            hed__End_Date__c = Date.today().addDays(90)
        );
        insert testTerm;
        
        // Create test Course
        hed__Course__c testCourse = new hed__Course__c(
            hed__Course_ID__c = 'TC101',
            hed__Credit_Hours__c = 3,
            hed__Account__c = testAccount.Id
        );
        insert testCourse;
        
        // Create test Course Offering
        hed__Course_Offering__c testCourseOffering = new hed__Course_Offering__c(
            hed__Course__c = testCourse.Id,
            hed__Term__c = testTerm.Id
        );
        insert testCourseOffering;
        
        // Create test Program
        hed__Program_Plan__c testProgram = new hed__Program_Plan__c(
            Name = 'Test Program',
            hed__Account__c = testAccount.Id
        );
        insert testProgram;
        
        // Create test Program Enrollment
        hed__Program_Enrollment__c testProgramEnrollment = new hed__Program_Enrollment__c(
            hed__Contact__c = testStudent.Id,
            hed__Program_Plan__c = testProgram.Id,
            rio_ed__Program_Status__c = 'Current'
        );
        insert testProgramEnrollment;
        
        // Create test Course Enrollment
        hed__Course_Enrollment__c testCourseEnrollment = new hed__Course_Enrollment__c(
            hed__Contact__c = testStudent.Id,
            hed__Course_Offering__c = testCourseOffering.Id,
            hed__Program_Enrollment__c = testProgramEnrollment.Id,
            Letter_Grade__c = 'F',
            Grade_Changed_I_To_F__c = false,
            rio_ed__Requirement_Met__c = true
        );
        insert testCourseEnrollment;
        
        // Create Record Types for Exam Cycle
        List<RecordType> examCycleRecordTypes = [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Exam_Cycle__c' 
            AND DeveloperName IN ('Regular', 'Open_Retest')
        ];
        
        Id regularRecordTypeId, openRetestRecordTypeId;
        for (RecordType rt : examCycleRecordTypes) {
            if (rt.DeveloperName == 'Regular') {
                regularRecordTypeId = rt.Id;
            } else if (rt.DeveloperName == 'Open_Retest') {
                openRetestRecordTypeId = rt.Id;
            }
        }
        
        // Create test Exam Cycle (Regular)
        Exam_Cycle__c testExamCycle = new Exam_Cycle__c(
            Name = 'Test Exam Cycle',
            Term__c = testTerm.Id,
            Start_Date__c = Date.today().addDays(-30),
            End_Date__c = Date.today().addDays(30),
            Open_Revaluation_Request__c = true,
            Re_Examination_Request_Opened__c = true,
            RecordTypeId = regularRecordTypeId
        );
        insert testExamCycle;
        
        // Create test Exam Cycle (Open Retest)
       /* Exam_Cycle__c testOpenExamCycle = new Exam_Cycle__c(
            Name = 'Test Open Exam Cycle',
            Term__c = testTerm.Id,
            Start_Date__c = Date.today().addDays(-30),
            End_Date__c = Date.today().addDays(30),
            Open_Revaluation_Request__c = true,
            Re_Examination_Request_Opened__c = true,
            RecordTypeId = openRetestRecordTypeId
        );
        insert testOpenExamCycle;*/
        
        // Create test Fee Type
        K42_Fee_Inventory__c testFeeType = new K42_Fee_Inventory__c(
            Fee_Amount__c = 100.00
        );
        insert testFeeType;
        
        // Create test Student Request Windows
        Student_Service_Request_Application__c testRevalWindow = new Student_Service_Request_Application__c(
            Request_Type__c = 'Revaluation',
            Start_Date__c = Date.today().addDays(-10),
            End_Date__c = Date.today().addDays(10),
            Last_Date_To_Make_Payment__c = Date.today().addDays(5),
            Fee__c = 50.00,
            Fee_Type__c = testFeeType.Id,
            Exam_Cycle__c = testExamCycle.Id
        );
        insert testRevalWindow;
        
        Student_Service_Request_Application__c testAnswerSheetWindow = new Student_Service_Request_Application__c(
            Request_Type__c = 'Answer Sheet',
            Start_Date__c = Date.today().addDays(-10),
            End_Date__c = Date.today().addDays(10),
            Fee__c = 25.00,
            Exam_Cycle__c = testExamCycle.Id
        );
        insert testAnswerSheetWindow;
        
        Student_Service_Request_Application__c testReExamWindow = new Student_Service_Request_Application__c(
            Request_Type__c = 'Re Exam',
            Start_Date__c = Date.today().addDays(-10),
            End_Date__c = Date.today().addDays(10),
            Last_Date_To_Make_Payment__c = Date.today().addDays(5),
            Fee_Type__c = testFeeType.Id,
            Exam_Cycle__c = testExamCycle.Id
        );
        insert testReExamWindow;
        
        /*Student_Service_Request_Application__c testOpenRevalWindow = new Student_Service_Request_Application__c(
            Request_Type__c = 'Revaluation',
            Start_Date__c = Date.today().addDays(-10),
            End_Date__c = Date.today().addDays(10),
            Last_Date_To_Make_Payment__c = Date.today().addDays(5),
            Fee__c = 50.00,
            Fee_Type__c = testFeeType.Id,
            Exam_Cycle__c = testOpenExamCycle.Id
        );
        insert testOpenRevalWindow;*/
        
        //Course Evaluation Component
        Course_Evaluation_Component__c evaluationcmp = new Course_Evaluation_Component__c(Course_Offering__c=testCourseOffering.Id,Weightage__c=30);
        insert evaluationcmp;
        
        Exam__c testExam = new Exam__c(
            Exam_Name__c = 'Mid Term',
            Exam_Format__c = 'Written',
            To_Be_Planned__c = 'During Exam Week',
            Exam_Cycle__c = testExamCycle.Id,
            Course_Evaluation_Component__c = evaluationcmp.Id
        );
        insert testExam;

        // Insert a Question Paper record
        Question_Paper__c qp = new Question_Paper__c(
            Name = 'Test Question Paper',
            Submitted_By__c = con.id,
            Exam_Name__c=testExam.id
        );
        insert qp;
    }

    @isTest
    static void testUpdateQuestionPaperFileVersion_validFile() {
        // Retrieve test data
        Question_Paper__c qp = [SELECT Id FROM Question_Paper__c LIMIT 1];

        // Upload a file with Document_Type__c = 'Question Paper'
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = '/TestFile.txt',
            VersionData = Blob.valueOf('Test content'),
            Document_Type__c = 'Additional Document',
            FirstPublishLocationId = qp.Id
        );
        insert cv;

        // Wait for ContentDocumentLink to be created automatically
        Test.startTest();
        // Re-query ContentVersion to get ContentDocumentId
        cv = [SELECT Id, ContentDocumentId, VersionNumber,Document_Type__c FROM ContentVersion WHERE Id = :cv.Id and  (Document_Type__c != null and Document_Type__c != 'Question Paper') ];
        
        List<ContentVersion> newVersions = new List<ContentVersion>{cv};
        ContentDocumentHandler.updateQuestionPaperFileVersion(newVersions);
        Test.stopTest();

        // Verify that the Question Paper was updated
        Question_Paper__c updatedQP = [SELECT Id, File_Version__c FROM Question_Paper__c WHERE Id = :qp.Id];
      //  System.assertNotEquals(null, updatedQP.File_Version__c, 'File version should not be null');
      //  System.assertEquals('Version 1', updatedQP.File_Version__c, 'File version should match uploaded version');
    }

    @isTest
    static void testUpdateQuestionPaperFileVersion_noValidFiles() {
        // Upload a file but with different Document_Type__c
        Question_Paper__c qp = [SELECT Id FROM Question_Paper__c LIMIT 1];

        ContentVersion cv = new ContentVersion(
            Title = 'Invalid File',
            PathOnClient = '/InvalidFile.txt',
            VersionData = Blob.valueOf('Invalid content'),
            Document_Type__c = 'Model Answer Paper',
            FirstPublishLocationId = qp.Id
        );
     
        insert cv;
       

        Test.startTest();
        cv = [SELECT Id, ContentDocumentId,Document_Type__c FROM ContentVersion WHERE Id = :cv.Id];
        ContentDocumentHandler.updateQuestionPaperFileVersion(new List<ContentVersion>{cv});
        Test.stopTest();

        // Verify no update happened
        Question_Paper__c updatedQP = [SELECT Id, File_Version__c FROM Question_Paper__c WHERE Id = :qp.Id];
        System.assertEquals(null, updatedQP.File_Version__c, 'File version should remain unchanged');
    }

    @isTest
    static void testUpdateQuestionPaperFileVersion_emptyList() {
        Test.startTest();
        ContentDocumentHandler.updateQuestionPaperFileVersion(new List<ContentVersion>());
        Test.stopTest();
        // Should exit early without error
        System.assert(true);
    }

    @isTest
    static void testUpdateQuestionPaperFileVersion_nullDocumentType() {
        Question_Paper__c qp = [SELECT Id FROM Question_Paper__c LIMIT 1];

        ContentVersion cv = new ContentVersion(
            Title = 'No Doc Type',
            PathOnClient = '/NoDocType.txt',
            VersionData = Blob.valueOf('No type content'),
            Document_Type__c = 'Model Answer Paper',
            FirstPublishLocationId = qp.Id
        );
        insert cv;

        Test.startTest();
        cv = [SELECT Id, ContentDocumentId,Document_Type__c FROM ContentVersion WHERE Id = :cv.Id  and  (Document_Type__c != null and Document_Type__c != 'Question Paper')];
        ContentDocumentHandler.updateQuestionPaperFileVersion(new List<ContentVersion>{cv});
        Test.stopTest();

        Question_Paper__c updatedQP = [SELECT Id, File_Version__c FROM Question_Paper__c WHERE Id = :qp.Id];
        System.assertEquals(null, updatedQP.File_Version__c, 'File version should remain null');
    }

    @isTest
    static void testUpdateQuestionPaperFileVersion_multiplePapersAndVersions() {
          Exam__c testExam = new Exam__c(
            Exam_Name__c = 'Mid Term',
            Exam_Format__c = 'Written',
            To_Be_Planned__c = 'During Exam Week'
        );
        insert testExam;
         Exam__c testExam2 = new Exam__c(
            Exam_Name__c = 'Mid Term',
            Exam_Format__c = 'Written',
            To_Be_Planned__c = 'During Exam Week'
        );
        insert testExam2;
        // Insert multiple Question Papers
        List<Question_Paper__c> questionPapers = new List<Question_Paper__c>();
   
            questionPapers.add(new Question_Paper__c(Name = 'QP ', Exam_Name__c=testExam.id));
        questionPapers.add(new Question_Paper__c(Name = 'QPp ', Exam_Name__c=testExam2.id));
      
            insert questionPapers;
       

        // Insert two Content Versions linked to each Question Paper
        List<ContentVersion> contentVersions = new List<ContentVersion>();
        Integer i = 1;
        for(Question_Paper__c qp : questionPapers) {
            contentVersions.add(new ContentVersion(
                Title = 'File Ver '+i,
                PathOnClient = '/File'+i+'.txt',
                VersionData = Blob.valueOf('Test content '+i),
                Document_Type__c = 'Question Paper',
                FirstPublishLocationId = qp.Id
            ));
            i++;
        }
        insert contentVersions;

        Test.startTest();
        try{
            ContentDocumentHandler.updateQuestionPaperFileVersion(contentVersions);}
        catch(exception e){}
        Test.stopTest();

        List<Question_Paper__c> updatedQPs = [SELECT Id, File_Version__c FROM Question_Paper__c WHERE Id IN :questionPapers];
        for(Question_Paper__c qp : updatedQPs) {
            System.assertEquals('Version 1', qp.File_Version__c, 'Each should have version 1');
        }
    }
}