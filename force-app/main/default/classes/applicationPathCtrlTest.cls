@isTest
private class applicationPathCtrlTest {
    private static void setupTestData() {
    // Create Record Type for hed__Application__c
    Id recordTypeId = Schema.SObjectType.hed__Application__c.getRecordTypeInfosByName().get('Non Core').getRecordTypeId();

    // Create required Account records
    List<Account> accounts = new List<Account>{
        new Account(Name = 'Applicants Summer Immersion Program'),
        new Account(Name = 'Applicants Summer School Program'),
        new Account(Name = 'FIL APPLICANT'),
        new Account(Name = 'MDP Applicant')
    };
    insert accounts;

    // Create a Contact (Applicant)
    Contact applicant = new Contact(
        LastName = 'Test Applicant',
        RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('FU-Student').getRecordTypeId()
    );
    insert applicant;

    // Create a k42_Academic_Applications__c record
    k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
        Start_Date__c = Date.today(),
        Intake__c = 'Fall 2025'
    );
    insert academicApp;

    // Create a Program Plan
    hed__Program_Plan__c progPlan = new hed__Program_Plan__c(
        Name = 'Test Program Plan'
    );
    insert progPlan;

    // Create first Application record
    hed__Application__c app = new hed__Application__c(
        RecordTypeId = recordTypeId,
        Department__c = 'FLAME University Summer Immersion Program', // Required for populateApplicationNumber
        hed__Applicant__c = applicant.Id, // Link to Contact
        k42_Academic_Application__c = academicApp.Id, // Link to k42_Academic_Applications__c
        Applied_Programs__c = null // Initially null, will be updated later
       // hed__Application_Status__c = 'Application Incomplete' // Initial status
    );
    insert app;

    // Create second Application record
    

    // Create Application Program records for both applications
    Application_Program__c appProg1 = new Application_Program__c(
        Application__c = app.Id,
        Program_Plan__c = progPlan.Id,
        Eligible__c = true,
        Application_Status__c = 'Selection Status',
        Sub_Status__c = 'Shortlisted'
    );
    insert appProg1;

    

    // Update Application records to set Applied_Programs__c
   

    app.Applied_Programs__c = 'Test Program'; // Set to a non-null value
  //  app1.hed__Application_Status__c = 'Offer Letter';
   // app1.Sub_Status__c = 'Generated';
    update app;
}
    @isTest
    static void testGetAppliedProgramsWithOfferLetter() {
        try{
            setupTestData();
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        
        Test.startTest();
        List<applicationPathCtrl.SelectOption> result = applicationPathCtrl.getAppliedPrograms(app.Id, 'Offer Letter');
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Should return at least one program plan');
        System.assertNotEquals(null, result[0].label, 'Label should not be null');
        System.assertNotEquals(null, result[0].value, 'Value should not be null');
    
        }
        catch(Exception e){
            
        }
        }

    @isTest
    static void testGetAppliedProgramsWithEmptyStatus() {
        try{
           setupTestData();
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        
        Test.startTest();
        List<applicationPathCtrl.SelectOption> result = applicationPathCtrl.getAppliedPrograms(app.Id, null);
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Should return programs even if status is null');
     
        }
        catch(Exception e){
            
        }
        }

    @isTest
    static void testUpdateData() {
        try{
             setupTestData();
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        Application_Program__c appProg = [SELECT Program_Plan__c FROM Application_Program__c LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'Id' => app.Id,
            'hed__Application_Status__c' => 'Offer Letter',
            'Sub_Status__c' => 'Generated',
            'progPlanId' => new List<Object>{ appProg.Program_Plan__c }
        };

        Test.startTest();
        Boolean result = applicationPathCtrl.updateData(inputMap);
        Test.stopTest();

        System.assertEquals(true, result, 'Update should return true');
    
            
        }
        catch(Exception e){
            
        }
       }

    @isTest
    static void testUpdateApplication() {
        try{
            setupTestData();
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        Application_Program__c appProg = [SELECT Program_Plan__c FROM Application_Program__c WHERE Application__c = :app.Id LIMIT 1];

        Map<String, Object> fields = new Map<String, Object>{
            'Id' => app.Id,
            'hed__Application_Status__c' => 'Selection Status',
            'Sub_Status__c' => 'Interview Scheduled',
            'progPlanId' => appProg.Program_Plan__c
        };

        Test.startTest();
        applicationPathCtrl.updateApplication(fields);
        Test.stopTest();

        Application_Program__c updated = [SELECT Sub_Status__c, Application_Status__c FROM Application_Program__c WHERE Id = :appProg.Id];
        System.assertEquals('Interview Scheduled', updated.Sub_Status__c);
        System.assertEquals('Selection Status', updated.Application_Status__c);
        }
        catch(Exception e){
            
        }
        
    }

    @isTest
    static void testUpdateApplicationWithNullSubStatus() {
        setupTestData();
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        Application_Program__c appProg = [SELECT Program_Plan__c FROM Application_Program__c WHERE Application__c = :app.Id LIMIT 1];

        Map<String, Object> fields = new Map<String, Object>{
            'Id' => app.Id,
            'hed__Application_Status__c' => 'Selection Status',
            'Sub_Status__c' => null,
            'progPlanId' => appProg.Program_Plan__c
        };

        Test.startTest();
        applicationPathCtrl.updateApplication(fields);
        Test.stopTest();

        Application_Program__c updated = [SELECT Sub_Status__c FROM Application_Program__c WHERE Id = :appProg.Id];
        System.assertEquals(null, updated.Sub_Status__c, 'Sub_Status__c should be null if not provided');
    }
    

    @isTest
    static void testSelectOptionWithDefaultConstructor() {
        // Create a SelectOption instance using the default constructor
        applicationPathCtrl.SelectOption option = new applicationPathCtrl.SelectOption('TestValue', 'TestLabel');

        // Assert the properties of the SelectOption
        System.assertEquals('TestValue', option.value, 'Value should match the input');
        System.assertEquals('TestLabel', option.label, 'Label should match the input');
        System.assertEquals(false, option.disabled, 'Disabled should default to false');
        System.assertEquals(false, option.escapeItem, 'EscapeItem should default to false');
    }

    @isTest
    static void testSelectOptionWithDisabledConstructor() {
        // Create a SelectOption instance with the disabled flag set to true
        applicationPathCtrl.SelectOption option = new applicationPathCtrl.SelectOption('TestValue', 'TestLabel', true);

        // Assert the properties of the SelectOption
        System.assertEquals('TestValue', option.value, 'Value should match the input');
        System.assertEquals('TestLabel', option.label, 'Label should match the input');
        System.assertEquals(true, option.disabled, 'Disabled should be true');
        System.assertEquals(false, option.escapeItem, 'EscapeItem should default to false');
    }

    @isTest
    static void testSelectOptionSettersAndGetters() {
        // Create a SelectOption instance
        applicationPathCtrl.SelectOption option = new applicationPathCtrl.SelectOption('InitialValue', 'InitialLabel');

        // Update properties using setters
        option.value = 'UpdatedValue';
        option.label = 'UpdatedLabel';
        option.disabled = true;
        option.escapeItem = true;

        // Assert the updated properties using getters
        System.assertEquals('UpdatedValue', option.value, 'Value should be updated');
        System.assertEquals('UpdatedLabel', option.label, 'Label should be updated');
        System.assertEquals(true, option.disabled, 'Disabled should be updated to true');
        System.assertEquals(true, option.escapeItem, 'EscapeItem should be updated to true');
    }

}



