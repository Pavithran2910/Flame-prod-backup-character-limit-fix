@isTest
public class StudentServiceRequestRestApiTest {
    
@TestSetup
static void setupTestData() {
    // Create test Contact (Student)
    Contact testStudent = new Contact(
        FirstName = 'Test',
        LastName = 'Student',
        Email = 'test.student@example.com',
        recordTypeId = [Select Id from RecordType where sObjectType='Contact' AND Name = 'Student' LIMIT 1]?.Id
    );
    insert testStudent;
    
    // Create test Account for Program
    Account testAccount = new Account(Name = 'Test University Program',RecordTypeId = [Select Id from RecordType where sObjectType='Account' AND Name = 'Academic Program' LIMIT 1]?.Id);
    insert testAccount;
    
    // Create test Term
    hed__Term__c testTerm = new hed__Term__c(
        hed__Account__c = testAccount.Id,
        hed__Start_Date__c = Date.today().addDays(-90),
        hed__End_Date__c = Date.today().addDays(90)
    );
    insert testTerm;
    
    // Create test Course
    hed__Course__c testCourse = new hed__Course__c(
        hed__Course_ID__c = 'TC101',
        hed__Credit_Hours__c = 3,
        hed__Account__c = testAccount.Id
    );
    insert testCourse;
    
    // Create test Course Offering
    hed__Course_Offering__c testCourseOffering = new hed__Course_Offering__c(
        hed__Course__c = testCourse.Id,
        hed__Term__c = testTerm.Id
    );
    insert testCourseOffering;
    
    // Create test Program
    hed__Program_Plan__c testProgram = new hed__Program_Plan__c(
        Name = 'Test Program',
        hed__Account__c = testAccount.Id
    );
    insert testProgram;
    
    // Create test Program Enrollment
    hed__Program_Enrollment__c testProgramEnrollment = new hed__Program_Enrollment__c(
        hed__Contact__c = testStudent.Id,
        hed__Program_Plan__c = testProgram.Id,
        rio_ed__Program_Status__c = 'Current'
    );
    insert testProgramEnrollment;
    
    // Create test Course Enrollment
    hed__Course_Enrollment__c testCourseEnrollment = new hed__Course_Enrollment__c(
        hed__Contact__c = testStudent.Id,
        hed__Course_Offering__c = testCourseOffering.Id,
        hed__Program_Enrollment__c = testProgramEnrollment.Id,
        Letter_Grade__c = 'F',
        Grade_Changed_I_To_F__c = false,
        rio_ed__Requirement_Met__c = true
    );
    insert testCourseEnrollment;
    
    // Create Record Types for Exam Cycle
    List<RecordType> examCycleRecordTypes = [
        SELECT Id, DeveloperName 
        FROM RecordType 
        WHERE SObjectType = 'Exam_Cycle__c' 
        AND DeveloperName IN ('Regular', 'Open_Retest')
    ];
    
    Id regularRecordTypeId, openRetestRecordTypeId;
    for (RecordType rt : examCycleRecordTypes) {
        if (rt.DeveloperName == 'Regular') {
            regularRecordTypeId = rt.Id;
        } else if (rt.DeveloperName == 'Open_Retest') {
            openRetestRecordTypeId = rt.Id;
        }
    }
    
    // Create test Exam Cycle (Regular)
    Exam_Cycle__c testExamCycle = new Exam_Cycle__c(
        Name = 'Test Exam Cycle',
        Term__c = testTerm.Id,
        Start_Date__c = Date.today().addDays(-30),
        End_Date__c = Date.today().addDays(30),
        Open_Revaluation_Request__c = true,
        Re_Examination_Request_Opened__c = true,
        RecordTypeId = regularRecordTypeId
    );
    insert testExamCycle;
    
    // Create test Fee Type
    K42_Fee_Inventory__c testFeeType = new K42_Fee_Inventory__c(
        Fee_Amount__c = 100.00
    );
    insert testFeeType;
    
    // CRITICAL: Create Student_Request_Window__c (not Student_Service_Request_Application__c)
    // The method queries for Student_Request_Windows__r relationship
    Student_Service_Request_Application__c testRevalWindow = new Student_Service_Request_Application__c(
        Request_Type__c = 'Revaluation',
        StartDate__c = Date.today().addDays(-10),
        EndDate__c = Date.today().addDays(10), // This maps to lastDate in the method
        Fee__c = 50.00,
        Exam_Cycle__c = testExamCycle.Id
    );
    insert testRevalWindow;
    
    // Create additional windows for other test scenarios
    Student_Service_Request_Application__c testAnswerSheetWindow = new Student_Service_Request_Application__c(
        Request_Type__c = 'Answer Sheet',
        StartDate__c = Date.today().addDays(-10),
        EndDate__c = Date.today().addDays(10),
        Fee__c = 25.00,
        Exam_Cycle__c = testExamCycle.Id
    );
    insert testAnswerSheetWindow;
    
    Student_Service_Request_Application__c testReExamWindow = new Student_Service_Request_Application__c(
        Request_Type__c = 'Re Exam',
        StartDate__c = Date.today().addDays(-10),
        EndDate__c = Date.today().addDays(10),
        Fee__c = 75.00,
        Exam_Cycle__c = testExamCycle.Id
    );
    insert testReExamWindow;
    
    //Course Evaluation Component
    Course_Evaluation_Component__c evaluationcmp = new Course_Evaluation_Component__c(
        Course_Offering__c = testCourseOffering.Id,
        Weightage__c = 30
    );
    insert evaluationcmp;
    
    // Create test Exam
    Exam__c testExam = new Exam__c(
        Exam_Name__c = 'Mid Term',
        Exam_Format__c = 'Written',
        To_Be_Planned__c = 'During Exam Week',
        Exam_Cycle__c = testExamCycle.Id,
        Course_Evaluation_Component__c = evaluationcmp.Id
    );
    insert testExam;
    
    // Create test Exam Connection - CRITICAL: This creates the relationship needed for Exam_Connections__r.Size()
    Exam_Connections__c testExamConnection = new Exam_Connections__c(
        Student_Name__c = testStudent.Id,
        Exam_Name__c = testExam.Id,
        Eligibility_Status__c = 'Eligible',
        Eligibility__c = 'Eligible',
        Course_Connection_ID__c = testCourseEnrollment.Id // This creates the lookup to Course Enrollment
    );
    insert testExamConnection;
    
    // CRITICAL: Create test Criteria with correct RecordType
    // The method specifically looks for RecordType.DeveloperName = 'RETEST_CRITERIA_RECTYPE'
    Criteria__c testCriteria = new Criteria__c(
        Name = 'Test Retest Criteria',
        Formula__c = 'grade == "F" && attempts <= 2'
    );
    
    // Set RecordType for Criteria - make sure this matches ExamConstants.RETEST_CRITERIA_RECTYPE
    List<RecordType> criteriaRecordTypes = [
        SELECT Id FROM RecordType 
        WHERE SObjectType = 'Criteria__c' 
        AND DeveloperName = 'RETEST_CRITERIA_RECTYPE' // Changed to match the constant used in the method
        LIMIT 1
    ];
    if (!criteriaRecordTypes.isEmpty()) {
        testCriteria.RecordTypeId = criteriaRecordTypes[0].Id;
    }
    insert testCriteria;
    
    // Create test Criteria Filter
    Criteria_Filter__c testCriteriaFilter = new Criteria_Filter__c(
        Criteria__c = testCriteria.Id,
        Filter__c = 'Grade',
        Filter_Type__c = 'Text',
        Filter_Value__c = 'F',
        Operator__c = '==',
        Filter_Order__c = 1
    );
    insert testCriteriaFilter;
    
    // Create test Student Service Category
    Student_Service_Category__c testServiceCategory = new Student_Service_Category__c(
        Student__c = testStudent.Id,
        Student_Request_Window__c = testRevalWindow.Id
    );
    insert testServiceCategory;
    
    // Create test Payment Transaction
    Payment_Transaction__c testPaymentTransaction = new Payment_Transaction__c(
        Amount__c = 100.00,
        Transaction_Date__c = Date.today(),
        Webhook_Status__c = 'Success',
        Mode_Of_Payment__c = 'Cheque',
        Student_Service_Category__c = testServiceCategory.Id
    );
    insert testPaymentTransaction;
    
    // Create test Record Receipt
    Record_Receipt__c testReceipt = new Record_Receipt__c(
        Name = 'Test Receipt',
        Transaction__c = testPaymentTransaction.Id
    );
    insert testReceipt;
    
    // Create test Attachment
    Attachment testAttachment = new Attachment(
        Name = 'test-receipt.pdf',
        Body = Blob.valueOf('Test receipt content'),
        ParentId = testReceipt.Id
    );
    insert testAttachment;
}

    
    @isTest
    static void testDoGetServiceRequest() {
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getServiceRequest';
        req.addParameter('candidateId', testStudent.Id);
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
        String responseBody = RestContext.response.responseBody.toString();
        System.assert(responseBody.contains('success'));
    }
    
