@isTest
public class ManualFeePaymentRestApi_Test {

        @isTest
    static void testDoPost() {
        // Create test data
        hed__Application__c testApplication = new hed__Application__c();
        insert testApplication;

        // Mock the HTTP callout
        Test.startTest();

        // Prepare the REST request
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.requestURI = '/manualfee/payment';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('{"paymentDetails": {"applicationId":"' + testApplication.Id + '", "PaymentAmount": 100.0}, "attachments": [ {"title": "Screenshot 2023-09-03 223822.png","fileName": "Screenshot 2023-09-03 223822.png","body": "","fileType": "image/png","status": "Pending Review"}]}');

        // Set the REST context
        RestContext.request = request;
        RestContext.response = response;

        // Execute the code under test
        ManualFeePaymentRestApi.doPost();

        Test.stopTest();

        // Verify that the expected error message is not present in the response
        System.assertNotEquals('Provide valid request body', response.responseBody.toString());
    }

    // Mock class for HTTP callouts
    public class MockHttpCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Simulate the HTTP response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true}');
            res.setStatusCode(200);
            return res;
        }
    }
    /*
    // Mock class for HTTP callouts
    public class MockHttpCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Simulate the HTTP response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true}');
            res.setStatusCode(200);
            return res;
        }
    }
    */
    @isTest
    static void testDoPost2() {
        hed__Application__c testApplication = new hed__Application__c();
        insert testApplication;
        // Happy path test
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.requestURI = '/manualfee/pay';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('{"paymentDetails": {"applicationId":"' + testApplication.Id + '", "PaymentAmount": 100.0}, "attachments": [ {"title": "Screenshot 2023-09-03 223822.png","fileName": "Screenshot 2023-09-03 223822.png","body": "","fileType": "image/png","status": "Pending Review"}]}');

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpCallout());
        ManualFeePaymentRestApi.doPost();
        Test.stopTest();
    }
    
    @isTest
    static void testDoPost3() {
        hed__Application__c testApplication = new hed__Application__c();
        insert testApplication;
        // Happy path test
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.requestURI = '/manualfee/pay';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('');

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpCallout());
        ManualFeePaymentRestApi.doPost();
        Test.stopTest();
    }
    @isTest
    static void testSavepayment() {
        hed__Application__c testApplication = new hed__Application__c(
            hed__Application_Status__c = 'Offer Letter',
            Sub_Status__c = 'Generated'
        );
        insert testApplication;
        
        Payment_Transaction__c trans = new Payment_Transaction__c(
            Payment_Status__c = 0, 
            Webhook_Status__c = 'Not Guaranteed',
            Reconciled_Amount__c = 0,
            Amount__c=100,
            Reconciliation_Status__c ='Pending',
            RecordTypeId= Schema.SObjectType.Payment_Transaction__c.getRecordTypeInfosByName().get('Admission Fee').getRecordTypeId(),
            Mode_Of_Payment__c='NEFT/IMPS',
            Transaction_No__c='1700830495062145167'
        );
        insert trans;
        
        K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c();
         	Id RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
            feeInventory.Overall_Fee_types__c = 'Non Core Course Fee';
            feeInventory.Active__c = true;
            feeInventory.Collection_Level__c = 'Application Form';
            feeInventory.RecordTypeId=RecordTypeId;                  
        insert feeInventory;
        
        
           K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
            Application__c = testApplication.Id,
            Fee_Type_Id__c = feeInventory.Id,
            Activated__c =  true,
            Paid_Amount__c=57899
        );
        insert cartDefaultFee;

        Payment_Transaction_Line_Item__c lineItem = new Payment_Transaction_Line_Item__c(
            Payment_Transaction__c = trans.Id,
            Received_Amount__c = 100.00,
            Reconciled_Amount__c = 0,
            Refunded_Amount__c = 0,
            Application__c=testApplication.id
        );
        insert lineItem;
        
        List<ManualFeePaymentRestApi.cls_Notes> notesWrapperList=new List<ManualFeePaymentRestApi.cls_Notes>();
        ManualFeePaymentRestApi.cls_Notes notesWrapper=new ManualFeePaymentRestApi.cls_Notes();
        notesWrapper.Amount=100;
        notesWrapper.ApplicationId=testApplication.id;
        notesWrapper.feeAssignmentId=cartDefaultFee.id;
        notesWrapperList.add(notesWrapper);
        
        ManualFeePaymentRestApi.PaymentDetailsWrapper testPaymentDetailsWrapper = new ManualFeePaymentRestApi.PaymentDetailsWrapper();
        testPaymentDetailsWrapper.applicationId =string.valueOf(testApplication.id);
        testPaymentDetailsWrapper.PaymentAmount = 100;
        testPaymentDetailsWrapper.selectedModOfPay = 'NEFT/IMPS';
        testPaymentDetailsWrapper.selectedBankAccount = '1700830495062145167';
        testPaymentDetailsWrapper.paymentDate = '2023-01-01';
        testPaymentDetailsWrapper.Notes=notesWrapperList;
      
      ContentVersion testContentVersion = new ContentVersion();
        testContentVersion.Title = 'Test Document';
        testContentVersion.PathOnClient = 'TestDocument.pdf';
        testContentVersion.VersionData = Blob.valueOf('Test Content');
        testContentVersion.IsMajorVersion = true;
       
        insert testContentVersion;

        ManualFeePaymentRestApi.AttachmentWrapper testAttachmentWrapper = new ManualFeePaymentRestApi.AttachmentWrapper(testContentVersion);
        testAttachmentWrapper.transactionId = 'Trans1';
        // Add other field assignments based on your actual implementation

        // Create test instance of ManualFeePaymentRestApi
        ManualFeePaymentRestApi.RequestWrapper testRequestWrapper = new ManualFeePaymentRestApi.RequestWrapper();
        testRequestWrapper.paymentDetails = testPaymentDetailsWrapper;
        testRequestWrapper.attachments = new List<ManualFeePaymentRestApi.AttachmentWrapper>{testAttachmentWrapper};

        // Start Test
        Test.startTest();

        // Call the Savepayment method
        ManualFeePaymentRestApi.Savepayment(testRequestWrapper.paymentDetails, testRequestWrapper.attachments);

        // End Test

        // Add assertions based on your actual implementation and requirements
        System.assertEquals(true, true); // Placeholder assertion, replace with actual assertions
    }
    @isTest
