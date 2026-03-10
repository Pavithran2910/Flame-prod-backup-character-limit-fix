@isTest
public class ApplicationFeeServiceRestApi_Test {
 
    @isTest
    static void testDoGet_NoParameters() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/portalfee/';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ApplicationFeeServiceRestApi.doGet();
        Test.stopTest();

        System.assertEquals(404, res.statusCode);
    }

    @isTest
    static void testDoGet_InvalidURL() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/portalfee/invalidurl';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ApplicationFeeServiceRestApi.doGet();
        Test.stopTest();

        System.assertEquals(404, res.statusCode);
    }

    @isTest
    static void testDoGet_RetrieveFeeDetails_NoData() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/portalfee/retrieve/feedetails';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ApplicationFeeServiceRestApi.doGet();
        Test.stopTest();

        System.assertEquals(404, res.statusCode);
    }

    @isTest
    static void testRetrieveFeeDetails_NoApplicantId_NoData() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/portalfee/retrieve/feedetails';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ApplicationFeeServiceRestApi.retrieveFeeDetails();
        Test.stopTest();

        System.assertEquals(404, res.statusCode);
    }

    @isTest
    static void testRetrieveFeeDetails_WithApplicantId_NoData() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/portalfee/retrieve/feedetails';
        req.params.put('applicantid', 'yourApplicantId');
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ApplicationFeeServiceRestApi.retrieveFeeDetails();
        Test.stopTest();

        System.assertEquals(400, res.statusCode);
    }

    @isTest
    static void testRetrieveFeeDetails_WithApplicantId_WithData() {
        try{
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Contact con = new Contact(LastName = 'Test');
        insert con;
		
        k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c();
            insert academicApp;
            
        hed__Application__c testApplication = new hed__Application__c(
            hed__Applicant__c = con.Id,
            Applied_Programs__c = 'Test Program',
            k42_Academic_Application__c=academicApp.id
        );
        insert testApplication;

        // Create a related program plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan',hed__Account__c=testAccount.Id);
        insert programPlan;

         Application_Form_Program__c appFormProg = new Application_Form_Program__c(
         Application_Form__c=academicApp.Id,
         Program_Plan__c=programPlan.Id
          
         );
         insert appFormProg;
         
        // Link the application to the program plan
        Application_Program__c appProgram = new Application_Program__c(
            Application__c = testApplication.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c='Selection Status',
            Sub_Status__c = 'Shortlisted'
        );
        insert appProgram;

        // Create test data for fees
        K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c();
         	Id RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
            feeInventory.Overall_Fee_types__c = 'Non Core Course Fee';
            feeInventory.Active__c = true;
            feeInventory.Collection_Level__c = 'Application Form';
            feeInventory.Application_Form_Program__c=appFormProg.Id;
            feeInventory.Application_Form__c=academicApp.id;
            feeInventory.RecordTypeId=RecordTypeId;                  
        insert feeInventory;
            
            K42_Fee_Inventory__c feeInventory1 = new K42_Fee_Inventory__c();
         	Id RecordTypeId1 = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
            feeInventory1.Overall_Fee_types__c = 'Non Core Course Fee';
            feeInventory1.Active__c = true;
            feeInventory1.Collection_Level__c = 'Application Program';
            feeInventory1.Application_Form_Program__c=appFormProg.Id;
            feeInventory1.Application_Form__c=academicApp.id;
            feeInventory1.RecordTypeId=RecordTypeId1;                  
        insert feeInventory1;
        
        Payment_Transaction__c testTransaction = new Payment_Transaction__c();
         testTransaction.Webhook_Status__c = 'guaranteed';
        testTransaction.Payment_Status__c=3;
        testTransaction.Application__c=testApplication.id;
        insert testTransaction;

       K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
            Application__c = testApplication.Id,
           //Application_Program__c=appProgram.Id,
            Fee_Type_Id__c = feeInventory1.Id,
            Activated__c =  true
        );
        insert cartDefaultFee;
            
        

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/portalfee/retrieve/feedetails';
        req.params.put('applicantid', con.Id);
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ApplicationFeeServiceRestApi.retrieveFeeDetails();
        Test.stopTest();

        System.assertEquals(200, res.statusCode);
        // Add more assertions as needed
    }
         catch(exception e){
      e.getmessage();  
    }
    }

    @isTest
