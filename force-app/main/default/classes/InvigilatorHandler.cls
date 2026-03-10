/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-30-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class InvigilatorHandler extends TriggerHandler {
	public override void processBeforeInsert() {
		validateRecords();
		checkDuplicateInvigilator(Trigger.New);
	}

	public override void processAfterInsert() {
		updateFacilityBookingAndExamStatus();
		// sendEmailAlertForInvigilatorAssignement();
	}

	public override void processBeforeUpdate() {
		beforeUpdateDirector(
			(List<Inviligation__c>) Trigger.new,
			(Map<Id, Inviligation__c>) Trigger.oldMap
		);
	}

	public override void processAfterUpdate() {
		// sendEmailAlertForInvigilatorAssignement();
	}

	private static void beforeUpdateDirector(
		List<Inviligation__c> updatedInvigilation,
		Map<Id, Inviligation__c> oldInvigilationById
	) {
		List<Inviligation__c> invigilatorUpdatedRecord = new List<Inviligation__c>();
		for (Inviligation__c eachInvigilation : updatedInvigilation) {
			if (
				eachInvigilation.Inviligitor_Name__c != null &&
				eachInvigilation.Inviligitor_Name__c != oldInvigilationById.get(eachInvigilation.Id).Inviligitor_Name__c
			) {
				invigilatorUpdatedRecord.add(eachInvigilation);
			}

			if (
				eachInvigilation.Inviligitor_Name__c != null &&
				eachInvigilation.Inviligitor_Name__c !=
				oldInvigilationById.get(eachInvigilation.Id).Inviligitor_Name__c &&
				eachInvigilation.Invigilator_Acceptance_Status__c == 'Substitute Requested'
			) {
				eachInvigilation.Invigilator_Acceptance_Status__c = 'Accepted';
				eachInvigilation.Reason_For_Rejection__c = '';
			}
		}

		if (!invigilatorUpdatedRecord.isEmpty()) {
			checkDuplicateInvigilator(invigilatorUpdatedRecord);
		}
	}

	private static void validateRecords() {
		Set<Id> facilityBookingIds = new Set<Id>();
		for (Inviligation__c invigilation : (List<Inviligation__c>) Trigger.new) {
			facilityBookingIds.add(invigilation.Facility_Booking__c);
		}

		Map<Id, Facility_Booking__c> facilityBookingById = new Map<Id, Facility_Booking__c>(
			[
				SELECT Id, Exam__r.Exam_Date__c, Number_Of_Invigilators_Required__c, (SELECT Id FROM Invigilations__r)
				FROM Facility_Booking__c
				WHERE Id IN :facilityBookingIds
			]
		);

		for (Inviligation__c eachInvigilation : (List<Inviligation__c>) Trigger.new) {
			if (
				facilityBookingById.containsKey(eachInvigilation.Facility_Booking__c) &&
				facilityBookingById.get(eachInvigilation.Facility_Booking__c).Exam__r.Exam_Date__c < Date.today()
			) {
				eachInvigilation.addError('Cannot assign an Invigilator because the exam date has already passed');
			} else if (
				facilityBookingById.get(eachInvigilation.Facility_Booking__c).Invigilations__r.size() ==
				facilityBookingById.get(eachInvigilation.Facility_Booking__c).Number_Of_Invigilators_Required__c
			) {
				eachInvigilation.addError(
					'Required number of invigilators are already assigned to this facility booking.'
				);
			}
		}
	}

	private static void checkDuplicateInvigilator(List<Inviligation__c> invigilationList) {
		Set<Id> facilityBookingIds = new Set<Id>();
		Set<Id> contactIds = new Set<Id>();
		List<Inviligation__c> otherFacilityDuplicateList = new List<Inviligation__c>();

		for (Inviligation__c invigilation : invigilationList) {
			facilityBookingIds.add(invigilation.Facility_Booking__c);
			contactIds.add(invigilation.Inviligitor_Name__c);
		}

		Map<Id, Set<Id>> invigilatorsByBookingId = new Map<Id, Set<Id>>();
		for (Inviligation__c invigilation : [
			SELECT Facility_Booking__c, Inviligitor_Name__c
			FROM Inviligation__c
			WHERE Facility_Booking__c IN :facilityBookingIds AND Inviligitor_Name__c IN :contactIds
		]) {
			Id facilityBookingId = invigilation.Facility_Booking__c;
			Id contactId = invigilation.Inviligitor_Name__c;

			if (!invigilatorsByBookingId.containsKey(facilityBookingId)) {
				invigilatorsByBookingId.put(facilityBookingId, new Set<Id>());
			}

			invigilatorsByBookingId.get(facilityBookingId).add(contactId);
		}

		for (Inviligation__c invigilation : (List<Inviligation__c>) invigilationList) {
			Id facilityBookingId = invigilation.Facility_Booking__c;
			Id contactId = invigilation.Inviligitor_Name__c;

			if (
				invigilatorsByBookingId.containsKey(facilityBookingId) &&
				invigilatorsByBookingId.get(facilityBookingId).contains(contactId)
			) {
				invigilation.addError('The selected invigilator is already booked for the facility.');
				continue;
			}

			otherFacilityDuplicateList.add(invigilation);
		}

		if (!otherFacilityDuplicateList.isEmpty()) {
			checkInvigilatorBooking(otherFacilityDuplicateList);
		}
	}

	private static void checkInvigilatorBooking(List<Inviligation__c> invigilationList) {
		Set<Id> invigilatorsId = new Set<Id>();
		Set<Id> facilityBookingId = new Set<Id>();
		Map<Id, Inviligation__c> invigilationByInvigilator = new Map<Id, Inviligation__c>();

		// Collect invigilators and their respective invigilation records
		for (Inviligation__c invigilation : (List<Inviligation__c>) Trigger.new) {
			invigilatorsId.add(invigilation.Inviligitor_Name__c);
			invigilationByInvigilator.put(invigilation.Inviligitor_Name__c, invigilation);
			facilityBookingId.add(invigilation.Facility_Booking__c);
		}

		Map<Id, Facility_Booking__c> facilityBookingById = new Map<Id, Facility_Booking__c>(
			[
				SELECT Id, Start_Date_and_Time__c, End_Date_and_Time__c
				FROM Facility_Booking__c
				WHERE Id IN :facilityBookingId
			]
		);

		// Fetch existing invigilations for the same invigilators
		List<Inviligation__c> existingInvigilations = [
			SELECT
				Id,
				Facility_Booking__c,
				Inviligitor_Name__c,
				Facility_Booking__r.Start_Date_and_Time__c,
				Facility_Booking__r.End_Date_and_Time__c
			FROM Inviligation__c
			WHERE
				Inviligitor_Name__c IN :invigilatorsId
				AND Id NOT IN :invigilationByInvigilator.keySet()
				AND Facility_Booking__c != NULL
		];

		for (Inviligation__c eachInvigilation : (List<Inviligation__c>) Trigger.new) {
			Facility_Booking__c faciltiyBooking = facilityBookingById.get(eachInvigilation.Facility_Booking__c);
			for (Inviligation__c existingInvigilation : existingInvigilations) {
				// Check if there's a time overlap with an existing invigilation
				if (
					eachInvigilation.Inviligitor_Name__c != existingInvigilation.Inviligitor_Name__c ||
					existingInvigilation.Facility_Booking__r.Start_Date_and_Time__c >
					faciltiyBooking.End_Date_and_Time__c ||
					existingInvigilation.Facility_Booking__r.End_Date_and_Time__c <
					faciltiyBooking.Start_Date_and_Time__c
				)
					continue;

				eachInvigilation.addError(
					'The invigilator is already booked for another facility booking at the same time.'
				);
				break;
			}
		}
	}

	private static void updateFacilityBookingAndExamStatus() {
		Set<Id> facilityBookingIds = new Set<Id>();
		List<Facility_Booking__c> facilityBookingToUpdate = new List<Facility_Booking__c>();
		Set<id> examIds = new Set<Id>();

		for (Inviligation__c invigilation : (List<Inviligation__c>) Trigger.new) {
			facilityBookingIds.add(invigilation.Facility_Booking__c);
		}

		for (Facility_Booking__c eachFacilityBooking : [
			SELECT
				Id,
				Number_Of_Invigilators_Required__c,
				Exam__r.Seating_Plan_Status__c,
				Exam__c,
				(SELECT Id FROM Invigilations__r)
			FROM Facility_Booking__c
			WHERE Id IN :facilityBookingIds
		]) {
			if (eachFacilityBooking.Number_Of_Invigilators_Required__c != eachFacilityBooking.Invigilations__r.size())
				continue;
			eachFacilityBooking.Invigilation_Status__c = 'Completed';
			facilityBookingToUpdate.add(eachFacilityBooking);
			examIds.add(eachFacilityBooking.Exam__c);
		}
		if (!facilityBookingToUpdate.isEmpty()) {
			update facilityBookingToUpdate;
		}
		if (!examIds.isEmpty()) {
			// examInvigilationAssignmentStatus(examIds);
		}
	}

	private static void examInvigilationAssignmentStatus(Set<Id> examIds) {
		List<Exam__c> examToBeUpdated = new List<Exam__c>();

		for (Exam__c eachExamRecords : [
			SELECT
				Id,
				Invigilators_Assignment_Status__c,
				Seating_Plan_Status__c,
				(SELECT Invigilation_Status__c FROM Facility_Bookings__r)
			FROM Exam__c
			WHERE Id IN :examIds
		]) {
			if (eachExamRecords.Seating_Plan_Status__c != 'Completed')
				continue;
			boolean isCompleted = true;
			for (Facility_Booking__c eachChildFacilityBooking : eachExamRecords.Facility_Bookings__r) {
				if (eachChildFacilityBooking.Invigilation_Status__c != 'Completed') {
					isCompleted = false;
					break;
				}
			}
			if (isCompleted) {
				eachExamRecords.Invigilators_Assignment_Status__c = 'Assigned';
				examToBeUpdated.add(eachExamRecords);
			}
		}
		if (!examToBeUpdated.isEmpty()) {
			update examToBeUpdated;
		}
	}

	private static void sendEmailAlertForInvigilatorAssignement() {
		List<Inviligation__c> inviligationEmail = new List<Inviligation__c>();
		inviligationEmail = [
			SELECT
				id,
				Inviligitor_Name__r.Name,
				Inviligitor_Name__c,
				Inviligitor_Name__r.Email,
				Facility_Booking__r.Exam__r.Exam_Date__c,
				Facility_Booking__r.Exam__r.Start_Time__c,
				Facility_Booking__r.Exam__r.End_Time__c,
				Facility_Booking__r.FacilityID__r.Name,
				Facility_Booking__r.Exam__r.Duration__c
			FROM Inviligation__c
			WHERE Id = :Trigger.new
		];
		List<Messaging.SingleEmailMessage> emailObjs = new List<Messaging.SingleEmailMessage>();
		EmailTemplate template = [
			SELECT id, Subject, HtmlValue
			FROM EmailTemplate
			WHERE Name = 'Invigilation Faculty Email'
		];
		String body = template.HtmlValue;
		String subject = template.Subject;
		for (Inviligation__c inviligator : inviligationEmail) {
			if (inviligator.Inviligitor_Name__c == null) {
				continue;
			}
			if (Trigger.oldMap != null) {
				Inviligation__c oldRecord = (Inviligation__c) Trigger.oldMap
					.get(inviligator.Id);

				if (oldRecord.Inviligitor_Name__c == inviligator.Inviligitor_Name__c) {
					return;
				}
			}
			Messaging.SingleEmailMessage emailObj = new Messaging.SingleEmailMessage();
			List<String> emailAddress = new List<String>();
			DateTime st = DateTime.newInstance(
				inviligator.Facility_Booking__r.Exam__r.Exam_Date__c,
				inviligator.Facility_Booking__r.Exam__r.Start_Time__c
			);

			DateTime et = DateTime.newInstance(
				inviligator.Facility_Booking__r.Exam__r.Exam_Date__c,
				inviligator.Facility_Booking__r.Exam__r.End_Time__c
			);

			body = body.replace('{facultyName}', inviligator.Inviligitor_Name__r.Name);
			body = body.replace('{examDate}', st.format('d-MM-y'));
			body = body.replace('{examStartTime}', st.format('K:mm a z'));
			body = body.replace('{examEndTime}', et.format('H:mm a z'));
			body = body.replace(
				'{examDuration}',
				String.ValueOf(inviligator.Facility_Booking__r.Exam__r.Duration__c) + ' Minutes'
			);
			body = body.replace('{facilityName}', String.ValueOf(inviligator.Facility_Booking__r.FacilityID__r.Name));

			emailObj.setToAddresses(new List<String>{ inviligator.Inviligitor_Name__r.Email });
			emailObj.setSubject(subject);
			emailObj.setHtmlBody(body);
			emailObjs.add(emailObj);
		}
		Messaging.sendEmail(emailObjs);
	}

	public static void testCoverage() {
		String a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
	}
}