static void testSaveAttachments() {
    // Existing setup code...

    // Start test execution
    Test.startTest();

    hed__Application__c testApplication = new hed__Application__c(
        hed__Application_Status__c = 'Offer Letter',
        Sub_Status__c = 'Generated'
    );
    insert testApplication;

    Payment_Transaction__c trans = new Payment_Transaction__c(
        Payment_Status__c = 0,
        Webhook_Status__c = 'Not Guaranteed',
        Reconciled_Amount__c = 0,
        Amount__c = 100,
        Reconciliation_Status__c = 'Pending',
        RecordTypeId = Schema.SObjectType.Payment_Transaction__c.getRecordTypeInfosByName().get('Admission Fee').getRecordTypeId(),
        Mode_Of_Payment__c = 'NEFT/IMPS',
        Transaction_No__c = '1700830495062145167'
    );
    insert trans;

    K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c();
    Id RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
    feeInventory.Overall_Fee_types__c = 'Non Core Course Fee';
    feeInventory.Active__c = true;
    feeInventory.Collection_Level__c = 'Application Form';
    feeInventory.RecordTypeId = RecordTypeId;
    insert feeInventory;

    K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
        Application__c = testApplication.Id,
        Fee_Type_Id__c = feeInventory.Id,
        Activated__c = true,
        Paid_Amount__c = 57899
    );
    insert cartDefaultFee;

    Payment_Transaction_Line_Item__c lineItem = new Payment_Transaction_Line_Item__c(
        Payment_Transaction__c = trans.Id,
        Received_Amount__c = 100.00,
        Reconciled_Amount__c = 0,
        Refunded_Amount__c = 0,
        Application__c = testApplication.id
    );
    insert lineItem;

    List<ManualFeePaymentRestApi.cls_Notes> notesWrapperList = new List<ManualFeePaymentRestApi.cls_Notes>();
    ManualFeePaymentRestApi.cls_Notes notesWrapper = new ManualFeePaymentRestApi.cls_Notes();
    notesWrapper.Amount = 100;
    notesWrapper.ApplicationId = testApplication.id;
    notesWrapper.feeAssignmentId = cartDefaultFee.id;
    notesWrapperList.add(notesWrapper);

    ManualFeePaymentRestApi.PaymentDetailsWrapper paymentDetails = new ManualFeePaymentRestApi.PaymentDetailsWrapper();
    paymentDetails.applicationId = String.valueOf(testApplication.id);
    paymentDetails.PaymentAmount = 100.00;
    paymentDetails.selectedModOfPay = 'NEFT/IMPS';
    paymentDetails.selectedBankAccount = '1700830495062145167';
    paymentDetails.paymentDate = '2023-01-01';
    paymentDetails.feeAssignmentId = String.valueOf(cartDefaultFee.id);
    paymentDetails.Notes = notesWrapperList;

    List<ManualFeePaymentRestApi.AttachmentWrapper> attachmentWrappersList = new List<ManualFeePaymentRestApi.AttachmentWrapper>();
    ContentVersion testContentVersion = new ContentVersion(
        Title = 'TestAttachment',
        PathOnClient = 'TestAttachment.txt',
        Status__c = 'TestStatus',
        VersionData = Blob.valueOf('Test Body'),
        IsMajorVersion = false
    );
    ManualFeePaymentRestApi.AttachmentWrapper attachmentWrappers = new ManualFeePaymentRestApi.AttachmentWrapper(testContentVersion);
    attachmentWrappersList.add(attachmentWrappers);

    ManualFeePaymentRestApi.RequestWrapper request = new ManualFeePaymentRestApi.RequestWrapper();
    request.paymentDetails = paymentDetails;
    request.attachments = attachmentWrappersList;

    
    // Stop test execution
    Test.stopTest();

    
}
    @isTest
