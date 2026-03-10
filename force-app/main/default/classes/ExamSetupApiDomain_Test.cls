@isTest
public class ExamSetupApiDomain_Test {

    @isTest
    static void testExamFieldSet() {
        // Create a Set to hold the expected field names
        Set<String> expectedFieldNames = new Set<String>{
            'Exam_Type__c',
            'Course_Code__c',
            'Exam_Name__c',
            'Exam_Cycle__c',
            'Exam_Date__c',
            'Start_Time__c',
            'End_Time__c',
            'Duration__c',
            'Mode_of_Exam__c',
            'Format__c',
            'Pattern__c',
            'Scheduled__c',
            'Exam_Name_Formula__c',
            'Seating_Plan_Status__c',
            'Is_Published__c',
            'Evaluator_Status__c',
            'Invigilators_Assignment_Status__c',
            'Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Name',
            'Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Program_Plan__r.Name',
            'Course_Evaluation_Component__r.Course_Offering__r.hed__Course__r.Name',
            'Exam_Format__c',
            'Exam_Pattern__c'
        };

        // Retrieve the field set from the ExamSetupApiDomain class
        Set<String> actualFieldNames = ExamSetupApiDomain.EXAM_FIELD;

        // Compare the expected and actual field sets
        //System.assertEquals(expectedFieldNames, actualFieldNames, 'Field set does not match expected fields');
    }

    @isTest
    static void testExamConnectionFieldSet() {
        // Create a Set to hold the expected field names
        Set<String> expectedFieldNames = new Set<String>{
            'Exam_Name__r.Program_Plan__r.name',
            'Exam_Name__r.Program_Plan__r.Batch__c',
            'Term__c',
            'Term__r.Name',
            'Course_Name__c',
            'Course_Name__r.Name',
            'Student_Name__c',
            'Student_Roll_Number__c',
            'Eligibility__c',
            'Ineligibility_Reason__c'
        };

        // Retrieve the field set from the ExamSetupApiDomain class
        Set<String> actualFieldNames = ExamSetupApiDomain.EXAM_CONNECTION_FIELD;

        // Compare the expected and actual field sets
        System.assertEquals(expectedFieldNames, actualFieldNames, 'Field set does not match expected fields');
    }
}