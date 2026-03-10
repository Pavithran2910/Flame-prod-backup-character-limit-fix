@isTest
private class CourseOfferingExmConnectionHandlerTest {
    
    static testMethod void testCreateExamConnections() {

        Account acc = new Account(Name = 'Institute');
        insert acc;
        
        hed__Program_Plan__c prgPlan = new hed__Program_Plan__c(
            Name = 'Program plan',
            hed__Account__c = acc.Id,
            hed__Start_Date__c = Date.today(),
            hed__End_Date__c = Date.today() + 15,
            hed__Status__c = 'Current',
            Batch__c = '2023'
        );
        insert prgPlan;
        
        hed__Term__c term = new hed__Term__c(
            hed__Account__c = acc.Id,
            Program_Plan__c = prgPlan.Id,
            hed__Start_Date__c = Date.today(),
            hed__End_Date__c = Date.today() + 15,
            Name = 'Term 1'
        );
        insert term;
        
        hed__Course__c course = new hed__Course__c(
            Name = 'Course A',
            hed__Account__c = acc.Id,
            hed__Credit_Hours__c = 3
        );
        insert course;
        
        hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
            Name = 'Offering A',
            hed__Course__c = course.Id,
            hed__Term__c = term.Id
        );
        insert courseOffering;
        
        hed__Course_Offering__c courseOfferingWithoutEnrollment = new hed__Course_Offering__c(
            Name = 'Offering B',
            hed__Course__c = course.Id,
            hed__Term__c = term.Id
        );
        insert courseOfferingWithoutEnrollment;
        
        Course_Evaluation_Component__c evalComponent = new Course_Evaluation_Component__c(
            Name = 'Midterm',
            Exam_Required__c = true,
            Exam_Type__c = 'Retest'
        );
        insert evalComponent;
        
        Exam__c exam = new Exam__c(
            Exam_Name__c = 'Mid Term',
            Course_Evaluation_Component__c = evalComponent.Id,
            Exam_Type__c = 'Retest'
        );
        insert exam;
        
        Contact student = new Contact(LastName = 'Student One', Email = 'student@example.com');
        insert student;
        
        Id studentRT = Schema.SObjectType.hed__Course_Enrollment__c.getRecordTypeInfosByDeveloperName().get('Student').getRecordTypeId();
        
        hed__Course_Enrollment__c enrollment = new hed__Course_Enrollment__c(
            hed__Course_Offering__c = courseOffering.Id,
            hed__Contact__c = student.Id,
            RecordTypeId = studentRT
        );
        insert enrollment;
        
        Test.startTest();
        
        Course_Offering_Exam_Connection__c validExamConn = new Course_Offering_Exam_Connection__c(
            Course_Offering__c = courseOffering.Id,
            Exam__c = exam.Id
        );
        insert validExamConn;
        
        Course_Offering_Exam_Connection__c noEnrollExamConn = new Course_Offering_Exam_Connection__c(
            Course_Offering__c = courseOfferingWithoutEnrollment.Id,
            Exam__c = exam.Id
        );
        insert noEnrollExamConn;
        
        Test.stopTest();
    }
}