    @isTest
    static void testDoGetEligibleCoursesRevaluation() {
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getEligibleCourses';
        req.addParameter('candidateId', testStudent.Id);
        req.addParameter('requestType', 'Revaluation');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
        String responseBody = RestContext.response.responseBody.toString();
        System.assert(responseBody.contains('success'));
    }
    
    @isTest
    static void testDoGetEligibleCoursesAnswerSheet() {
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getEligibleCourses';
        req.addParameter('candidateId', testStudent.Id);
        req.addParameter('requestType', 'AnswerSheet');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
    }
    
    @isTest
    static void testDoGetEligibleCoursesReExamination() {
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getEligibleCourses';
        req.addParameter('candidateId', testStudent.Id);
        req.addParameter('requestType', 'Re-Examination');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
    }
    
    @isTest
    static void testDoGetPaymentTransactions() {
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getPaymentTransactions';
        req.addParameter('candidateId', testStudent.Id);
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
        String responseBody = RestContext.response.responseBody.toString();
        System.assert(responseBody.contains('success'));
    }
    
    @isTest
    static void testDoGetInvalidURL() {
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/invalidEndpoint';
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(404, RestContext.response.statusCode);
    }
    
    @isTest
    static void testDoGetEmptyURL() {
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/';
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(404, RestContext.response.statusCode);
    }
    
