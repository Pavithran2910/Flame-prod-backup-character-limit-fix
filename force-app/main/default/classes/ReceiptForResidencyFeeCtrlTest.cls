@isTest
private class ReceiptForResidencyFeeCtrlTest {
    
    // Setup test data
    @TestSetup
    static void setupTestData() {
        // Create Account
        Account acc = new Account(
            Name = 'Test University',
            BillingStreet = '123 Test St',
            BillingCity = 'Test City',
            BillingState = 'Test State',
            BillingPostalCode = '12345',
            Website = 'www.testuniversity.com'
        );
        insert acc;
        
        // Create Contacts
        Contact applicant = new Contact(
            FirstName = 'Test',
            LastName = 'Applicant',
            AccountId = acc.Id,
            Email = 'test@example.com',
            //hed__Preferred_Email__c = 'University',
            Registration_Number__c = 'REG-001',
            Permanent_Address_Line_1__c = '123 Permanent St',
            Permanent_Address_Line_2__c = 'Apt 100',
            FU_Applicant_Other_City__c = 'Other City',
            FU_Applicant_Other_State__c = 'Other State',
            FU_Applicant_Other_Country__c = 'Other Country',
            Permanent_Postal_Code__c = '54321'
        );
        insert applicant;
        
        Contact tenant = new Contact(
            FirstName = 'Test',
            LastName = 'Tenant',
            AccountId = acc.Id,
            Email = 'tenant@example.com',
            //hed__Preferred_Email__c = 'University',
            Registration_Number__c = 'REG-002',
            Permanent_Address_Line_1__c = '456 Permanent St',
            Permanent_Address_Line_2__c = 'Apt 200',
            FU_Applicant_Other_City__c = 'Other City',
            FU_Applicant_Other_State__c = 'Other State',
            FU_Applicant_Other_Country__c = 'Other Country',
            Permanent_Postal_Code__c = '65432'
        );
        insert tenant;
        
        // Create Application
        hed__Application__c application = new hed__Application__c(
            hed__Applicant__c = applicant.Id
        );
        insert application;
        
        // Create Tax
        Tax__c parentTax = new Tax__c(
            Name = 'GST Tax'
        );
        insert parentTax;
        
        // Create Tax Components (CGST and SGST)
        Tax__c cgst = new Tax__c(
            Name = 'CGST',
            Tax_Percentage__c = 9,
            Parent_Tax__c = parentTax.Id
        );
        insert cgst;
        
        Tax__c sgst = new Tax__c(
            Name = 'SGST',
            Tax_Percentage__c = 9,
            Parent_Tax__c = parentTax.Id
        );
        insert sgst;
        
        // Create Fee Type
        K42_Fee_Inventory__c feeType = new K42_Fee_Inventory__c(
            //Overall_Fee_types__c = 'Registration Fee',
            Tax__c = parentTax.Id
        );
        insert feeType;
        
        Residence__c testResidence = new Residence__c(
            RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType='Residence__c' AND Name = 'Floor' limit 1 ].Id,//
            Name__c = 'testResidence'
        );
        insert testResidence;
        
        Ken_Room__c testRoom = new Ken_Room__c(
        	Floor__c = testResidence.Id
        );
        insert testRoom;
        
        // Create Housing Allotment
        Room_Allotment__c housing = new Room_Allotment__c(
            Tenant__c = tenant.Id,
            Room__c = testRoom.Id
        );
        insert housing;
        
        // Create Fee Assignment with Housing Allotment
        K42_Cart_Default_Fee__c feeAssignmentWithHousing = new K42_Cart_Default_Fee__c(
            Fee_Type_Id__c = feeType.Id,
            Paid_Amount__c = 11800,
            Housing_Allotment__c = housing.Id
        );
        insert feeAssignmentWithHousing;
        
        // Create Fee Assignment without Housing Allotment
        K42_Cart_Default_Fee__c feeAssignmentWithoutHousing = new K42_Cart_Default_Fee__c(
            Fee_Type_Id__c = feeType.Id,
            Paid_Amount__c = 5900
        );
        insert feeAssignmentWithoutHousing;
        
