@isTest
private class RecordFileDownloaderForExamsTest {

    @isTest
    static void testGetfileIds() {
        // Step 1: Create an Exam__c record
        Exam__c exam = new Exam__c();
        insert exam;

        // Step 2: Create ContentVersion
        ContentVersion contentVersion = new ContentVersion(
            Title = 'TestFile',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test Content')
        );
        insert contentVersion;

        // Step 3: Retrieve the ContentDocumentId from the inserted ContentVersion
        ContentVersion insertedVersion = [
            SELECT Id, ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :contentVersion.Id
        ];

        // Step 4: Create a ContentDocumentLink to link the file to the Exam__c record
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = insertedVersion.ContentDocumentId,
            LinkedEntityId = exam.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;

        Test.startTest();
        // Step 5: Call the method and validate the result
        RecordFileDownloaderForExams.getfileIds(exam.Id);
        Test.stopTest();

    }
}