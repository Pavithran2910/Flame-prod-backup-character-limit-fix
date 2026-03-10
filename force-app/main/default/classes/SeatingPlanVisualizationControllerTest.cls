@isTest
public class SeatingPlanVisualizationControllerTest {
    @isTest
    static void testGetSeatingPlan() {
        Exam__c exam = new Exam__c();
        exam.Exam_Name__c = 'Mid Term';
        exam.Exam_Type__c = 'Retest';
        exam.Exam_Date__c = Date.newInstance(2023, 10, 30);
        exam.Start_Time__c = Time.newInstance(3, 3, 3, 0);
        exam.End_Time__c = Time.newInstance(4, 3, 3, 0);
        insert exam;
        Facility_Booking__c facilityBooking = new Facility_Booking__c(
            Number_Of_Student_To_Be_Booked__c = 10,
            Exam__c = exam.Id
        );
        Exam_Connections__c examConnection1 = new Exam_Connections__c(
            Facility_Booking__c = facilityBooking.Id,
            Seat_Number__c = 1,
            Student_Name__c = UserInfo.getUserId()
            //Student_Roll_Number__c = '12345'
        );
        List<SeatingPlanVisualizationController.SeatingPlan> seatingPlanList = SeatingPlanVisualizationController.getSeatingPlan(exam.Id);
    }

    @isTest
    static void testGetSeatingPlan_NoRecords() {
        
        Account account = new Account(Name = 'Test Account');
        insert account;
        
        Exam__c exam = new Exam__c();
        exam.Exam_Name__c = 'Mid Term';
        exam.Exam_Type__c = 'Retest';
        exam.Exam_Date__c = Date.newInstance(2023, 10, 30);
        exam.Start_Time__c = Time.newInstance(3, 3, 3, 0);
        exam.End_Time__c = Time.newInstance(4, 3, 3, 0);
        insert exam;
        hed__Facility__c facilityRecord = new hed__Facility__c(Name = 'test john', hed__Capacity__c = 100,hed__Account__c = account.Id);
        insert facilityRecord;
        Facility_Booking__c facilityBooking = new Facility_Booking__c(
            Number_Of_Student_To_Be_Booked__c = 0,
            Exam__c = exam.Id,
            FacilityID__c = facilityRecord.Id
        );
        insert facilityBooking;
        Contact con = new Contact(LastName = 'Test Ravi', Registration_Number__c = 'TEST3232', email = 'ravitest@test.com');
        insert con;
        List<Exam_Connections__c> examConlist = new List<Exam_Connections__c>();
        Exam_Connections__c connection = new Exam_Connections__c(
            Student_Name__c = con.Id,
            Exam_Name__c = exam.Id,
            Seat_Number__c = 3
        );
        examConlist.add(connection);
        insert examConlist;
        SeatingPlanVisualizationController.ExamConnection ec = new SeatingPlanVisualizationController.ExamConnection(connection);
        ec.seatNumber = 3;
        ec.studentName = 'Test Ravi';
        ec.studentRollNumber = 'TEST3232';
        SeatingPlanVisualizationController.SeatingPlan spvc = new SeatingPlanVisualizationController.SeatingPlan();
        spvc.facilityName = 'test john';
        spvc.examConnection = new List<SeatingPlanVisualizationController.ExamConnection>{ec};
        List<SeatingPlanVisualizationController.SeatingPlan> seatingPlanList = SeatingPlanVisualizationController.getSeatingPlan(exam.Id);
    }
    
    @isTest
    static void testUpdateSeatNumber() {
        
        Account account = new Account(Name = 'Test Account');
        insert account;
        
        // Create test data
        Exam__c exam = new Exam__c();
        exam.Exam_Name__c = 'Mid Term';
        exam.Exam_Type__c = 'Retest';
        exam.Exam_Date__c = Date.newInstance(2023, 10, 30);
        exam.Start_Time__c = Time.newInstance(3, 3, 3, 0);
        exam.End_Time__c = Time.newInstance(4, 3, 3, 0);
        insert exam;
        
        hed__Facility__c facilityRecord = new hed__Facility__c(Name = 'Test Facility', hed__Capacity__c = 100, hed__Account__c = account.Id);
        insert facilityRecord;
        
        Facility_Booking__c facilityBooking = new Facility_Booking__c(
            Number_Of_Student_To_Be_Booked__c = 0,
            Exam__c = exam.Id,
            FacilityID__c = facilityRecord.Id
        );
        insert facilityBooking;
        
        Contact con = new Contact(LastName = 'Test Student', Registration_Number__c = 'TEST123', Email = 'student@test.com');
        insert con;
        
        // Create Exam Connection records
        List<Exam_Connections__c> examConnections = new List<Exam_Connections__c>();
        Exam_Connections__c connection1 = new Exam_Connections__c(
            Student_Name__c = con.Id,
            Exam_Name__c = exam.Id,
            Facility_Booking__c = facilityBooking.Id,
            Seat_Number__c = 1
        );
        Exam_Connections__c connection2 = new Exam_Connections__c(
            Student_Name__c = con.Id,
            Exam_Name__c = exam.Id,
            Facility_Booking__c = facilityBooking.Id,
            Seat_Number__c = 2
        );
        examConnections.add(connection1);
        examConnections.add(connection2);
        insert examConnections;
        
        // Create ExamConnection wrapper objects with updated seat numbers
        List<SeatingPlanVisualizationController.ExamConnection> examConnectionWrappers = new List<SeatingPlanVisualizationController.ExamConnection>();
        
        SeatingPlanVisualizationController.ExamConnection wrapper1 = new SeatingPlanVisualizationController.ExamConnection(connection1);
        wrapper1.seatNumber = 5; // Updated seat number
        examConnectionWrappers.add(wrapper1);
        
        SeatingPlanVisualizationController.ExamConnection wrapper2 = new SeatingPlanVisualizationController.ExamConnection(connection2);
        wrapper2.seatNumber = 6; // Updated seat number
        examConnectionWrappers.add(wrapper2);
        
        // Serialize the wrapper objects to JSON
        String examConnectionsJson = JSON.serialize(examConnectionWrappers);
        
        Test.startTest();
        // Call the method under test
        SeatingPlanVisualizationController.updateSeatNumber(examConnectionsJson);
        Test.stopTest();
    }
    
    @isTest
    static void testUpdateSeatNumber_Exception() {
        // Test with invalid JSON to trigger exception
        String invalidJson = 'invalid json string';
        
        Test.startTest();
        try {
            SeatingPlanVisualizationController.updateSeatNumber(invalidJson);
            //System.assert(false, 'Expected AuraHandledException to be thrown');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('Unexpected character'), 'Should contain JSON parsing error message');
        }
        Test.stopTest();
    }
}