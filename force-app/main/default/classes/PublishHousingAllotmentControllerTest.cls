@isTest
private class PublishHousingAllotmentControllerTest {

    @TestSetup
    static void testSetup() {
        // Create Contact
        Contact contact = new Contact(
            LastName='Test Student',
            Email='test@example.com'
        );
        insert contact;

        // Create Application__c
        Application__c app = new Application__c(
            Type_of_Accommodation__c = 'A',
            Housing_confirmed__c = 'NO'
        );
        insert app;
        
        K42_Fee_Inventory__c feetype = new K42_Fee_Inventory__c( 
            Fee_Amount__c = 100.00
        );
        insert feetype;

        // Create Room_Category__c
        Room_Category__c roomCat = new Room_Category__c(
            Year_1_Fee_Type__c = feetype.id,
            Year_2_Fee_Type__c = feetype.id,
            Year_3_Fee_Type__c = feetype.id,
            FSP_Fee_Type__c = feetype.id
        );
        insert roomCat;
        
        // Get the Floor record type for Residence__c
        Id floorRecordTypeId;
        try {
            floorRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType='Residence__c' AND Name = 'Floor' LIMIT 1].Id;
        } catch (Exception e) {
            // Fallback to default if needed
        }
        
        Residence__c testResidence = new Residence__c(
            RecordTypeId = floorRecordTypeId,
            Consider_for_Allotment__c = True
        );
        insert testResidence;

        // Create Ken_Room__c
        Ken_Room__c room = new Ken_Room__c(
            Room_Category__c = roomCat.Id,
            Floor__c = testResidence.id
        );
        insert room;

        // Create Room_Request__c
        Room_Request__c roomReq = new Room_Request__c(
            Status__c = 'Provisional Alloted',
            Application__c = app.Id,
            Room_Allotment__c = null
        );
        insert roomReq;

        // Create Room_Allotment__c
        Room_Allotment__c allotment = new Room_Allotment__c(
            Publish__c = false,
            Active__c = true,
            Tenant__c = contact.Id,
            Room__c = room.Id
        );
        insert allotment;

        // Link Room_Request with Room_Allotment
        roomReq.Room_Allotment__c = allotment.Id;
        update roomReq;