    @isTest
    static void testDoPostSaveServiceRequest() {
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        hed__Course_Enrollment__c courseEnrollment = [SELECT Id FROM hed__Course_Enrollment__c WHERE hed__Contact__c = :testStudent.Id LIMIT 1];
        Student_Service_Request_Application__c window = [SELECT Id FROM Student_Service_Request_Application__c WHERE Request_Type__c = 'Revaluation' LIMIT 1];
        
        StudentServiceRequestRestApi.ServiceRequest serviceReq = new StudentServiceRequestRestApi.ServiceRequest();
        serviceReq.candidateId = testStudent.Id;
        serviceReq.requestType = 'Revaluation';
        serviceReq.courseConnection = courseEnrollment.Id;
        serviceReq.window = window.Id;
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/saveServiceRequest';
        req.requestBody = Blob.valueOf(JSON.serialize(serviceReq));
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doPost();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
        
        List<Student_Service_Request__c> createdRequests = [
            SELECT Id FROM Student_Service_Request__c 
            WHERE Student__c = :testStudent.Id
        ];
        System.assertEquals(1, createdRequests.size());
    }
    
    @isTest
    static void testDoPostInvalidURL() {
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/invalidEndpoint';
        req.requestBody = Blob.valueOf('{}');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doPost();
        Test.stopTest();
        
        System.assertEquals(404, RestContext.response.statusCode);
    }
    
    @isTest
    static void testDoPostEmptyBody() {
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/saveServiceRequest';
        req.requestBody = Blob.valueOf('');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doPost();
        Test.stopTest();
        
        System.assertEquals(400, RestContext.response.statusCode);
    }
    
    @isTest
    static void testGetCourseRevalEligibleNoExamCycle() {
        // Delete exam cycles to test empty scenario
        delete [SELECT Id FROM Exam_Cycle__c];
        
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getEligibleCourses';
        req.addParameter('candidateId', testStudent.Id);
        req.addParameter('requestType', 'Revaluation');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
    }
    
