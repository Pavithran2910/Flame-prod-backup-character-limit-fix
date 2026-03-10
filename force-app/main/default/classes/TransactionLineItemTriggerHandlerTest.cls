@isTest
private class TransactionLineItemTriggerHandlerTest {
    @isTest
    static void testUpdateFeeAssignmentFee() {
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
        
        List<K42_Cart_Default_Fee__c> cartDefaultFeeList=new List<K42_Cart_Default_Fee__c>();
           K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
            Application__c = testApplication.Id,
            Fee_Type_Id__c = feeInventory.Id,
            Activated__c =  true,
            Paid_Amount__c=2000.00
        );
        cartDefaultFeeList.add(cartDefaultFee);
        
         K42_Cart_Default_Fee__c cartDefaultFee1 = new K42_Cart_Default_Fee__c(
            Application__c = testApplication.Id,
            Fee_Type_Id__c = feeInventory.Id,
            Activated__c =  true,
            Paid_Amount__c=1500.00
        );
        cartDefaultFeeList.add(cartDefaultFee1);
        insert cartDefaultFeeList;
        
        
		List<Payment_Transaction_Line_Item__c> lineItemList=new List<Payment_Transaction_Line_Item__c>();
        Payment_Transaction_Line_Item__c lineItem = new Payment_Transaction_Line_Item__c(
            Payment_Transaction__c = trans.Id,
            Received_Amount__c = 100.00,
            Reconciled_Amount__c = 0,
            Refunded_Amount__c =1000.00,
            Application__c=testApplication.id,
            Fee_Assignment__c=cartDefaultFee.id
        );
        lineItemList.add(lineItem);
        insert lineItemList;
        
        lineItemList[0].Fee_Assignment__c=cartDefaultFeeList[1].id;

        Test.startTest();
        update  lineItemList[0];
        TransactionLineItemTriggerHandler.updateFeeAssignmentFee(new List<Payment_Transaction_Line_Item__c>{ lineItem });
        Test.stopTest();

        // Add debug statements to check values
        System.debug('lineItemList size: ' + lineItemList.size());
        System.debug('Processing Fee Assignment Id: ' + lineItemList[0].Fee_Assignment__c);
        System.debug('Current Paid Amount: ' + cartDefaultFeeList[0].Paid_Amount__c);
        Map<Id, Decimal> refundAmountByAssignmentId = new Map<Id, Decimal>();
        refundAmountByAssignmentId.put(lineItemList[0].Fee_Assignment__c,lineItemList[0].Refunded_Amount__c);
        System.debug('Refunded Amount: ' + refundAmountByAssignmentId);
        System.debug('cartDefaultFeeList size: ' + cartDefaultFeeList.size());
        
    }
    
    @isTest
static void testProcessBeforeUpdate_CoversPaidAmountBlock() {
    // Setup: Application
    hed__Application__c testApplication = new hed__Application__c(
        hed__Application_Status__c = 'Offer Letter',
        Sub_Status__c = 'Accepted'
    );
    insert testApplication;

    // Setup: Fee Inventory
    K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c(
        Overall_Fee_types__c = 'Accommodation Fee',
        Active__c = true,
        Collection_Level__c = 'Application Form',
        RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId()
    );
    insert feeInventory;

    // Setup: Cart Default Fee
    K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
        Application__c = testApplication.Id,
        Fee_Type_Id__c = feeInventory.Id,
        Activated__c = true,
        Paid_Amount__c = 2000.00
    );
    insert cartDefaultFee;

    // Setup: Payment Transaction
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

    // Setup: Line Item with refund
    Payment_Transaction_Line_Item__c lineItem = new Payment_Transaction_Line_Item__c(
        Payment_Transaction__c = trans.Id,
        Received_Amount__c = 100.00,
        Reconciled_Amount__c = 0,
        Refunded_Amount__c = 500.00,
        Application__c = testApplication.Id,
        Fee_Assignment__c = cartDefaultFee.Id
    );
    insert lineItem;

    // Update to trigger the before update logic
    lineItem.Refunded_Amount__c = 600.00;

    Test.startTest();
    update lineItem;
    Test.stopTest();
}

    @isTest
