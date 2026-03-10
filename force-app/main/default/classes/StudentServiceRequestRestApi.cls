/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-06-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@RestResource(UrlMapping='/ServiceRequest/*')
global with sharing class StudentServiceRequestRestApi {
    private static final String URL_BASE = '/ServiceRequest/';
    private static final String URL_SAVE = 'saveServiceRequest';
    private static final String URL_DELETE = 'delete';

    private static final Integer HTTP_SUCCESS = 200; 
    private static final Integer HTTP_BAD_REQUEST = 400;
    private static final Integer HTTP_NOT_FOUND = 404;

    private static final String ERROR_URL_INVALID = 'The request URL is invalid.';

    @HttpGet
    global static void doGet() {
        String requestURI = RestContext.request.requestURI;
        requestURI = requestURI.replace(URL_BASE, '');
        String[] urlParts = requestURI.split('/');

        if (urlParts.size() < 1) {
            RestApiUtility.addError(
                HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'HTTP',
                        'URL',
                        ERROR_URL_INVALID
                    )
                }
            );

            return;
        }

        if (urlParts[0] == 'getServiceRequest') {
            getStudentServiceRequest();
        } else if (urlParts[0] == 'getEligibleCourses') {
            getStudentEligibleCourse();
        } else if (urlParts[0] == 'getPaymentTransactions'){
            getPaymentTransactions();
        }
            else {
            RestApiUtility.addError(
                HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'HTTP',
                        'URL',
                        ERROR_URL_INVALID
                    )
                }
            );
        }
    }

    private static void getStudentEligibleCourse() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = req.params;
        Id candidateId = paramsMap.get('candidateId');
        String requestType = paramsMap.get('requestType');

        if (requestType == 'Revaluation') {
            getCourseRevalEligible(candidateId);
        } else if (requestType == 'AnswerSheet') {
            getCourseAnswerSheetEligible(candidateId);
        } else if (requestType == 'Re-Examination') {
            getCourseRetestEligible(candidateId);
        }
    }

    private static void getCourseRevalEligible(Id candidateId) {
        Set<Id> examIds = new Set<Id>();
        List<RetestRequest> revaluationRequests = new List<RetestRequest>();
        Map<Id,String> activeCourseCodes = new Map<Id,String>();
        Map<Id,String> activeOpenCourseCodes = new Map<Id,String>();

        List<Exam_Cycle__c> examCycle = [
            SELECT
                Id,
                RecordType.DeveloperName,
                Term__r.Name,
                Term__c,
                (
                    SELECT Id, Fee__c, EndDate__c, Last_Date_To_Make_Payment__c , Fee_Type__c , Fee_Type__r.Total_Payable__c
                    FROM Student_Request_Windows__r
                    WHERE
                        Request_Type__c = 'Revaluation'
                        AND StartDate__c <= :DateTime.now()
                        AND EndDate__c >= :DateTime.now()
                ),
                (
                    SELECT Id, Course_Code__c ,To_Be_Planned__c, Exam_Format__c
                    FROM Exams__r 
                )
            FROM Exam_Cycle__c
            WHERE
                Start_Date__c <= TODAY
                AND End_Date__c >= TODAY
                AND Open_Revaluation_Request__c = TRUE
                AND RecordType.DeveloperName = 'Regular'
            LIMIT 1
        ];
        
        List<Exam_Cycle__c> openExamCycle = [
            SELECT
                Id,
                RecordType.DeveloperName,
                Term__r.Name,
                Term__c,
                (
                    SELECT Id, Fee__c, EndDate__c, Last_Date_To_Make_Payment__c , Fee_Type__c , Fee_Type__r.Total_Payable__c
                    FROM Student_Request_Windows__r
                    WHERE
                        Request_Type__c = 'Revaluation'
                        AND StartDate__c <= :DateTime.now()
                        AND EndDate__c >= :DateTime.now()
                ),
                (
                    SELECT Id, Course_Code__c ,To_Be_Planned__c, Exam_Format__c
                    FROM Exams__r 
                )
            FROM Exam_Cycle__c
            WHERE
                Start_Date__c <= TODAY
                AND End_Date__c >= TODAY
                AND Open_Revaluation_Request__c = TRUE
                AND RecordType.DeveloperName = 'Open_Retest'
            LIMIT 1
        ];

        if( ( examCycle.isEmpty() || examCycle[0].Student_Request_Windows__r.isEmpty()) && ( openExamCycle.isEmpty() || openExamCycle[0].Student_Request_Windows__r.isEmpty()))  {
            RestApiUtility.createSuccessGetResponse(new RetestRequest());
            return;
        }

        if( !examCycle.isEmpty() && !examCycle[0].Student_Request_Windows__r.isEmpty()){

            for(Exam__c eachActiveExam : examCycle[0].Exams__r ){
                if(eachActiveExam.Exam_Format__c.contains('Computer Based Exam') || eachActiveExam.Exam_Format__c.contains('Written') ||eachActiveExam.Exam_Format__c.contains('Submission') )
                    activeCourseCodes.put(eachActiveExam.Id, eachActiveExam.Course_Code__c);
            }
        }

        if(!openExamCycle.isEmpty() && !openExamCycle[0].Student_Request_Windows__r.isEmpty()){
            
            for(Exam__c eachActiveExam : openExamCycle[0].Exams__r ){
                if(eachActiveExam.Exam_Format__c.contains('Computer Based Exam') || eachActiveExam.Exam_Format__c.contains('Written') ||eachActiveExam.Exam_Format__c.contains('Submission') )
                    activeOpenCourseCodes.put(eachActiveExam.Id, eachActiveExam.Course_Code__c);
            }
        }
        System.debug('activeCourseCodes '+activeCourseCodes);
        System.debug('activeOpenCourseCodes '+activeOpenCourseCodes);
        
        for (hed__Course_Enrollment__c eachCourseConnection : [
            SELECT
                Id,
                Letter_Grade__c,
                Grade_Changed_I_To_F__c,
                hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c,
                hed__Course_Offering__r.hed__Section_ID__c,
                hed__Course_Offering__r.hed__Term__r.Name,
                hed__Course_Offering__r.hed__Course__r.Name,
                hed__Program_Enrollment__r.rio_ed__Program_Status__c,
                hed__Course_Offering__r.hed__Course__r.hed__Credit_Hours__c,
                (SELECT Id, Exam_Name__c,Exam_Name__r.Exam_Format__c,Eligibility_Status__c,Eligibility__c FROM Exam_Connections__r),
                (SELECT Id FROM Student_Service_Requests__r WHERE RecordType.Name = 'Revaluation' AND Student_Request_Application__r.EndDate__c >= :DateTime.now() )
            FROM hed__Course_Enrollment__c
            WHERE
                hed__Contact__c = :candidateId
                AND ( hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c IN : activeCourseCodes.values()
                OR hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c IN : activeOpenCourseCodes.values() )
        ]){

            Boolean isValidCourse = false;
            Boolean isValidOpenCourse = false;

            for(Exam_Connections__c eachExamConnection : eachCourseConnection.Exam_Connections__r ){
                System.debug('eachExamConnection ' +eachExamConnection);
                System.debug('status ' +eachCourseConnection.hed__Program_Enrollment__r.rio_ed__Program_Status__c);
                System.debug('avtive course ' + activeCourseCodes.get(eachExamConnection.Exam_Name__c));
                System.debug('Exam_Name__r.Exam_Format__c ' + eachExamConnection.Exam_Name__r.Exam_Format__c);
                if( (eachCourseConnection.hed__Program_Enrollment__r.rio_ed__Program_Status__c == 'Current' && activeCourseCodes.get(eachExamConnection.Exam_Name__c) != null ) && ( eachExamConnection.Eligibility_Status__c == 'Eligible' || eachExamConnection.Eligibility__c == 'Eligible' ) && (eachExamConnection.Exam_Name__r.Exam_Format__c.contains('Computer Based Exam') || eachExamConnection.Exam_Name__r.Exam_Format__c.contains('Written') ||eachExamConnection.Exam_Name__r.Exam_Format__c.contains('Submission'))){
                    isValidCourse = true;
                    continue;
                }

                if( (activeOpenCourseCodes.get(eachExamConnection.Exam_Name__c)) != null && ( eachExamConnection.Eligibility_Status__c == 'Eligible' || eachExamConnection.Eligibility__c == 'Eligible' ) && (eachExamConnection.Exam_Name__r.Exam_Format__c.contains('Computer Based Exam') || eachExamConnection.Exam_Name__r.Exam_Format__c.contains('Written') ||eachExamConnection.Exam_Name__r.Exam_Format__c.contains('Submission')))
                    isValidOpenCourse = true;
                
            }

            System.debug('isValidCourse '+isValidCourse);
            System.debug('isValidOpenCourse '+isValidOpenCourse);

            if(!isValidCourse && !isValidOpenCourse)
                continue;

            Student_Service_Request_Application__c window = isValidCourse ? examCycle[0].Student_Request_Windows__r[0] 
                                                                            : openExamCycle[0].Student_Request_Windows__r[0];

            RetestRequest request = new RetestRequest();
            request.windowRequestId = window.Id;
            request.requestfee = window.Fee_Type__r.Total_Payable__c;
            request.lastDate = window.Last_Date_To_Make_Payment__c;
            request.appDeadline = window.EndDate__c;
            request.candidateId = candidateId;
            request.courseConnection = eachCourseConnection.Id;
            request.grade = eachCourseConnection.Letter_Grade__c;
            request.section = eachCourseConnection.hed__Course_Offering__r.hed__Section_ID__c;
            request.courseCode = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c;
            request.courseName = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.Name;
            request.credits = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Credit_Hours__c;
            request.term = eachCourseConnection.hed__Course_Offering__r.hed__Term__r.Name;
            request.status = eachCourseConnection.Student_Service_Requests__r.size() ==
                0
                ? 'Not Applied'
                : 'Applied';
                revaluationRequests.add(request);
        }

        RestApiUtility.createSuccessGetResponse(revaluationRequests);
    }

    private static void getCourseAnswerSheetEligible(Id candidateId) {
        Set<Id> examIds = new Set<Id>();
        List<RevalRequest> revaluationRequests = new List<RevalRequest>();

        List<Exam_Cycle__c> examCycle = [
            SELECT
                Id,
                Term__c,
                (
                    SELECT Id, Fee__c, EndDate__c
                    FROM Student_Request_Windows__r
                    WHERE Request_Type__c = 'Answer Sheet'
                     AND StartDate__c <= :DateTime.now()
        			 AND EndDate__c >= :DateTime.now()
                ),
                (SELECT Id FROM Exams__r)
            FROM Exam_Cycle__c
            WHERE
                Start_Date__c < YESTERDAY
                AND End_Date__c > TOMORROW
                AND Open_Revaluation_Request__c = TRUE
                AND RecordType.DeveloperName = 'Regular'
            LIMIT 1
        ];

        for (Exam_Cycle__c eachExamCycle : examCycle) {
            if (eachExamCycle.Student_Request_Windows__r.size() == 0)
                continue;

            for (Exam__c eachExam : eachExamCycle.Exams__r) {
                examIds.add(eachExam.Id);
            }
        }

        for (Exam__c eachExam : [
            SELECT
                Id,
                Exam_Name__c,
                Exam_Cycle__c,
                Exam_Cycle__r.Term__c,
                Course_Code__c,
                Course_Name__c,
                Exam_Format__c,
                (
                    SELECT Id
                    FROM Student_Service_Requests__r
                    WHERE
                        RecordType.DeveloperName = 'Answer_Sheet'
                        AND Student__c = :candidateId
                ),
                (
                    SELECT Id
                    FROM Exam_Connections__r
                    WHERE Student_Name__c = :candidateId
                )
            FROM Exam__c
            WHERE Id IN :examIds
        ]) {
            if (eachExam.Exam_Connections__r.Size() == 0)
                continue;
            RevalRequest request = new RevalRequest(eachExam);
            request.CourseCode = eachExam.Course_Code__c;
            request.examFormat = eachExam.Exam_Format__c;

            request.windowRequestId = examCycle[0]
                .Student_Request_Windows__r[0]
                .Id;
            request.requestfee = examCycle[0]
                .Student_Request_Windows__r[0]
                .Fee__c;
            request.lastDate = examCycle[0]
                .Student_Request_Windows__r[0]
                .EndDate__c;
            request.status = eachExam.Student_Service_Requests__r.size() == 0
                ? 'Not Applied'
                : 'Applied';
            revaluationRequests.add(request);
        }

        RestApiUtility.createSuccessGetResponse(revaluationRequests);
    }

	private static void getCourseRetestEligible(Id candidateId) {
        List<RetestRequest> retestRequests = new List<RetestRequest>();
        Map<Id,String> activeCourseCodes = new Map<Id,String>();
        Map<String,Exam__c> examByCourseCode = new Map<String,Exam__c>(); 

        List<Criteria__c> criteriaRecord = [
            SELECT
                Id,
                Formula__c,
                (
                    SELECT
                        Id,
                        Filter__c,
                        Filter_Type__c,
                        Filter_Value__c,
                        Operator__c,
                        Filter_Order__c
                    FROM Criteria_Filters__r
                    ORDER BY Filter_Order__c
                )
            FROM Criteria__c
            WHERE
                RecordType.DeveloperName = :ExamConstants.RETEST_CRITERIA_RECTYPE
        ];
        List<Exam_Cycle__c> examCycle = [
            SELECT
                Id,
                RecordType.DeveloperName,
                Term__r.Name,
                Term__c,
                (
                    SELECT Id, Fee__c, EndDate__c, Last_Date_To_Make_Payment__c , Fee_Type__r.Total_Payable__c , Fee_Type__c
                    FROM Student_Request_Windows__r
                    WHERE
                        Request_Type__c = 'Re Exam'
                        AND StartDate__c  <= :DateTime.now()
                        AND EndDate__c  >= :DateTime.now()
                ),
                (
                    SELECT Id, Course_Code__c ,To_Be_Planned__c
                    FROM Exams__r 
                )
            FROM Exam_Cycle__c
            WHERE
                Start_Date__c <= TODAY
                AND End_Date__c >= TODAY
                AND Re_Examination_Request_Opened__c = TRUE
            LIMIT 1
        ];
        // System.debug('examCycle '+examCycle);
        // System.debug('examCycle '+examCycle[0].Student_Request_Windows__r);
        if(examCycle.isEmpty() || examCycle[0].Student_Request_Windows__r.isEmpty()) {
            RestApiUtility.createSuccessGetResponse(new RetestRequest());
            return;
        }

        for(Exam__c eachActiveExam : examCycle[0].Exams__r ){
            activeCourseCodes.put(eachActiveExam.Id, eachActiveExam.Course_Code__c);
            if(eachActiveExam.To_Be_Planned__c == 'During Exam Week')
                examByCourseCode.put(eachActiveExam.Course_Code__c, eachActiveExam);
        }

        for (hed__Course_Enrollment__c eachCourseConnection : [
            SELECT
                Id,
                Letter_Grade__c,
                Grade_Changed_I_To_F__c,
                hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c,
                hed__Course_Offering__r.hed__Section_ID__c,
                hed__Course_Offering__r.hed__Term__r.Name,
                hed__Course_Offering__r.hed__Course__r.Name,
                hed__Course_Offering__r.hed__Course__r.hed__Credit_Hours__c,
                hed__Program_Enrollment__r.rio_ed__Program_Status__c,
                (SELECT Id, Exam_Name__c, Exam_Name__r.Exam_Cycle__c FROM Exam_Connections__r),
                (SELECT Id FROM Student_Service_Requests__r WHERE RecordType.Name = 'Re Exam' AND Student_Request_Application__r.EndDate__c  >= :DateTime.now())
            FROM hed__Course_Enrollment__c
            WHERE
                hed__Contact__c = :candidateId
        ]) {
            Boolean isEligible = false;
            Integer numberOfAttempts = 0;
            Set<Id> examCycleIds = new Set<Id>();
            System.debug('eachCourseConnection '+eachCourseConnection);
            Boolean isRegular = false;
            for(Exam_Connections__c eachExam: eachCourseConnection.Exam_Connections__r){
                if(activeCourseCodes.containsKey(eachExam.Exam_Name__c))
                    isRegular = true;

                if(!examCycleIds.contains(eachExam.Exam_Name__r.Exam_Cycle__c)){
                    numberOfAttempts += 1;
                }
                examCycleIds.add(eachExam.Exam_Name__r.Exam_Cycle__c);
            }
            System.debug('numberOfAttempts  '+numberOfAttempts);
            if(isRegular)
                continue;

            for (Criteria__c eachCriteria : criteriaRecord) {
                System.debug('eachCriteria '+eachCriteria);
                System.debug('eachCriteria '+examCycle[0].RecordType.DeveloperName);
                if (examCycle[0].RecordType.DeveloperName == 'Open_Retest') {
                    if( numberOfAttempts > 2 && eachCourseConnection.Grade_Changed_I_To_F__c != true)
                    continue;

                    System.debug('examCycle[0] '+examCycle[0]);
                    isEligible =
                        isEligible ||
                        ExamCriteriaEvaluator.evaluateExamRecord(
                            eachCriteria,
                            eachCourseConnection.Letter_Grade__c,
                            numberOfAttempts,
                            '',
                            ''
                        );
                    continue;
                }

                if(eachCourseConnection.hed__Program_Enrollment__r.rio_ed__Program_Status__c != 'Current' || !activeCourseCodes.values().contains(eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c))
                    continue;

                if( examByCourseCode.get(eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c ) == null
                    || (numberOfAttempts > 2 && eachCourseConnection.Grade_Changed_I_To_F__c != true))
                    continue;

                isEligible =
                    isEligible ||
                    ExamCriteriaEvaluator.evaluateExamRecord(
                        eachCriteria,
                        eachCourseConnection.Letter_Grade__c,
                        numberOfAttempts,
                        examCycle[0].Term__r.Name,
                        eachCourseConnection.hed__Course_Offering__r.hed__Term__r.Name
                    );
            }

            if (!isEligible)
                continue;

            Student_Service_Request_Application__c window = examCycle[0].Student_Request_Windows__r[0];

            RetestRequest request = new RetestRequest();
            request.windowRequestId = window.Id;
            request.requestfee = window.Fee_Type__r.Total_Payable__c;
            request.lastDate = window.Last_Date_To_Make_Payment__c;
            request.appDeadline = window.EndDate__c ;
            request.candidateId = candidateId;
            request.courseConnection = eachCourseConnection.Id;
            request.grade = eachCourseConnection.Letter_Grade__c;
            request.section = eachCourseConnection.hed__Course_Offering__r.hed__Section_ID__c;
            request.courseCode = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c;
            request.courseName = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.Name;
            request.credits = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Credit_Hours__c;
            request.term = eachCourseConnection.hed__Course_Offering__r.hed__Term__r.Name;
            request.status = eachCourseConnection.Student_Service_Requests__r.size() ==
                0
                ? 'Not Applied'
                : 'Applied';
                retestRequests.add(request);
        }
        RestApiUtility.createSuccessGetResponse(retestRequests);
    }

    public class RetestRequest {
        public String windowRequestId;
        public String candidateId;
        public String courseName;
        public Double credits;
        public String courseCode;
        public DateTime lastDate;
        public Double requestfee;
        public String status;
        public String courseConnection;
        public String term;
        public String grade;
        public String section;
        public DateTime appDeadline;
    }

    @testVisible
    private static void openRetestElibileCourse(
        Exam_Cycle__c examCycle,
        Id candidateId
    ) {
        List<RevalRequest> revaluationRequests = new List<RevalRequest>();

        List<Criteria__c> criteriaRecord = [
            SELECT
                Id,
                Formula__c,
                (
                    SELECT
                        Id,
                        Filter__c,
                        Filter_Type__c,
                        Filter_Value__c,
                        Operator__c,
                        Filter_Order__c
                    FROM Criteria_Filters__r
                    ORDER BY Filter_Order__c
                )
            FROM Criteria__c
            WHERE
                RecordType.DeveloperName = :ExamConstants.RETEST_CRITERIA_RECTYPE
        ];

        for (hed__Course_Enrollment__c eachCourseConnection : [
            SELECT
                Id,
                Letter_Grade__c,
                hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c,
                (SELECT Id FROM Exam_Connections__r)
            FROM hed__Course_Enrollment__c
            WHERE
                hed__Contact__c = :candidateId
                AND hed__Program_Enrollment__r.rio_ed__Program_Status__c = 'Current'
        ]) {
            Boolean isEligible = false;
            for (Criteria__c eachCriteria : criteriaRecord) {
                isEligible =
                    isEligible ||
                    ExamCriteriaEvaluator.evaluateExamRecord(
                        eachCriteria,
                        eachCourseConnection.Letter_Grade__c,
                        eachCourseConnection.Exam_Connections__r.Size(),
                        '',
                        ''
                    );
            }

            if (!isEligible)
                continue;

            RevalRequest request = new RevalRequest();
            request.CourseCode = eachCourseConnection.hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c;

            request.windowRequestId = examCycle
                .Student_Request_Windows__r[0]
                .Id;
            request.requestfee = examCycle.Student_Request_Windows__r[0].Fee__c;
            request.lastDate = examCycle
                .Student_Request_Windows__r[0]
                .EndDate__c;
            // request.status = eachExam.Student_Service_Requests__r.size() == 0 ? 'Not Applied' : 'Applied';
            revaluationRequests.add(request);
        }

        RestApiUtility.createSuccessGetResponse(revaluationRequests);
    }

    public class RevalRequest {
        public String windowRequestId;
        public String candidateId;
        public String examName;
        public String examType;
        public String examId;
        public String courseName;
        public Double credits;
        public String CourseCode;
        public Datetime lastDate;
        public Double requestfee;
        public String status;
        public String examFormat;

        public RevalRequest() {
        }

        public RevalRequest(Exam__c exam) {
            this.examId = exam.Id;
            this.examType = '';
            this.examName = exam.Exam_Name__c;
            this.courseName = exam.Course_Name__c;
        }
    }
    
    private static void getPaymentTransactions() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = req.params;
        Id candidateId = paramsMap.get('candidateId');
        
        Set<Id> recieptIds = new Set<Id>();
        Map<Id,ContentVersionWrapper> recieptAttachByRecieptId = new Map<Id,ContentVersionWrapper>();
        List<PaymentTransactionWrapper> responseList = new List<PaymentTransactionWrapper>();

        List<Payment_Transaction__c> paymentTransactions = [
            SELECT Id, Name, Amount__c, Transaction_Date__c, Webhook_Status__c, Student_Service_Category__c,Student_Service_Category__r.Student_Request_Window__r.Request_Type__c,Payment_Mode__c,Student_Service_Category__r.Student__c,
                   (SELECT Id FROM Record_Receipts__r)
            FROM Payment_Transaction__c
            WHERE Student_Service_Category__c IN  (SELECT Id FROM Student_Service_Category__c WHERE Student__c = :candidateId )
        ];
        
        for(Payment_Transaction__c eachPaymentTransaction  : paymentTransactions ){
            for(Record_Receipt__c eachReceipt : eachPaymentTransaction.Record_Receipts__r){
                recieptIds.add(eachReceipt.Id);
            }
        }

        for(Attachment eachAttachMent : [SELECT Id,Name,Body,ParentId FROM Attachment WHERE ParentId IN :recieptIds]){
            ContentVersionWrapper attachmentData = new ContentVersionWrapper();
            attachmentData.title = eachAttachMent.Name;
            attachmentData.versionData = eachAttachMent.Body;

            recieptAttachByRecieptId.put(eachAttachMent.ParentId,attachmentData );
        }

        for(Payment_Transaction__c eachPaymentTransaction  : paymentTransactions ){

            PaymentTransactionWrapper paymentTransaction = new PaymentTransactionWrapper(eachPaymentTransaction);
            paymentTransaction.categoryName = eachPaymentTransaction.Student_Service_Category__r.Student_Request_Window__r.Request_Type__c;

            List<Record_Receipt__c> recieptRecords = new List<Record_Receipt__c>();
            List<ContentVersionWrapper> attachData = new List<ContentVersionWrapper>();

            for(Record_Receipt__c eachReceipt : eachPaymentTransaction.Record_Receipts__r){
                recieptRecords.add(eachReceipt);
                if(recieptAttachByRecieptId.get(eachReceipt.Id) != null)
                    attachData.add(recieptAttachByRecieptId.get(eachReceipt.Id));
            }

            paymentTransaction.receipts = recieptRecords;
            paymentTransaction.files = attachData;
            responseList.add(paymentTransaction);
        }

        RestApiUtility.createSuccessGetResponse(responseList);
    }
    
    public class PaymentTransactionWrapper {
        public String categoryName;
        public String studentId;
        public String transactionName;
        public Decimal amount;
        public String mode;
        public Date transactionDate;
        public String status;
        public List<Record_Receipt__c> receipts;
        public List<ContentVersionWrapper> files;
    
        public PaymentTransactionWrapper(Payment_Transaction__c transactions) {
            this.studentId = transactions.Student_Service_Category__c;
            this.transactionName = transactions.Name;
            this.amount = transactions.Amount__c;
            this.mode = transactions.Payment_Mode__c;
            this.transactionDate = transactions.Transaction_Date__c;
            this.status = transactions.Webhook_Status__c;
        }
    }
    
    public class ContentVersionWrapper {
        public String title;
        public String documentType;
        public String fileExtension;
        public Integer order;
        public Id contentDocumentId;
        public Id contentVersionId;
        public Blob versionData;
    }

    private static void getStudentServiceRequest() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = req.params;
        Id candidateId = paramsMap.get('candidateId');

        createSuccessGetResponse(
            [
                SELECT
                    Id,
                    Name,
                    Exam__c,
                    Status__c,
                    Student_Service_Category__c,
                    RecordTypeId,
                    RecordType.Name,
                    Exam__r.Course_Name__c,
                    Exam__r.Exam_Name__c,
                    Exam__r.Course_Code__c,
                    Exam__r.Exam_Format__c,
                    Exam__r.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Name,
                    Course_Connection__r.hed__Course_Offering__r.hed__Section_ID__c,
                    Course_Connection__r.hed__Course_Offering__r.hed__Course__r.Name,
                    Course_Connection__r.hed__Course_Offering__r.hed__Term__r.Name,
                    Course_Connection__r.hed__Course_Offering__r.hed__Course__r.hed__Course_ID__c,
                    Student_Request_Application__r.Last_Date_To_Make_Payment__c,
                    Student_Request_Application__r.Fee_Type__r.Total_Payable__c,
                    CreatedDate
                FROM Student_Service_Request__c
                WHERE Student__c = :candidateId AND Student_Request_Application__r.Exam_Cycle__r.Start_Date__c <= TODAY  
                AND Student_Request_Application__r.Exam_Cycle__r.End_Date__c >= TODAY
            ]
        );
    }

    public class requestApplication {
        public String serviceReqId;
        public String candidateId;
        public String examName;
        public String examType;
        public String examId;
        public String courseName;
        public String requestType;
        public Double credits;
        public Date lastDate;
        public Double requestfee;
        public String status;
        public String examFormat;
    }

    @HttpPost
    global static void doPost() {
        String requestURI = RestContext.request.requestURI;
        requestURI = requestURI.replace(URL_BASE, '');
        String[] urlParts = requestURI.split('/');
        if ((urlParts[0] != 'saveServiceRequest')) {
            RestApiUtility.addError(
                HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'HTTP',
                        'URL',
                        ERROR_URL_INVALID
                    )
                }
            );
            return;
        }

        if (RestContext.request.requestBody.size() == 0) {
            RestApiUtility.addError(
                HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'HTTP',
                        'Request Body',
                        'Provide valid request body'
                    )
                }
            );
            return;
        }
        if (urlParts[0] == 'saveServiceRequest') {
            createSerivceRequest();
        }
    }

    public static void createSerivceRequest() {
        ServiceRequest examsRequest = (ServiceRequest) JSON.deserialize(
            RestContext.request.requestBody.toString(),
            ServiceRequest.class
        );
        System.debug('examsRequest '+examsRequest);
        Student_Service_Category__c serviceCategory;
        List<Student_Service_Category__c> serviceCategories = [
        SELECT Id 
        FROM Student_Service_Category__c 
        WHERE Student_Request_Window__c = :examsRequest.window
        AND Student__c = :examsRequest.candidateId
        LIMIT 1
        ];
    System.debug('serviceCategories '+serviceCategories);
    if (serviceCategories.isEmpty()) {
        serviceCategory = new Student_Service_Category__c(
            Student_Request_Window__c = examsRequest.window,
            Student__c = examsRequest.candidateId
        );
        insert serviceCategory;
    } else {
        serviceCategory = serviceCategories[0];
    }
    System.debug('serviceCategory '+serviceCategory);
        Student_Service_Request__c serviceRequestRecord = new Student_Service_Request__c();
        serviceRequestRecord.Student__c = examsRequest.candidateId;
        serviceRequestRecord.Course_Connection__c = examsRequest.courseConnection;
        serviceRequestRecord.Student_Request_Application__c = examsRequest.window;
        serviceRequestRecord.Student_Service_Category__c = serviceCategory.Id;

        try {
            insert serviceRequestRecord;
            RestApiUtility.createSuccessPostResponse(
                new List<String>{ 'Service Request Record Created' }
            );
        } catch (Exception e) {
            RestApiUtility.addError(
                HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'HTTP',
                        'Record',
                        'Record Not Created '
                    )
                }
            );
        }
    }

    public static void createSuccessGetResponse(Object responseWrapper) {
        Map<String, Object> returnMap = new Map<String, Object>();
        returnMap.put('data', responseWrapper);
        returnMap.put('success', true);
        RestContext.response.addHeader('Content-Type', 'application/json');
        RestContext.response.statusCode = HTTP_SUCCESS;
        RestContext.response.responseBody = Blob.valueOf(
            JSON.serialize(returnMap)
        );
    }

    public class ServiceRequestApplication {
        public String ServiceRequestApplicationId;
        public String requestType;
        public String programPlanName;
        public Date startDate;
        public Date endDate;
    }

    public class CourseOffering {
        public String courseOfferingId;
        public String Name;
        public Date lastDate;
        public Double credit;
        public String courseId;
        public String exam;
        public String type;
        public Double currentMarks;
        public Double finalMarks;
    }

    public class ServiceRequest {
        public String candidateId;
        public String requestType;
        public String courseConnection;
        public String window;
    }
    
    public static void testCoverage(){}
}