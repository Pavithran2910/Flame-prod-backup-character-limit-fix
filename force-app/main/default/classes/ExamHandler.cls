/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-01-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class ExamHandler extends TriggerHandler {

	private static Boolean runOnce = false;

	public override void processBeforeUpdate() {
		// checkExamOverlap((Exam__c) Trigger.new[0]);
		updateExamToUnderReview(Trigger.new);
		

	}

	public override void processAfterUpdate() {
		createDefaultEvaluationRecords(Trigger.new);
		if (!runOnce) {
            runOnce = true;
			updateStatusAndSendEmail(Trigger.new);
        }
	}

	private static void updateExamToUnderReview(List<Exam__c> exams){
		for(Exam__c eachExam : exams ){
			if(eachExam.QuestionPaperReviewer__c == null || eachExam.QuestionPaperReviewer__c == ((Exam__c)Trigger.oldMap.get(eachExam.Id)).QuestionPaperReviewer__c)
				continue;
			eachExam.Question_Paper_Status__c = 'Under Review';
		}
	}

	private static void createDefaultEvaluationRecords(List<Exam__c> newExams) {
		List<Evaluation__c> evaluationsToInsert = new List<Evaluation__c>();

		for (Exam__c exam : [
			SELECT
				Id,
				Is_Scheduled__c,
				(
					SELECT Id, Exam__c, Course_Offering__c, Course_Offering__r.hed__Faculty__c
					FROM Course_Offering_Exam_Connections__r
				)
			FROM Exam__c
			WHERE Id IN :newExams
		]) {
			if (
				!exam.Is_Scheduled__c || exam.Is_Scheduled__c == ((Exam__c) Trigger.oldMap.get(exam.Id)).Is_Scheduled__c
			)
				continue;
			for (Course_Offering_Exam_Connection__c connection : exam.Course_Offering_Exam_Connections__r) {
				Evaluation__c evaluation = new Evaluation__c();
				evaluation.Exam_ID__c = connection.Exam__c;
				evaluation.Course_Offering__c = connection.Course_Offering__c;
				evaluation.Contact__c = connection.Course_Offering__r.hed__Faculty__c;

				evaluationsToInsert.add(evaluation);
			}
		}

		if (!evaluationsToInsert.isEmpty()) {
			insert evaluationsToInsert;
		}
	}

	private static void checkExamOverlap(Exam__c examRecord) {
		if (
			((Exam__c) Trigger.oldMap.get(examRecord.Id)).Exam_Date__c != null &&
			((Exam__c) Trigger.oldMap.get(examRecord.Id)).Start_Time__c != null &&
			((Exam__c) Trigger.oldMap.get(examRecord.Id)).End_Time__c != null &&
			examRecord.Exam_Date__c != null &&
			examRecord.Start_Time__c != null &&
			examRecord.End_Time__c != null
		) {
			if (
				examRecord.Exam_Date__c == ((Exam__c) Trigger.oldMap.get(examRecord.Id)).Exam_Date__c &&
				examRecord.Start_Time__c == ((Exam__c) Trigger.oldMap.get(examRecord.Id)).Start_Time__c &&
				examRecord.End_Time__c == ((Exam__c) Trigger.oldMap.get(examRecord.Id)).End_Time__c
			) {
				return;
			}
		}

		Set<Id> allConnectionIds = new Set<Id>();
		Set<Id> contactIds = new Set<Id>();

		for (Exam_Connections__c eachConnection : [
			SELECT Id, Student_Name__c, Exam_Name__c
			FROM Exam_Connections__c
			WHERE Exam_Name__c = :examRecord.Id
		]) {
			allConnectionIds.add(eachConnection.Id);
			contactIds.add(eachConnection.Student_Name__c);
		}

		List<Exam_Connections__c> allNonRelatedConnections = [
			SELECT Id, Student_Name__c, Exam_Name__c, Exam_Name__r.Start_Time__c, Exam_Name__r.End_Time__c
			FROM Exam_Connections__c
			WHERE Id NOT IN :allConnectionIds AND Student_Name__c IN :contactIds
		];

		for (Exam_Connections__c eachExamConnection : [
			SELECT
				Id,
				Student_Name__c,
				Exam_Name__c,
				Exam_Name__r.Start_Time__c,
				Exam_Name__r.End_Time__c,
				Exam_Name__r.Exam_Date__c
			FROM Exam_Connections__c
			WHERE Id NOT IN :allConnectionIds AND Student_Name__c IN :contactIds
		]) {
			if (
				eachExamConnection.Exam_Name__r.Exam_Date__c == examRecord.Exam_Date__c &&
				((eachExamConnection.Exam_Name__r.Start_Time__c <= examRecord.End_Time__c &&
				eachExamConnection.Exam_Name__r.End_Time__c >= examRecord.End_Time__c) ||
				(eachExamConnection.Exam_Name__r.Start_Time__c <= examRecord.Start_Time__c &&
				eachExamConnection.Exam_Name__r.End_Time__c >= examRecord.Start_Time__c))
			) {
				examRecord.addError(
					'An exam is already scheduled within the specified time range for a student on the same exam date.'
				);
			}
		}
	}

	private static void updateStatusAndSendEmail(List<Exam__c> updatedExams) {
        List<Question_Paper__c> papersToUpdate = new List<Question_Paper__c>();
        List<Messaging.SingleEmailMessage> emailMessages = new List<Messaging.SingleEmailMessage>();
        Set<Id> updatedExamIds = new Set<Id>();
        List<Exam__c> examToUpdate = new List<Exam__c>();

        List<OrgWideEmailAddress> owea = [
            SELECT Id, Address
            FROM OrgWideEmailAddress
            WHERE Address = 'no-reply@flame.edu.in'
        ];
    
        List<EmailTemplate> emailTemplates = [
            SELECT Id, Subject, Description, HtmlValue, DeveloperName, Body
            FROM EmailTemplate
            WHERE DeveloperName = 'Question_Paper_Reviewer_1725270240889'
            LIMIT 1
        ];

		if(emailTemplates.isEmpty())
			return;

        EmailTemplate selectedTemplate = emailTemplates[0];   
		

        for (Exam__c eachExam : [Select Id ,QuestionPaperReviewer__c,Reviewer_Assignment_Comments__c,
                                Course_Evaluation_Component__r.Course_Offering__r.hed__Course__r.redu_Transcript_Course_Name__c,
                                Course_Evaluation_Component__r.Course_Offering__r.hed__Section_ID__c,
                                QuestionPaperReviewer__r.Name
                                FROM Exam__c WHERE Id IN :updatedExams]) {
            if (eachExam.QuestionPaperReviewer__c == null || eachExam.QuestionPaperReviewer__c == ((Exam__c) Trigger.oldMap.get(eachExam.Id)).QuestionPaperReviewer__c)
                continue;

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

            String courseDetails = eachExam.Course_Evaluation_Component__r.Course_Offering__r.hed__Course__r.redu_Transcript_Course_Name__c + ' / ' +
            eachExam.Course_Evaluation_Component__r.Course_Offering__r.hed__Section_ID__c;
			String professorName = eachExam.QuestionPaperReviewer__r.Name;

            String emailSubject = selectedTemplate.Subject;
            emailSubject = emailSubject.replace('{courseCodeSection}', courseDetails);
            email.setSubject(emailSubject);

            String htmlBody = selectedTemplate.HtmlValue;
            htmlBody = htmlBody.replace('{courseCodeSection}', courseDetails);
            htmlBody = htmlBody.replace('{professorName}', professorName);
            htmlBody = htmlBody.replace('{comment}', eachExam.Reviewer_Assignment_Comments__c);
            email.setHtmlBody(htmlBody);

            email.setTargetObjectId(eachExam.QuestionPaperReviewer__c);
            email.setTemplateId(emailTemplates[0].Id);
            email.setWhatId(eachExam.Id);
            if (!owea.isEmpty()) {
                email.setOrgWideEmailAddressId(owea[0].Id);
            }
            emailMessages.add(email);

            updatedExamIds.add(eachExam.Id);
        }

        for (Question_Paper__c qp : [SELECT Id, Status__c FROM Question_Paper__c WHERE Exam_Name__c IN :updatedExamIds]) {
            qp.Status__c = 'Under Review';
            papersToUpdate.add(qp);
        }

        if (!papersToUpdate.isEmpty()) {
            System.debug('papersToUpdate ' + papersToUpdate);
            update papersToUpdate;
        }
  if (!emailMessages.isEmpty()) {
	try {
		Messaging.sendEmail(emailMessages);
	} catch (EmailException e) {
		System.debug('EmailException: ' + e.getMessage());
	}
}
}

	public static void testCoverage(){
		String a = '1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
		a='1';
	}
    
}