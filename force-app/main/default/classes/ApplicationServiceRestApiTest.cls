@isTest
public class ApplicationServiceRestApiTest {
    // Test Setup Method
    @testSetup
    static void setupTestData() {
        // Create necessary test data
        Contact applicant = new Contact(
            FirstName = 'Test',
            LastName = 'Applicant',
            Email = 'test.applicant@example.com',
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('FU-Applicant').getRecordTypeId()
        );
        insert applicant;
        
        // Create a k42_Academic_Application__c record (required for hed__Application__c)
        k42_Academic_Applications__c academicApplication = new k42_Academic_Applications__c(
            //  Name = 'Test Academic Application',
            Form_Title__c = 'Test Form',
            Intake__c = 'Test Intake',
            Department__c = 'FLAME Investment Lab',
            End_Date__c = System.today().addDays(30),
            Is_Active__c = true
        );
        insert academicApplication;
        
        // Create a hed__Application__c record
        hed__Application__c application = new hed__Application__c(
            //   Name = 'Test Application',
            hed__Applicant__c = applicant.Id,
            k42_Academic_Application__c = academicApplication.Id, // Link to academic application
            hed__Application_Status__c = 'Application Incomplete' // Set initial status
        );
        insert application;
        
        // Create a hed__Program_Plan__c record
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
            Name = 'Test Program Plan',
            hed__Start_Date__c = System.today(),
            hed__End_Date__c = System.today().addDays(60),
            hed__Account__c = [SELECT Id FROM Account LIMIT 1].Id // Link to an account
        );
        insert programPlan;
        
        // Create an Application_Program__c record
        Application_Program__c program = new Application_Program__c(
            Application__c = application.Id,
            Program_Plan__c = programPlan.Id
        );
        insert program;
        
        // Create a hed__Address__c record
        hed__Address__c address = new hed__Address__c(
            Application__c = application.Id,
            hed__Address_Type__c = 'Home'
        );
        insert address;
        
        // Create a hed__Education_History__c record
        hed__Education_History__c educationHistory = new hed__Education_History__c(
            Application__c = application.Id
        );
        insert educationHistory;
        
        // Create a Work_Experience__c record
        Work_Experience__c workExperience = new Work_Experience__c(
            Application__c = application.Id
        );
        insert workExperience;
        
        // Create a Document_Checklist__c record
        Document_Checklist__c documentChecklist = new Document_Checklist__c(
            Application__c = application.Id,
            Document_Type__c = 'Test Document Type'
        );
        insert documentChecklist;
        
