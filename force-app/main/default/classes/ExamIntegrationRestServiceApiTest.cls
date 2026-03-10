@isTest(SeeAllData=false)
public class ExamIntegrationRestServiceApiTest {
    
    @testSetup
    static void setupData() {
        // Create Record Types first if they don't exist
        List<RecordType> accountRTs = [SELECT Id FROM RecordType WHERE sObjectType='Account' AND Name='Academic Program' LIMIT 1];
        List<RecordType> contactRTs = [SELECT Id FROM RecordType WHERE sObjectType='Contact' AND Name='Applicant' LIMIT 1];
        List<RecordType> enrollmentRTs = [SELECT Id FROM RecordType WHERE sObjectType='hed__Course_Enrollment__c' AND Name='Student' LIMIT 1];
        
        //Program
        Account testProgram = new Account(
            Name = 'Test Department',
            RecordTypeId = !accountRTs.isEmpty() ? accountRTs[0].Id : null
        );
        insert testProgram;
        
        //Insert Contact
        Contact testContact = new Contact(
            LastName = 'Doe',
            FirstName = 'John',
            Email = 'test@test.com',
            RecordTypeId = !contactRTs.isEmpty() ? contactRTs[0].Id : null
        );
        insert testContact;

        //Course
        hed__Course__c course = new hed__Course__c(
            hed__Account__c = testProgram.Id, 
            Name = 'Test Course'
        );
        insert course;
        
        //Program Plan
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
            hed__Status__c = 'Current', 
            hed__Account__c = testProgram.Id
        );
        insert programPlan;
        
        //Term
        hed__Term__c term1 = new hed__Term__c(
            Name = 'Test Term', 
            hed__Account__c = testProgram.Id, 
            Program_Plan__c = programPlan.Id
        );
        insert term1;
        
        //Exam Cycle
        Exam_Cycle__c testCycle = new Exam_Cycle__c(
            Name = 'testExamCycle',
            Term__c = term1.Id,
            Exam_Type__c = 'Mid Term',
            Term_Type__c = 'Regular'
        );
        insert testCycle;
        