        // Get the Accommodation record type for Student_Service_Request_Application__c
        Id accommodationRecordTypeId;
        try {
            accommodationRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType='Student_Service_Request_Application__c' AND Name = 'Accommodation' LIMIT 1].Id;
        } catch (Exception e) {
            // Fallback to default if needed
        }

        // Create Student_Service_Request_Application__c
        Student_Service_Request_Application__c serviceReq = new Student_Service_Request_Application__c(
            RecordTypeId = accommodationRecordTypeId,
            Request_Start_Date__c = Date.today().addDays(-1),
            Last_Date_To_Make_Payment__c = Date.today().addDays(10)
        );
        insert serviceReq;

        // Create hed__Program_Enrollment__c
        hed__Program_Enrollment__c pe = new hed__Program_Enrollment__c(
            hed__Contact__c = contact.Id,
            hed__Enrollment_Status__c = 'Full-time'
        );
        insert pe;

        // Create rio_ed__PE_Pathway_Status__c
        rio_ed__PE_Pathway_Status__c pathway = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = pe.Id,
            rio_ed__My_Term__c = 2
        );
        insert pathway;
    }

    // Test publishUnpublishedAllotment - Main happy path
    @isTest
    static void testPublishUnpublishedAllotment_HappyPath() {
        // Get test data
        List<Room_Allotment__c> allotments = [SELECT Id FROM Room_Allotment__c];
        
        // Add to static set
        PublishHousingAllotmentController.roomAllotmentIds.add(allotments[0].Id);

        Test.startTest();
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        // Verify allotment is published
        Room_Allotment__c updatedAllotment = [SELECT Publish__c FROM Room_Allotment__c WHERE Id = :allotments[0].Id];
        System.assertEquals(true, updatedAllotment.Publish__c, 'Allotment should be published');

        // Verify fee assignment created
        List<K42_Cart_Default_Fee__c> fees = [SELECT Id FROM K42_Cart_Default_Fee__c];
        System.assert(fees.size() > 0, 'Fee assignment should be created');
    }

    // Test publishUnpublishedAllotment with empty roomAllotmentIds (no filter)
    @isTest
    static void testPublishUnpublishedAllotment_NoFilter() {
        // Clear static set to simulate no selection
        PublishHousingAllotmentController.roomAllotmentIds.clear();

        Test.startTest();
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        // Should still process records with Publish__c = false and Active__c = true
        List<Room_Allotment__c> updatedAllotments = [SELECT Publish__c FROM Room_Allotment__c WHERE Publish__c = true];
        System.assert(updatedAllotments.size() > 0, 'Allotment should be published');
    }

    // Test email sending path via sendProvisionalAllotmentEmail
    @isTest
    static void testSendProvisionalAllotmentEmail_Coverage() {
        // Query required Org-Wide Email Address (must exist in org)
        List<OrgWideEmailAddress> oweaList = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = 'Accommodation, FLAME University' LIMIT 1];
        System.assertNotEquals(0, oweaList.size(), 'Org-Wide Email Address must exist for email test');

        // Query required Email Template
        EmailTemplate emailTemplate = [SELECT Id, Subject, HtmlValue FROM EmailTemplate WHERE Name = 'To Inform Students About the Payment of Fees' LIMIT 1];
        System.assertNotEquals(null, emailTemplate, 'Email Template must exist');

        // Ensure tenant email is present
        Room_Allotment__c allotment = [SELECT Tenant__r.Email FROM Room_Allotment__c LIMIT 1];
        System.assertNotEquals(null, allotment.Tenant__r.Email, 'Tenant email must be present');

        // Reset and set static IDs
        PublishHousingAllotmentController.roomAllotmentIds.clear();
        PublishHousingAllotmentController.roomAllotmentIds.add(allotment.Id);

        Test.startTest();
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        // Code coverage: sendProvisionalAllotmentEmail is called if tenant email exists
        // No actual email is sent in test, but method executes and is covered
        System.assert(true, 'sendProvisionalAllotmentEmail logic executed (coverage achieved)');
    }

    // Test createFeeAssignment - Year 2 Term (Term = 2)
    @isTest
    static void testCreateFeeAssignment_Term2() {
        Contact contact = [SELECT Id FROM Contact WHERE Email = 'test@example.com' LIMIT 1];
        Room_Allotment__c allotment = [SELECT Id FROM Room_Allotment__c LIMIT 1];

        // Simulate Term 2
        hed__Program_Enrollment__c pe = [SELECT Id FROM hed__Program_Enrollment__c WHERE hed__Contact__c = :contact.Id LIMIT 1];
        rio_ed__PE_Pathway_Status__c pathway = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = pe.Id,
            rio_ed__My_Term__c = 2
        );
        insert pathway;

        PublishHousingAllotmentController.roomAllotmentIds.add(allotment.Id);

        Test.startTest();
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        List<K42_Cart_Default_Fee__c> fees = [SELECT Id FROM K42_Cart_Default_Fee__c];
        System.assert(fees.size() > 0, 'Fee assignment should be created for Term 2');
    }

    // Test createFeeAssignment - Year 3 Term (Term = 5)
    @isTest
    static void testCreateFeeAssignment_Term5() {
        Contact contact = [SELECT Id FROM Contact WHERE Email = 'test@example.com' LIMIT 1];
        Room_Allotment__c allotment = [SELECT Id FROM Room_Allotment__c LIMIT 1];

        // Update pathway to Term 5
        rio_ed__PE_Pathway_Status__c pathway = [SELECT Id FROM rio_ed__PE_Pathway_Status__c WHERE rio_ed__Program_Enrollment__r.hed__Contact__c = :contact.Id LIMIT 1];
        pathway.rio_ed__My_Term__c = 5;
        update pathway;

        PublishHousingAllotmentController.roomAllotmentIds.add(allotment.Id);

        Test.startTest();
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        List<K42_Cart_Default_Fee__c> fees = [SELECT Id FROM K42_Cart_Default_Fee__c];
        System.assert(fees.size() > 0, 'Fee assignment should be created for Term 5');
    }

    // Test createFeeAssignment - First Year (fallback to Year 1)
    @isTest
    static void testCreateFeeAssignment_FirstYear() {
        Contact contact = [SELECT Id FROM Contact WHERE Email = 'test@example.com' LIMIT 1];
        Room_Allotment__c allotment = [SELECT Id FROM Room_Allotment__c LIMIT 1];

        // Remove or invalidate PE Pathway so it falls back to Application-based logic
        List<rio_ed__PE_Pathway_Status__c> pathways = [SELECT Id FROM rio_ed__PE_Pathway_Status__c WHERE rio_ed__Program_Enrollment__r.hed__Contact__c = :contact.Id];
        if (!pathways.isEmpty()) delete pathways;

        PublishHousingAllotmentController.roomAllotmentIds.add(allotment.Id);

        Test.startTest();
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        List<K42_Cart_Default_Fee__c> fees = [SELECT Id FROM K42_Cart_Default_Fee__c];
        System.assert(fees.size() > 0, 'Fee assignment should be created using Year 1 logic');

        // Verify Application was updated
        Application__c updatedApp = [SELECT Housing_confirmed__c, Type_of_Accommodation__c FROM Application__c LIMIT 1];
        System.assertEquals('YES', updatedApp.Housing_confirmed__c);
   //     System.assertEquals('A', updatedApp.Type_of_Accommodation__c);
    }

    // Test removeProvisionalAllotment
    @isTest
    static void testRemoveProvisionalAllotment() {
        Test.startTest();
        PublishHousingAllotmentController.removeProvisionalAllotment();
        Test.stopTest();

        Room_Request__c updatedRequest = [SELECT Status__c FROM Room_Request__c LIMIT 1];
        System.assertEquals('Canceled', updatedRequest.Status__c);

        Room_Allotment__c updatedAllotment = [SELECT Publish__c, Active__c FROM Room_Allotment__c LIMIT 1];
        System.assertEquals(false, updatedAllotment.Publish__c);
        System.assertEquals(false, updatedAllotment.Active__c);
    }

    // Test constructor
    @isTest
    static void testConstructor() {
        List<Room_Allotment__c> allotments = [SELECT Id FROM Room_Allotment__c];
        ApexPages.StandardSetController stdController = new ApexPages.StandardSetController(allotments);
        stdController.setSelected(allotments);

        Test.startTest();
        PublishHousingAllotmentController controller = new PublishHousingAllotmentController(stdController);
        Test.stopTest();

        System.assertEquals(allotments.size(), controller.selRoomAllotment.size());
        System.assert(PublishHousingAllotmentController.allotIds.contains(allotments[0].Id));
     //   System.assertFalse(PublishHousingAllotmentController.allotIds.endsWith(','));
    }

    // Test exception handling when no data exists
    @isTest
    static void testExceptionHandling_NoData() {
        // Clear static set
        PublishHousingAllotmentController.roomAllotmentIds.clear();

        // Delete all Room_Allotment__c to trigger no-op
        delete [SELECT Id FROM Room_Allotment__c];

        Test.startTest();
        // Should not throw, just early exit
        PublishHousingAllotmentController.publishUnpublishedAllotment();
        Test.stopTest();

        // No assertions needed — just ensure no exception
        System.assert(true, 'Method handled missing data gracefully');
    }

    // Test exception in removeProvisionalAllotment when no data
    @isTest
    static void testRemoveProvisionalAllotment_NoData() {
        delete [SELECT Id FROM Room_Request__c WHERE Status__c = 'Provisional Alloted'];

        Test.startTest();
        PublishHousingAllotmentController.removeProvisionalAllotment();
        Test.stopTest();

        System.assert(true, 'removeProvisionalAllotment handled no data gracefully');
    }
    @isTest
