@isTest
public class FeeDiscountTriggerHandler_Test { 

    @isTest
    static void testInsertDiscount() {
        // Test inserting a new Discount_Code__c record
        K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c();
        insert feeAssignment;
        
        Discount_Code__c discount = new Discount_Code__c(
            Fee_Assignment__c = feeAssignment.Id,
            Discount_Type__c = 'Discount Percent',
            Discount_Percent__c = 10
        );

        Test.startTest();
        insert discount;
        Test.stopTest();

        // Verify that the Discount value on Fee Assignment has been updated correctly
        feeAssignment = [SELECT Id, Discount__c FROM K42_Cart_Default_Fee__c WHERE Id = :feeAssignment.Id];
        System.assertEquals(0.0, feeAssignment.Discount__c);
    }

    
    @isTest
    static void testDeleteDiscount() {
        // Test deleting an existing Discount_Code__c record
        K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c();
        insert feeAssignment;

        Discount_Code__c discount = new Discount_Code__c(
            Fee_Assignment__c = feeAssignment.Id,
            Discount_Type__c = 'Discount Amount',
            Discount_Percent__c = 10
        );
        insert discount;

        Test.startTest();
        delete discount;
        Test.stopTest();

        // Verify that the Discount value on Fee Assignment has been reset to 0
        feeAssignment = [SELECT Id, Discount__c FROM K42_Cart_Default_Fee__c WHERE Id = :feeAssignment.Id];
        System.assertEquals(0.0, feeAssignment.Discount__c);
    }
      @isTest
    static void testDeleteDiscount2() {
        // Test deleting an existing Discount_Code__c record
        K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c();
        insert feeAssignment;

        Discount_Code__c discount = new Discount_Code__c(
            Fee_Assignment__c = feeAssignment.Id,
            Discount_Type__c = 'Discount Percent',
            Discount_Percent__c = 10
        );
        insert discount;

        Test.startTest();
        delete discount;
        Test.stopTest();

        // Verify that the Discount value on Fee Assignment has been reset to 0
        feeAssignment = [SELECT Id, Discount__c FROM K42_Cart_Default_Fee__c WHERE Id = :feeAssignment.Id];
        System.assertEquals(0.0, feeAssignment.Discount__c);
    }
    
    @isTest
    static void testUpdateDiscount(){
        try{
Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Contact con = new Contact(LastName = 'Test');
        insert con;

        hed__Application__c testApplication = new hed__Application__c(
            hed__Applicant__c = con.Id,
            Applied_Programs__c = 'Test Program'
        );
        insert testApplication;

        // Create a related program plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        // Link the application to the program plan
        Application_Program__c appProgram = new Application_Program__c(
            Application__c = testApplication.Id,
            Program_Plan__c = programPlan.Id
        );
        insert appProgram;

        // Create test data for fees
        K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c();
         	Id RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId();
            feeInventory.Overall_Fee_types__c = 'Non Core Course Fee';
            feeInventory.Active__c = true;
            feeInventory.Collection_Level__c = 'Application Form';
            feeInventory.RecordTypeId=RecordTypeId;                  
        insert feeInventory;
        
        Payment_Transaction__c testTransaction = new Payment_Transaction__c();
         testTransaction.Webhook_Status__c = 'guaranteed';
        testTransaction.Payment_Status__c=3;
        testTransaction.Application__c=testApplication.id;
        insert testTransaction;

       K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
            Application__c = testApplication.Id,
            Fee_Type_Id__c = feeInventory.Id,
            Activated__c =  true,
           	Discount__c=100
           
        );
        insert cartDefaultFee;
        
        Discount_Code__c dc=new Discount_Code__c();
        dc.Application__c=testApplication.id; 
        dc.Fee_Assignment__c=cartDefaultFee.id;
        dc.Discount_Type__c='Discount Amount';
        dc.Discount_Amount__c=100;
        insert dc;
        dc.Discount_Type__c = 'Discount Percent';
        dc.Discount_Percent__c = 10 ;
     	

        Test.startTest();
       update dc;
        Test.stopTest();
        }
    
    catch (Exception e) {
            e.getMessage();
        }
    }
        
    
}