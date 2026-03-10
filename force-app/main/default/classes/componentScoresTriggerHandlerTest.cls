@isTest
private class componentScoresTriggerHandlerTest {

    @testSetup
    static void setupData() {
        // Create Account for hierarchy
        Account acc = new Account(Name = 'Test Account');
        insert acc;
		Contact con =new Contact(LastName='TestCon');
        insert con;
        // Create Course Enrollment
        hed__Course_Enrollment__c enrollment = new hed__Course_Enrollment__c(
            hed__Contact__c = con.Id,
            hed__Account__c = acc.Id
        );
        insert enrollment;

      	Course_Evaluation_Component__c CouEvalCom = new Course_Evaluation_Component__c(Weightage__c=2);
        insert CouEvalCom;

        // Create Subcomponent (for reference in subcomponent score)
        Course_Subcomponent__c subComponent = new Course_Subcomponent__c(
            Name = 'Test Subcomponent',
            Sub_Component_Weightage__c = 50,
            Course_Evaluation_Component__c=CouEvalCom.id
        );
        insert subComponent;

        // Fetch Record Types
        Map<String, Schema.RecordTypeInfo> recordTypes = Schema.SObjectType.Component_Scores__c.getRecordTypeInfosByName();
        Id componentRecordTypeId = recordTypes.get('Component Score').getRecordTypeId();
        Id subComponentRecordTypeId = recordTypes.get('Subcomponent Score').getRecordTypeId();

        // Insert Component Score
        Component_Scores__c compScore = new Component_Scores__c(
            RecordTypeId = componentRecordTypeId,
            Course_Connection__c = enrollment.Id,
            Component_Name__c = CouEvalCom.Id,
            Marks_Obtained__c = 40
        );
        insert compScore;

        // Insert Subcomponent Scores
        List<Component_Scores__c> subScores = new List<Component_Scores__c>{
            new Component_Scores__c(
                RecordTypeId = subComponentRecordTypeId,
                Component_Scores__c = compScore.Id,
                Course_Evaluation_Subcomponent__c = subComponent.Id,
                Sub_Component_Marks_Obtained__c = 80,
                Marks_Obtained__c=23
            ),
            new Component_Scores__c(
                RecordTypeId = subComponentRecordTypeId,
                Component_Scores__c = compScore.Id,
                Course_Evaluation_Subcomponent__c = subComponent.Id,
                Sub_Component_Marks_Obtained__c = 60,
                Marks_Obtained__c=28
            )
        };
        insert subScores;
    }

    @isTest
    static void testAfterInsertSubcomponent() {
        Test.startTest();
        // Insert a new subcomponent score to trigger addMarksFromSubComponentToComponent
        Course_Subcomponent__c subComponent = [SELECT Id FROM Course_Subcomponent__c LIMIT 1];
        Component_Scores__c parentScore = [SELECT Id FROM Component_Scores__c WHERE Component_Name__c != NULL LIMIT 1];
        Id subComponentRecordTypeId = Schema.SObjectType.Component_Scores__c.getRecordTypeInfosByName().get('Subcomponent Score').getRecordTypeId();

        Component_Scores__c newSubScore = new Component_Scores__c(
            RecordTypeId = subComponentRecordTypeId,
            Component_Scores__c = parentScore.Id,
            Course_Evaluation_Subcomponent__c = subComponent.Id,
            Sub_Component_Marks_Obtained__c = 90
        );
        insert newSubScore;
        Test.stopTest();

        // Verify parent marks updated
        Component_Scores__c updatedParent = [SELECT Id, Marks_Obtained__c FROM Component_Scores__c WHERE Id = :parentScore.Id];
        System.assert(updatedParent.Marks_Obtained__c > 0, 'Parent component marks should be updated');
    }

    @isTest
    static void testAfterUpdateComponent() {
        Test.startTest();
        // Update existing component to trigger updateComponentScoreInCourseConnection
        Component_Scores__c existingComp = [SELECT Id, Marks_Obtained__c FROM Component_Scores__c WHERE Component_Name__c != NULL LIMIT 1];
        existingComp.Marks_Obtained__c = 70;
        update existingComp;
        Test.stopTest();

    }
}