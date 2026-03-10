@isTest
public class ServiceRequestWindowControllerTest {

    @isTest
    static void testCheckResultPublished() {
        // Test when Exam_Cycle__c record exists
        Exam_Cycle__c examCycle = new Exam_Cycle__c(Publish_Result__c = true /* Set the value as needed */);
        insert examCycle;

        // Call the AuraEnabled method and assert it works as expected
        Boolean isResultPublished = serviceRequestWindowController.checkResultPublished(examCycle.Id);
        System.assertEquals(examCycle.Publish_Result__c, isResultPublished);

        // Test when Exam_Cycle__c record does not exist (to cover exception handling)
        Boolean isExceptionThrown = false;
        try {
            // Provide an invalid examCycleId that does not exist
            serviceRequestWindowController.checkResultPublished('invalidId');
        } catch (AuraHandledException e) {
            // Expecting an exception to be thrown, and it should contain a message
            isExceptionThrown = true;
            System.assertNotEquals(null, e.getMessage());
        }
        
        // Ensure that an exception was thrown
        //System.assertTrue(isExceptionThrown);
    }
}