static void testRetrieveFeeDetails_ApplicationFormLevelCondition() {
    // Setup Test Account
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    // Setup Test Contact
    Contact con = new Contact(LastName = 'Test Contact');
    insert con;

    // Setup Academic Application
    k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c();
    insert academicApp;

    // Setup Application
    hed__Application__c testApplication = new hed__Application__c(
        hed__Applicant__c = con.Id,
        Applied_Programs__c = 'Test Program',
        k42_Academic_Application__c = academicApp.Id
    );
    insert testApplication;

    // Setup Program Plan
    hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
        Name = 'Test Program Plan',
        hed__Account__c = testAccount.Id
    );
    insert programPlan;

    // Setup Application Form Program
    Application_Form_Program__c appFormProg = new Application_Form_Program__c(
        Application_Form__c = academicApp.Id,
        Program_Plan__c = programPlan.Id
    );
    insert appFormProg;

    // Create Fee Inventory for Application Form level
    Id recordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
    K42_Fee_Inventory__c feeInventoryForm = new K42_Fee_Inventory__c(
        Overall_Fee_types__c = 'Non Core Course Fee',
        Active__c = true,
        Collection_Level__c = 'Application Form',
        Application_Form_Program__c = appFormProg.Id,
        Application_Form__c = academicApp.Id,
        RecordTypeId = recordTypeId
    );
    insert feeInventoryForm;

    // Create Default Fee record pointing to the Application Form level inventory
    K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
        Application__c = testApplication.Id,
        Fee_Type_Id__c = feeInventoryForm.Id,
        Activated__c = true
    );
    insert cartDefaultFee;

    // Create Payment Transaction (optional if required for processing)
    Payment_Transaction__c testTransaction = new Payment_Transaction__c(
        Webhook_Status__c = 'guaranteed',
        Payment_Status__c = 3,
        Application__c = testApplication.Id
    );
    insert testTransaction;

    // Prepare REST request and response
    RestRequest req = new RestRequest();
    RestResponse res = new RestResponse();
    req.requestURI = '/services/apexrest/portalfee/retrieve/feedetails';
    req.params.put('applicantid', con.Id);
    RestContext.request = req;
    RestContext.response = res;

    Test.startTest();
    ApplicationFeeServiceRestApi.retrieveFeeDetails();
    Test.stopTest();

    System.assertEquals(200, res.statusCode);
    // Optionally, check logs to see fdwList populated
    System.debug('Completed test for Application Form level fee condition');
}

    
    
   static Id createDummyTransaction() {
        // Simulate your Transaction object if it exists
        Payment_Transaction__c txn = new Payment_Transaction__c();
        insert txn;
        return txn.Id;
    }

@isTest
static void testRetrieveReceipt_Success() {
    // Prepare data
    Id transactionId = createDummyTransaction();

    Record_Receipt__c receipt = new Record_Receipt__c(
        Name = 'Test Receipt',
        Transaction__c = transactionId
    );
    insert receipt;

    Attachment attachment = new Attachment(
        Name = 'Receipt-Test.pdf',
        Body = Blob.valueOf('Sample content'),
        ParentId = receipt.Id
    );
    insert attachment;

    // Setup mock REST request
    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/receipt?transactionid=' + String.valueOf(transactionId); // ✅ Do it here
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = new RestResponse();

    // Run the method
    Test.startTest();
    ApplicationFeeServiceRestApi.retrieveReceipt();
    Test.stopTest();
}

  @isTest
    static void testFeeWithApplicationProgramLevel() {
        
        // Setup Test Account
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    // Setup Test Contact
    Contact con = new Contact(LastName = 'Test Contact');
    insert con;
        
          k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c();
            insert academicApp;
        
         hed__Application__c testApplication = new hed__Application__c(
        hed__Applicant__c = con.Id,
        Applied_Programs__c = 'Test Program',
        k42_Academic_Application__c = academicApp.Id
    );
    insert testApplication;

        // Create a Program Plan
         hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
        Name = 'Test Program Plan',
        hed__Account__c = testAccount.Id
    );
    insert programPlan;
        
        Application_Form_Program__c appFormProg = new Application_Form_Program__c(
         Application_Form__c=academicApp.Id,
         Program_Plan__c=programPlan.Id
          
         );
         insert appFormProg;
         
        // Link the application to the program plan
        Application_Program__c appProgram = new Application_Program__c(
            Application__c = testApplication.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c='Selection Status',
            Sub_Status__c = 'Shortlisted'
        );
        insert appProgram;

        // Update Application with the child relationship
       // application = [SELECT Id, (SELECT Id, Program_Plan__r.Name FROM Application_Programs__r) FROM Application__c WHERE Id = :application.Id];

        K42_Fee_Inventory__c feeInventory1 = new K42_Fee_Inventory__c();
         	Id RecordTypeId1 = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
            feeInventory1.Overall_Fee_types__c = 'Non Core Course Fee';
            feeInventory1.Active__c = true;
            feeInventory1.Collection_Level__c = 'Application Program';
            feeInventory1.Application_Form_Program__c=appFormProg.Id;
            feeInventory1.Application_Form__c=academicApp.id;
            feeInventory1.RecordTypeId=RecordTypeId1;                  
        insert feeInventory1;
        
       

        // Assert you hit that path - optionally add asserts on the logic
        //System.assertEquals('Application Program', fee.Collection_Level__c);
    }

    /*@isTest
    static void testRetrieveReceipt_MissingTransactionId() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/receipt?transactionid='+null; // No transactionid in query
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ApplicationFeeServiceRestApi.retrieveReceipt();
        Test.stopTest();

    }*/
 

    
}