        // Create Payment Transaction with Housing
        Payment_Transaction__c paymentWithHousing = new Payment_Transaction__c(
            Amount__c = 11800,
            Fee_Assignment__c = feeAssignmentWithHousing.Id,
            Webhook_Status__c = 'Successful',
            Mode_of_payment__c = 'Cheque',
            Payment_Mode__c = 'Credit Card',
            Transaction_No__c = 'TXN-001'
        );
        insert paymentWithHousing;
        
        // Create Payment Transaction without Housing
        Payment_Transaction__c paymentWithoutHousing = new Payment_Transaction__c(
            Amount__c = 5900,
            Fee_Assignment__c = feeAssignmentWithoutHousing.Id,
            Application__c = application.Id,
            Webhook_Status__c = 'Successful',
            Mode_of_payment__c = 'Cheque',
            Payment_Mode__c = 'Cheque',
            Transaction_No__c = 'TXN-002'
        );
        insert paymentWithoutHousing;
        
        // Create Record Receipt for both payments
        Record_Receipt__c receiptWithHousing = new Record_Receipt__c(
            Transaction__c = paymentWithHousing.Id,
            Receipt_Number__c = 'RCT-001'
        );
        insert receiptWithHousing;
        
        Record_Receipt__c receiptWithoutHousing = new Record_Receipt__c(
            Transaction__c = paymentWithoutHousing.Id,
            Receipt_Number__c = 'RCT-002'
        );
        insert receiptWithoutHousing;
    }
    
    // Test controller with Housing Allotment
    @isTest
    static void testControllerWithHousingAllotment() {
        // Get the receipt ID with housing allotment
        Record_Receipt__c receipt = [SELECT Id FROM Record_Receipt__c WHERE Receipt_Number__c = 'RCT-001' LIMIT 1];
        
        // Set up the page reference and parameters
        PageReference pageRef = Page.ReceiptForResidencyFee; // Assuming this is the Visualforce page name
        pageRef.getParameters().put('ReceiptId', receipt.Id);
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        Test.startTest();
        ReceiptForResidencyFeeCtrl controller = new ReceiptForResidencyFeeCtrl();
        Test.stopTest();
       
    }
    
    // Test controller with Application (without Housing Allotment)
    @isTest
    static void testControllerWithApplication() {
        // Get the receipt ID without housing allotment
        Record_Receipt__c receipt = [SELECT Id FROM Record_Receipt__c WHERE Receipt_Number__c = 'RCT-002' LIMIT 1];
        
        // Set up the page reference and parameters
        PageReference pageRef = Page.ReceiptForResidencyFee; // Assuming this is the Visualforce page name
        pageRef.getParameters().put('ReceiptId', receipt.Id);
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        Test.startTest();
        ReceiptForResidencyFeeCtrl controller = new ReceiptForResidencyFeeCtrl();
        Test.stopTest();
        
        Decimal totalPaid = controller.getTotalPaidAmount();
    }
    
    // Test controller with default receipt ID
    @isTest
    static void testControllerWithDefaultId() {
        // Set up the page reference without parameters
        PageReference pageRef = Page.ReceiptForResidencyFee; // Assuming this is the Visualforce page name
        Test.setCurrentPage(pageRef);
        
        // Initialize controller
        Test.startTest();
        try{
        	ReceiptForResidencyFeeCtrl controller = new ReceiptForResidencyFeeCtrl();
        }
        catch(Exception e){
            //
        }
        Test.stopTest();

    }
    
    // Test PaymentTransactionWrapper class
    @isTest
    static void testPaymentTransactionWrapper() {
        // Create a wrapper instance
        ReceiptForResidencyFeeCtrl.PaymentTransactionWrapper wrapper = 
            new ReceiptForResidencyFeeCtrl.PaymentTransactionWrapper(
                'Test Program',
                'Test Fee Type',
                1000,
                90,
                90,
                1180
            );

    }
}