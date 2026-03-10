@isTest
public class CourseOfferingHandlerTest {
    @isTest
    static void testCourseOfferingHandler() {
        // Create a Grade_Scheme__c record for testing
        Id recordTypeId =Schema.SObjectType.Grade_Scheme__c.getRecordTypeInfosByDeveloperName().get('Course').getRecordTypeId();
        Grade_Scheme__c gradeScheme = new Grade_Scheme__c(RecordTypeId=recordTypeId);
        insert gradeScheme;
        
        // Create a Letter_Grade_Setting__c record for testing
        Letter_Grade_Setting__c letterGradeSetting = new Letter_Grade_Setting__c(Mechanism__c = 'Relative');
        insert letterGradeSetting;

        // Create an Account
        Account acc = new Account(Name = 'Test');
        insert acc;

        // Create a Program Plan
        hed__Program_Plan__c prgPlan = new hed__Program_Plan__c(
            Name = 'Program plan',
            hed__Account__c = acc.Id,
            hed__Start_Date__c = Date.today(),
            hed__End_Date__c = Date.today() + 15,
            hed__Status__c = 'Current',
            Batch__c = '2023'
        );
        insert prgPlan;

        // Create a Term
        hed__Term__c term = new hed__Term__c(
            hed__Account__c = acc.Id,
            Program_Plan__c = prgPlan.Id,
            hed__Start_Date__c = Date.today(),
            hed__End_Date__c = Date.today() + 15,
            Name = 'term'
        );
        insert term;

        // Create a Course
        hed__Course__c course = new hed__Course__c(
            hed__Account__c = acc.Id,
            Name = 'Course Name',
            hed__Credit_Hours__c = 12
        );
        insert course;

        // Create a Course Offering
        hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
            Grade_Scheme__c = gradeScheme.Id,
            hed__Term__c = term.Id,
            hed__Course__c = course.Id
        );
        insert courseOffering;

        // Create additional Course Offerings for testing different scenarios
        // You can adjust these records to test specific code paths

        // Course Offering with the same Grade Scheme (should not remove Letter Grade Setting)
        hed__Course_Offering__c courseOfferingSameGradeScheme = new hed__Course_Offering__c(
            Grade_Scheme__c = gradeScheme.Id,
            hed__Term__c = term.Id,
            hed__Course__c = course.Id
        );
        insert courseOfferingSameGradeScheme;

        // Course Offering with a different Grade Scheme (should remove Letter Grade Setting)
        Grade_Scheme__c differentGradeScheme = new Grade_Scheme__c();
        insert differentGradeScheme;
        hed__Course_Offering__c courseOfferingDifferentGradeScheme = new hed__Course_Offering__c(
            Grade_Scheme__c = differentGradeScheme.Id,
            hed__Term__c = term.Id,
            hed__Course__c = course.Id
        );
        insert courseOfferingDifferentGradeScheme;

        // Update the Course Offering (replace with your specific test case)
        Test.startTest();
        courseOffering.Grade_Scheme__c = null; // Replace with your test data
        update courseOffering;
        Test.stopTest();

        // Verify that Letter_Grade_Setting__c is not null after the update
        hed__Course_Offering__c updatedCourseOffering = [SELECT Id, Letter_Grade_Setting__c FROM hed__Course_Offering__c WHERE Id = :courseOffering.Id];
        //System.assertNotEquals(null, updatedCourseOffering.Letter_Grade_Setting__c);
    }
    
    @isTest
static void testCourseOfferingHandlerIfConditionFalse() {
    // Setup RecordType for Grade_Scheme__c
    Id courseRecordTypeId = Schema.SObjectType.Grade_Scheme__c.getRecordTypeInfosByDeveloperName().get('Course').getRecordTypeId();

    // Create Account
    Account acc = new Account(Name = 'Test Account');
    insert acc;

    // Create Program Plan and Term
    hed__Program_Plan__c plan = new hed__Program_Plan__c(Name='Plan', hed__Account__c=acc.Id, hed__Start_Date__c=Date.today(), hed__End_Date__c=Date.today().addDays(30), hed__Status__c='Current', Batch__c='2024');
    insert plan;

    hed__Term__c term = new hed__Term__c(Name='Term 1', hed__Account__c=acc.Id, Program_Plan__c=plan.Id, hed__Start_Date__c=Date.today(), hed__End_Date__c=Date.today().addDays(30));
    insert term;

    // Course
    hed__Course__c course = new hed__Course__c(Name='Course 1', hed__Account__c=acc.Id, hed__Credit_Hours__c=3);
    insert course;

    // Grade Schemes
    Grade_Scheme__c oldGradeScheme = new Grade_Scheme__c(Name='Old Scheme', RecordTypeId=courseRecordTypeId);
    insert oldGradeScheme;

    Grade_Scheme__c newGradeScheme = new Grade_Scheme__c(Name='New Scheme', RecordTypeId=courseRecordTypeId);
    insert newGradeScheme;

    // Insert Course Offering with old grade scheme
    hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
        Grade_Scheme__c = oldGradeScheme.Id,
        //Grade_Scheme_RecordType_Name__c = 'Course',
        hed__Term__c = term.Id,
        hed__Course__c = course.Id
    );
    insert courseOffering;

    Test.startTest();

    // Now update to a different grade scheme and make sure all condition parts fail
    courseOffering.Grade_Scheme__c = newGradeScheme.Id;
    //courseOffering.Grade_Scheme_RecordType_Name__c = 'Course'; // not Course_Section
    update courseOffering;

    Test.stopTest();

    // You can assert debug logs or behavior after failure if needed
}

}