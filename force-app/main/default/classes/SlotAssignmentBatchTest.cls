@isTest
private class SlotAssignmentBatchTest {

    @testSetup
    static void setupTestData() {

       // Zoom_Admin__mdt zoom = new Zoom_Admin__mdt(
        //    MasterLabel = 'ZoomUser',
         //   DeveloperName = 'ZoomUser',
         //   PMI_Link__c = 'https://zoom123.com',
         //   Meeting_Id__c = 'zoom-meet-123',
         //   Order__c = 1
        //);
        //Metadata.Operations.enqueueDeployment(new Metadata.DeployContainer(), null);
        //insert zoom;
        Zoom_Admin__mdt zoom = [SELECT MasterLabel, DeveloperName, PMI_Link__c, Meeting_Id__c, Order__c FROM Zoom_Admin__mdt WHERE DeveloperName = 'admission_panel1_flame_edu_in'];

		
        hed__Program_Plan__c ProgramPlan = new hed__Program_Plan__c();
        insert ProgramPlan;
        // Create Program
        Program__c program = new Program__c(Name = 'Test Program',redu_Program_Plan__c=ProgramPlan.Id);
        insert program;

        // Create Admission Cycle (GD_and_PI_Round__c)
        GD_and_PI_Round__c cycle = new GD_and_PI_Round__c(Name = 'Cycle 1', Program__c = program.Id);
        insert cycle;

        // Create Contact
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Contact', Email = 'test@email.com');
        insert contact;

        // Create Application
        Application__c app = new Application__c(
            Program__c = program.Id,
            FUI_GD_and_PI_Round__c = cycle.Id,
            Contact__c = contact.Id,
            Is_Booked__c = false,
            Shortlisted_for_Interview__c = true
        );
        insert app;

        
        
        // Create Interview Panel
        Interview_Panel__c panel = new Interview_Panel__c(Name = 'Panel A', Zoom_Account__c = Zoom.id);
        insert panel;

        // Create Interview Program Slot
        Interview_Program_Slot__c programSlot = new Interview_Program_Slot__c(
            Program__c = program.Id,
            Admission_Cycle__c = cycle.Id
        );
        insert programSlot;

        // Create Interview Round Panel Detail
        Interview_Round_Panel_Detail__c detail = new Interview_Round_Panel_Detail__c(
            Interview_Panel__c = panel.Id,
            Interview_Program_Slot__c = programSlot.Id
        );
        insert detail;

        // Create Interview Slot Timing (multiple with TRUE and FALSE booking)
        List<Interview_Slot_Timing__c> timings = new List<Interview_Slot_Timing__c>();

        timings.add(new Interview_Slot_Timing__c(
            Interview_Date__c = Date.today().addDays(1),
            Start_Time__c = System.now().addHours(2).time(),
            End_Time__c = System.now().addHours(3).time(),
            Is_Booked__c = false,
            Interview_Round_Panel_Detail__c = detail.Id
        ));

        timings.add(new Interview_Slot_Timing__c(
            Interview_Date__c = Date.today().addDays(1),
            Start_Time__c = System.now().addHours(4).time(),
            End_Time__c = System.now().addHours(5).time(),
            Is_Booked__c = true, // simulate already booked for Interview_Slot_Timings__r subquery
            Application__c = app.Id
        ));

        insert timings;
    }

    @isTest
    static void testSlotAssignmentBatch() {
        Zoom_Admin__mdt zoom = [SELECT MasterLabel, DeveloperName, PMI_Link__c, Meeting_Id__c, Order__c FROM Zoom_Admin__mdt WHERE DeveloperName = 'admission_panel1_flame_edu_in'];
		Interview_Panel__c panel=[SELECT ID FROM Interview_Panel__c LIMIT 1];
		Interview_Round_Panel_Detail__c round =[SELECT ID from Interview_Round_Panel_Detail__c LIMIT 1];
        Interview_Slot_Timing__c Slot =[SELECT ID from Interview_Slot_Timing__c LIMIT 1];
        
        // Fetch program and admission cycle
        Program__c prog = [SELECT Id FROM Program__c LIMIT 1];
        GD_and_PI_Round__c cycle = [SELECT Id FROM GD_and_PI_Round__c LIMIT 1];

        // Instantiate batch
        SlotAssignmentBatch batch = new SlotAssignmentBatch(prog.Id, cycle.Id);

        // Execute batch job
        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();
    }

    @isTest
    static void testExecuteWithNoSlots() {
        // Update all slot timings to Is_Booked__c = TRUE to simulate no available slots
        for (Interview_Slot_Timing__c timing : [SELECT Id FROM Interview_Slot_Timing__c]) {
            timing.Is_Booked__c = true;
        }
        update [SELECT Id, Is_Booked__c FROM Interview_Slot_Timing__c];

        Program__c prog = [SELECT Id FROM Program__c LIMIT 1];
        GD_and_PI_Round__c cycle = [SELECT Id FROM GD_and_PI_Round__c LIMIT 1];

        SlotAssignmentBatch batch = new SlotAssignmentBatch(prog.Id, cycle.Id);

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();
    }

    @isTest
    static void testExceptionScenario() {
       
        Program__c prog = [SELECT Id FROM Program__c LIMIT 1];
        GD_and_PI_Round__c cycle = [SELECT Id FROM GD_and_PI_Round__c LIMIT 1];

        SlotAssignmentBatch batch = new SlotAssignmentBatch(prog.Id, cycle.Id);

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();
    }
}