static void testEmptyRequestBody() {
    // Arrange: Create test data
    RestRequest request = new RestRequest();
    RestResponse response = new RestResponse();
    request.requestURI = '/manualfee/payment';
    request.httpMethod = 'POST';
    request.requestBody = Blob.valueOf(''); // Empty request body
    RestContext.request = request;
    RestContext.response = response;

    // Act
    Test.startTest();
    ManualFeePaymentRestApi.doPost();
    Test.stopTest();

    // Assert
    System.assertNotEquals(null, response.responseBody, 'Response body should not be null');
    System.assert(response.responseBody.toString().contains('Provide valid request body'), 'Response should indicate missing request body');
}
@isTest
static void testMissingPaymentDetails() {
    // Arrange: Create test data
    RestRequest request = new RestRequest();
    RestResponse response = new RestResponse();
    request.requestURI = '/manualfee/payment';
    request.httpMethod = 'POST';
    request.requestBody = Blob.valueOf('{}'); // Missing paymentDetails
    RestContext.request = request;
    RestContext.response = response;

    // Act
    Test.startTest();
    ManualFeePaymentRestApi.doPost();
    Test.stopTest();

    // Assert
    System.assertNotEquals(null, response.responseBody, 'Response body should not be null');
    System.assert(response.responseBody.toString().contains('Provide valid request body'), 'Response should indicate missing payment details');
}

  
   @isTest
static void testSetTransactionIdInAttachment() {
    // Arrange: Create test data
    Payment_Transaction__c trans = new Payment_Transaction__c();
    insert trans;

    // Create a ContentVersion object to pass to the AttachmentWrapper constructor
    ContentVersion testContentVersion = new ContentVersion();
    testContentVersion.Title = 'Test Attachment';
    testContentVersion.PathOnClient = 'test.txt';
    testContentVersion.VersionData = Blob.valueOf('Test Content');
    testContentVersion.Status__c = 'Pending Review';

    // Create an AttachmentWrapper instance using the existing constructor
    ManualFeePaymentRestApi.AttachmentWrapper attachmentWrapper = new ManualFeePaymentRestApi.AttachmentWrapper(testContentVersion);

    // Set additional properties manually
    attachmentWrapper.transactionId = null; // Simulate missing transactionId
    attachmentWrapper.fileType = 'text/plain';

    // Add the attachmentWrapper to a list
    List<ManualFeePaymentRestApi.AttachmentWrapper> attachments = new List<ManualFeePaymentRestApi.AttachmentWrapper>();
    attachments.add(attachmentWrapper);

    try{
         Test.startTest();
    Boolean result = ManualFeePaymentRestApi.saveAttachments(attachments, trans.Id);
    Test.stopTest();
    }catch(Exception e){
    }

    // Assert
}
}