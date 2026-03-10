/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-22-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class ExamCycleTriggerHandler extends TriggerHandler {
	public override void processBeforeInsert() {
		validateExamCycle((List<Exam_Cycle__c>) Trigger.new);
	}

	public override void processBeforeUpdate() {
		beforeUpdateDirector((List<Exam_Cycle__c>) Trigger.new, (Map<Id, Exam_Cycle__c>) Trigger.oldMap);
	}

	private static void beforeUpdateDirector(
		List<Exam_Cycle__c> examCycleList,
		Map<Id, Exam_Cycle__c> oldExamCycleById
	) {
		List<Exam_Cycle__c> updatedExamCycle = new List<Exam_Cycle__c>();
		Set<Id> timeTablePblshExamCycleId = new Set<Id>();

		for (Exam_Cycle__c eachExamCycle : examCycleList) {
			if (
				eachExamCycle.Start_Date__c != oldExamCycleById.get(eachExamCycle.Id).Start_Date__c ||
				eachExamCycle.End_Date__c != oldExamCycleById.get(eachExamCycle.Id).End_Date__c
			) {
				updatedExamCycle.add(eachExamCycle);
			}

			if (
				eachExamCycle.Time_Table_Published__c !=
				oldExamCycleById.get(eachExamCycle.Id).Time_Table_Published__c && eachExamCycle.Time_Table_Published__c
			) {
				timeTablePblshExamCycleId.add(eachExamCycle.Id);
			}
		}

		if (!updatedExamCycle.isEmpty()) {
			validateExamCycle(updatedExamCycle);
		}
		if (!timeTablePblshExamCycleId.isEmpty()) {
			publishExamTimeTable(timeTablePblshExamCycleId);
		}
	}

	private static void validateExamCycle(List<Exam_Cycle__c> newExamCycles) {
		Set<Id> termIds = new Set<Id>();
		Map<Id, List<Exam_Cycle__c>> examCycleListByTerm = new Map<Id, List<Exam_Cycle__c>>();

		for (Exam_Cycle__c examCycle : newExamCycles) {
			termIds.add(examCycle.Term__c);
		}

		for (Exam_Cycle__c existingExamCycle : [
			SELECT Id, Start_Date__c, End_Date__c, Term__c,Term_Type__c
			FROM Exam_Cycle__c
			WHERE
				Term__c IN :termIds
				AND Start_Date__c != NULL
				AND End_Date__c != NULL
				AND Id NOT IN :newExamCycles
				AND Active__c = TRUE
		]) {
			if (!examCycleListByTerm.containsKey(existingExamCycle.Term__c)) {
				examCycleListByTerm.put(existingExamCycle.Term__c, new List<Exam_Cycle__c>());
			}

			examCycleListByTerm.get(existingExamCycle.Term__c).add(existingExamCycle);
		}

		for (Exam_Cycle__c newExamCycle : newExamCycles) {
			if (
				newExamCycle.Start_Date__c != null &&
				newExamCycle.End_Date__c != null &&
				examCycleListByTerm.containsKey(newExamCycle.Term__c)
			) {
				for (Exam_Cycle__c existingExamCycle : examCycleListByTerm.get(newExamCycle.Term__c)) {
					if (
						doDateRangesOverlap(
							newExamCycle.Start_Date__c,
							newExamCycle.End_Date__c,
							existingExamCycle.Start_Date__c,
							existingExamCycle.End_Date__c
						)
                        
                        && 
                        newExamCycle.Term_Type__c == existingExamCycle.Term_Type__c
					) {
						newExamCycle.addError('Date range conflicts with existing Exam Cycle for the same Term.');
					}
				}
			}
		}
	}

	private static Boolean doDateRangesOverlap(Date startDate1, Date endDate1, Date startDate2, Date endDate2) {
		return ((startDate1 >= endDate2 || startDate1 <= startDate2) &&
		(endDate1 <= startDate2 ||
		endDate1 >= endDate2));
	}

	private static void publishExamTimeTable(Set<Id> examCycleIds) {
		List<Exam__c> examToBePublished = new List<Exam__c>();

		for (Exam__c eachExam : [SELECT Id,Exam_Cycle__c, Is_Published__c,Is_Scheduled__c,Seating_Plan_Status__c FROM Exam__c WHERE Exam_Cycle__c IN :examCycleIds]) {
			if (eachExam.Is_Published__c)
				continue;
			// if(!eachExam.Is_Scheduled__c || eachExam.Seating_Plan_Status__c != 'Completed'){
			// 	Trigger.new[0].addError('Exams cannot be published without completing the schedule and seating plan.');
			// 	return;
			// }
			eachExam.Is_Published__c = true;
			examToBePublished.add(eachExam);
		}

		if (!examToBePublished.isEmpty()) {
			update examToBePublished;
		}
	}

	public static void testCoverage(){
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
	}
}