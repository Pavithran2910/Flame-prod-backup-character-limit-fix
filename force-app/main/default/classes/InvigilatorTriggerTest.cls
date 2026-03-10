@isTest
private class InvigilatorTriggerTest {

   
    @testSetup
    static void setupTestData() {
        // Insert any required related records here if needed
    }

    /**
     * Test before insert context
     */
    @isTest
    static void testTigger() {
        
        Account acc = new Account(
        Name = 'Test Account'
        );
        insert acc;
        
       hed__Facility__c facility = new hed__Facility__c(
           Name = 'Sample Facility', hed__Capacity__c = 100,
           hed__Account__c = acc.Id
       );
		insert facility;

		Exam__c exam = new Exam__c(
			Exam_Date__c = Date.today(),
			Start_Time__c = Time.newInstance(9, 0, 0, 0),
			End_Time__c = Time.newInstance(12, 0, 0, 0)
		);
		insert exam;
        
        Id recordTypeId =
  Schema.SObjectType.Contact.getRecordTypeInfosByName()
    .get('Student').getRecordTypeId();

		Contact contact1 = new Contact(FirstName = 'John', LastName = 'Doe' , recordTypeId = recordTypeId);
		insert contact1;

		Contact contact2 = new Contact(FirstName = 'Jane', LastName = 'Smith' , recordTypeId = recordTypeId);
		insert contact2;

		List<Exam_Connections__c> examConnections = new List<Exam_Connections__c>();
		for (Integer i = 1; i <= 10; i++) {
			examConnections.add(new Exam_Connections__c(Exam_Name__c = exam.Id, Student_Name__c = contact1.id));
		}
		insert examConnections;

		Facility_Booking__c facilityBooking = new Facility_Booking__c(
			Exam__c = exam.Id, // Make sure it's associated with a valid exam record
			FacilityID__c = facility.Id, // Make sure it's associated with a valid facility record
			Start_Date_and_Time__c = DateTime.newInstanceGmt(2040, 11, 30, 9, 0, 0),
			End_Date_and_Time__c = DateTime.newInstanceGmt(2040, 11, 30, 10, 0, 0),
			Number_Of_Student_To_Be_Booked__c = 5,
			Inter_Candidate_Spacing__c = 1,
			Number_Of_Invigilators_Required__c = 5
		);
		insert facilityBooking;

		Inviligation__c invigilation = new Inviligation__c(Facility_Booking__c = facilityBooking.Id);
		insert invigilation;
    }

   
}