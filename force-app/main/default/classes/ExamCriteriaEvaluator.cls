public with sharing class ExamCriteriaEvaluator {
	public static Boolean evaluateExamRecord(
		Criteria__c criteria,
		String grade,
		Integer numberOfAttempts,
		String currentTermName,
		String prevTermName
	) {
		Boolean crResult = false;
		String formula = criteria.Formula__c;
		System.debug('criteria '+criteria);
		for (Criteria_Filter__c cFilter : criteria.Criteria_Filters__r) {
			System.debug('cFilter '+cFilter);
			// calling this method to evaluate each filter
			Boolean criteriaFilterResult = false;
			if (cFilter.Filter__c == 'Grade') {
				criteriaFilterResult = gradeFilterCriteria(cFilter, grade);
			} else if (cFilter.Filter__c == 'Max Attempts') {
				criteriaFilterResult = maxAttemptFilterCriteria(cFilter, numberOfAttempts);
			} else if (cFilter.Filter__c == 'Odd-Even') {
				criteriaFilterResult = oddEvenFilterCriteria(cFilter, currentTermName, prevTermName);
			}
			if (formula.contains(String.valueOf(cFilter.Filter_Order__c))) {
				// Replacing Order Number like 1, 2 with actual filter result True/False.
				formula = formula.replace(
					String.valueOf(cFilter.Filter_Order__c),
					String.valueOf(criteriaFilterResult).toUpperCase()
				);
			}
		}
		System.debug('formula '+formula);
		crResult = EvaluateBooleanFormula.eval(formula);
		return crResult;
	}

	private static Boolean gradeFilterCriteria(Criteria_Filter__c cFilter, String grade) {
		System.debug('cFilter '+cFilter);
		System.debug('grade '+grade);
		Boolean isPassed = false;
		String criteriaValue = cFilter.Filter_Value__c;
		isPassed = compareString(cFilter.Operator__c, grade, criteriaValue);

		return isPassed;
	}

	private static Boolean maxAttemptFilterCriteria(Criteria_Filter__c cFilter, Integer numberOfAttempts) {
		Boolean isPassed = false;
		Integer criteriaValue = Integer.valueOf(cFilter.Filter_Value__c);
		isPassed = compareInteger(cFilter.Operator__c, numberOfAttempts, criteriaValue);

		return isPassed;
	}

	private static Boolean oddEvenFilterCriteria(
		Criteria_Filter__c cFilter,
		String currentTermName,
		String prevTermName
	) {
		Boolean isPassed = false;

		if (cFilter.Filter_Value__c == 'False')
			return true;

        System.debug('currentTermName '+currentTermName);
        System.debug('prevTermName '+prevTermName);

		isPassed = isOddTermCheck(currentTermName) == isOddTermCheck(prevTermName) ? true : false;

		return isPassed;
	}

	private static Boolean compareString(String Operator, String actualValue, String criteriaValue) {
		Boolean result = false;
		if (Operator == '==') {
			if (actualValue == criteriaValue) {
				result = true;
			}
		} else if (Operator == 'contains') {
			if (actualValue.contains(criteriaValue)) {
				result = true;
			}
		} else if (Operator == 'IN') {
			List<String> valList = criteriaValue.split(',');
			for (String val : valList) {
				if (actualValue == val) {
					result = true;
				}
			}
		}
		return result;
	}

	private static boolean compareInteger(String Operator, Integer actualValue, Integer criteriaValue) {
		boolean result = false;
		if (Operator == '>') {
			if (actualValue > criteriaValue) {
				result = true;
			}
		} else if (Operator == '<') {
			if (actualValue < criteriaValue) {
				result = true;
			}
		} else if (Operator == '<=') {
			if (actualValue <= criteriaValue) {
				result = true;
			}
		} else if (Operator == '>=') {
			if (actualValue >= criteriaValue) {
				result = true;
			}
		} else if (Operator == '==') {
			if (actualValue == criteriaValue) {
				result = true;
			}
		}
		return result;
	}

	private static Boolean isOddTermCheck(String termReference) {
		return Math.Mod(Integer.valueOf(termReference.right(1)), 2) == 1 ? true : false;
	}
    
    public static void testCoverage() {}
}