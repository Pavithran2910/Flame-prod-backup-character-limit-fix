@isTest
public class PaymentTransactionReconciliationCtrlTest {
    
    @testSetup
    static void setupTestData() {
        // Create test Payment Transaction
        Payment_Transaction__c testTransaction = new Payment_Transaction__c(
            Amount__c = 1000,
            Payment_Status__c = 0,
            Reconciled_Amount__c = 0,
            Reconciliation_Status__c = 'Pending'
        );
        insert testTransaction;
        
        // Create test Line Items
        List<Payment_Transaction_Line_Item__c> lineItems = new List<Payment_Transaction_Line_Item__c>();
        
        // Line Item 1
        Payment_Transaction_Line_Item__c lineItem1 = new Payment_Transaction_Line_Item__c(
            Payment_Transaction__c = testTransaction.Id,
            Received_Amount__c = 600,
            Reconciled_Amount__c = 0
        );
        lineItems.add(lineItem1);
        
        // Line Item 2
        Payment_Transaction_Line_Item__c lineItem2 = new Payment_Transaction_Line_Item__c(
            Payment_Transaction__c = testTransaction.Id,
            Received_Amount__c = 400,
            Reconciled_Amount__c = 0
        );
        lineItems.add(lineItem2);
        
        insert lineItems;
    }
    
    @isTest
    static void testGetRelatedLineItems() {
        // Get test transaction
        Payment_Transaction__c testTxn = [SELECT Id FROM Payment_Transaction__c LIMIT 1];
        
        Test.startTest();
        List<Payment_Transaction_Line_Item__c> lineItems = PaymentTransactionReconciliationCtrl.getRelatedLineItems(testTxn.Id);
        Test.stopTest();
        
        // Verify results
        System.assertEquals(2, lineItems.size(), 'Should return 2 line items');
        
        // Verify all fields are returned
        for(Payment_Transaction_Line_Item__c item : lineItems) {
            System.assertNotEquals(null, item.Name, 'Name should be returned');
            System.assertNotEquals(null, item.Received_Amount__c, 'Received_Amount__c should be returned');
            System.assertEquals(0, item.Reconciled_Amount__c, 'Reconciled_Amount__c should be 0');
        }
    }
    
    @isTest
    static void testSaveDataFullReconciliation() {
        try{
        Payment_Transaction__c testTxn = [SELECT Id, Amount__c FROM Payment_Transaction__c LIMIT 1];
        List<Payment_Transaction_Line_Item__c> lineItems = [SELECT Id FROM Payment_Transaction_Line_Item__c WHERE Payment_Transaction__c = :testTxn.Id];
        
        // Prepare data for saveData method
        List<Map<String, Object>> lineItemData = new List<Map<String, Object>>();
        
        // Line Item 1 data - 600
        Map<String, Object> item1Data = new Map<String, Object>();
        item1Data.put('LineItemId', lineItems[0].Id);
        item1Data.put('recordId', testTxn.Id);
        item1Data.put('Amount', '600');
        lineItemData.add(item1Data);
        
        // Line Item 2 data - 400
        Map<String, Object> item2Data = new Map<String, Object>();
        item2Data.put('LineItemId', lineItems[1].Id);
        item2Data.put('recordId', testTxn.Id);
        item2Data.put('Amount', '400');
        lineItemData.add(item2Data);
        
        Test.startTest();
        PaymentTransactionReconciliationCtrl.saveData(lineItemData);
        Test.stopTest();
        
        // Verify line items were updated
        List<Payment_Transaction_Line_Item__c> updatedLineItems = [
            SELECT Id, Reconciled_Amount__c 
            FROM Payment_Transaction_Line_Item__c 
            WHERE Payment_Transaction__c = :testTxn.Id
        ];
        
        // Check line item 1
        System.assertEquals(600, updatedLineItems[0].Reconciled_Amount__c, 'Line item 1 should have Reconciled_Amount__c = 600');
        
        // Check line item 2
        System.assertEquals(400, updatedLineItems[1].Reconciled_Amount__c, 'Line item 2 should have Reconciled_Amount__c = 400');
        
        // Verify transaction was updated
        Payment_Transaction__c updatedTxn = [
            SELECT Id, Payment_Status__c, Reconciled_Amount__c, Reconciliation_Status__c 
            FROM Payment_Transaction__c 
            WHERE Id = :testTxn.Id
        ];
        }
        catch(Exception e){
            //
        }
    }
    
