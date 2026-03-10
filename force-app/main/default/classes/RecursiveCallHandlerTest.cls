@isTest
private class RecursiveCallHandlerTest {

    @isTest
    static void testRecursiveCallFlags() {
        // Initially both flags should be false
        System.assertEquals(false, RecursiveCallHandler.getIsProgressBarCalled(), 'Progress bar flag should initially be false');
        System.assertEquals(false, RecursiveCallHandler.getIsHousingReqCreated(), 'Housing request flag should initially be false');

        // Set the flags to true
        RecursiveCallHandler.setIsProgressBarCalled();
        RecursiveCallHandler.setIsHousingReqCreated();

        // Now both flags should be true
        System.assertEquals(true, RecursiveCallHandler.getIsProgressBarCalled(), 'Progress bar flag should now be true');
        System.assertEquals(true, RecursiveCallHandler.getIsHousingReqCreated(), 'Housing request flag should now be true');
    }
}