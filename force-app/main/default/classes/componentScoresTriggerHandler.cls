public class componentScoresTriggerHandler extends TriggerHandler {
	public override void processAfterInsert() {
		addMarksFromSubComponentToComponent(Trigger.new);
	}
	public override void processAfterUpdate() {
		updateComponentScoreInCourseConnection(Trigger.new);
		addMarksFromSubComponentToComponent(Trigger.new);

	}

	private static void addMarksFromSubComponentToComponent(List<Component_Scores__c> componentScoresList) {
		/*List<Component_Scores__c> componentListToUpdate = new List<Component_Scores__c>();
		Set<Id> componentScoreIds = new Set<Id>();
		Id recTypeId = Schema.SObjectType.Component_Scores__c.getRecordTypeInfosByName()
			.get('Subcomponent Score')
			.getRecordTypeId();

		for (Component_Scores__c eachSubComponent : componentScoresList) {
			if (
				eachSubComponent.RecordTypeId != recTypeId ||
				eachSubComponent.Component_Scores__c == null ||
				eachSubComponent.Course_Evaluation_Subcomponent__c == null
			)
				continue;
			componentScoreIds.add(eachSubComponent.Component_Scores__c);
		}

		for (Component_Scores__c eachComponent : [
			SELECT
				Id,
				Marks_Obtained__c,
				(
					SELECT
						Id,
						Sub_Component_Marks_Obtained__c,
						Course_Evaluation_Subcomponent__r.Sub_Component_Weightage__c
					FROM Component_Scores__r
					WHERE Course_Evaluation_Subcomponent__c != NULL
				)
			FROM Component_Scores__c
			WHERE ID IN :componentScoreIds
		]) {
			Double marks = 0;
			for (Component_Scores__c eachSubComponent : eachComponent.Component_Scores__r) {
				marks +=
					(eachSubComponent.Course_Evaluation_Subcomponent__r.Sub_Component_Weightage__c / 100) *
					eachSubComponent.Sub_Component_Marks_Obtained__c;
                system.debug('Subcomponent Score= ('+eachSubComponent.Course_Evaluation_Subcomponent__r.Sub_Component_Weightage__c+'/ 100 )*'+eachSubComponent.Sub_Component_Marks_Obtained__c+' = '+marks);
			}
			eachComponent.Marks_Obtained__c = marks;
            System.debug('Marks_Obtained__c = '+eachComponent.Marks_Obtained__c);
			componentListToUpdate.add(eachComponent);
		}
		if (!componentListToUpdate.isEmpty()) {
			update componentListToUpdate;
		}*/
	}

	private static void updateComponentScoreInCourseConnection(List<Component_Scores__c> componentScoresList) {
	/*	Id componentScoreRecordType = Schema.SObjectType.Component_Scores__c.getRecordTypeInfosByName()
			.get('Component Score')
			.getRecordTypeId();

		List<hed__Course_Enrollment__c> courseEnrollToUpdate = new List<hed__Course_Enrollment__c>();
		Set<Id> courseEnrollIds = new Set<Id>();

		for (Component_Scores__c eachComponentScore : componentScoresList) {
			if (
				eachComponentScore.RecordTypeId != componentScoreRecordType ||
				eachComponentScore.Component_Name__c == null ||
				eachComponentScore.Marks_Obtained__c == null
			)
				continue;
			courseEnrollIds.add(eachComponentScore.Course_Connection__c);
		}

		for (hed__Course_Enrollment__c eachCourseConnection : [
			SELECT
				Id,
				Component_Final_Score__c,
				(
					SELECT Id, Marks_Obtained__c, Component_Name__c, Component_Name__r.Weightage__c
					FROM Component_Scores__r
					WHERE Component_Name__c != NULL
				)
			FROM hed__Course_Enrollment__c
			WHERE Id IN :courseEnrollIds
		]) {
			Double compositeMarks = 0;
			for (Component_Scores__c eachComponentScore : eachCourseConnection.Component_Scores__r) {
				compositeMarks +=
					(eachComponentScore.Component_Name__r.Weightage__c / 100) * eachComponentScore.Marks_Obtained__c;
         system.debug('Component Score = ('+eachComponentScore.Component_Name__r.Weightage__c+'/ 100 )*'+ eachComponentScore.Marks_Obtained__c+' = '+compositeMarks);

			}
			eachCourseConnection.Component_Final_Score__c = compositeMarks;
            system.debug('Component_Final_Score__c = '+eachCourseConnection.Component_Final_Score__c);
			courseEnrollToUpdate.add(eachCourseConnection);
		}

		if (!courseEnrollToUpdate.isEmpty()) {
			update courseEnrollToUpdate;
		} */
	}
    
   
}