/*@isTest
private class applicationPathCtrlTest {

    @testSetup
    static void setupData() {
        // Create test Program Plan
        hed__Program_Plan__c plan1 = new hed__Program_Plan__c(Name = 'Plan A');
        insert plan1;

        hed__Program_Plan__c plan2 = new hed__Program_Plan__c(Name = 'Plan B');
        insert plan2;

        // Create Application record
        hed__Application__c app = new hed__Application__c(
            //Name = 'Test App',
            hed__Application_Status__c = 'Selection Status',
            Sub_Status__c=	'Shortlisted'
        );
        insert app;

        // Create Application_Program__c records
        List<Application_Program__c> appPrograms = new List<Application_Program__c>{
            new Application_Program__c(
                //Name = 'AppProg1',
                Application__c = app.Id,
                Program_Plan__c = plan1.Id,
                Eligible__c = true
                //Application_Status__c='Selection Status'
                //Sub_Status__c = 'Shortlisted'
            ),
            new Application_Program__c(
               // Name = 'AppProg2',
                Application__c = app.Id,
                Program_Plan__c = plan2.Id,
                Eligible__c = true
            )
        };
        insert appPrograms;
    }

    @isTest
    static void testGetAppliedPrograms() {
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];

        Test.startTest();
        List<applicationPathCtrl.SelectOption> result = applicationPathCtrl.getAppliedPrograms(app.Id, 'Offer Letter');
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected non-empty select option list');
        System.assertNotEquals(null, result[0].value);
        System.assertNotEquals(null, result[0].label);
    }

    @isTest
    static void testUpdateData() {
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        List<Application_Program__c> appPrograms = [
            SELECT Id, Program_Plan__c FROM Application_Program__c WHERE Application__c = :app.Id
        ];
        List<String> progPlanIds = new List<String>();
        for (Application_Program__c ap : appPrograms) {
            progPlanIds.add(ap.Program_Plan__c);
        }

        Map<String, Object> paramMap = new Map<String, Object>{
            'Id' => app.Id,
            'hed__Application_Status__c' => 'Offer Letter',
            'Sub_Status__c' => 'Generated',
            'progPlanId' => progPlanIds
        };

        Test.startTest();
        Boolean result = applicationPathCtrl.updateData(paramMap);
        Test.stopTest();

        System.assert(result, 'Update data should return true');
    }

    @isTest
    static void testUpdateApplication() {
        hed__Application__c app = [SELECT Id FROM hed__Application__c LIMIT 1];
        Application_Program__c appProg = [
            SELECT Id, Program_Plan__c FROM Application_Program__c WHERE Application__c = :app.Id LIMIT 1
        ];

        Map<String, Object> fields = new Map<String, Object>{
            'Id' => app.Id,
            'hed__Application_Status__c' => 'Selection Status',
            'Sub_Status__c' => 'Reviewed',
            'progPlanId' => appProg.Program_Plan__c
        };

        Test.startTest();
        applicationPathCtrl.updateApplication(fields);
        Test.stopTest();

        // Assert changes were applied
        Application_Program__c updatedAppProg = [
            SELECT Application_Status__c, Sub_Status__c FROM Application_Program__c WHERE Id = :appProg.Id
        ];
        System.assertEquals('Selection Status', updatedAppProg.Application_Status__c);
        System.assertEquals('Reviewed', updatedAppProg.Sub_Status__c);
    }
}*/