@isTest
public class populateGradingOnFinalSubControllerTest {
    @isTest
    static void testPopulateGrade() {
        // Create test data: hed__Course_Offering__c, Letter_Grading__c, and hed__Course_Enrollment__c records

        // Create a hed__Course_Offering__c record
         Account acc = new Account(Name = 'Institute');
    insert acc;

    Contact con = new Contact(LastName = 'Faculty', Email = 'faculty@gmail.com');
    insert con;

    hed__Program_Plan__c prgPlan = new hed__Program_Plan__c(
        Name = 'Program plan',
        hed__Account__c = acc.Id,
        hed__Start_Date__c = Date.today(),
        hed__End_Date__c = Date.today() + 15,
        hed__Status__c = 'Current',
        //intake__c = 'Jan',
        Batch__c = '2023'
    );
    insert prgPlan;
         hed__Term__c term = new hed__Term__c(
        hed__Account__c = acc.Id,
        Program_Plan__c = prgPlan.Id,
        hed__Start_Date__c = Date.today(),
        hed__End_Date__c = Date.today() + 15,
        Name = 'term'
    );
    insert term;
         hed__Course__c course = new hed__Course__c(
        hed__Account__c = acc.Id,
        Name = 'Course Name',
        hed__Credit_Hours__c = 12
    );
    insert course;
        Letter_Grade_Setting__c letterGradeSetting = new Letter_Grade_Setting__c( Mechanism__c  = 'Absolute');
        Insert letterGradeSetting;
        
        Id recordTypeId1 =Schema.SObjectType.Grade_Scheme__c.getRecordTypeInfosByDeveloperName().get('Course').getRecordTypeId();
        Grade_Scheme__c gradeScheme = new Grade_Scheme__c(RecordTypeId=recordTypeId1);
        insert gradeScheme;
        
        hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
            Name = 'Test Course Offering',
            //Grade_Scheme_RecordType_Name__c = 'Course',
            hed__Term__c = term.id,
            hed__Course__c = course.id,
            Letter_Grade_Setting__c = letterGradeSetting.Id,
            Grade_Scheme__c = gradeScheme.Id
        );
        insert courseOffering;
        
        

        // Create Letter_Grading__c records
        List<Letter_Grading__c> letterGradings = new List<Letter_Grading__c>();
        for (Integer i = 0; i < 5; i++) {
            Letter_Grading__c letterGrading = new Letter_Grading__c(
                Letter_Grade_Setting__c = letterGradeSetting.Id,
                Range_Start__c = 0.0,
                Range_End__c = 10.0,
                Letter_Grade__c = 'A',
                Grade_Point__c = 4.0
            );
            letterGradings.add(letterGrading);
        }
        insert letterGradings;
        
        Id recordTypeId =
  Schema.SObjectType.hed__Course_Enrollment__c.getRecordTypeInfosByName()
    .get('Student').getRecordTypeId();

        // Create hed__Course_Enrollment__c records
        List<hed__Course_Enrollment__c> courseEnrollments = new List<hed__Course_Enrollment__c>();
        for (Integer i = 0; i < 5; i++) {
            hed__Course_Enrollment__c courseEnrollment = new hed__Course_Enrollment__c(
                hed__Course_Offering__c = courseOffering.Id,
                Component_Final_Score__c = 8.0,
                RecordTypeId = recordTypeId
            );
            courseEnrollments.add(courseEnrollment);
        }
        insert courseEnrollments;

        // Call the method to populate grading
        Test.startTest();
        populateGradingOnFinalSubController.populateGrade(courseOffering.Id);
        Test.stopTest();

    }
        @isTest
    static void testPopulateGrade1() {
        // Create test data: hed__Course_Offering__c, Letter_Grading__c, and hed__Course_Enrollment__c records

        // Create a hed__Course_Offering__c record
         Account acc = new Account(Name = 'Institute');
    insert acc;

    Contact con = new Contact(LastName = 'Faculty', Email = 'faculty@gmail.com');
    insert con;

    hed__Program_Plan__c prgPlan = new hed__Program_Plan__c(
        Name = 'Program plan',
        hed__Account__c = acc.Id,
        hed__Start_Date__c = Date.today(),
        hed__End_Date__c = Date.today() + 15,
        hed__Status__c = 'Current',
        //intake__c = 'Jan',
        Batch__c = '2023'
    );
    insert prgPlan;
         hed__Term__c term = new hed__Term__c(
        hed__Account__c = acc.Id,
        Program_Plan__c = prgPlan.Id,
        hed__Start_Date__c = Date.today(),
        hed__End_Date__c = Date.today() + 15,
        Name = 'term'
    );
    insert term;
         hed__Course__c course = new hed__Course__c(
        hed__Account__c = acc.Id,
        Name = 'Course Name',
        hed__Credit_Hours__c = 12
    );
    insert course;
        Letter_Grade_Setting__c letterGradeSetting = new Letter_Grade_Setting__c( Mechanism__c  = 'Relative');
        Insert letterGradeSetting;
        
        Id recordTypeId1 =Schema.SObjectType.Grade_Scheme__c.getRecordTypeInfosByDeveloperName().get('Course').getRecordTypeId();
        Grade_Scheme__c gradeScheme = new Grade_Scheme__c(RecordTypeId=recordTypeId1);
        insert gradeScheme;
        
        hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
            Name = 'Test Course Offering',
            //Grade_Scheme_RecordType_Name__c = 'Course',
            hed__Term__c = term.id,
            hed__Course__c = course.id,
            Letter_Grade_Setting__c = letterGradeSetting.Id,
            Grade_Scheme__c = gradeScheme.Id
        );
        insert courseOffering;
        
        

        // Create Letter_Grading__c records
        List<Letter_Grading__c> letterGradings = new List<Letter_Grading__c>();
        for (Integer i = 0; i < 5; i++) {
            Letter_Grading__c letterGrading = new Letter_Grading__c(
                Letter_Grade_Setting__c = letterGradeSetting.Id,
                Range_Start__c = 0.0,
                Range_End__c = 10.0,
                Letter_Grade__c = 'A',
                Grade_Point__c = 4.0
            );
            letterGradings.add(letterGrading);
        }
        insert letterGradings;
        
        Id recordTypeId =
  Schema.SObjectType.hed__Course_Enrollment__c.getRecordTypeInfosByName()
    .get('Student').getRecordTypeId();

        // Create hed__Course_Enrollment__c records
        List<hed__Course_Enrollment__c> courseEnrollments = new List<hed__Course_Enrollment__c>();
        for (Integer i = 0; i < 5; i++) {
            hed__Course_Enrollment__c courseEnrollment = new hed__Course_Enrollment__c(
                hed__Course_Offering__c = courseOffering.Id,
                Component_Final_Score__c = 8.0,
                RecordTypeId = recordTypeId
            );
            courseEnrollments.add(courseEnrollment);
        }
        insert courseEnrollments;

        // Call the method to populate grading
        Test.startTest();
        populateGradingOnFinalSubController.populateGrade(courseOffering.Id);
        Test.stopTest();

    }
}