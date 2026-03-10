public with sharing class customFacilityBookingController {
    
    
	@AuraEnabled(cacheable=true)
	public static ExamDetail getExamDetail(Id examId) {
		try {

			ExamDetail examInfo = new ExamDetail();
			Set<String>  sectionSet = new Set<String>();
			List<Integer> examDetails = new List<Integer>();
			Exam__c examRecord = [SELECT Id,Is_Scheduled__c,Start_Date__c ,Start_Time__c,Exam_Date__c,End_Time__c,Mode_of_Exam__c FROM Exam__c WHERE Id =: examId];
			examDetails.add(examRecord.Mode_of_Exam__c == 'Online' ? 0 : 1);
			
			Integer IsScheduled = examRecord.Is_Scheduled__c ? 1 : 0;
			examDetails.add(IsScheduled);

			List<Exam_Connections__c> examConnections = [
				SELECT Id,Course_Connection_ID__r.hed__Course_Offering__r.Name
				FROM Exam_Connections__c
				WHERE Exam_Name__c = :examId AND Seat_Number__c = NULL AND ( Eligibility_Status__c = 'Eligible' OR Eligibility__c = 'Eligible' ) 
			];
			examDetails.add(examConnections.size() );

			for(Exam_Connections__c eachExamConnection : examConnections ){
				sectionSet.add(eachExamConnection.Course_Connection_ID__r.hed__Course_Offering__r.Name);
			}

			Datetime startDateTimeVal = Datetime.newInstance(examRecord.Start_Date__c, examRecord.Start_Time__c);
			Datetime endDateTimeVal = Datetime.newInstance(examRecord.Exam_Date__c, examRecord.End_Time__c);

			examInfo.integerList = examDetails;
			examInfo.sectionList = sectionSet;
			examInfo.startDateTime = startDateTimeVal;
			examInfo.endDateTime = endDateTimeVal;

			return examInfo;
		} catch (Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
	}

	@AuraEnabled
	public static Double getFacilityAvailableSeats(Datetime startDateTime,Datetime endDateTime, Id facilityId) {
		// try {
			// Exam__c examRecord = [SELECT Id, Exam_Date__c, Start_Time__c, End_Time__c FROM Exam__c WHERE Id = :examId];
			hed__Facility__c facilityRecord = [
				SELECT Id, hed__Capacity__c
				FROM hed__Facility__c
				WHERE Id = :facilityId
			];

			Double totalCapaicty = facilityRecord.hed__Capacity__c;

			for (Facility_Booking__c eachFacilityBooking : [
				SELECT
					Id,
					Number_Of_Student_To_Be_Booked__c,
					Inter_Candidate_Spacing__c,
					FacilityID__r.hed__Capacity__c,
					Exam__r.Start_Time__c,
					Exam__r.End_Time__c,
					Start_Date_and_Time__c,
					End_Date_and_Time__c
				FROM Facility_Booking__c
				WHERE FacilityID__c = :facilityId 
			]) {

				if (
					eachFacilityBooking.Start_Date_and_Time__c > endDateTime ||
					eachFacilityBooking.End_Date_and_Time__c < startDateTime
				)
					continue;

				totalCapaicty -= eachFacilityBooking.Number_Of_Student_To_Be_Booked__c;
			}

			return totalCapaicty > 0 ? totalCapaicty : 0;
		// } catch (Exception e) {
		// 	throw new AuraHandledException(e.getMessage());
		// }
	}


	@AuraEnabled
	public static Double getSectionalPendingExamiee(Id examId, String section) {
		try {
			List<Double> requestList = new List<Double>();

			Exam__c examRecord = [SELECT Id, Exam_Date__c, Start_Time__c, End_Time__c,(SELECT Id FROM Exam_Connections__r WHERE Course_Connection_ID__r.hed__Course_Offering__r.Name =: section AND Seat_Number__c = null AND ( Eligibility_Status__c = 'Eligible' OR Eligibility__c = 'Eligible' ) ) FROM Exam__c WHERE Id = :examId];

			return (Double)examRecord.Exam_Connections__r.size();
		} catch (Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
	}

	public class ExamDetail {
		@AuraEnabled
		public List<Integer> integerList { get; set; }

		@AuraEnabled
		public Set<String> sectionList { get; set; }

		@AuraEnabled
		public Datetime startDateTime{ get; set; }

		@AuraEnabled
		public Datetime endDateTime{ get; set; }

	}
    
    public static void testCoverage() {}
}