static void testUpdateFeeAssignmentsToUpdateListNotEmpty() {
    // Setup Application
    hed__Application__c testApplication = new hed__Application__c(
        hed__Application_Status__c = 'Offer Letter',
        Sub_Status__c = 'Generated'
    );
    insert testApplication;

    // Setup Fee Inventory
    K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c(
        Overall_Fee_types__c = 'Non Core Course Fee',
        Active__c = true,
        Collection_Level__c = 'Application Form',
        RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c.getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId()
    );
    insert feeInventory;

    // Setup Cart Default Fee with Paid Amount
    K42_Cart_Default_Fee__c cartDefaultFee = new K42_Cart_Default_Fee__c(
        Application__c = testApplication.Id,
        Fee_Type_Id__c = feeInventory.Id,
        Activated__c = true,
        Paid_Amount__c = 1000.00
    );
    insert cartDefaultFee;

    // Setup Payment Transaction
    Payment_Transaction__c trans = new Payment_Transaction__c(
        Payment_Status__c = 0,
        Webhook_Status__c = 'Not Guaranteed',
        Reconciled_Amount__c = 0,
        Amount__c = 100,
        Reconciliation_Status__c = 'Pending',
        RecordTypeId = Schema.SObjectType.Payment_Transaction__c.getRecordTypeInfosByName().get('Admission Fee').getRecordTypeId(),
        Mode_Of_Payment__c = 'NEFT/IMPS',
        Transaction_No__c = '1234567890'
    );
    insert trans;

    // Setup Line Item with refund and Fee_Assignment reference
    Payment_Transaction_Line_Item__c lineItem = new Payment_Transaction_Line_Item__c(
        Payment_Transaction__c = trans.Id,
        Received_Amount__c = 100.00,
        Reconciled_Amount__c = 0,
        Refunded_Amount__c = 200.00,
        Application__c = testApplication.Id,
        Fee_Assignment__c = cartDefaultFee.Id
    );
    insert lineItem;

    // Update line item to fire before update logic
    lineItem.Refunded_Amount__c = 300.00;

    Test.startTest();
    update lineItem;
    Test.stopTest();
}

@isTest
static void testAssignmentAndRefundedAmountConditionHit() {
    // Create Application
    hed__Application__c application = new hed__Application__c(
        hed__Application_Status__c = 'Offer Letter',
        Sub_Status__c = 'Generated'
    );
    insert application;

    // Create Fee Inventory
    K42_Fee_Inventory__c feeInventory = new K42_Fee_Inventory__c(
        Overall_Fee_types__c = 'Non Core Course Fee',
        Active__c = true,
        Collection_Level__c = 'Application Form',
        RecordTypeId = Schema.SObjectType.K42_Fee_Inventory__c
            .getRecordTypeInfosByName().get('Accommodation Fee').getRecordTypeId()
    );
    insert feeInventory;

    // Create Fee Assignment with paid amount
    K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c(
        Application__c = application.Id,
        Fee_Type_Id__c = feeInventory.Id,
        Activated__c = true,
        Paid_Amount__c = 800.00
    );
    insert feeAssignment;

    // Create Transaction
    Payment_Transaction__c transactions = new Payment_Transaction__c(
        Payment_Status__c = 0,
        Webhook_Status__c = 'Not Guaranteed',
        Reconciled_Amount__c = 0,
        Amount__c = 100,
        Reconciliation_Status__c = 'Pending',
        Mode_Of_Payment__c = 'NEFT/IMPS',
        Transaction_No__c = 'TXN-CONDITION-HIT',
        RecordTypeId = Schema.SObjectType.Payment_Transaction__c
            .getRecordTypeInfosByName().get('Admission Fee').getRecordTypeId()
    );
    insert transactions;

    // Create Line Item with Refunded Amount and Fee Assignment
    Payment_Transaction_Line_Item__c txnLineItem = new Payment_Transaction_Line_Item__c(
        Payment_Transaction__c = transactions.Id,
        Received_Amount__c = 100,
        Reconciled_Amount__c = 0,
        Refunded_Amount__c = 200,
        Application__c = application.Id,
        Fee_Assignment__c = feeAssignment.Id
    );
    insert txnLineItem;

    // Update the line item to trigger logic inside updateFeeAssignmentFee
    Test.startTest();
    TransactionLineItemTriggerHandler.updateFeeAssignmentFee(
        new List<Payment_Transaction_Line_Item__c> { txnLineItem }
    );
    Test.stopTest();
}
    
}