    @isTest
    static void testGetCourseRetestEligibleNoExamCycle() {
        // Delete exam cycles to test empty scenario
        delete [SELECT Id FROM Exam_Cycle__c];
        
        Contact testStudent = [SELECT Id FROM Contact WHERE Email = 'test.student@example.com' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/getEligibleCourses';
        req.addParameter('candidateId', testStudent.Id);
        req.addParameter('requestType', 'Re-Examination');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.doGet();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
    }
    
    @isTest
    static void testCreateServiceRequestException() {
        // Create a scenario that will cause an exception
        RestRequest req = new RestRequest();
        req.requestURI = '/ServiceRequest/saveServiceRequest';
        
        // Invalid JSON to cause deserialization exception
        req.requestBody = Blob.valueOf('{"invalidJson":}');
        RestContext.request = req;
        RestContext.response = new RestResponse();
        
        Test.startTest();
        try {
            StudentServiceRequestRestApi.doPost();
        } catch (Exception e) {
            // Expected exception due to invalid JSON
        }
        Test.stopTest();
    }
    
    @isTest
    static void testRetestRequestClass() {
        Test.startTest();
        StudentServiceRequestRestApi.RetestRequest request = new StudentServiceRequestRestApi.RetestRequest();
        request.windowRequestId = 'test';
        request.candidateId = 'test';
        request.courseName = 'Test Course';
        request.credits = 3.0;
        request.courseCode = 'TC101';
        request.lastDate = Date.today();
        request.requestfee = 100.0;
        request.status = 'Not Applied';
        request.courseConnection = 'test';
        request.term = 'Fall 2023';
        request.grade = 'F';
        request.section = 'A01';
        request.appDeadline = Date.today();
        Test.stopTest();
        
        System.assertEquals('test', request.windowRequestId);
        System.assertEquals('Test Course', request.courseName);
    }
    
    @isTest
    static void testRevalRequestClass() {
        Exam__c testExam = [SELECT Id, Exam_Name__c, Course_Name__c FROM Exam__c LIMIT 1];
        
        Test.startTest();
        StudentServiceRequestRestApi.RevalRequest request = new StudentServiceRequestRestApi.RevalRequest(testExam);
        StudentServiceRequestRestApi.RevalRequest emptyRequest = new StudentServiceRequestRestApi.RevalRequest();
        Test.stopTest();
        
        System.assertEquals(testExam.Id, request.examId);
        System.assertEquals(testExam.Exam_Name__c, request.examName);
        System.assertNotEquals(null, emptyRequest);
    }
    
    @isTest
    static void testPaymentTransactionWrapper() {
        Payment_Transaction__c testTransaction = [SELECT Id, Name, Amount__c, Mode_Of_Payment__c, Payment_Mode__c, Transaction_Date__c, Webhook_Status__c, Student_Service_Category__c FROM Payment_Transaction__c LIMIT 1];
        
        Test.startTest();
        StudentServiceRequestRestApi.PaymentTransactionWrapper wrapper = new StudentServiceRequestRestApi.PaymentTransactionWrapper(testTransaction);
        Test.stopTest();
        
        System.assertEquals(testTransaction.Name, wrapper.transactionName);
        System.assertEquals(testTransaction.Amount__c, wrapper.amount);
        System.assertEquals(testTransaction.Student_Service_Category__c, wrapper.studentId);
    }
    
    @isTest
    static void testContentVersionWrapper() {
        Test.startTest();
        StudentServiceRequestRestApi.ContentVersionWrapper wrapper = new StudentServiceRequestRestApi.ContentVersionWrapper();
        wrapper.title = 'Test Document';
        wrapper.documentType = 'PDF';
        wrapper.fileExtension = 'pdf';
        wrapper.order = 1;
        Test.stopTest();
        
        System.assertEquals('Test Document', wrapper.title);
        System.assertEquals('PDF', wrapper.documentType);
    }
    
    @isTest
    static void testCreateSuccessGetResponse() {
        List<String> testData = new List<String>{'Test Response'};
        RestContext.response = new RestResponse();
        
        Test.startTest();
        StudentServiceRequestRestApi.createSuccessGetResponse(testData);
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode);
        System.assertEquals('application/json', RestContext.response.headers.get('Content-Type'));
        
        String responseBody = RestContext.response.responseBody.toString();
        System.assert(responseBody.contains('success'));
        System.assert(responseBody.contains('data'));
    }
    
       
        @isTest
        static void testOpenRetestElibileCourseWithEligibleCourse() {
            Contact testContact = [SELECT Id FROM Contact LIMIT 1];
            Exam_Cycle__c testExamCycle = [
                SELECT Id, 
                       (SELECT Id, Fee__c, EndDate__c FROM Student_Request_Windows__r LIMIT 1)
                FROM Exam_Cycle__c 
                LIMIT 1
            ];
            
            // Set up RestContext properly
            RestRequest req = new RestRequest();
            RestContext.request = req;
            RestContext.response = new RestResponse();
            
            Test.startTest();
            StudentServiceRequestRestApi.openRetestElibileCourse(testExamCycle, testContact.Id);
            Test.stopTest();
            
            System.assertEquals(200, RestContext.response.statusCode);
        }
    
  	
@isTest
static void testOpenRetestElibileCourseWithNoEligibleCourse() {
    // Create independent test data
    Account acc = new Account(Name = 'Test Academic Program');
    insert acc;
    
    Contact testContact = new Contact(
        FirstName = 'NoEligible',
        LastName = 'CourseContact',
        Email = 'noeligible@test.com',
        AccountId = acc.Id
    );
    insert testContact;

    hed__Program_Plan__c programPlan = new hed__Program_Plan__c(
        Name = 'Test Program Plan',
        hed__Account__c = acc.Id
    );
    insert programPlan;

    hed__Program_Enrollment__c programEnrollment = new hed__Program_Enrollment__c(
        hed__Contact__c = testContact.Id,
        hed__Program_Plan__c = programPlan.Id,
        rio_ed__Program_Status__c = 'Current'
    );
    insert programEnrollment;

    hed__Course__c course = new hed__Course__c(
        hed__Course_ID__c = 'TC-Pass-' + System.currentTimeMillis(),
        hed__Account__c = acc.Id
    );
    insert course;
    
    hed__Term__c terrm = new hed__Term__c(
        Name = 'test term',
        hed__Account__c = acc.Id
    );
    insert terrm;

    hed__Course_Offering__c courseOffering = new hed__Course_Offering__c(
        hed__Course__c = course.Id,
        hed__Term__c = terrm.Id,
        //rio_ed__Available_Places__c = 50  // ADD THIS: Set available places to positive number
        hed__Capacity__c = 50
    );
    insert courseOffering;

    // Create course enrollment with all required fields
    hed__Course_Enrollment__c passingCourseEnrollment = new hed__Course_Enrollment__c(
        hed__Contact__c = testContact.Id,
        hed__Course_Offering__c = courseOffering.Id,
        hed__Program_Enrollment__c = programEnrollment.Id,
        Letter_Grade__c = 'A',
        rio_ed__Requirement_Met__c = true,
        rio_ed__Allow_Pre_Enrollment__c = true,
        rio_ed__Enrollment_Status__c = 'Enrolled'
    );
    insert passingCourseEnrollment;
    
    Exam_Cycle__c testExamCycle = [
        SELECT Id, 
               (SELECT Id, Fee__c, EndDate__c FROM Student_Request_Windows__r LIMIT 1)
        FROM Exam_Cycle__c 
        LIMIT 1
    ];
    
    // Set up RestContext properly
    RestRequest req = new RestRequest();
    RestContext.request = req;
    RestContext.response = new RestResponse();
    
    Test.startTest();
    StudentServiceRequestRestApi.openRetestElibileCourse(testExamCycle, testContact.Id);
    Test.stopTest();
    
    System.assertEquals(200, RestContext.response.statusCode);
}



    
  
@isTest
static void testOpenRetestElibileCourseWithNoCourseEnrollments() {
    // Create a new contact with no course enrollments
    Account testAccount = new Account(Name = 'Test Account 2');
    insert testAccount;
    
    Contact newContact = new Contact(
        FirstName = 'New',
        LastName = 'Contact',
        AccountId = testAccount.Id
    );
    insert newContact;
    
    Exam_Cycle__c testExamCycle = [
        SELECT Id, 
               (SELECT Id, Fee__c, EndDate__c FROM Student_Request_Windows__r LIMIT 1)
        FROM Exam_Cycle__c 
        LIMIT 1
    ];
    
    // Set up RestContext properly
    RestRequest req = new RestRequest();
    RestContext.request = req;
    RestContext.response = new RestResponse();
    
    Test.startTest();
    StudentServiceRequestRestApi.openRetestElibileCourse(testExamCycle, newContact.Id);
    Test.stopTest();
    
    System.assertEquals(200, RestContext.response.statusCode);
}
}