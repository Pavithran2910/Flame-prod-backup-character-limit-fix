@isTest
private class FileBulkDeleteControllerTest {
    
    @testSetup
    static void setupTestData() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'TestFile.txt',
            VersionData = Blob.valueOf('Sample content'),
            FirstPublishLocationId = acc.Id
        );
        insert cv;
    }

	@isTest
    static void testFileBulkDeleteControllerMethods() {
        ContentVersion insertedVersion = [SELECT Id, ContentDocumentId FROM ContentVersion LIMIT 1];
        Id documentId = insertedVersion.ContentDocumentId;

        ContentDocumentLink docLink = [SELECT LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :documentId LIMIT 1];

        Test.startTest();
        
        List<ContentDocumentLink> fileLinks = FileBulkDeleteController.getFiles(docLink.LinkedEntityId);

        FileBulkDeleteController.deleteFiles(new List<Id>{documentId});

        Test.stopTest();
    }
	
	static testMethod void testGetFiles_Exception() {
        Test.startTest();
        try {
            FileBulkDeleteController.getFiles(null);
        } catch (Exception e) {}
        Test.stopTest();
    }
    
    static testMethod void testDeleteFiles_Exception() {
        Test.startTest();
        try {
            FileBulkDeleteController.deleteFiles(new List<Id>{'069XXXXXXXXXXXX'});
        } catch (Exception e) {}
        Test.stopTest();
    }

}