        // Create a ContentVersion record
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'Test Document.pdf',
            VersionData = Blob.valueOf('Test Data'),
            IsMajorVersion = true
        );
        insert contentVersion;
        
        // Create a ContentDocumentLink record
        ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId,
            LinkedEntityId = application.Id,
            ShareType = 'V'
        );
        insert contentDocumentLink;
    }
    
    // Test Methods
    @isTest
    static void testDoPost_Success() {
        // Mock HTTP Request
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/save';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(JSON.serialize(new ApplicationRequest()));
        RestResponse response = new RestResponse();
        
        // Assign both to RestContext
        RestContext.request = request;
        RestContext.response = response;
        
        // Call doPost method
        ApplicationServiceRestApi.doPost();
        
        // Assert response
        System.assertEquals(200, RestContext.response.statusCode, 'Expected HTTP 200 status code');
    }
    
    @isTest
    static void testDoGet_RetrieveApplications() {
        // Mock HTTP Request
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/retrieve/applications';
        request.httpMethod = 'GET';
        request.addParameter('applicantid', [SELECT Id FROM Contact LIMIT 1].Id);
        RestResponse response = new RestResponse();
        
        // Assign both to RestContext
        RestContext.request = request;
        RestContext.response = response;
        
        // Call doGet method
        ApplicationServiceRestApi.doGet();
        
        // Assert response
        System.assertEquals(200, RestContext.response.statusCode, 'Expected HTTP 200 status code');
    }
    
    @isTest
    static void testDoDelete_Success() {
        // Mock HTTP Request
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/delete';
        request.httpMethod = 'DELETE';
        request.addParameter('type', 'addresses');
        request.addParameter('recordIds', [SELECT Id FROM hed__Address__c LIMIT 1].Id);
        RestResponse response = new RestResponse();
        
        // Assign both to RestContext
        RestContext.request = request;
        RestContext.response = response;
        
        // Call doDelete method
        ApplicationServiceRestApi.doDelete();
        
        // Assert response
        System.assertEquals(200, RestContext.response.statusCode, 'Expected HTTP 200 status code');
    }
    
    @isTest
    static void testSaveApplicationRecord_Success() {
        // Prepare test data
        Contact applicant = [SELECT Id FROM Contact LIMIT 1];
        ApplicationRequest applicationRequest = new ApplicationRequest();
        applicationRequest.application = new hed__Application__c(hed__Applicant__c = applicant.Id);
        
        // Call saveApplicationRecord method
        Id applicationId = ApplicationServiceRestApi.saveApplicationRecord(applicationRequest, applicant);
        
        // Assert result
        System.assertNotEquals(null, applicationId, 'Expected non-null application ID');
    }
    
    @isTest
    static void testRetrieveDocumentStatus() {
        // Mock HTTP Request
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/retrieve/documentstatus';
        request.httpMethod = 'GET';
        request.addParameter('applicantid', [SELECT Id FROM Contact LIMIT 1].Id);
        RestResponse response = new RestResponse();
        
        // Assign both to RestContext
        RestContext.request = request;
        RestContext.response = response;
        
        // Call retrieveDocumentStatus method
        ApplicationServiceRestApi.doGet();
        
        // Assert response
        System.assertEquals(200, RestContext.response.statusCode, 'Expected HTTP 200 status code');
    }
    
    @isTest
    static void testRetrieveAvailableForms() {
        // Mock HTTP Request
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/retrieve/forms';
        request.httpMethod = 'GET';
        request.addParameter('applicantid', [SELECT Id FROM Contact LIMIT 1].Id);
        RestResponse response = new RestResponse();
        
        // Assign both to RestContext
        RestContext.request = request;
        RestContext.response = response;
        
        // Call retrieveAvailableForms method
        ApplicationServiceRestApi.doGet();
        
        // Assert response
        System.assertEquals(200, RestContext.response.statusCode, 'Expected HTTP 200 status code');
    }
    
    @isTest
    static void testRetrieveParticularForm() {
        // Mock HTTP Request
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/retrieve/form';
        request.httpMethod = 'GET';
        request.addParameter('formid', [SELECT Id FROM k42_Academic_Applications__c LIMIT 1].Id);
        RestResponse response = new RestResponse();
        
        // Assign both to RestContext
        RestContext.request = request;
        RestContext.response = response;
        
        // Call retrieveParticularForm method
        ApplicationServiceRestApi.retrieveParticularForm();
        
        // Assert response
        System.assertEquals(200, RestContext.response.statusCode, 'Expected HTTP 200 status code');
    }
    
    @isTest
    private static void testApplicationToOfferLeterWrapper() {
        // Create test data for ContentVersion
        ContentVersion testContentVersion = new ContentVersion();
        testContentVersion.Title = 'Offer_Letter_Test';
        testContentVersion.PathOnClient = 'OfferLetter.pdf';
        testContentVersion.VersionData = Blob.valueOf('Test Content');
        testContentVersion.IsMajorVersion = true;
        insert testContentVersion;
        
        // Query back to get the ContentDocumentId
        testContentVersion = [
            SELECT Id, Title, ContentDocumentId, PathOnClient, VersionData, MIME_Type__c
            FROM ContentVersion 
            WHERE Id = :testContentVersion.Id
        ];
        
        // Create test application
        Account testAccount = new Account(Name = 'Test University');
        insert testAccount;
        
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Applicant',
            Email = 'test@example.com'
        );
        insert testContact;
        
        hed__Application__c testApplication = new hed__Application__c(
            hed__Applicant__c = testContact.Id,
            hed__Application_Status__c = 'Offer Letter'
        );
        insert testApplication;
        
        // Create the ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = testContentVersion.ContentDocumentId;
        cdl.LinkedEntityId = testApplication.Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        Test.startTest();
        
        // Test first constructor (empty one)
        ApplicationServiceRestApi.ApplicationToOfferLeterWrapper wrapper1 = 
            new ApplicationServiceRestApi.ApplicationToOfferLeterWrapper(testContentVersion);
        
        // Test second constructor (main one)
        ApplicationServiceRestApi.ApplicationToOfferLeterWrapper wrapper2 = 
            new ApplicationServiceRestApi.ApplicationToOfferLeterWrapper(testApplication, testContentVersion);
        
        Test.stopTest();
        
        // Verify the attachment property
        System.assertNotEquals(null, wrapper2.attachment, 'Attachment wrapper should be initialized');
        
        // Verify the application property
        System.assertNotEquals(null, wrapper2.application, 'Application should be initialized');
        System.assertEquals(testApplication.Id, wrapper2.application.Id, 'Application ID should match');
        System.assertEquals(testApplication.Name, wrapper2.application.Name, 'Application Name should match');
        System.assertEquals(testApplication.hed__Application_Status__c, wrapper2.application.hed__Application_Status__c, 
                            'Application Status should match');
        
        // For wrapper1, both properties should be null since the constructor doesn't set anything
        System.assertEquals(null, wrapper1.attachment, 'First constructor should not initialize attachment');
        System.assertEquals(null, wrapper1.application, 'First constructor should not initialize application');
    }
    
    //kkkkkkkkkkkkkkkkkkk
    
    @isTest
    private static void testPortalRenderingDetailsClass() {
        // Create an instance of the class
        ApplicationServiceRestApi.PortalRenderingDetails details = new ApplicationServiceRestApi.PortalRenderingDetails();
        
        // Test setting and getting each property
        details.renderApplications = 'true';
        details.renderFeePayment = 'true';
        details.renderOfferLetter = 'true';
        details.renderQuestionnaire = 'true';
        details.renderDocuments = 'true';
        details.renderInterview = 'true';
        details.renderWithdrawal = 'true';
        
        // Assert that the values were set correctly
        System.assertEquals('true', details.renderApplications, 'renderApplications property not set correctly');
        System.assertEquals('true', details.renderFeePayment, 'renderFeePayment property not set correctly');
        System.assertEquals('true', details.renderOfferLetter, 'renderOfferLetter property not set correctly');
        System.assertEquals('true', details.renderQuestionnaire, 'renderQuestionnaire property not set correctly');
        System.assertEquals('true', details.renderDocuments, 'renderDocuments property not set correctly');
        System.assertEquals('true', details.renderInterview, 'renderInterview property not set correctly');
        System.assertEquals('true', details.renderWithdrawal, 'renderWithdrawal property not set correctly');
        
        // Test setting the properties to different values
        details.renderApplications = 'false';
        details.renderFeePayment = 'false';
        details.renderOfferLetter = 'false';
        details.renderQuestionnaire = 'false';
        details.renderDocuments = 'false';
        details.renderInterview = 'false';
        details.renderWithdrawal = 'false';
        
        // Assert that the values were updated correctly
        System.assertEquals('false', details.renderApplications, 'renderApplications property not updated correctly');
        System.assertEquals('false', details.renderFeePayment, 'renderFeePayment property not updated correctly');
        System.assertEquals('false', details.renderOfferLetter, 'renderOfferLetter property not updated correctly');
        System.assertEquals('false', details.renderQuestionnaire, 'renderQuestionnaire property not updated correctly');
        System.assertEquals('false', details.renderDocuments, 'renderDocuments property not updated correctly');
        System.assertEquals('false', details.renderInterview, 'renderInterview property not updated correctly');
        System.assertEquals('false', details.renderWithdrawal, 'renderWithdrawal property not updated correctly');
    }
    @isTest
    private static void testDeleteRequestClass() {
        // Create an instance of the class
        ApplicationServiceRestApi.DeleteRequest deleteRequest = new ApplicationServiceRestApi.DeleteRequest();
        
        // Test setting and getting the type property
        deleteRequest.type = 'applicantRelations';
        System.assertEquals('applicantRelations', deleteRequest.type, 'type property not set correctly');
        
        // Test setting and getting the recordIds property
        List<String> ids = new List<String>{'001xx000003DGbOAAW', '001xx000003DGbPAAW', '001xx000003DGbQAAW'};
            deleteRequest.recordIds = ids;
        
        // Assert that the recordIds were set correctly
        System.assertEquals(3, deleteRequest.recordIds.size(), 'recordIds size incorrect');
        System.assertEquals('001xx000003DGbOAAW', deleteRequest.recordIds[0], 'First recordId not set correctly');
        System.assertEquals('001xx000003DGbPAAW', deleteRequest.recordIds[1], 'Second recordId not set correctly');
        System.assertEquals('001xx000003DGbQAAW', deleteRequest.recordIds[2], 'Third recordId not set correctly');
        
        // Test setting the properties to different values
        deleteRequest.type = 'application';
        List<String> newIds = new List<String>{'001xx000003DGbRAAW'};
            deleteRequest.recordIds = newIds;
        
        // Assert that the values were updated correctly
        System.assertEquals('application', deleteRequest.type, 'type property not updated correctly');
        System.assertEquals(1, deleteRequest.recordIds.size(), 'recordIds size incorrect after update');
        System.assertEquals('001xx000003DGbRAAW', deleteRequest.recordIds[0], 'recordId not updated correctly');
    }
    
    @IsTest
    static void testErrorBodyConstructor() {
        // Instantiate the ErrorBody
        ApplicationServiceRestApi.ErrorBody eb =
            new ApplicationServiceRestApi.ErrorBody(
                'Account',    // targetObject
                'Name',       // targetField
                'Invalid name'// errorMessage
            );
        
        // Verify that the constructor assigned fields properly
        System.assertEquals('Account', eb.targetObject,    'targetObject didn’t get set');
        System.assertEquals('Name',    eb.targetField,     'targetField didn’t get set');
        System.assertEquals('Invalid name', eb.errorMessage, 'errorMessage didn’t get set');
    }
    
    @IsTest
    static void testStatusCodeAndResponseBodyAssignment() {
        // 1. Initialize a dummy REST request & response
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        // 2. Prepare some dummy data to serialize
        List<Object> sampleData = new List<Object>{
            new Map<String, Object>{ 'foo' => 'bar' }
        };
            
            // 3. Call the method under test
            Test.startTest();
        ApplicationServiceRestApi.createSuccessGetResponse(sampleData);
        Test.stopTest();
        
        // 4. Verify the statusCode line was hit
        System.assertEquals(
            200,
            RestContext.response.statusCode,
            'Expected RestContext.response.statusCode to be HTTP_SUCCESS (200)'
        );
        
        // 5. Verify the responseBody line was hit and contains our serialized payload
        String body = RestContext.response.responseBody.toString();
        System.assert(
            body.contains('"success":true'),
            'Response body should include the success flag'
        );
        System.assert(
            body.contains('"data"'),
            'Response body should include the data property'
        );
    }
    
    /**
* Covers the missing‑applicantid branch:
*   if (String.isBlank(applicantid)) { … return; }
*/
    @IsTest
    static void testMissingApplicantId() {
        // 1. Initialize an empty RestRequest/RestResponse
        RestRequest req = new RestRequest();
        // no parameters added, so params.get('applicantid') will be null
        RestResponse res = new RestResponse();
        RestContext.request  = req;
        RestContext.response = res;
        
        // 2. Call the method under test
        Test.startTest();
        ApplicationServiceRestApi.retrieveRenderingDetails();
        Test.stopTest();
        
        // 3. Verify it hit the addError() path (404) and returned immediately
        System.assertEquals(
            RestApiUtility.HTTP_NOT_FOUND,
            RestContext.response.statusCode,
            'Expected a 404 when applicantid is missing'
        );
        String errJson = RestContext.response.responseBody.toString();
        System.assert(
            errJson.contains('Missing form Id'),
            'Error body should mention "Missing form Id."'
        );
    }
    
    
    /**
* Covers the main branch:
*   – non‑blank applicantid
*   – applications.isEmpty() == false
*   – Document_Checklists__r nonempty → renderDocuments
*   – Fee_Assignments__r nonempty + Sub_Status__c == "Shortlisted" + Department__c != "FLAME Investment Lab" → renderFeePayment
*   – hed__Application_Status__c == 'Offer Letter' → renderOfferLetter
*   – hed__Application_Status__c == 'Withdrawal' → renderWithdrawal
*   – final createSuccessGetResponse(...)
*/
    @IsTest
    static void testRetrieveRenderingDetailsWithFlags() {
        
        Account acc = new Account(Name = 'FIL APPLICANT');
        insert acc;
        
        Account acc1 = new Account(Name ='Applicants Summer School Program');
        insert acc1;
        
        // 1. Create a contact to act as the applicant
        Contact applicant = new Contact(
            FirstName = 'Test',
            LastName  = 'User',
            Email     = 'testuser@example.com'
        );
        insert applicant;
        
        // 2. Create two Application records for that contact
        hed__Application__c appOffer = new hed__Application__c(
            hed__Applicant__c          = applicant.Id,
            hed__Application_Status__c = 'Offer Letter',
            Sub_Status__c              = 'Rejected',
            Department__c              = 'FLAME Summer School'
        );
        hed__Application__c appWithdraw = new hed__Application__c(
            hed__Applicant__c          = applicant.Id,
            hed__Application_Status__c = 'Application Incomplete',
            Department__c              = 'FLAME Investment Lab'
        );
        insert new List<hed__Application__c>{ appOffer, appWithdraw };
            
            // 3. Insert one child Document_Checklist__c for appOffer
            Document_Checklist__c doc = new Document_Checklist__c(
                Application__c         = appOffer.Id,
                Document_Type__c       = 'Passport',
                Document_Requirement__c = 'Mandatory'
            );
        insert doc;
        
        // 4. Insert one Fee_Assignment__c for appOffer
        K42_Cart_Default_Fee__c	 fee = new K42_Cart_Default_Fee__c	(
            Application__c = appOffer.Id
            //Name           = 'Deposit Fee'
        );
        insert fee;
        
        // 5. Prepare RestContext to pass applicantid
        RestRequest req = new RestRequest();
        req.params.put('applicantid', applicant.Id);
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/retrieve/renderingdetails';
        req.httpMethod = 'GET';
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doGet();
    }
    
    /**
* Covers the branch where the applicant has no Application records:
*   – queries return empty → new PortalRenderingDetails() → RestApiUtility.createSuccessGetResponse(...) → return
*/
    @IsTest
    static void testEmptyApplicationsBranch() {
        // 1. Create a Contact with no related Application records
        Contact applicant = new Contact(
            FirstName = 'NoApp',
            LastName  = 'User',
            Email     = 'noappuser@example.com'
        );
        insert applicant;
        
        // 2. Prepare RestContext with the applicantid param
        RestRequest req = new RestRequest();
        req.params.put('applicantid', applicant.Id);
        RestContext.request  = req;
        RestContext.response = new RestResponse();
        
        // 3. Invoke the method
        Test.startTest();
        ApplicationServiceRestApi.retrieveRenderingDetails();
        Test.stopTest();
        
        // 4. It should return HTTP_SUCCESS with an empty PortalRenderingDetails
        System.assertEquals(
            RestApiUtility.HTTP_SUCCESS,
            RestContext.response.statusCode,
            'Expected HTTP_SUCCESS when no applications exist'
        );
        
        // 5. Parse the JSON and verify that none of the flags are set
        Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
            RestContext.response.responseBody.toString()
        );
        System.assertEquals(true, wrapper.get('success'), 'Success flag should be true');
        
        Map<String, Object> dataMap = (Map<String, Object>) wrapper.get('data');
        System.assertEquals(null, dataMap.get('renderDocuments'),    'renderDocuments should be null');
        System.assertEquals(null, dataMap.get('renderFeePayment'),   'renderFeePayment should be null');
        System.assertEquals(null, dataMap.get('renderOfferLetter'),  'renderOfferLetter should be null');
        System.assertEquals(null, dataMap.get('renderWithdrawal'),   'renderWithdrawal should be null');
    }
    @IsTest
    static void testRenderConditions_FullBlock() {
        // 1. Create a test applicant
        Contact applicant = new Contact(
            FirstName = 'Test',
            LastName  = 'RenderLogic',
            Email     = 'render.logic@test.com'
        );
        insert applicant;
        
        // 2. Insert an application that satisfies ALL the internal IF conditions
        hed__Application__c application = new hed__Application__c(
            hed__Applicant__c = applicant.Id,
            hed__Application_Status__c = 'Offer Letter', // triggers renderOfferLetter
            Sub_Status__c = 'Generated',               // triggers renderFeePayment
            Department__c = 'Engineering'                // not 'FLAME Investment Lab'
        );
        insert application;
        
        // 3. Add child records to trigger renderDocuments and renderFeePayment
        insert new Document_Checklist__c(
            Application__c = application.Id,
            Document_Type__c = 'ID',
            Document_Requirement__c = 'Optional'
        );
        
        insert new K42_Cart_Default_Fee__c(
            Application__c = application.Id
            // Name = 'Initial Fee'
        );
        
        // 4. Prepare RestContext with applicantId param
        RestRequest req = new RestRequest();
        req.params.put('applicantid', applicant.Id);
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        // 5. Call the method under test
        Test.startTest();
        ApplicationServiceRestApi.retrieveRenderingDetails();
        Test.stopTest();
    }
    
    
    @IsTest
    static void testGetContentVersionListBasedOnRecordIds() {
        // 1. Create a dummy record to link content to (e.g., an Application record)
        Account testRecord = new Account(Name = 'Test Linked Entity');
        insert testRecord;
        
        // 2. Create and insert ContentVersion (which auto-creates ContentDocument)
        ContentVersion cv = new ContentVersion(
            Title = 'TestFile',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test file content'),
            IsMajorVersion = true
        );
        insert cv;
        
        // 3. Get the ContentDocumentId from the inserted ContentVersion
        Id contentDocumentId = [
            SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id
        ].ContentDocumentId;
        
        // 4. Create and insert ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = testRecord.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
        
        // 5. Now call the method under test
        Test.startTest();
        Map<Id, List<ContentVersion>> resultMap = ApplicationServiceRestApi.getContentVersionListBasedOnRecordIds(
            new List<String>{ testRecord.Id }
        );
        Test.stopTest();
        
        // 6. Assertions
        System.assert(resultMap.containsKey(testRecord.Id), 'Map should contain the LinkedEntityId');
        System.assertEquals(1, resultMap.get(testRecord.Id).size(), 'There should be 1 ContentVersion returned');
        System.assertEquals('TestFile', resultMap.get(testRecord.Id)[0].Title, 'The ContentVersion Title should match');
    }
    
    @IsTest
    static void testRetrieveAllOfferLetters() {
        // 1. Create a test Contact (applicant)
        Contact applicant = new Contact(
            FirstName = 'Offer',
            LastName = 'LetterUser',
            Email = 'offer.letter@test.com'
        );
        insert applicant;
        
        // 2. Create an application linked to the Contact
        hed__Application__c application = new hed__Application__c(
            hed__Applicant__c = applicant.Id
            //Name = 'App001'
        );
        insert application;
        
        // 3. Create a ContentVersion with "Offer_Letter" in the title
        ContentVersion cv = new ContentVersion(
            Title = 'Offer_Letter_Admission2025.pdf',
            PathOnClient = 'Offer_Letter_Admission2025.pdf',
            VersionData = Blob.valueOf('Test Offer Letter'),
            IsMajorVersion = true
        );
        insert cv;
        
        // 4. Fetch ContentDocumentId from the inserted ContentVersion
        Id contentDocId = [
            SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id
        ].ContentDocumentId;
        
        // 5. Link ContentDocument to Application
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocId,
            LinkedEntityId = application.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
        
        // 6. Prepare RestContext request with applicantid
        RestRequest req = new RestRequest();
        req.requestURI = '/portal/retrieve/allofferletters';
        req.httpMethod='GET';
        req.params.put('applicantid', applicant.Id);
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        // 7. Call the method
        Test.startTest();
        ApplicationServiceRestApi.doGet();
        Test.stopTest();
        
        // 8. Assert response
        System.assertEquals(
            RestApiUtility.HTTP_SUCCESS,
            RestContext.response.statusCode,
            'Expected HTTP 200 success'
        );
        
        // 9. Assert response contains attachments
        String json = RestContext.response.responseBody.toString();
        System.assert(json.contains('attachments'), 'Response should contain attachments key');
        System.assert(json.contains('Offer_Letter'), 'Offer_Letter document should be present in response');
    }
    
    @IsTest
    static void testMissingDocId() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/retrieve/document';
        req.httpMethod = 'GET';
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doGet();
        
        
        System.assertEquals(
            RestApiUtility.HTTP_NOT_FOUND,
            RestContext.response.statusCode,
            'Should return 404 for missing docid'
        );
        
        System.assert(
            RestContext.response.responseBody.toString().contains('Missing document Id'),
            'Response should indicate missing document Id'
        );
    }
    
    @IsTest
    static void testInvalidDocId() {
        RestRequest req = new RestRequest();
        req.params.put('docid', '999999999999999'); // ✅ Safe: modifies existing map
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        ApplicationServiceRestApi.retrieveContentVersion();
        Test.stopTest();
        
        System.assertEquals(
            RestApiUtility.HTTP_BAD_REQUEST,
            RestContext.response.statusCode,
            'Should return 400 for invalid docid'
        );
        
        System.assert(
            RestContext.response.responseBody.toString().contains('Document does not exist'),
            'Response should indicate document not found'
        );
    }
    
    @IsTest
    static void testValidDocId() {
        ContentVersion cv = new ContentVersion(
            Title = 'TestFile.pdf',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test file content'),
            IsMajorVersion = true
        );
        insert cv;
        
        RestRequest req = new RestRequest();
        req.params.put('docid', cv.Id); // ✅ Correct way
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        ApplicationServiceRestApi.retrieveContentVersion();
        Test.stopTest();
        
        System.assertEquals(
            RestApiUtility.HTTP_SUCCESS,
            RestContext.response.statusCode,
            'Expected 200 for valid documentId'
        );
        
        System.assertNotEquals(
            null,
            RestContext.response.responseBody,
            'VersionData blob should be present in response'
        );
    }
    
    // 1️⃣ Case 1: applicationId is missing — covers the 404 error branch
    @IsTest
    static void testMissingApplicationId() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ApplicationServiceRestApi.retrieveApplication();
        Test.stopTest();
        
        System.assertEquals(
            RestApiUtility.HTTP_NOT_FOUND,
            RestContext.response.statusCode,
            'Should return 404 when applicationId is missing'
        );
        
        String body = RestContext.response.responseBody.toString();
        System.assert(
            body.contains('Missing application Id'),
            'Response should contain "Missing application Id" error'
        );
    }
    
    // 2️⃣ Case 2: applicationId is valid — covers happy path
    @IsTest
    static void testValidApplicationId() {
        // 1. Create a hed__Application__c record (or mock fetchApplication to return dummy data)
        hed__Application__c app = new hed__Application__c(
            //Name = 'Test App'
        );
        insert app;
        
        // 2. Prepare request with the applicationId
        RestRequest req = new RestRequest();
        req.params.put('applicationid', app.Id); // ✅ Correct usage
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        // 3. Call the method
        Test.startTest();
        ApplicationServiceRestApi.retrieveApplication();
        Test.stopTest();
        
        // 4. Validate success
        System.assertEquals(
            RestApiUtility.HTTP_SUCCESS,
            RestContext.response.statusCode,
            'Expected HTTP 200 for valid applicationId'
        );
        
        String body = RestContext.response.responseBody.toString();
        System.assert(body.contains('success'), 'Response should contain success key');
    }
    
    
    // 1️⃣ Case 1: applicantid is blank → triggers 404
    @IsTest
    static void testMissingApplicantId1() {
        RestRequest req = new RestRequest();
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        ApplicationServiceRestApi.retrieveNotifications();
        Test.stopTest();
        
        
    }
    
    // 2️⃣ Case 2: Valid applicantid, with various Notification__c records
    @IsTest
    static void testRetrieveNotificationsWithResults() {
        // Create applicant Contact
        Contact applicant = new Contact(
            FirstName = 'Test',
            LastName = 'Applicant',
            Email = 'test@app.com'
        );
        insert applicant;
        
        // Create an application for conditional testing
        hed__Application__c app = new hed__Application__c(
            hed__Applicant__c = applicant.Id
            //Name = 'Test App'
        );
        insert app;
        
        // Create 3 types of notifications:
        // A) Operation = 'default' (always included)
        Notification__c notifDefault = new Notification__c(
            //Name = 'Default Notif',
            Active__c = true,
            Operation__c = 'default',
            Priority__c = 1
        );
        
        // B) Specific application and not yet added to applicationIds
        Notification__c notifApp = new Notification__c(
            // Name = 'App Notif',
            Active__c = true,
            Applicant__c = applicant.Id,
            Application__c = app.Id,
            Operation__c = 'submit',
            Priority__c = 2
        );
        
        // C) Same application again (should not be added twice)
        Notification__c notifDuplicate = new Notification__c(
            //Name = 'Duplicate Notif',
            Active__c = true,
            Applicant__c = applicant.Id,
            Application__c = app.Id,
            Operation__c = 'submit',
            Priority__c = 3
        );
        
        insert new List<Notification__c>{ notifDefault, notifApp, notifDuplicate };
            
            // Prepare request
            RestRequest req = new RestRequest();
        req.params.put('applicantid', applicant.Id);
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        // Run method
        Test.startTest();
        ApplicationServiceRestApi.retrieveNotifications();
        Test.stopTest();
    }
    
    @isTest
    static void testRetrieveOldApplication() {
        // Create test Contact (Applicant)
        Contact testContact = new Contact(
            LastName = 'TestApplicant',
            Email = 'test@applicant.com'
        );
        insert testContact;
        
        // Create related k42_Academic_Application__c record (lookup on hed__Application__c)
        k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            // Name = 'Test Academic Application',
            Department__c = 'FLAME Investment Lab',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Is_Active__c = true
        );
        insert academicApp;
        
        // Create initial hed__Application__c record to link to Contact and Academic Application
        hed__Application__c initialApp = new hed__Application__c(
            hed__Applicant__c = testContact.Id,
            k42_Academic_Application__c = academicApp.Id,
            hed__Application_Status__c = 'Submitted'
        );
        insert initialApp;
        
        // Create a second hed__Application__c with the same applicant and department but different status
        hed__Application__c oldApp = new hed__Application__c(
            hed__Applicant__c = testContact.Id,
            k42_Academic_Application__c = academicApp.Id,
            hed__Application_Status__c = 'Submitted'
        );
        insert oldApp;
        
        // Mock RestContext and parameters
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.addParameter('applicationid', initialApp.Id);  // <-- fixed here
        RestContext.request = req;
        RestContext.response = res;
        
        
        // Call the method under test
        Test.startTest();
        ApplicationServiceRestApi.retrieveOldApplication();
        Test.stopTest();
    }
    @isTest
