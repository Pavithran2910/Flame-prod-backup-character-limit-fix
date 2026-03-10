@isTest
public class ResidenceAllotmentControllerTest {
	
    @testSetup
    static void setupData() {
        
        List<Room_Category__c> categories = new List<Room_Category__c>{
            new Room_Category__c(Name__c = 'Type A Residence', Capacity__c = 2),
            new Room_Category__c(Name__c = 'Type B Residence', Capacity__c = 2),
            new Room_Category__c(Name__c = 'Type C Residence')
        };
        insert categories;
        
        // Create Parent Residences
        Residence__c residenceA = new Residence__c(Order__c = 1, Consider_for_Allotment__c = true, Reservation__c='Male');
        Residence__c residenceB = new Residence__c(Order__c = 2, Consider_for_Allotment__c = true);
        insert new List<Residence__c>{residenceA, residenceB};
            
        // Create Floors
        Residence__c floorA = new Residence__c(Parent_Residence__c = residenceA.Id, RecordTypeId = Schema.SObjectType.Residence__c.getRecordTypeInfosByDeveloperName().get('Floor').getRecordTypeId());
        Residence__c floorB = new Residence__c(Parent_Residence__c = residenceB.Id, RecordTypeId = Schema.SObjectType.Residence__c.getRecordTypeInfosByDeveloperName().get('Floor').getRecordTypeId());
        insert new List<Residence__c>{floorA, floorB};
            
        // Create Rooms
        List<Ken_Room__c> rooms = new List<Ken_Room__c>{
            new Ken_Room__c(Floor__c = floorA.Id, Consider_For_Allotment__c = true, Room_Category__c = categories[0].Id),
            new Ken_Room__c(Floor__c = floorA.Id, Consider_For_Allotment__c = true, Room_Category__c = categories[0].Id),
            new Ken_Room__c(Floor__c = floorB.Id, Consider_For_Allotment__c = true, Room_Category__c = categories[0].Id)
        };
        insert rooms;
        
        // Create Contacts (students)
        List<Contact> contacts = new List<Contact>{
            new Contact(LastName = 'Student A', Gender__c = 'Male', RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('FU_Student').getRecordTypeId()),
            new Contact(LastName = 'Student B', Gender__c = 'Male', RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('FU_Student').getRecordTypeId())
        };
        insert contacts;
        
        // Funding Allocation for "Need-Based"
        rio_ed__Funding__c funding = new rio_ed__Funding__c(Name = 'Need-Based Grant');
        insert funding;

        rio_ed__Funding_Allocation__c allocation = new rio_ed__Funding_Allocation__c(
            rio_ed__Contact__c = contacts[0].Id,
            rio_ed__Funding__c = funding.Id,
            rio_ed__Status__c = 'Approved'
        );
        insert allocation;
        
        // Create Room Requests
        List<Room_Request__c> requests = new List<Room_Request__c>{
            new Room_Request__c(Requested_By__c = contacts[0].Id, Status__c = 'Pending', Preference_1__c = categories[0].Id),
            new Room_Request__c(Requested_By__c = contacts[1].Id, Status__c = 'Pending', Preference_1__c = categories[0].Id, Preferred_Partner__c = contacts[0].Id)
        };
        insert requests;
        
    }

    @isTest
    static void testAllocateRoomQueueable() {
        Test.startTest();
        ResidenceAllotmentController.allocateRoom(new List<String>{'Pending'});
        Test.stopTest();

    }
}