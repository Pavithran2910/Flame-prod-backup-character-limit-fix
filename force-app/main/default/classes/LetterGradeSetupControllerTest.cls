@isTest
private class LetterGradeSetupControllerTest {

    @testSetup
    static void setupData() {

        // Create Letter_Grade_Setting__c
        Letter_Grade_Setting__c masterSetting = new Letter_Grade_Setting__c(
            Name = 'Test Master',
            Mechanism__c = 'Absolute',
            Is_Active__c = true,
            RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Letter_Grade_Setting__c' AND DeveloperName = 'Master' LIMIT 1].Id
        );
        insert masterSetting;

        // Related grading
        Letter_Grading__c grade = new Letter_Grading__c(
            Range_Start__c = 90,
            Range_End__c = 100,
            Letter_Grade__c = 'A',
            Grade_Point__c = 4,
            Definition__c = 'Excellent',
            Letter_Grade_Setting__c = masterSetting.Id
        );
        insert grade;
    }

    @isTest
    static void testGetLetterGradeSettingsWithIdAndWithoutId() {
        // Get inserted setting
        Letter_Grade_Setting__c setting = [SELECT Id FROM Letter_Grade_Setting__c LIMIT 1];

        // With ID
        LetterGradeSetupController.LetterGradeSetting result = LetterGradeSetupController.getLetterGradeSettings(setting.Id);

        // Without ID
        LetterGradeSetupController.LetterGradeSetting defaultResult = LetterGradeSetupController.getLetterGradeSettings(null);
    }

    @isTest
    static void testSaveLetterGradeSettingsWithUpdateAndDelete() {
        Letter_Grade_Setting__c setting = [SELECT Id, RecordType.DeveloperName FROM Letter_Grade_Setting__c LIMIT 1];
        List<Letter_Grading__c> ranges = [SELECT Id FROM Letter_Grading__c WHERE Letter_Grade_Setting__c = :setting.Id];

        // Build wrapper
        LetterGradeSetupController.LetterGradeSetting settingWrap = new LetterGradeSetupController.LetterGradeSetting();
        settingWrap.Id = setting.Id;
        settingWrap.name = 'Updated Test Master';
        settingWrap.recordType = setting.RecordType.DeveloperName;
        settingWrap.mechanism = 'Absolute';
        settingWrap.isActive = true;

        // Modify one range, remove others (to test deletion logic)
        LetterGradeSetupController.LetterGradeRange range = new LetterGradeSetupController.LetterGradeRange(
            new Letter_Grading__c(
                Id = ranges[0].Id,
                Range_Start__c = 85,
                Range_End__c = 95,
                Letter_Grade__c = 'B',
                Grade_Point__c = 3.0,
                Definition__c = 'Good'
            )
        );
        settingWrap.gradeRanges = new List<LetterGradeSetupController.LetterGradeRange>{ range };

        String inputJSON = JSON.serialize(settingWrap);

        Test.startTest();
        LetterGradeSetupController.saveLetterGradeSettings(inputJSON, true);
        Test.stopTest();
    }

    @isTest
    static void testCheckActiveLetterGrade() {
        Letter_Grade_Setting__c setting = [SELECT Id, Mechanism__c FROM Letter_Grade_Setting__c LIMIT 1];
        Boolean result = LetterGradeSetupController.checkActiveLetterGrade(setting.Id, setting.Mechanism__c);
    }

    @isTest
    static void testSaveLetterGradeSettingsInsertNew() {
        // New record (no Id) test
        LetterGradeSetupController.LetterGradeSetting newSetting = new LetterGradeSetupController.LetterGradeSetting();
        newSetting.name = 'Insert Test';
        newSetting.recordType = 'Master';
        newSetting.mechanism = 'New Mechanism';
        newSetting.isActive = true;
        newSetting.gradeRanges = new List<LetterGradeSetupController.LetterGradeRange>();

        // Add 1 new range
        LetterGradeSetupController.LetterGradeRange newRange = new LetterGradeSetupController.LetterGradeRange(
            new Letter_Grading__c(
                Range_Start__c = 70,
                Range_End__c = 80,
                Letter_Grade__c = 'C',
                Grade_Point__c = 2.0,
                Definition__c = 'Average'
            )
        );
        newSetting.gradeRanges.add(newRange);

        String inputJSON = JSON.serialize(newSetting);

        Test.startTest();
        try{
        LetterGradeSetupController.saveLetterGradeSettings(inputJSON, false);
        } catch(Exception e){}
        Test.stopTest();
    }
	@isTest
    static void testDeactiveOldLetterGradeSettingCoverage() {
        // Insert original active setting with same mechanism
        Letter_Grade_Setting__c oldActive = new Letter_Grade_Setting__c(
            Name = 'Old Active',
            Mechanism__c = 'Absolute',
            Is_Active__c = true,
            RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Letter_Grade_Setting__c' AND DeveloperName = 'Master' LIMIT 1].Id
        );
        insert oldActive;
    
        LetterGradeSetupController.LetterGradeSetting newSetting = new LetterGradeSetupController.LetterGradeSetting();
        newSetting.name = 'New Active';
        newSetting.recordType = 'Master';
        newSetting.mechanism = 'Absolute';
        newSetting.isActive = true;
        newSetting.gradeRanges = new List<LetterGradeSetupController.LetterGradeRange>();
    
        String jsonInput = JSON.serialize(newSetting);
    
        Test.startTest();
        LetterGradeSetupController.saveLetterGradeSettings(jsonInput, true);
        Test.stopTest();    }
}