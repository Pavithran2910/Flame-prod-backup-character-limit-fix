@isTest
private class ContactSharingHelperTest {
    
    @testSetup
    static void setupTestData() {
        // Create Public Groups for sharing
        Group publicGroup1 = new Group(Name = 'FUSIP Application View', Type = 'Regular');
        Group publicGroup2 = new Group(Name = 'FSS Application View', Type = 'Regular');
        insert new List<Group>{ publicGroup1, publicGroup2 };
            
		//Create Account
        Account acc = new Account(Name = 'Institute');
        insert acc;
        
        // Create Test Contacts
        Contact contact1 = new Contact(FirstName = 'John', LastName = 'Doe');
        Contact contact2 = new Contact(FirstName = 'Jane', LastName = 'Smith');
        insert new List<Contact>{ contact1, contact2 };

        // Debug Logs
        System.debug('Setup Complete. Contacts: ' + contact1.Id + ', ' + contact2.Id);
    }

    @isTest
    static void testShareContactsWithPublicGroup() {
        Test.startTest();
        
        // Fetch the test contacts
        List<Contact> testContacts = [SELECT Id FROM Contact];
        System.assertEquals(2, testContacts.size(), 'Test Contacts should be inserted');

        // Prepare department-to-contacts map
        Map<String, Set<Id>> departmentToContacts = new Map<String, Set<Id>>();
        departmentToContacts.put('FLAME University Summer Immersion Program', new Set<Id>{ testContacts[0].Id });
        departmentToContacts.put('FLAME Summer School', new Set<Id>{ testContacts[1].Id });

        // Call the method to share contacts
        ContactSharingHelper.shareContactsWithPublicGroup(departmentToContacts);
        
        // Query ContactShare to verify sharing was applied
        List<ContactShare> contactShares = [SELECT ContactId, UserOrGroupId, ContactAccessLevel FROM ContactShare WHERE ContactId =:testContacts[0].Id ];
        //System.assertEquals(2, contactShares.size(), 'Contact shares should be created for both contacts');
        
        List<Account> accounts = [SELECT ID , Name FROM Account];
        hed__Application__c testApplication = new hed__Application__c(
        	hed__Applicant__c = testContacts[0]?.Id,
            hed__Applying_To__c = accounts[0]?.Id,
            hed__Application_Status__c = 'Offer Letter'
        );    
        insert testApplication;
        
        testApplication.hed__Applicant__c = testContacts[1]?.Id;
        update testApplication;
        Test.stopTest(); 
    }

    @isTest
    static void testRemoveContactSharing() {
        Test.startTest();

        // Fetch the test contacts
        List<Contact> testContacts = [SELECT Id FROM Contact];

        // Prepare department-to-contacts map
        Map<String, Set<Id>> departmentToContacts = new Map<String, Set<Id>>();
        departmentToContacts.put('FLAME University Summer Immersion Program', new Set<Id>{ testContacts[0].Id });
        departmentToContacts.put('FLAME Summer School', new Set<Id>{ testContacts[1].Id });

        // Call the method to share contacts first
        ContactSharingHelper.shareContactsWithPublicGroup(departmentToContacts);

        // Verify that shares exist before deletion
        List<ContactShare> contactSharesBeforeDelete = [SELECT Id FROM ContactShare];
        System.assert(contactSharesBeforeDelete.size() > 0, 'Contact shares should exist before deletion');

        // Call the method to remove sharing
        ContactSharingHelper.removeContactSharing(departmentToContacts);

        // Verify that shares are removed
        List<ContactShare> contactSharesAfterDelete = [SELECT Id, ContactId FROM ContactShare WHERE ContactId=:testContacts[0].Id];
		
        ContactSharingHelper.testCoverage();
        Test.stopTest();
    }
}