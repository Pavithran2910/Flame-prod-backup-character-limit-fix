@isTest
public class RecordFileDownloaderControllerTest {
    
    @TestSetup
    static void setupTestData() {
        
        Account acc = new Account(Name ='Test');
        insert acc;
        
        // Create test data for Program Plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
            Name = 'Test Program Plan'
        );
        insert programPlan;
        
        // Create test Term
        hed__Term__c term = new hed__Term__c(
            Name = 'Test Term',
            Program_Plan__c = programPlan.Id,
            hed__Account__c = acc.Id
        );
        insert term;
        
        // Create test Exam Cycle
        Exam_Cycle__c examCycle = new Exam_Cycle__c(
            Name = 'Test Exam Cycle',
            Term__c = term.Id,
            Exam_Type__c = 'Final Exam',
            Term_Type__c = 'Regular'
        );
        insert examCycle;
        
        // Create test Program Enrollment
        hed__Program_Enrollment__c programEnrollment = new hed__Program_Enrollment__c();
        insert programEnrollment;
        
        // Create test PE Pathway Status
        rio_ed__PE_Pathway_Status__c pathwayStatus = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = programEnrollment.Id,
            rio_ed__Term__c = term.Id
        );
        insert pathwayStatus;
        
        // Create ContentVersion (this automatically creates ContentDocument)
        ContentVersion cv = new ContentVersion(
            Title = 'Test Exam Cycle Document',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test file content'),
            IsMajorVersion = true
        );
        insert cv;
        
        // Get the ContentDocument Id
        ContentVersion insertedCV = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        
        // Create ContentDocumentLink to link the document to Program Enrollment
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = insertedCV.ContentDocumentId,
            LinkedEntityId = programEnrollment.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
    }
    
   /* @isTest
    static void testGetFileIds_WithValidRecordId_ReturnsContentVersionIds() {
        // Get test data
        Exam_Cycle__c examCycle = [SELECT Id FROM Exam_Cycle__c WHERE Name = 'Test Exam Cycle' LIMIT 1];
        
        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds(examCycle.Id);
        Test.stopTest();
        
        // Add assertions
        System.assertNotEquals(null, result, 'Result should not be null');
        // Add more specific assertions based on expected behavior
    }*/
    
    @isTest
    static void testGetFileIds_WithBlankRecordId_ReturnsEmptyList() {
        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds('');
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Result should be empty list for blank record ID');
    }
    
    @isTest
    static void testGetFileIds_WithNullRecordId_ReturnsEmptyList() {
        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds(null);
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Result should be empty list for null record ID');
    }
    
   /* @isTest
    static void testGetFileIds_WithNoMatchingPathwayStatus_ReturnsEmptyList() {
        // Create isolated test data
        Account acc = new Account(Name = 'Test Account X');
        insert acc;
        
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Plan X');
        insert programPlan;

        hed__Term__c term = new hed__Term__c(
            Name = 'Term X', 
            Program_Plan__c = programPlan.Id, 
            hed__Account__c = acc.Id
        );
        insert term;

        Exam_Cycle__c examCycle = new Exam_Cycle__c(
            Name = 'Exam X', 
            Term__c = term.Id, 
            Exam_Type__c = 'Final Exam', 
            Term_Type__c = 'Regular'
        );
        insert examCycle;

        // Create program enrollment but don't create pathway status for this term
        hed__Program_Enrollment__c pe = new hed__Program_Enrollment__c();
        insert pe;

        // Create ContentDocument linked to the program enrollment
        ContentVersion cv = new ContentVersion(
            Title = 'Exam X',
            PathOnClient = 'FileX.pdf',
            VersionData = Blob.valueOf('Test content'),
            IsMajorVersion = true
        );
        insert cv;

        ContentVersion cvFetched = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = cvFetched.ContentDocumentId,
            LinkedEntityId = pe.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;

        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds(examCycle.Id);
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Should return empty list when no matching pathway status');
    }*/

    @isTest
    static void testGetFileIds_WithNoMatchingContentDocuments_ReturnsEmptyList() {
        // Create isolated test data without ContentDocumentLink
        Account acc = new Account(Name = 'Test Account 3');
        insert acc;
        
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
            Name = 'Test Program Plan 3'
        );
        insert programPlan;
        
        hed__Term__c term3 = new hed__Term__c(
            Name = 'Test Term 3',
            Program_Plan__c = programPlan.Id,
            hed__Account__c = acc.Id,
            hed__Start_Date__c = Date.today().addDays(-5),  // 5 days ago
    		hed__End_Date__c = Date.today().addDays(5)      // 5 days in future
        );
        insert term3;
        
        Exam_Cycle__c examCycle3 = new Exam_Cycle__c(
            Name = 'Test Exam Cycle 3',
            Term__c = term3.Id,
            Exam_Type__c = 'Final Exam',
            Term_Type__c = 'Regular'
        );
        insert examCycle3;
        
        hed__Program_Enrollment__c programEnrollment3 = new hed__Program_Enrollment__c();
        insert programEnrollment3;
        
        rio_ed__PE_Pathway_Status__c pathwayStatus3 = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = programEnrollment3.Id,
            rio_ed__Term__c = term3.Id
        
        );
        insert pathwayStatus3;
         ContentVersion cv = new ContentVersion(
            Title = 'Test Exam Cycle Document',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test file content'),
            IsMajorVersion = true
        );
        insert cv;
        
        // Get the ContentDocument Id
        ContentVersion insertedCV = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        
        // Create ContentDocumentLink to link the document to Program Enrollment
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = insertedCV.ContentDocumentId,
            LinkedEntityId = programEnrollment3.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
        
        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds(examCycle3.Id);
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Should return empty list when no matching content documents');
    }
    
   /* @isTest
    static void testGetFileIds_WithNonMatchingContentVersionTitle_ReturnsEmptyList() {
        // Get existing test data
        hed__Program_Enrollment__c programEnrollment = [SELECT Id FROM hed__Program_Enrollment__c LIMIT 1];
        hed__Term__c term = [SELECT Id FROM hed__Term__c LIMIT 1];
        
        // Create ContentVersion with non-matching title
        ContentVersion cv2 = new ContentVersion(
            Title = 'Different Document Name',
            PathOnClient = 'DifferentFile.pdf',
            VersionData = Blob.valueOf('Different file content'),
            IsMajorVersion = true
        );
        insert cv2;
        
        ContentVersion insertedCV2 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id LIMIT 1];
        
        ContentDocumentLink cdl2 = new ContentDocumentLink(
            ContentDocumentId = insertedCV2.ContentDocumentId,
            LinkedEntityId = programEnrollment.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl2;
        
        // Create new exam cycle with different name
        Exam_Cycle__c examCycle4 = new Exam_Cycle__c(
            Name = 'Different Exam Name',
            Term__c = term.Id,
            Exam_Type__c = 'Final Exam',
            Term_Type__c = 'Regular'
        );
        insert examCycle4;
        
        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds(examCycle4.Id);
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Should return empty list when content version title does not match');
    }
    
    @isTest
    static void testGetFileIds_WithMultipleMatchingRecords_ReturnsMultipleIds() {
        // Get existing test data
        Exam_Cycle__c examCycle = [SELECT Id FROM Exam_Cycle__c WHERE Name = 'Test Exam Cycle' LIMIT 1];
        hed__Program_Enrollment__c programEnrollment = [SELECT Id FROM hed__Program_Enrollment__c LIMIT 1];
        
        // Create additional ContentVersion with matching title pattern
        ContentVersion cv2 = new ContentVersion(
            Title = 'Test Exam Cycle Additional Document',
            PathOnClient = 'TestFile2.pdf',
            VersionData = Blob.valueOf('Test file content 2'),
            IsMajorVersion = true
        );
        insert cv2;
        
        ContentVersion insertedCV2 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id LIMIT 1];
        
        ContentDocumentLink cdl2 = new ContentDocumentLink(
            ContentDocumentId = insertedCV2.ContentDocumentId,
            LinkedEntityId = programEnrollment.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl2;
        
        Test.startTest();
        List<String> result = RecordFileDownloaderController.getfileIds(examCycle.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        // Add more specific assertions based on expected behavior
    }*/
}