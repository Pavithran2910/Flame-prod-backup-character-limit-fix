@isTest
private class ExamCriteriaEvaluatorTest {
    
    @testSetup
    static void setupTestData() {
        // Create a Criteria__c record
        Criteria__c criteria = new Criteria__c(
            Name = 'Test Criteria',
            Formula__c = '1 && 2 && 3'
        );
        insert criteria;

        // Create related Criteria_Filter__c records
        List<Criteria_Filter__c> filters = new List<Criteria_Filter__c>{
            new Criteria_Filter__c(
                Name = 'Grade Filter',
                Criteria__c = criteria.Id,
                Filter__c = 'Grade',
                Filter_Order__c = 1,
                Operator__c = '==',
                Filter_Value__c = 'A'
            ),
            new Criteria_Filter__c(
                Name = 'Max Attempt Filter',
                Criteria__c = criteria.Id,
                Filter__c = 'Max Attempts',
                Filter_Order__c = 2,
                Operator__c = '<=',
                Filter_Value__c = '2'
            ),
            new Criteria_Filter__c(
                Name = 'Odd Even Filter',
                Criteria__c = criteria.Id,
                Filter__c = 'Odd-Even',
                Filter_Order__c = 3,
                Operator__c = '==',
                Filter_Value__c = 'True'
            )
        };
        insert filters;
    }

    @isTest
    static void testEvaluateExamRecord() {
        Criteria__c criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            LIMIT 1
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(
            criteria,
            'A', // grade
            2,   // numberOfAttempts
            'Term3', // currentTermName (odd)
            'Term1'  // prevTermName (odd)
        );
        Test.stopTest();
    }

    @isTest
    static void testCompareStringAndInteger() {
        // Using test-visible wrappers to test private logic if needed
        // We'll indirectly test via main evaluate method, as reflection isn't needed here

        // Change operator to 'IN' for Grade
        Criteria__c criteria = new Criteria__c(
            Name = 'IN Criteria',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Grade IN',
            Criteria__c = criteria.Id,
            Filter__c = 'Grade',
            Filter_Order__c = 1,
            Operator__c = 'IN',
            Filter_Value__c = 'A,B,C'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'B', 1, 'Term1', 'Term3');
        Test.stopTest();

    }

     @isTest
    static void testCompareStringAndInteger1() {
        // Using test-visible wrappers to test private logic if needed
        // We'll indirectly test via main evaluate method, as reflection isn't needed here

        // Change operator to 'IN' for Grade
        Criteria__c criteria = new Criteria__c(
            Name = 'IN Criteria',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Grade IN',
            Criteria__c = criteria.Id,
            Filter__c = 'Grade',
            Filter_Order__c = 1,
            Operator__c = '==',
            Filter_Value__c = 'A,B,C'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'B', 1, 'Term1', 'Term3');
        Test.stopTest();

    }

     /*@isTest
    static void testCompareStringAndInteger2() {
        // Using test-visible wrappers to test private logic if needed
        // We'll indirectly test via main evaluate method, as reflection isn't needed here

        // Change operator to 'IN' for Grade
        Criteria__c criteria = new Criteria__c(
            Name = 'IN Criteria',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Grade IN',
            Criteria__c = criteria.Id,
            Filter__c = 'Grade',
            Filter_Order__c = 1,
            Operator__c = 'contains',
            Filter_Value__c = 'A,B,C'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'B', 1, 'Term1', 'Term3');
        Test.stopTest();

    }*/

    
    @isTest
    static void testOddEvenFalsePath() {
        // Test Odd-Even with filter value = 'False' (should always return true)
        Criteria__c criteria = new Criteria__c(
            Name = 'OddEven False',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Odd Even False Filter',
            Criteria__c = criteria.Id,
            Filter__c = 'Odd-Even',
            Filter_Order__c = 1,
            Operator__c = '==',
            Filter_Value__c = 'False'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
       	ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'Z', 5, 'Term1', 'Term2');
        Test.stopTest();

    }

    @isTest
    static void testCompareIntegerFalseCase() {
        // Test where attempt is more than allowed
        Criteria__c criteria = new Criteria__c(
            Name = 'Max Attempt Fail',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Max Attempt',
            Criteria__c = criteria.Id,
            Filter__c = 'Max Attempts',
            Filter_Order__c = 3,
            Operator__c = '<',
            Filter_Value__c = '6'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'X', 3, 'Term1', 'Term2');
        Test.stopTest();

    }
    
    @isTest
    static void testCompareIntegerFalseCase1() {
        // Test where attempt is more than allowed
        Criteria__c criteria = new Criteria__c(
            Name = 'Max Attempt Fail',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Max Attempt',
            Criteria__c = criteria.Id,
            Filter__c = 'Max Attempts',
            Filter_Order__c = 3,
            Operator__c = '>',
            Filter_Value__c = '1'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'X', 3, 'Term1', 'Term2');
        Test.stopTest();

    }
    @isTest
    static void testCompareIntegerFalseCase2() {
        // Test where attempt is more than allowed
        Criteria__c criteria = new Criteria__c(
            Name = 'Max Attempt Fail',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Max Attempt',
            Criteria__c = criteria.Id,
            Filter__c = 'Max Attempts',
            Filter_Order__c = 1,
            Operator__c = '<=',
            Filter_Value__c = '3'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'X', 3, 'Term1', 'Term2');
        Test.stopTest();

    }
    @isTest
    static void testCompareIntegerFalseCase3() {
        // Test where attempt is more than allowed
        Criteria__c criteria = new Criteria__c(
            Name = 'Max Attempt Fail',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Max Attempt',
            Criteria__c = criteria.Id,
            Filter__c = 'Max Attempts',
            Filter_Order__c = 1,
            Operator__c = '>=',
            Filter_Value__c = '3'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'X', 3, 'Term1', 'Term2');
        Test.stopTest();

    }
        @isTest
    static void testCompareIntegerFalseCase4() {
        // Test where attempt is more than allowed
        Criteria__c criteria = new Criteria__c(
            Name = 'Max Attempt Fail',
            Formula__c = '1'
        );
        insert criteria;

        Criteria_Filter__c filter = new Criteria_Filter__c(
            Name = 'Max Attempt',
            Criteria__c = criteria.Id,
            Filter__c = 'Max Attempts',
            Filter_Order__c = 3,
            Operator__c = '==',
            Filter_Value__c = '3'
        );
        insert filter;

        criteria = [
            SELECT Id, Formula__c,
                (SELECT Id, Filter__c, Filter_Order__c, Operator__c, Filter_Value__c FROM Criteria_Filters__r)
            FROM Criteria__c
            WHERE Id = :criteria.Id
        ];

        Test.startTest();
        ExamCriteriaEvaluator.evaluateExamRecord(criteria, 'X', 3, 'Term1', 'Term2');
        Test.stopTest();

    }
}