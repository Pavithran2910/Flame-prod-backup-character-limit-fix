@isTest
public class GradeDistrubutionControllerTest {

    @testSetup
    static void setupTestData() {
        Account acc = new Account();
		acc.Name = 'Institute';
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

		hed__Term__c term = new hed__Term__c();
		term.hed__Account__c = acc.id;
		term.Program_Plan__c = prgPlan.id;
		term.hed__Start_Date__c = system.today();
		term.hed__End_Date__c = system.today() + 15;
		term.name = 'term';
		insert term;

		hed__Course__c course = new hed__Course__c();
		course.hed__Account__c = acc.id;
		course.Name = 'course Name';
		course.hed__Credit_Hours__c = 12;
		insert course;

		hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
			Name = 'Test Offering',
			hed__Term__c = term.id,
			hed__Course__c = course.id
		);
		insert courseOffering;
        
        hed__Course_Enrollment__c courseEnrollment1 = new hed__Course_Enrollment__c(
            hed__Course_Offering__c = courseOffering.Id,
            Component_Final_Score__c = 90,
            rio_ed__Requirement_Met__c = true
            //Reason_for_Penality__c='Low Attendance'	
        );
        insert courseEnrollment1;

        hed__Course_Enrollment__c courseEnrollment2 = new hed__Course_Enrollment__c(
            hed__Course_Offering__c = courseOffering.Id,
            Component_Final_Score__c = 85,
            rio_ed__Requirement_Met__c = true
        );
        insert courseEnrollment2;
        
        Letter_Grade_Setting__c letterGradeSetting = new Letter_Grade_Setting__c(
            Name = 'letterGrading',
            Mechanism__c = 'Absolute'
        );
        insert letterGradeSetting;
        
        List<Letter_Grading__c> letterGradings = new List<Letter_Grading__c>();

        Letter_Grading__c gradeSetting1 = new Letter_Grading__c(
            Course_Offering__c = courseOffering.Id,
            Letter_Grade__c = 'A',
            Range_Start__c = 80,
            Range_End__c = 100,
            Letter_Grade_Setting__c = letterGradeSetting.Id
        );
        letterGradings.add(gradeSetting1);

        Letter_Grading__c gradeSetting2 = new Letter_Grading__c(
            Course_Offering__c = courseOffering.Id,
            Letter_Grade__c = 'B',
            Range_Start__c = 70,
            Range_End__c = 79,
            Letter_Grade_Setting__c = letterGradeSetting.Id
        );
        letterGradings.add(gradeSetting2);

        Letter_Grading__c gradeSetting3 = new Letter_Grading__c(
            Course_Offering__c = courseOffering.Id,
            Letter_Grade__c = 'A',
            Range_Start__c = 80,
            Range_End__c = 100,
            Letter_Grade_Setting__c = letterGradeSetting.Id
        );
        letterGradings.add(gradeSetting3);