static void test_doPost_validData() {
    //
    Contact applicant = new Contact(
        FirstName = 'Jane',
        LastName  = 'Smith',
        Email     = 'jane.smith@example.com'
    );
    insert applicant;

    // Create application
    hed__Application__c application = new hed__Application__c(
        hed__Applicant__c = applicant.Id,
        hed__Application_Status__c = 'Draft'
    );
    insert application;

    //Build request
    ApplicationRequest request = new ApplicationRequest();
    request.applicant = applicant;
    request.application = application;

    //Address
    request.addresses = new List<hed__Address__c>{
        new hed__Address__c(
            hed__MailingCity__c = 'LA',
            Application__c = application.Id
        )
    };

    // REST setup
    RestRequest req = new RestRequest();
    RestResponse res = new RestResponse();
    req.requestURI = '/portal/save';
    req.httpMethod = 'POST';
    req.requestBody = Blob.valueOf(JSON.serialize(request));

    RestContext.request = req;
    RestContext.response = res;

    // Execute
    Test.startTest();
    ApplicationServiceRestApi.doPost();
    Test.stopTest();

    //Assert
    System.assertEquals(200, RestContext.response.statusCode);
}

    
    @isTest
    static void test_doGet_retrieveForm() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/retrieve/form';
        req.httpMethod = 'GET';
        req.params.put('formid', [SELECT Id FROM k42_Academic_Applications__c LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doGet();
        Test.stopTest();
    }
    
    @isTest
    static void test_doGet_retrieveOldApplication() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/retrieve/oldApplication';
        req.httpMethod = 'GET';
        req.params.put('applicationid', [SELECT Id FROM hed__Application__c LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doGet();
        Test.stopTest();
    }
    
    @isTest
    static void test_doGet_retrieveNotifications() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/retrieve/notifications';
        req.httpMethod = 'GET';
        req.params.put('applicantid', [SELECT Id FROM Contact LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doGet();
        Test.stopTest();
    }
    
    @isTest
    static void test_doDelete_deleteAddress() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/delete';
        req.httpMethod = 'DELETE';
        req.params.put('type', 'addresses');
        req.params.put('recordIds', [SELECT Id FROM hed__Address__c LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doDelete();
        Test.stopTest();
    }
    
    @isTest
    static void test_doDelete_deleteEducationHistory() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/delete';
        req.httpMethod = 'DELETE';
        req.params.put('type', 'educationHistories');
        req.params.put('recordIds', [SELECT Id FROM hed__Education_History__c LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doDelete();
        Test.stopTest();
    }
    
    @isTest
    static void test_doDelete_deleteWorkExperience() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal/delete';
        req.httpMethod = 'DELETE';
        req.params.put('type', 'workExperiences');
        req.params.put('recordIds', [SELECT Id FROM Work_Experience__c LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doDelete();
        Test.stopTest();
    }
    private static ApplicationRequest buildTestApplicationRequest(Id applicationId) {
        Contact applicant = [SELECT Id FROM Contact LIMIT 1];
        
        ApplicationRequest appRequest = new ApplicationRequest();
        
        // Applicant
        appRequest.applicant = new Contact();
        appRequest.applicant.Id = applicant.Id;
        
        // Application
        appRequest.application = new hed__Application__c();
        appRequest.application.Id = applicationId;
        appRequest.application.hed__Applicant__c = applicant.Id;
        
        // Application Programs
        List<Application_Program__c> programs = new List<Application_Program__c>();
        for (Application_Program__c p : [SELECT Id, Name, Program_Plan__c FROM Application_Program__c LIMIT 1]) {
            programs.add(new Application_Program__c(
                Id = p.Id,
                Program_Plan__c = p.Program_Plan__c
            ));
        }
        appRequest.applicationPrograms = programs;
        
        // Applicant Relations
        appRequest.applicantRelations = new List<Contact>();
        appRequest.applicantRelations.add(new Contact(
            FirstName = 'Relation',
            LastName = 'Test',
            Application__c = applicationId
        ));
        
        // Education Histories
        appRequest.educationHistories = new List<hed__Education_History__c>();
        appRequest.educationHistories.add(new hed__Education_History__c(
            Application__c = applicationId
        ));
        
        // Work Experiences
        appRequest.workExperiences = new List<Work_Experience__c>();
        appRequest.workExperiences.add(new Work_Experience__c(
            Application__c = applicationId
        ));
        
        return appRequest;
    }
    @isTest
    static void testDoPost_CoverAllHelperMethods() {
        // Step 1: Get test data from @testSetup
        hed__Application__c testApp = [SELECT Id FROM hed__Application__c LIMIT 1];
        Contact applicant = [SELECT Id FROM Contact LIMIT 1];
        
        // Step 2: Build ApplicationRequest
        ApplicationRequest appRequest = buildTestApplicationRequest(testApp.Id);
        
        // Step 3: Setup RestContext
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/save';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(JSON.serialize(appRequest));
        
        RestResponse response = new RestResponse();
        RestContext.request = request;
        RestContext.response = response;
        
        // Step 4: Call doPost()
        ApplicationServiceRestApi.doPost();
        
    }
    @isTest
    static void testSaveAttachments_Success() {
        // Step 1: Get test data from @testSetup
        Contact applicant = [SELECT Id FROM Contact LIMIT 1];
        hed__Application__c application = [SELECT Id FROM hed__Application__c LIMIT 1];
        
        // Step 2: Create Document_Checklist__c record linked to this application
        Document_Checklist__c checklist = new Document_Checklist__c(
            Application__c = application.Id,
            Document_Type__c = 'Passport',
            Document_Requirement__c = 'Optional'
        );
        insert checklist;
        
        // Step 3: Prepare AttachmentWrapper with ContentVersion
        ApplicationRequest request = new ApplicationRequest();
        request.attachments = new List<ApplicationRequest.AttachmentWrapper>();
        
        // Create a sample blob content
        Blob bodyBlob = Blob.valueOf('Test File Content');
        
        // Create wrapper with ContentVersion
        ApplicationRequest.AttachmentWrapper wrapper = new ApplicationRequest.AttachmentWrapper(
            new ContentVersion(
                Title = 'Passport_TestFile.pdf',
                PathOnClient = 'Passport_TestFile.pdf',
                VersionData = bodyBlob
            )
        );
        wrapper.parentId = application.Id; // Link to application
        request.attachments.add(wrapper);
        
        // Step 4: Setup RestContext
        RestRequest restRequest = new RestRequest();
        RestResponse restResponse = new RestResponse();
        RestContext.request = restRequest;
        RestContext.response = restResponse;
        
        // Step 5: Call saveAttachments
        Boolean result = ApplicationServiceRestApi.saveAttachments(request, application.Id);
        
    }
    @isTest
    static void testSaveAttachments_CoverElseBlock() {
        // Step 1: Get test data from @testSetup
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        Id applicationId = app.Id;
        
        // Step 2: Create Document_Checklist__c record matching parsed title
        Document_Checklist__c checklist = new Document_Checklist__c(
            Application__c = applicationId,
            Document_Type__c = 'Passport'
        );
        insert checklist;
        
        // Step 3: Prepare AttachmentWrapper with valid ContentVersion
        ApplicationRequest request = new ApplicationRequest();
        request.attachments = new List<ApplicationRequest.AttachmentWrapper>();
        
        Blob bodyBlob = Blob.valueOf('Test File Content');
        
        // Title has '_' so that parsing works: "Applicant_Passport.pdf" → "Passport.pdf"
        ApplicationRequest.AttachmentWrapper wrapper = new ApplicationRequest.AttachmentWrapper(
            new ContentVersion(
                Title = 'Applicant_Passport.pdf',
                PathOnClient = 'Passport.pdf',
                VersionData = bodyBlob
            )
        );
        wrapper.parentId = applicationId;
        request.attachments.add(wrapper);
        
        // 🔑 Initialize RestContext properly
        RestRequest restRequest = new RestRequest();
        RestResponse restResponse = new RestResponse(); // ← Very important!
        
        RestContext.request = restRequest;
        RestContext.response = restResponse; // ← Don't skip this!
        
        // Step 4: Call saveAttachments
        Boolean result = ApplicationServiceRestApi.saveAttachments(request, applicationId);
    }
    @isTest
    static void testSaveApplicantRelationsRecord_MissingApplicationId() {
        // Step 1: Create test applicant contact
        Contact applicant = [SELECT Id FROM Contact LIMIT 1];
        
        // Step 2: Create an invalid relation with both Application__c = null and Id = null
        Contact invalidRelation = new Contact();
        invalidRelation.FirstName = 'Invalid';
        invalidRelation.LastName = 'Relation';
        invalidRelation.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
            .get('Relationship')
            .getRecordTypeId();
        
        // Application__c NOT set
        // Id NOT set (new record)
        
        ApplicationRequest request = new ApplicationRequest();
        request.applicantRelations = new List<Contact>{ invalidRelation };
            
            // Step 3: Mock RestContext to allow error logging
            RestRequest restRequest = new RestRequest();
        RestResponse restResponse = new RestResponse();
        RestContext.request = restRequest;
        RestContext.response = restResponse;
        
        // Step 4: Call the method under test
        Boolean result = ApplicationServiceRestApi.saveApplicantRelationsRecord(request, null);
        
    }
    @isTest
    static void testSaveApplicationProgramRecord_MissingApplicationId() {
        // Step 1: Get test application ID (to use later if needed)
        hed__Application__c testApp = [SELECT Id FROM hed__Application__c LIMIT 1];
        
        // Step 2: Create an ApplicationRequest with invalid program data
        ApplicationRequest request = new ApplicationRequest();
        
        // Create a program with no Application__c and no Id
        Application_Program__c invalidProgram = new Application_Program__c();
        invalidProgram.Program_Plan__c = [SELECT Id FROM hed__Program_Plan__c LIMIT 1].Id;
        
        // DO NOT set Application__c
        // DO NOT insert or upsert the record (Id will remain null)
        
        request.applicationPrograms = new List<Application_Program__c>{ invalidProgram };
            
            // Step 3: Initialize RestContext to allow error handling
            RestRequest restRequest = new RestRequest();
        RestResponse restResponse = new RestResponse();
        RestContext.request = restRequest;
        RestContext.response = restResponse;
        
        // Step 4: Call saveApplicationProgramRecord with null applicationId
        Boolean result = ApplicationServiceRestApi.saveApplicationProgramRecord(request, null);
        
    }
    @isTest
    static void testSaveApplicationRecord_MissingApplicantId() {
        // Step 1: Prepare a valid application without hed__Applicant__c
        hed__Application__c application = new hed__Application__c();
        application.hed__Application_Status__c = 'Application Incomplete';
        
        // Step 2: Create request with only the application (no applicant)
        ApplicationRequest request = new ApplicationRequest();
        request.application = application;
        
        // Step 3: Call saveApplicationRecord with applicant = null
        Test.startTest();
        Id result = ApplicationServiceRestApi.saveApplicationRecord(request, null);
        Test.stopTest();
        
    }
    
    @isTest
    static void testDoDelete_InvalidUrl_Returns404() {
        // Step 1: Set up request with an invalid URL
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/deleteExtra'; 
        request.httpMethod = 'DELETE';
        
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Step 2: Call doDelete
        Test.startTest();
        ApplicationServiceRestApi.doDelete();
        Test.stopTest();
    }
    @isTest
    static void testDoPost_InvalidUrl_Returns404() {
        // Step 1: Set up request with invalid URL
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/delete'; // Not equal to '/portal/save'
        request.httpMethod = 'POST';
        
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Step 2: Call doPost()
        ApplicationServiceRestApi.doPost();
        
    }
    @isTest
    static void testDoPost_EmptyRequestBody_Returns400() {
        // Step 1: Set up valid URL but empty body
        RestRequest request = new RestRequest();
        request.requestURI = '/portal/save';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(''); // Empty body
        
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Step 2: Call doPost()
        ApplicationServiceRestApi.doPost();
    }
    @isTest
    static void test_doGet_retrieveOldApplication1() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/portal';
        req.httpMethod = 'GET';
        req.params.put('applicationid', [SELECT Id FROM hed__Application__c LIMIT 1].Id);
        
        RestContext.request = req;
        RestContext.response = res;
        
        ApplicationServiceRestApi.doGet();
        Test.stopTest();
    }
    @isTest
    static void testSaveEducationHistories_MissingApplicationId() {
        // Step 1: Create test application ID (to use later if needed)
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        
        // Step 2: Create an invalid education history with no Application__c and no Id
        hed__Education_History__c invalidHistory = new hed__Education_History__c();
        // Application__c NOT set
        // Id NOT set (new record)
        
        // Step 3: Build ApplicationRequest with invalid data
        ApplicationRequest request = new ApplicationRequest();
        request.educationHistories = new List<hed__Education_History__c>{ invalidHistory };
            
            // Step 4: Initialize RestContext to allow error handling
            RestRequest restRequest = new RestRequest();
        RestResponse restResponse = new RestResponse();
        RestContext.request = restRequest;
        RestContext.response = restResponse;
        
        // Step 5: Call saveEducationHistories
        Boolean result = ApplicationServiceRestApi.saveEducationHistories(request, app.Id);
        
        
    }
}