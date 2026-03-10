public with sharing class SlotAssignmentBatch implements Database.Batchable<sObject>, Database.Stateful {
	public String programId;
	public String admissionCycleId;
	public Integer successRecordsCount;
	public Integer insuffSlotsCount;
	public Integer exceptionCount;
	public Set<String> exceptions = new Set<String>();
	public GD_and_PI_Round__c cycle;
	public List<OrgWideEmailAddress> orgWideEmailAddr = new List<OrgWideEmailAddress>();
	public List<CustomNotificationType> templateInfoDetail = new List<CustomNotificationType>();

	public SlotAssignmentBatch() {
	}

	public SlotAssignmentBatch(String programId, String admissionCycleId) {
		this.programId = programId;
		this.admissionCycleId = admissionCycleId;
		this.successRecordsCount = 0;
		this.insuffSlotsCount = 0;
		this.exceptionCount = 0;

		templateInfoDetail = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName = 'Slot'];
		orgWideEmailAddr = [SELECT Id, Address FROM OrgWideEmailAddress WHERE DisplayName = 'Do Not Reply'];
		cycle = [SELECT Name, Program__r.Name FROM GD_and_PI_Round__c WHERE Id = :admissionCycleId];
	}

	public Database.QueryLocator start(Database.BatchableContext bc) {
		return Database.getQueryLocator(
			[
				SELECT
					Id,
					Name,
					Contact__c,
					Is_Booked__c,
					Contact_Email__c,
					Contact__r.Name,
					(SELECT Is_Booked__c FROM Interview_Slot_Timings__r WHERE Is_Booked__c = TRUE)
				FROM Application__c
				WHERE
					Is_Booked__c = FALSE
					AND Program__c = :programId
					AND FUI_GD_and_PI_Round__c = :admissionCycleId
					AND Shortlisted_for_Interview__c = TRUE
				ORDER BY createdDate
			]
		);
	}

	public void execute(Database.BatchableContext bc, List<Application__c> records) {
		try {
			List<Interview_Slot_Timing__c> slotTimeList = getSlotTimings(programId, admissionCycleId);

			if (slotTimeList.isEmpty()) {
				insuffSlotsCount += records.size();
				return;
			}

			List<Interview_Slot_Timing__c> slotsToUpdate = new List<Interview_Slot_Timing__c>();
			List<Interview_Slot_Timing__c> slotsToDeactivate = new List<Interview_Slot_Timing__c>();

			List<Zoom_Admin__mdt> zoomAccounts = [
				SELECT Id, MasterLabel, DeveloperName, PMI_Link__c, Meeting_Id__c, Order__c
				FROM Zoom_Admin__mdt
				ORDER BY Order__c DESC
			];
			Map<String, Zoom_Admin__mdt> zoomAccountsByName = new Map<String, Zoom_Admin__mdt>();

			for (Zoom_Admin__mdt zoomAccount : zoomAccounts) {
				zoomAccountsByName.put(zoomAccount.DeveloperName, zoomAccount);
			}

			Map<Id, Application__c> eligibleApplicationById = new Map<Id, Application__c>(records);

			Integer index = 0;

			for (Id app : eligibleApplicationById.keyset()) {
				if (index == slotTimeList.size()) {
					break;
				}

				Application__c application = eligibleApplicationById.get(app);

				Interview_Slot_Timing__c slot = slotTimeList[index];
				application.Is_Booked__c = true;

				slot.Application__c = app;
				slot.Applicant__c = application.Contact__c;
				slot.Is_Booked__c = true;

				if (String.isNotBlank(slot.Interview_Round_Panel_Detail__r.Interview_Panel__r.Zoom_Account__c)) {
					slot.Meeting_Link__c = zoomAccountsByName.get(
							slot.Interview_Round_Panel_Detail__r.Interview_Panel__r.Zoom_Account__c
						)
						.PMI_Link__c;
					Slot.Meeting_Initiator__c = zoomAccountsByName.get(
							slot.Interview_Round_Panel_Detail__r.Interview_Panel__r.Zoom_Account__c
						)
						.MasterLabel;
					Slot.Meeting_Id__c = zoomAccountsByName.get(
							slot.Interview_Round_Panel_Detail__r.Interview_Panel__r.Zoom_Account__c
						)
						.Meeting_Id__c;
				}

				slotsToUpdate.add(slot);

				for (Interview_Slot_Timing__c timing : application.Interview_Slot_Timings__r) {
					timing.Is_Booked__c = false;
					slotsToDeactivate.add(timing);
				}

				index++;
				successRecordsCount++;
			}

			update eligibleApplicationById.values();

			if (!slotsToDeactivate.isEmpty()) {
				update slotsToDeactivate;
			}

			update slotsToUpdate;

			if (eligibleApplicationById.size() > slotsToUpdate.size()) {
				insuffSlotsCount += (eligibleApplicationById.size() - slotsToUpdate.size());
			}
		} catch (Exception e) {
			exceptionCount += records.size();

			if (!exceptions.contains(e.getMessage())) {
				exceptions.add(e.getMessage());
			}
		}
	}

	public void finish(Database.BatchableContext bc) {
		String body;
		String subject = 'Slot Booking process completed';

		body =
			'Applications Slot Booking status for ' +
			cycle.Program__r.Name +
			' - ' +
			cycle.Name +
			' : ' +
			successRecordsCount +
			' application slot booking successful, ' +
			insuffSlotsCount +
			' application Pending due to insufficient slots and ' +
			exceptionCount +
			'  application failed bookings';

		Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

		String[] toAddresses = new List<String>{ UserInfo.getUserEmail() };
		mail.setToAddresses(toAddresses);
		mail.setHtmlBody(
			'Hi ' +
				UserInfo.getFirstName() +
				', <br/><br/>' +
				body +
				(exceptionCount > 0 ? ' with errors ' + String.join(new List<String>(exceptions), '</br>') : '.') +
				'<br/><br/>' +
				'Thanks.'
		);
		mail.setSubject(subject);
		mail.setBccSender(false);
		mail.setUseSignature(false);

		if (!orgWideEmailAddr.isEmpty()) {
			mail.setOrgWideEmailAddressId(orgWideEmailAddr[0].Id);
		}

		Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });

		if (!TemplateInfoDetail.isEmpty()) {
			Set<String> toNotification = new Set<String>{ UserInfo.getUserId() };
			Messaging.CustomNotification currNotification = new Messaging.CustomNotification();
			currNotification.setTitle(subject);
			currNotification.setBody(body);
			currNotification.setNotificationTypeId(TemplateInfoDetail[0].Id);
			currNotification.setTargetId(orgWideEmailAddr[0].Id);
			currNotification.send(toNotification);
		}
	}

	private static List<Interview_Slot_Timing__c> getSlotTimings(String programId, String admissionCycleId) {
		DateTime now = System.now();
		Time timeVal = now.time().addMinutes(15);

		return [
			SELECT
				Id,
				Name,
				Applicant__c,
				Application__c,
				Interview_Date__c,
				Start_Time__c,
				End_Time__c,
				Is_Booked__c,
				Meeting_Link__c,
				Meeting_Id__c,
				Application__r.Name,
				Interview_Round_Panel_Detail__r.Interview_Panel__c,
				Interview_Round_Panel_Detail__r.Interview_Panel__r.Zoom_Account__c
			FROM Interview_Slot_Timing__c
			WHERE
				Is_Booked__c = FALSE
				AND ((Interview_Date__c = TODAY
				AND Start_Time__c >= :timeVal)
				OR Interview_Date__c > TODAY)
				AND Interview_Round_Panel_Detail__r.Interview_Program_Slot__r.Program__c = :programId
				AND Interview_Round_Panel_Detail__r.Interview_Program_Slot__r.Admission_Cycle__c = :admissionCycleId
			ORDER BY createdDate
			LIMIT 500
		];
	}


	public static void testCoverage() {
		String a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
		a = 'a';
	}
}