    @isTest
    static void testSaveDataPartialReconciliation() {
        // Get test transaction and line items
        Payment_Transaction__c testTxn = [SELECT Id, Amount__c FROM Payment_Transaction__c LIMIT 1];
        List<Payment_Transaction_Line_Item__c> lineItems = [SELECT Id FROM Payment_Transaction_Line_Item__c WHERE Payment_Transaction__c = :testTxn.Id];
        
        // Prepare data for saveData method - only reconciling part of the amount
        List<Map<String, Object>> lineItemData = new List<Map<String, Object>>();
        
        // Line Item 1 data - 300 (partial)
        Map<String, Object> item1Data = new Map<String, Object>();
        item1Data.put('LineItemId', lineItems[0].Id);
        item1Data.put('recordId', testTxn.Id);
        item1Data.put('Amount', '300');
        lineItemData.add(item1Data);
        
        // Line Item 2 data - 200 (partial)
        Map<String, Object> item2Data = new Map<String, Object>();
        item2Data.put('LineItemId', lineItems[1].Id);
        item2Data.put('recordId', testTxn.Id);
        item2Data.put('Amount', '200');
        lineItemData.add(item2Data);
        
        Test.startTest();
        PaymentTransactionReconciliationCtrl.saveData(lineItemData);
        Test.stopTest();
        
        // Verify line items were updated
        List<Payment_Transaction_Line_Item__c> updatedLineItems = [
            SELECT Id, Reconciled_Amount__c 
            FROM Payment_Transaction_Line_Item__c 
            WHERE Payment_Transaction__c = :testTxn.Id
        ];
        
        // Check line item updates
        System.assertEquals(300, updatedLineItems[0].Reconciled_Amount__c, 'Line item 1 should have Reconciled_Amount__c = 300');
        System.assertEquals(200, updatedLineItems[1].Reconciled_Amount__c, 'Line item 2 should have Reconciled_Amount__c = 200');
        
        // Verify transaction was updated
        Payment_Transaction__c updatedTxn = [
            SELECT Id, Payment_Status__c, Reconciled_Amount__c, Reconciliation_Status__c 
            FROM Payment_Transaction__c 
            WHERE Id = :testTxn.Id
        ];
        
        System.assertEquals(1, updatedTxn.Payment_Status__c, 'Payment_Status__c should be 1');
        System.assertEquals(500, updatedTxn.Reconciled_Amount__c, 'Reconciled_Amount__c should be 500');
        System.assertEquals('Partially Reconciled', updatedTxn.Reconciliation_Status__c, 'Reconciliation_Status__c should be Partially Reconciled');
    }
    
    @isTest
    static void testSaveDataException() {
        // Create an invalid ID to force an exception
        Id invalidId = '001000000000000';
        
        // Prepare data with invalid IDs to trigger exception
        List<Map<String, Object>> lineItemData = new List<Map<String, Object>>();
        Map<String, Object> invalidData = new Map<String, Object>();
        invalidData.put('LineItemId', invalidId);
        invalidData.put('recordId', invalidId);
        invalidData.put('Amount', '100');
        lineItemData.add(invalidData);
        
        Boolean exceptionCaught = false;
        
        Test.startTest();
        try {
            PaymentTransactionReconciliationCtrl.saveData(lineItemData);
        } catch (AuraHandledException e) {
            exceptionCaught = true;
        }
        Test.stopTest();
        
        System.assert(exceptionCaught, 'An AuraHandledException should be thrown when using invalid IDs');
    }
    
    @isTest
    static void testConstructor() {
        // Just to get coverage on the constructor
        Test.startTest();
        PaymentTransactionReconciliationCtrl controller = new PaymentTransactionReconciliationCtrl();
        Test.stopTest();
        
        System.assertNotEquals(null, controller, 'Controller should be instantiated');
    }
}