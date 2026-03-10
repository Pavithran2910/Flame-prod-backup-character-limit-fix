@isTest
private class TriggerHandlerTest {
    
    @isTest
    static void testTrigger() {
		
		Test.startTest();

		Contact con = new Contact(LastName='test');
		insert con;	

		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

        hed__Application__c app = new hed__Application__c(
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'New',
            Applied_Programs__c = 'Program A;Program B',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id
        );
        insert testAppProgram;

        delete testAppProgram;

		Course_Evaluation_Component__c courseEvalComponent = new Course_Evaluation_Component__c(
            Name = 'Mid Term',
            Exam_Required__c = true,
            Exam_Type__c='Retest'
        );
        insert courseEvalComponent;

        Course_Subcomponent__c courseSubcomponent = new Course_Subcomponent__c(
            Name = 'Subcomponent Name',
            Course_Evaluation_Component__c =courseEvalComponent.id
        );

        insert courseSubcomponent;

        delete courseSubcomponent;

        undelete courseSubcomponent;		

        Test.stopTest();
        
    }
}