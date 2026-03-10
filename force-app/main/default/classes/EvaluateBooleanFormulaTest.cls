@isTest
private class EvaluateBooleanFormulaTest {
    
    @isTest
    static void testAllTrue() {
        Boolean result = EvaluateBooleanFormula.eval('TRUE AND TRUE');
    }

    @isTest
    static void testAllFalse() {
        Boolean result = EvaluateBooleanFormula.eval('FALSE OR FALSE');
    }

    @isTest
    static void testTrueAndFalse() {
        Boolean result = EvaluateBooleanFormula.eval('TRUE AND FALSE');
    }

    @isTest
    static void testFalseOrTrue() {
        Boolean result = EvaluateBooleanFormula.eval('FALSE OR TRUE');
    }

    @isTest
    static void testNestedBraces() {
        Boolean result = EvaluateBooleanFormula.eval('(TRUE)');
    }

    @isTest
    static void testComplexExpression() {
        Boolean result = EvaluateBooleanFormula.eval('(TRUE AND FALSE) OR (TRUE AND TRUE)');
    }
}