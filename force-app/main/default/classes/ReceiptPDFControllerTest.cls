@isTest
public class ReceiptPDFControllerTest {
    
    @testSetup
    static void setupTestData() {
        // Create Account
        Account acc = new Account(
            Name = 'Test Account',
            BillingStreet = '123 Test Street',
            BillingCity = 'Test City',
            BillingState = 'TS',
            BillingPostalCode = '12345',
            Website = 'www.test.com'
        );
        insert acc;
        
        // Create Contact
        Contact con = new Contact(
            LastName = 'TestContact',
            Email = 'test@example.com',
            Registration_Number__c = 'REG123456',
            AccountId = acc.Id
        );
        insert con;
        
        // Create Tax Records
        Tax__c tax = new Tax__c(Name = 'Test Tax');
        insert tax;
        
        Tax__c subTax1 = new Tax__c(Name = 'CGST', Tax_Percentage__c = 9, Parent_Tax__c = tax.Id);
        Tax__c subTax2 = new Tax__c(Name = 'SGST', Tax_Percentage__c = 9, Parent_Tax__c = tax.Id);
        insert new List<Tax__c>{subTax1, subTax2};
            
            // Create Fee Type
            K42_Fee_Inventory__c feeType = new K42_Fee_Inventory__c(
                Overall_Fee_types__c = '',
                Tax__c = tax.Id
            );
        insert feeType;
        
        // Create Fee Assignment
        K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c(
            Fee_Type_Id__c = feeType.Id,
            Paid_Amount__c = 10000,
            Paid_Amount_In_Words__c = 'Ten Thousand Only'
        );
        insert feeAssignment;
        
        // Create Application
        hed__Application__c app = new hed__Application__c(
            hed__Applicant__c = con.Id,
            Applied_Programs__c = 'Test Program'
        );
        insert app;
        
        // Query the RecordType Id dynamically
        RecordType resRecordType = [
            SELECT Id 
            FROM RecordType 
            WHERE SObjectType = 'Residence__c' AND DeveloperName = 'Floor' 
            LIMIT 1
        ];
        
        // Use the fetched RecordTypeId
        Residence__c res = new Residence__c(
            RecordTypeId = resRecordType.Id
        );
        insert res;
        
        Ken_Room__c room = new Ken_Room__c(
            Floor__c = res.id
        );
        insert room;
        
        // Create Housing Allotment
        Room_Allotment__c housingAllotment = new Room_Allotment__c(
            Tenant__c = con.Id,
            Room__c = room.id
        );
        insert housingAllotment;
        
        // Update Fee Assignment with Housing Allotment
        feeAssignment.Housing_Allotment__c = housingAllotment.Id;
        update feeAssignment;
        
        // Create Payment Transaction
        Payment_Transaction__c paymentTransaction = new Payment_Transaction__c(
            Webhook_Status__c = 'Success',
            Mode_of_payment__c = 'Direct Bank Transfer',
            Application__c = app.Id
        );
        insert paymentTransaction;
        
        // Create Payment Transaction Line Item
        Payment_Transaction_Line_Item__c ptli = new Payment_Transaction_Line_Item__c(
            Payment_Transaction__c = paymentTransaction.Id,
            Fee_Assignment__c = feeAssignment.Id,
            Received_Amount__c = 10000
        );
        insert ptli;
        
        // Create Record Receipt
        Record_Receipt__c recordReceipt = new Record_Receipt__c(
            Name = 'Test Record Receipt',
            Receipt_Number__c = 'REC123456',
            Transaction__c = paymentTransaction.Id
        );
        insert recordReceipt;
        
        hed__Address__c add = new hed__Address__c(
            hed__Address_Type__c = 'Permanent',
            hed__MailingStreet__c = 'teststreet',
            hed__MailingStreet2__c = 'teststreet',
            hed__MailingCity__c = 'teststreet',
            hed__MailingState__c = 'teststreet',
            hed__MailingPostalCode__c = 'teststreet',
            hed__MailingCountry__c = 'teststreet',
            Application__c = app.id
        );
        insert add;
    }
    
    @isTest
    static void testReceiptPDFController() {
        // Get the Record Receipt Id
        Record_Receipt__c rr = [SELECT Id FROM Record_Receipt__c LIMIT 1];
        String receiptId = rr.Id;
        
        // Set the page parameters
        Test.setCurrentPage(Page.ReceiptPDF);
        ApexPages.currentPage().getParameters().put('ReceiptId', receiptId);
        
        // Instantiate the controller
        ReceiptPDFController controller = new ReceiptPDFController();
        
    }
    
    /**
* Dedicated test method for getTotalPaidAmount()
*/
    @isTest
    static void testGetTotalPaidAmount() {
        // Get the Record Receipt Id
        Record_Receipt__c rr = [SELECT Id FROM Record_Receipt__c LIMIT 1];
        String receiptId = rr.Id;
        
        // Set the page parameters
        Test.setCurrentPage(Page.ReceiptPDF);
        ApexPages.currentPage().getParameters().put('ReceiptId', receiptId);
        
        // Instantiate the controller
        ReceiptPDFController controller = new ReceiptPDFController();
        
        // Call the method to test
        Decimal totalPaidAmount = controller.getTotalPaidAmount();
        
        // Assertions
        System.assertEquals(10000, totalPaidAmount, 'The total paid amount should be 10000');
        //System.assertEquals('Ten Thousand Only', controller.paidAmountInWords, 'The paid amount in words should match the expected value');
    }
}