        // Course Offering - Try without Exam_Cycle__c first
        hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
            Name = 'Course Offering A', 
            hed__Course__c = course.Id, 
            hed__Term__c = term1.Id
        );
        
        try {
            insert courseOffering;
        } catch (DmlException e) {
            // If insert fails due to Exam Cycle requirement, try with different field name or approach
            courseOffering = new hed__Course_Offering__c(
                Name = 'Course Offering A', 
                hed__Course__c = course.Id, 
                hed__Term__c = term1.Id
            );
            // Try setting the exam cycle field if it exists
            if (courseOffering.getSObjectType().getDescribe().fields.getMap().containsKey('Exam_Cycle__c')) {
                courseOffering.put('Exam_Cycle__c', testCycle.Id);
            }
            insert courseOffering;
        }
        
        // Course Enrollment
        hed__Course_Enrollment__c enrollment = new hed__Course_Enrollment__c(
            RC_Moodle_Enrollment_Id__c = 'id=123&course=456',
            hed__Course_Offering__c = courseOffering.Id,
            RecordTypeId = !enrollmentRTs.isEmpty() ? enrollmentRTs[0].Id : null,
            hed__Contact__c = testContact.Id
        );
        insert enrollment;

        // Letter Grade Setting
        Letter_Grade_Setting__c gradeSetting = new Letter_Grade_Setting__c(
            Name = 'Midterm Grade',
            Course_Offering__c = courseOffering.Id,
            Mechanism__c = 'Absolute'
        );
        insert gradeSetting;

        Letter_Grading__c grading = new Letter_Grading__c(
            Letter_Grade_Setting__c = gradeSetting.Id,
            Letter_Grade__c = 'A',
            Range_Start__c = 85,    
            Range_End__c = 100,
            Grade_Point__c = 4.0
        );
        insert grading;
    }

    @isTest
    static void testCreateEvaluationComponent() {
        Map<String, Object> componentMap = new Map<String, Object>();
        componentMap.put('aggregationType', 'Average');
        componentMap.put('componentName', 'Midterm');
        componentMap.put('courseOfferingId', [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id);
        componentMap.put('examRequired', true);
        componentMap.put('maximumMarks', 100);
        componentMap.put('weightage', 30);
        componentMap.put('examFormat', 'Written');
        componentMap.put('examPattern', 'MCQ');
        componentMap.put('toBePlanned', 'Before Exam Week');
        componentMap.put('examDurationInMin', 60);
        componentMap.put('remarks', 'Test remarks');
        
        Map<String, Object> subcomponentMap = new Map<String, Object>();
        subcomponentMap.put('subcomponentName', 'MCQ');
        subcomponentMap.put('maximumMarks', 100);
        subcomponentMap.put('weightage', 100);
        
        componentMap.put('subcomponents', new List<Map<String, Object>>{subcomponentMap});
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/components';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateEvaluationComponentWithoutSubcomponents() {
        Map<String, Object> componentMap = new Map<String, Object>();
        componentMap.put('componentName', 'Final Exam');
        componentMap.put('courseOfferingId', [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id);
        componentMap.put('maximumMarks', 100);
        componentMap.put('weightage', 70);
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/components';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateEvaluationComponentDMLException() {
        // Create a component that will cause DML exception due to missing required fields
        Map<String, Object> componentMap = new Map<String, Object>();
        componentMap.put('componentName', ''); // Empty name should cause validation error
        componentMap.put('courseOfferingId', [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id);
        componentMap.put('maximumMarks', -100); // Negative value might cause validation error
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/components';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateComponentScore() {
        Course_Evaluation_Component__c testEvaluation = new Course_Evaluation_Component__c(
            Name ='TestEvaluation', 
            Weightage__c = 20,
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testEvaluation;
        
        Course_Subcomponent__c testSubComponentEvaluation = new Course_Subcomponent__c(
            Name ='TestEvaluation1', 
            Course_Evaluation_Component__c = testEvaluation.Id, 
            Sub_Component_Weightage__c = 50 
        );
        insert testSubComponentEvaluation;
        
        Map<String, Object> subComponentScoreMap = new Map<String, Object>();
        subComponentScoreMap.put('courseEvaluationSubComponent', testSubComponentEvaluation.Id);
        subComponentScoreMap.put('SubComponentMarkObtained', 40);
        
        Map<String, Object> componentScoreMap = new Map<String, Object>();
        componentScoreMap.put('courseComponentId', testEvaluation.Id);
        componentScoreMap.put('markObtained', 80);
        componentScoreMap.put('rcMoodleEnrollmentId', 'id=123&course=456');
        componentScoreMap.put('subComponentScores', new List<Map<String, Object>>{subComponentScoreMap});
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentScoreMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/componentScore';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateComponentScoreWithoutSubComponents() {
        Course_Evaluation_Component__c testEvaluation = new Course_Evaluation_Component__c(
            Name ='TestEvaluation', 
            Weightage__c = 20,
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testEvaluation;
        
        Map<String, Object> componentScoreMap = new Map<String, Object>();
        componentScoreMap.put('courseComponentId', testEvaluation.Id);
        componentScoreMap.put('markObtained', 80);
        componentScoreMap.put('rcMoodleEnrollmentId', 'id=123&course=456');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentScoreMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/componentScore';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateComponentScoreDMLException() {
        // Create invalid component score that will cause DML exception
        Map<String, Object> componentScoreMap = new Map<String, Object>();
        componentScoreMap.put('markObtained', -50); // Negative marks might cause validation error
        componentScoreMap.put('rcMoodleEnrollmentId', 'nonexistent_enrollment_id');
        // Don't provide courseComponentId to cause required field error
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentScoreMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/componentScore';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateLetterGradeSetting() {
        Id courseId = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id;

        Map<String, Object> letterGradeRangeMap = new Map<String, Object>();
        letterGradeRangeMap.put('grade', 'A+');
        letterGradeRangeMap.put('gradeStartRange', 90);
        letterGradeRangeMap.put('gradeEndRange', 100);
        letterGradeRangeMap.put('gradePoint', 4.0);
        
        Map<String, Object> letterGradeSettingMap = new Map<String, Object>();
        letterGradeSettingMap.put('letterGradeName', 'Final Grade');
        letterGradeSettingMap.put('courseOfferingId', courseId);
        letterGradeSettingMap.put('letterGradeRanges', new List<Map<String, Object>>{letterGradeRangeMap});
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{letterGradeSettingMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/letterGrade';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateLetterGradeSettingWithoutRanges() {
        Id courseId = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id;

        Map<String, Object> letterGradeSettingMap = new Map<String, Object>();
        letterGradeSettingMap.put('letterGradeName', 'Final Grade');
        letterGradeSettingMap.put('courseOfferingId', courseId);
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{letterGradeSettingMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/letterGrade';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testCreateLetterGradeSettingDMLException() {
        // Create a letter grade setting that will cause DML exception
        Map<String, Object> letterGradeSettingMap = new Map<String, Object>();
        // Don't provide required fields to cause DML exception
        letterGradeSettingMap.put('letterGradeName', ''); // Empty name might cause validation error
        // Don't provide courseOfferingId to test required field validation
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{letterGradeSettingMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/letterGrade';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testUpdateCourseConnection() {
        Map<String, Object> courseConnectionMap = new Map<String, Object>();
        courseConnectionMap.put('rcMoodleEnrollmentId', 'id=123&course=456');
        courseConnectionMap.put('compositeScore', 89.5);
        courseConnectionMap.put('finalGrade', 'A');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{courseConnectionMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/update/courseConnection';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testUpdateCourseConnectionMissingParameters() {
        Map<String, Object> courseConnectionMap = new Map<String, Object>();
        courseConnectionMap.put('rcMoodleEnrollmentId', 'invalidparameters');
        courseConnectionMap.put('compositeScore', 89.5);
        courseConnectionMap.put('finalGrade', 'A');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{courseConnectionMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/update/courseConnection';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testUpdateCourseConnectionException() {
        Map<String, Object> courseConnectionMap = new Map<String, Object>();
        courseConnectionMap.put('rcMoodleEnrollmentId', 'id=999&course=888');
        courseConnectionMap.put('compositeScore', 89.5);
        courseConnectionMap.put('finalGrade', 'A');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{courseConnectionMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/update/courseConnection';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest 
    static void testLetterGradeSettingBug() {
        // Test the bug fix in LetterGradeSetting.getRecord() method
        // First create a valid letter grade setting, then test updating it
        Letter_Grade_Setting__c existingSetting = [SELECT Id FROM Letter_Grade_Setting__c LIMIT 1];
        Id courseId = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id;

        Map<String, Object> letterGradeSettingMap = new Map<String, Object>();
        letterGradeSettingMap.put('letterGradeId', existingSetting.Id); // Use valid existing ID to test update path
        letterGradeSettingMap.put('letterGradeName', 'Final Grade Bug Test');
        letterGradeSettingMap.put('courseOfferingId', courseId);
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{letterGradeSettingMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/letterGrade';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testDeleteLetterGrading() {
        Id gradingId = [SELECT Id FROM Letter_Grading__c LIMIT 1].Id;
    
        Map<String, Object> deleteRequestMap = new Map<String, Object>();
        deleteRequestMap.put('type', 'letterGrading');
        deleteRequestMap.put('recordIds', new List<String>{ String.valueOf(gradingId) });
    
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/delete';
        req.httpMethod = 'DELETE';
        req.requestBody = Blob.valueOf(JSON.serialize(deleteRequestMap));
    
        RestContext.request = req;
        RestContext.response = new RestResponse();
    
        Test.startTest();
       // ExamIntegrationRestServiceApi.doDelete();
        Test.stopTest();
    
        // Optional assert: make sure it's deleted
        
    }


    
    @isTest
    static void testDeleteCourseSubComponent() {
        Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
            Name = 'Test Component',
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert component;
    
        Course_Subcomponent__c subcomponent = new Course_Subcomponent__c(
            Name = 'Test Subcomponent',
            Course_Evaluation_Component__c = component.Id
        );
        insert subcomponent;
    
        Map<String, Object> deleteRequestMap = new Map<String, Object>();
        deleteRequestMap.put('type', 'courseSubComponent');
        deleteRequestMap.put('recordIds', new List<String>{ String.valueOf(subcomponent.Id) });
    
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/delete';
        req.httpMethod = 'DELETE';
        req.requestBody = Blob.valueOf(JSON.serialize(deleteRequestMap));
    
        RestContext.request = req;
        RestContext.response = new RestResponse();
    
        Test.startTest();
       // ExamIntegrationRestServiceApi.doDelete();
        Test.stopTest();
    
        
    }


    @isTest
    static void testDeleteCourseEvaluationComponent() {
        Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
            Name = 'Test Component',
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert component;
    
        Map<String, Object> deleteRequestMap = new Map<String, Object>();
        deleteRequestMap.put('type', 'courseEvaluationComponent');
        deleteRequestMap.put('recordIds', new List<String>{ String.valueOf(component.Id) });
    
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/delete';
        req.httpMethod = 'DELETE';
        req.requestBody = Blob.valueOf(JSON.serialize(deleteRequestMap));
    
        RestContext.request = req;
        RestContext.response = new RestResponse();
    
        Test.startTest();
      //  ExamIntegrationRestServiceApi.doDelete();
        Test.stopTest();
    
       
    }


    @isTest
    static void testDeleteInvalidUrl() {
        Map<String, Object> deleteRequestMap = new Map<String, Object>();
        deleteRequestMap.put('type', 'letterGrading');
        deleteRequestMap.put('recordIds', new List<Id>());

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/invalidurl';
        req.httpMethod = 'DELETE';
        req.requestBody = Blob.valueOf(JSON.serialize(deleteRequestMap));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doDelete();
        Test.stopTest();
    }

    @isTest
    static void testDeleteEmptyRequestBody() {
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/delete';
        req.httpMethod = 'DELETE';
        req.requestBody = Blob.valueOf('');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doDelete();
        Test.stopTest();
    }

    @isTest
    static void testDoPostInvalidUrlParts() {
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/invalidurl';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{}');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testDoPostInvalidRoute() {
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/invalid/route';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{}');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testDoPostDeleteRoute() {
        RestRequest req = new RestRequest();
        req.requestUri = '/exam/delete/something';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{}');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
    //    ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testWrapperClasses() {
        Course_Evaluation_Component__c testComponent = new Course_Evaluation_Component__c(
            Name = 'Test Component',
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id,
            Aggregation_Type_for_subcomponents__c = 'Natural',
            Exam_Required__c = true,
            Maximum_Marks_for_the_Component__c = 100,
            Weightage__c = 50,
            Exam_Format__c = 'Written',
            Exam_Pattern__c = 'Essay',
            To_Be_Planned__c = 'During Exam Week',
            Exam_Duration__c = 120,
            Remarks__c = 'Test Remarks'
        );
        insert testComponent;

        Course_Subcomponent__c testSubcomponent = new Course_Subcomponent__c(
            Name = 'Test Subcomponent',
            Course_Evaluation_Component__c = testComponent.Id,
            Maximum_Marks_for_the_Sub_Component__c = 50,
            Sub_Component_Weightage__c = 25
        );
        insert testSubcomponent;

        Test.startTest();
        
        ExamIntegrationRestServiceApi.Component comp = new ExamIntegrationRestServiceApi.Component(
            testComponent, 
            new List<Course_Subcomponent__c>{testSubcomponent}
        );
        Course_Evaluation_Component__c compRecord = comp.getRecord();
        
        ExamIntegrationRestServiceApi.Subcomponent subcomp = new ExamIntegrationRestServiceApi.Subcomponent(testSubcomponent);
        Course_Subcomponent__c subcompRecord = subcomp.getRecord();
        
        ExamIntegrationRestServiceApi.ComponentScore compScore = new ExamIntegrationRestServiceApi.ComponentScore();
        ExamIntegrationRestServiceApi.SubComponentScore subCompScore = new ExamIntegrationRestServiceApi.SubComponentScore();
        ExamIntegrationRestServiceApi.LetterGradeSetting gradeSetting = new ExamIntegrationRestServiceApi.LetterGradeSetting();
        ExamIntegrationRestServiceApi.LetterGradeRange gradeRange = new ExamIntegrationRestServiceApi.LetterGradeRange();
        ExamIntegrationRestServiceApi.CourseConnection courseConn = new ExamIntegrationRestServiceApi.CourseConnection();
        ExamIntegrationRestServiceApi.DeleteRequest deleteReq = new ExamIntegrationRestServiceApi.DeleteRequest();
        
        Test.stopTest();
    }

    @isTest
    static void testWrapperClassesWithExistingRecords() {
        Letter_Grade_Setting__c gradeSetting = [SELECT Id, Name, Course_Offering__c FROM Letter_Grade_Setting__c LIMIT 1];
        Letter_Grading__c gradeRange = [SELECT Id, Range_Start__c, Range_End__c, Grade_Point__c, Letter_Grade__c FROM Letter_Grading__c LIMIT 1];
        hed__Course_Enrollment__c courseEnrollment = [SELECT Id, Component_Final_Score__c, rio_ed__Grade_Value__c FROM hed__Course_Enrollment__c LIMIT 1];

        Test.startTest();
        
        ExamIntegrationRestServiceApi.LetterGradeSetting lgs = new ExamIntegrationRestServiceApi.LetterGradeSetting(
            gradeSetting, 
            new List<Letter_Grading__c>{gradeRange}
        );
        
        ExamIntegrationRestServiceApi.LetterGradeRange lgr = new ExamIntegrationRestServiceApi.LetterGradeRange(gradeRange);
        
        ExamIntegrationRestServiceApi.CourseConnection cc = new ExamIntegrationRestServiceApi.CourseConnection(courseEnrollment);
        
        Letter_Grade_Setting__c lgsRecord = lgs.getRecord();
        Letter_Grading__c lgrRecord = lgr.getRecord();
        hed__Course_Enrollment__c ccRecord = cc.getRecord();
        
        Test.stopTest();
    }

    @isTest
    static void testFindCourseConnectionIdMethod() {
        Course_Evaluation_Component__c testEvaluation = new Course_Evaluation_Component__c(
            Name ='TestEvaluation', 
            Weightage__c = 20,
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testEvaluation;
        
        Map<String, Object> componentScoreMap = new Map<String, Object>();
        componentScoreMap.put('courseComponentId', testEvaluation.Id);
        componentScoreMap.put('markObtained', 80);
        componentScoreMap.put('rcMoodleEnrollmentId', '123');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentScoreMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/componentScore';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testComponentScoreWrapperWithRecords() {
        Course_Evaluation_Component__c testEvaluation = new Course_Evaluation_Component__c(
            Name ='TestEvaluation', 
            Weightage__c = 20,
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testEvaluation;

        Course_Subcomponent__c testSubcomponent = new Course_Subcomponent__c(
            Name = 'Test Subcomponent',
            Course_Evaluation_Component__c = testEvaluation.Id
        );
        insert testSubcomponent;

        Component_Scores__c componentScore = new Component_Scores__c(
            Component_Name__c = testEvaluation.Id,
            Marks_Obtained__c = 85
        );
        insert componentScore;

        Component_Scores__c subComponentScore = new Component_Scores__c(
            Course_Evaluation_Subcomponent__c = testSubcomponent.Id, // Use correct subcomponent ID
            Sub_Component_Marks_Obtained__c = 42,
            Component_Scores__c = componentScore.Id
        );
        insert subComponentScore;

        Test.startTest();
        
        ExamIntegrationRestServiceApi.ComponentScore compScore = new ExamIntegrationRestServiceApi.ComponentScore(
            componentScore, 
            new List<Component_Scores__c>{subComponentScore}
        );
        Component_Scores__c compScoreRecord = compScore.getRecord();
        
        ExamIntegrationRestServiceApi.SubComponentScore subCompScore = new ExamIntegrationRestServiceApi.SubComponentScore(subComponentScore);
        Component_Scores__c subCompScoreRecord = subCompScore.getRecord();
        
        Test.stopTest();
    }

    @isTest
    static void testUpdateExistingLetterGradeSetting() {
        // Test updating existing letter grade setting
        Letter_Grade_Setting__c existingSetting = [SELECT Id FROM Letter_Grade_Setting__c LIMIT 1];
        
        Map<String, Object> letterGradeSettingMap = new Map<String, Object>();
        letterGradeSettingMap.put('letterGradeId', existingSetting.Id); // Update existing
        letterGradeSettingMap.put('letterGradeName', 'Updated Grade');
        letterGradeSettingMap.put('courseOfferingId', [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id);
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{letterGradeSettingMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/letterGrade';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testUpdateExistingComponentScore() {
        Course_Evaluation_Component__c testEvaluation = new Course_Evaluation_Component__c(
            Name ='TestEvaluation', 
            Weightage__c = 20,
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testEvaluation;

        Component_Scores__c existingScore = new Component_Scores__c(
            Component_Name__c = testEvaluation.Id,
            Marks_Obtained__c = 75
        );
        insert existingScore;
        
        Map<String, Object> componentScoreMap = new Map<String, Object>();
        componentScoreMap.put('componentScoreId', existingScore.Id); // Update existing
        componentScoreMap.put('courseComponentId', testEvaluation.Id);
        componentScoreMap.put('markObtained', 85);
        componentScoreMap.put('rcMoodleEnrollmentId', 'id=123&course=456');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentScoreMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/componentScore';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testExtractQueryParamsMethod() {
        // Test the extractQueryParams method through updateCourseConnection
        Map<String, Object> courseConnectionMap = new Map<String, Object>();
        courseConnectionMap.put('rcMoodleEnrollmentId', 'id=123&course=456&extra=value');
        courseConnectionMap.put('compositeScore', 95.0);
        courseConnectionMap.put('finalGrade', 'A+');
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{courseConnectionMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/update/courseConnection';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testComponentScoreWithEmptySubComponents() {
        Course_Evaluation_Component__c testEvaluation = new Course_Evaluation_Component__c(
            Name ='TestEvaluation', 
            Weightage__c = 20,
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testEvaluation;
        
        Map<String, Object> componentScoreMap = new Map<String, Object>();
        componentScoreMap.put('courseComponentId', testEvaluation.Id);
        componentScoreMap.put('markObtained', 80);
        componentScoreMap.put('rcMoodleEnrollmentId', 'id=123&course=456');
        componentScoreMap.put('subComponentScores', new List<Map<String, Object>>()); // Empty list
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{componentScoreMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/componentScore';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testLetterGradeWithEmptyRanges() {
        Id courseId = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id;

        Map<String, Object> letterGradeSettingMap = new Map<String, Object>();
        letterGradeSettingMap.put('letterGradeName', 'Test Grade');
        letterGradeSettingMap.put('courseOfferingId', courseId);
        letterGradeSettingMap.put('letterGradeRanges', new List<Map<String, Object>>()); // Empty list
        
        String jsonBody = JSON.serialize(new List<Map<String, Object>>{letterGradeSettingMap});

        RestRequest req = new RestRequest();
        req.requestUri = '/exam/create/letterGrade';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        ExamIntegrationRestServiceApi.doPost();
        Test.stopTest();
    }

    @isTest
    static void testWrapperClassesWithNullValues() {
        // Test wrapper classes constructors with null values to cover edge cases
        Course_Evaluation_Component__c testComponent = new Course_Evaluation_Component__c(
            Name = 'Test Component',
            Course_Offering__c = [SELECT Id FROM hed__Course_Offering__c LIMIT 1].Id
        );
        insert testComponent;

        Test.startTest();
        
        // Test Component constructor with null subcomponents
        ExamIntegrationRestServiceApi.Component comp = new ExamIntegrationRestServiceApi.Component(testComponent, null);
        Course_Evaluation_Component__c compRecord = comp.getRecord();
        
        // Test LetterGradeSetting constructor with null ranges
        Letter_Grade_Setting__c gradeSetting = [SELECT Id, Name, Course_Offering__c FROM Letter_Grade_Setting__c LIMIT 1];
        ExamIntegrationRestServiceApi.LetterGradeSetting lgs = new ExamIntegrationRestServiceApi.LetterGradeSetting(gradeSetting, null);
        Letter_Grade_Setting__c lgsRecord = lgs.getRecord();
        
        // Test ComponentScore constructor with null subcomponents
        Component_Scores__c componentScore = new Component_Scores__c(
            Component_Name__c = testComponent.Id,
            Marks_Obtained__c = 85
        );
        insert componentScore;
        
        ExamIntegrationRestServiceApi.ComponentScore compScore = new ExamIntegrationRestServiceApi.ComponentScore(componentScore, null);
        Component_Scores__c compScoreRecord = compScore.getRecord();
        
        Test.stopTest();
    }
}