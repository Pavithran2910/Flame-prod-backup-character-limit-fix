@isTest
public class LetterGradeSettingHandlerTest {
    @testSetup
    static void setupTestData() {
        // Create your test data here, including any required RecordType, Letter_Grade_Setting__c, etc.
        RecordType masterRecordType = new RecordType(
            Name = 'Master',
            SObjectType = 'Letter_Grade_Setting__c',
            DeveloperName = 'Master'
        );
        

        Letter_Grade_Setting__c letterGradeSetting1 = new Letter_Grade_Setting__c(
            Name = 'Setting1',
            //RecordTypeId = masterRecordType.Id,
            Is_Active__c = true,
            Mechanism__c = 'Absolute'
        );
        insert letterGradeSetting1;

        Letter_Grade_Setting__c letterGradeSetting2 = new Letter_Grade_Setting__c(
            Name = 'Setting2',
            //RecordTypeId = masterRecordType.Id,
            Is_Active__c = true,
            Mechanism__c = 'Absolute'
        );
        insert letterGradeSetting2;
    }

    static testMethod void testAfterInsertDirector() {
        RecordType masterRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Letter_Grade_Setting__c' AND DeveloperName = 'Master' LIMIT 1];
        Letter_Grade_Setting__c letterGradeSetting3 = new Letter_Grade_Setting__c(
            Name = 'Setting3',
            //RecordTypeId = masterRecordType.Id,
            Is_Active__c = true,
            Mechanism__c = 'Absolute'
        );

        Test.startTest();
        insert letterGradeSetting3;
        Test.stopTest();

        // Verify that old records with Mechanism1 are deactivated
        List<Letter_Grade_Setting__c> deactivatedSettings = [SELECT Id, Is_Active__c FROM Letter_Grade_Setting__c WHERE Mechanism__c = 'Mechanism1' AND Id != :letterGradeSetting3.Id];
        for (Letter_Grade_Setting__c setting : deactivatedSettings) {
            System.assertEquals(false, setting.Is_Active__c);
        }
    }

    static testMethod void testAfterUpdateDirector() {
        RecordType masterRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Letter_Grade_Setting__c' AND DeveloperName = 'Master' LIMIT 1];
        Letter_Grade_Setting__c letterGradeSetting4 = new Letter_Grade_Setting__c(
            Name = 'Setting4',
            //RecordTypeId = masterRecordType.Id,
            Is_Active__c = true,
            Mechanism__c = 'Absolute'
        );
        insert letterGradeSetting4;

        letterGradeSetting4.Is_Active__c = false;

        Test.startTest();
        update letterGradeSetting4;
        Test.stopTest();

        // Verify that old records with Mechanism2 are deactivated
        List<Letter_Grade_Setting__c> deactivatedSettings = [SELECT Id, Is_Active__c FROM Letter_Grade_Setting__c WHERE Mechanism__c = 'Mechanism2' AND Id != :letterGradeSetting4.Id];
        for (Letter_Grade_Setting__c setting : deactivatedSettings) {
            System.assertEquals(false, setting.Is_Active__c);
        }
    }
}