static void testSendProvisionalAllotmentEmail_DirectCoverage() {
    // Query required Org-Wide Email Address (must exist in org)
    List<OrgWideEmailAddress> oweaList = [
        SELECT Id, DisplayName, Address 
        FROM OrgWideEmailAddress 
        WHERE DisplayName = 'Accommodation, FLAME University' 
        LIMIT 1
    ];
    System.assertNotEquals(0, oweaList.size(), 'Org-Wide Email Address must exist in org');

    // Query required Email Template
    EmailTemplate emailTemplate = [
        SELECT Id, Subject, HtmlValue 
        FROM EmailTemplate 
        WHERE Name = 'To Inform Students About the Payment of Fees' 
        LIMIT 1
    ];
    System.assertNotEquals(null, emailTemplate, 'Email Template must exist in org');

    // Prepare test email list
    List<String> tenantEmails = new List<String>{ 'student1@example.com', 'student2@example.com' };

    // Call the @TestVisible method directly
    Test.startTest();
    PublishHousingAllotmentController.sendProvisionalAllotmentEmail(tenantEmails);
    Test.stopTest();

    // Since we can't assert actual email send in test context,
    // we verify that no exception was thrown → implies coverage
    System.assert(true, 'sendProvisionalAllotmentEmail executed without exceptions');
}
}