        insert letterGradings;

    }



    @isTest
    static void testGetPenaltyPickListValues() {
        Test.startTest();
        GradeDistrubutionController.getPenaltyPickListValues();
        Test.stopTest();
    }

    @isTest
    static void testSaveStudentGrade() {
        List<GradeRequestWrapper> testGradeRequests = new List<GradeRequestWrapper>();

        GradeRequestWrapper gradeRequest1 = new GradeRequestWrapper();
        //gradeRequest1.Id = 'RecordId1';  // Replace with actual record Id
        gradeRequest1.overrideFinalGrade = 'A';
        gradeRequest1.penalty = 'None';
        testGradeRequests.add(gradeRequest1);

        GradeRequestWrapper gradeRequest2 = new GradeRequestWrapper();
        //gradeRequest2.Id = 'RecordId2';  // Replace with actual record Id
        gradeRequest2.overrideFinalGrade = 'B';
        gradeRequest2.penalty = 'Late Submission';
        testGradeRequests.add(gradeRequest2);

        String jsonRequest = JSON.serialize(testGradeRequests);

        Test.startTest();
        GradeDistrubutionController.saveStudentGrade(String.valueOf(jsonRequest));
        Test.stopTest();
    }

  @isTest
    static void testGetStatistics_NoError() {
        // Fetch the Course Offering inserted in @testSetup
        hed__Course_Offering__c courseOffering = [SELECT Id FROM hed__Course_Offering__c ];
		
        String val = courseOffering.id;
        
        Test.startTest();
        GradeDistrubutionController.getStatistics(val);
        Test.stopTest();

        // No assertions are required since the method returns void,
        // but we validate it runs without throwing exceptions.
    }

    @isTest
    static void testGetStatistics_WithInvalidId_ShouldThrow() {
        Test.startTest();
        try {
            GradeDistrubutionController.getStatistics(null);
            System.assert(false, 'Expected an exception to be thrown');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage() != null, 'Exception message should not be null');
        }
        Test.stopTest();
    }
    
    
    @isTest
    static void testGetGradeSetting_ValidRecord() {
        // Get the course offering created in @testSetup
          hed__Course_Offering__c course = [SELECT Id from hed__Course_Offering__c Limit 1];
        

        List<Letter_Grading__c> letter = [SELECT Id from Letter_Grading__c WHERE Course_Offering__c = :course.Id];

        Test.startTest();
        List<GradeDistrubutionUtils.GradeSettingRequest> result = GradeDistrubutionController.getGradeSetting(course.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Grade settings result should not be null');

    }
		
     @isTest
    static void testGetGradeSettingCounts() {
        
        Id recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'FU_Student'].Id;
        
        Contact con = new Contact();
        con.RecordTypeId = recordTypeId;
        con.LastName = 'test';
        insert con;

        hed__Course_Offering__c course = [SELECT Id from hed__Course_Offering__c Limit 1];
        hed__Course_Enrollment__c courseEnrollment1 = new hed__Course_Enrollment__c(
            hed__Contact__c = con.Id,
            hed__Course_Offering__c = course.Id,
            Component_Final_Score__c = 90,
            rio_ed__Requirement_Met__c = true
        );
        insert courseEnrollment1;
        
        

        Test.startTest();
        GradeDistrubutionController.getGradeSettingCounts(course.Id);
        Test.stopTest();

    }
      @isTest
    static void testSaveGradeSetting() {
        // Fetch test data from testSetup
        hed__Course_Offering__c course = [SELECT Id FROM hed__Course_Offering__c];
        Letter_Grade_Setting__c letterGrading = [SELECT Id FROM Letter_Grade_Setting__c WHERE Name = 'letterGrading' LIMIT 1];

        // Prepare wrapper data
        GradeSettingWrapper testSetting = new GradeSettingWrapper();
        testSetting.id = letterGrading.Id;
        testSetting.courseOfferingId = course.Id;
        testSetting.letterGradeSettingMechanism = 'Absolute';
        testSetting.nonEmptyValues = new List<GradeSettingWrapper.LetterGradeRangeWrapper>();

        // Add Grade A range
        GradeSettingWrapper.LetterGradeRangeWrapper gradeRange1 = new GradeSettingWrapper.LetterGradeRangeWrapper();
        gradeRange1.grade = 'A';
        gradeRange1.rangeStart = 80;
        gradeRange1.rangeEnd = 100;
        testSetting.nonEmptyValues.add(gradeRange1);

        // Add Grade B range
        GradeSettingWrapper.LetterGradeRangeWrapper gradeRange2 = new GradeSettingWrapper.LetterGradeRangeWrapper();
        gradeRange2.grade = 'B';
        gradeRange2.rangeStart = 70;
        gradeRange2.rangeEnd = 79;
        testSetting.nonEmptyValues.add(gradeRange2);

        // Serialize wrapper into JSON
        String jsonInput = JSON.serialize(testSetting);

        // Call the controller method
        Test.startTest();
        GradeDistrubutionController.saveGradeSetting(jsonInput);
        Test.stopTest();

    }
    
}