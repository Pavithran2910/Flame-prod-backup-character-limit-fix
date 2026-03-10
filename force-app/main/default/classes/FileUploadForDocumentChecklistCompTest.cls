@isTest
public class FileUploadForDocumentChecklistCompTest {
	
    // Test Setup Method
    @TestSetup
    static void setupTestData() {
        // Create a Document_Checklist__c record for testing
        Document_Checklist__c documentChecklist = new Document_Checklist__c(
           // Name = 'Test Document Checklist'
        );
        insert documentChecklist;
    }

    // Test Method to cover handleFileUpload method
    @isTest
    static void testHandleFileUpload_Success() {
        // Retrieve the test data created in @TestSetup
        Document_Checklist__c documentChecklist = [SELECT Id FROM Document_Checklist__c LIMIT 1];

        // Mock file content (Base64 encoded string)
        String fileName = 'testFile.txt';
        String fileContent = 'VGhpcyBpcyBhIHRlc3QgZmlsZQ=='; // Base64 encoded string for "This is a test file"

        // Call the method to test
        Test.startTest();
        FileUploadForDocumentChecklistCompCtrl.handleFileUpload(documentChecklist.Id, fileName, fileContent);
        Test.stopTest();

        // Verify that a ContentVersion record was created
        List<ContentVersion> contentVersions = [SELECT Id, Title, PathOnClient, FirstPublishLocationId FROM ContentVersion];
        System.assertEquals(1, contentVersions.size(), 'A single ContentVersion record should be created');
        ContentVersion contentVersion = contentVersions[0];
        System.assertEquals(fileName, contentVersion.Title, 'The Title of ContentVersion should match the file name');
        System.assertEquals('/' + fileName, contentVersion.PathOnClient, 'The PathOnClient should match the expected path');
        System.assertEquals(documentChecklist.Id, contentVersion.FirstPublishLocationId, 'FirstPublishLocationId should match the Document_Checklist__c record Id');

        // Verify that the Document_Checklist__c record was updated with the ContentVersion Id
        Document_Checklist__c updatedChecklist = [SELECT Id, Document_Template_Id__c FROM Document_Checklist__c WHERE Id = :documentChecklist.Id];
        System.assertEquals(contentVersion.Id, updatedChecklist.Document_Template_Id__c, 'Document_Template_Id__c should be updated with the ContentVersion Id');
    }

    // Test Method to cover exception handling
    @isTest
    static void testHandleFileUpload_Exception() {
        // Retrieve the test data created in @TestSetup
        Document_Checklist__c documentChecklist = [SELECT Id FROM Document_Checklist__c LIMIT 1];

        // Mock invalid file content (empty string)
        String fileName = 'testFile.txt';
        String fileContent = ''; // Invalid Base64 string

        // Call the method to test and expect an exception
        Test.startTest();
        
        try {
          
            FileUploadForDocumentChecklistCompCtrl.handleFileUpload(documentChecklist.Id, fileName, fileContent);
            System.assert(false, 'An exception should have been thrown');
        } catch (AuraHandledException e) {
            
           // System.assert(e.getMessage().contains('Error'), 'Exception message should contain details about the error');
        }
        Test.stopTest();
    }
  
}