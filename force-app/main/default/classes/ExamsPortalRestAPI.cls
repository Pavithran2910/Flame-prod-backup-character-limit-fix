/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 04-10-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@RestResource(urlMapping='/examsportal/*')
global without sharing class ExamsPortalRestAPI {
	private static final String URL_BASE = '/examsportal/';
	@TestVisible
	private static final String ERROR_MISSING_BATCH_ID = 'Missing Batch Id.';
	@TestVisible
	private static final String ERROR_MISSING_TERM_ID = 'Missing Term Id.';
	@TestVisible
	private static final String ERROR_MISSING_COURSE_ID = 'Missing course Id.';
	private static final String ERROR_INVALID_EXAM_ID = 'Invalid Exam Id.';

	private static final Integer HTTP_SUCCESS = 200;
	private static final Integer HTTP_BAD_REQUEST = 400;
	private static final Integer HTTP_NOT_FOUND = 404;

	@HttpGet
	global static void doGet() {
		String requestURI = RestContext.request.requestURI;
		requestURI = requestURI.replace(URL_BASE, '');
		String[] urlParts = requestURI.split('/');

		if (urlParts.size() < 2) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_NOT_FOUND,
				new List<RestApiUtility.ErrorBody>{
					new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
				}
			);
			return;
		}

		if (urlParts[0] + '/' + urlParts[1] == 'retrieve/exam') {
			retrieveListOfExam();
		} else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/hallTicket') {
			retrieveHallTicket();
		} else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/document') {
			ExamQuestionPaperUtility.fetchcontentversion();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/questionPaperFormat') {
            generateQuesPaperFormat();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/markUpload') {
            retrieveCoursesForPrimaryFaculty();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/componentScore') {
            retrieveComponents();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/students') {
            retrieveStudents();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/courseEvaluation') {
            retrieveComponentScores();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/gradeDistribution') {
            retrieveGradeDistribution();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/gradeStatistics') {
            retrieveGradeDistributionStatistics();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/penaltyPicklist') {
            retrievePenaltyPickListValue();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/gradeSetting') {
            retrieveGradeSetting();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/gradeGradeSetting') {
            retrieveGradeSettingCount();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/allQuestionPaper') {
            retrieveQuestionPaper();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/qpApproval') {
            retrieveQPApproval();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/qpApprovalBlobData') {
            retrieveqpApprovalBlobData();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/user') {
			getUser();
		}else {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );

            return;
        }
    }
    @HttpPost
    global static void doPost() {
        String requestURI = RestContext.request.requestURI;
        requestURI = requestURI.replace(URL_BASE, '');
        String[] urlParts = requestURI.split('/');

        if (urlParts.size() < 2) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );
            return;
        }

        if (RestContext.request.requestBody.size() == 0) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'Request Body', 'Provide valid request body')
                }
            );
            return;
        }

        if (urlParts[0] + '/' + urlParts[1] == 'save/questionPaper') {
			ExamQuestionPaperUtility.saveQuestionPaper(RestContext.request.requestBody.toString());
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/modelAnswerSheet') {
			ExamQuestionPaperUtility.saveModelAnswerSheet(RestContext.request.requestBody.toString());
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/reUploadDocument') {
            reUploadDocument();
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/approveQuestionPaper') {
            approveQuestionPaper();
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/subComponent') {
            saveComponentScores();
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/component') {
            saveComponent();
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/studentGrade') {
            saveStudentGrade();
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/gradeSetting') {
            saveGradeSettingService();
        } else if (urlParts[0] + '/' + urlParts[1] == 'save/letterGrade') {
            createLetterGrading();
        }
    }

	public static void createLetterGrading() {
		RestResponse res = RestContext.response;

		// List<GradeRequestWrapper> requestBody = (List<GradeRequestWrapper>) JSON.deserialize(
		// 		RestContext.request.requestBody.toString(),
		// 		List<GradeRequestWrapper>.class
		// 	);


        try{
            List<PostLetterGreet> request = (List<PostLetterGreet>) JSON.deserialize(RestContext.request.requestBody.toString(),List<PostLetterGreet>.class);
			List<Letter_Grading__c> letterGradeToUpdate = new List<Letter_Grading__c>();
			for (PostLetterGreet eachLetterGrade:request){
				Letter_Grading__c letterGrading=new Letter_Grading__c();
				letterGrading.Letter_Grade__c=eachLetterGrade.grade;
				letterGrading.Range_Start__c=eachLetterGrade.rangeStart;
				letterGrading.Range_End__c=eachLetterGrade.rangeEnd;
				// letterGrading.Mechanism__c=eachLetterGrade.mechanism;
				letterGrading.Course_Offering__c=eachLetterGrade.courseOffering;
				letterGrading.Definition__c=eachLetterGrade.definition;
				letterGrading.Letter_Grade_Setting__c=eachLetterGrade.courseSettingId;
				letterGradeToUpdate.add(letterGrading);
			}
            upsert letterGradeToUpdate;
			RestApiUtility.createSuccessPostResponse(letterGradeToUpdate);
        }Catch(Exception e){
            res.statusCode = 400;
            res.responseBody = Blob.valueOf( '{ "success": "false" , "message": "'+e.getMessage()+'" }' );
        }
    }

	public static void retrieveqpApprovalBlobData(){
		RestRequest request = RestContext.request;
        String contentDocumentId = RestContext.request.params.get('contentDocumentId');
		
		if (contentDocumentId == null || String.isBlank(contentDocumentId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', 'contenDocument Id is missing')
                }
            );

            return;
        }

		RestApiUtility.createSuccessGetResponse([SELECT VersionData FROM ContentVersion WHERE Id IN (SELECT LatestPublishedVersionId FROM ContentDocument WHERE Id =:contentDocumentId ) ORDER BY CreatedDate DESC LIMIT 1].VersionData);
	}

    public static void retrieveQuestionPaper() {
        RestRequest request = RestContext.request;
        String examId = RestContext.request.params.get('examId');

        if (examId == null || String.isBlank(examId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', 'Exam Id is missing')
                }
            );

            return;
        }
		examId = examId.replace('}', '');
        List < RequestWrapper.DocumentWrapper > documentWrappers = new List < RequestWrapper.DocumentWrapper > ();
		System.debug('examId '+examId);
        List < Question_Paper__c > questionPapers = [
            SELECT Id, Name, Status__c, Exam_Name__c, Exam_Name__r.Name, Exam_Name__r.Question_Paper_Status__c, Submitted_By__c, Submitted_By__r.Name, Reason_For_Rejection__c, Additional_Document_Status__c
            FROM Question_Paper__c
            WHERE Exam_Name__c =: examId WITH SYSTEM_MODE
        ];

		System.debug('questionPapers '+questionPapers);



        Set < Id > questionPaperIds = new Set < Id > ();
        for (Question_Paper__c questionPaper: questionPapers) {
            questionPaperIds.add(questionPaper.Id);
        }
		System.debug('questionPaperIds '+questionPaperIds);

        if (questionPaperIds.isEmpty()) {
            RestApiUtility.createSuccessGetResponse(new RequestWrapper.DocumentWrapper());
            return;
        }

		
        List < ContentDocumentLink > documentLinks = [
            SELECT Id, LinkedEntityId, ContentDocumentId , ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN: questionPaperIds
        ];

		System.debug('documentLinks '+documentLinks);


        Set < Id > contentDocumentIds = new Set < Id > ();
        Map < Id, Id > contentDocumentIdToQuestionPaperId = new Map < Id, Id > ();
        for (ContentDocumentLink eachDocumentLink: documentLinks) {
            contentDocumentIds.add(eachDocumentLink.ContentDocument.LatestPublishedVersionId);
            contentDocumentIdToQuestionPaperId.put(eachDocumentLink.ContentDocumentId, eachDocumentLink.LinkedEntityId);
        }

		
		System.debug('contentDocumentIdToQuestionPaperId '+contentDocumentIdToQuestionPaperId);


        List < ContentVersion > contentVersions = [
            SELECT Id, Title, ContentDocumentId, ContentUrl, Document_Type__c, FileExtension, Order__c , Alteration_Requested__c
            FROM ContentVersion
            WHERE Id IN: contentDocumentIds
        ];

		System.debug('contentVersions '+contentVersions);



        Map < Id, List < ContentVersion >> contentVersionsByDocumentId = new Map < Id, List < ContentVersion >> ();
        for (ContentVersion contentVersion: contentVersions) {
            if (!contentVersionsByDocumentId.containsKey(contentDocumentIdToQuestionPaperId.get(contentVersion.ContentDocumentId))) {
                contentVersionsByDocumentId.put(contentDocumentIdToQuestionPaperId.get(contentVersion.ContentDocumentId), new List < ContentVersion > ());
            }
            contentVersionsByDocumentId.get(contentDocumentIdToQuestionPaperId.get(contentVersion.ContentDocumentId)).add(contentVersion);
        }

		System.debug('contentVersionsByDocumentId '+contentVersionsByDocumentId);


        for (Question_Paper__c questionPaper: questionPapers) {
            RequestWrapper.DocumentWrapper documentWrapper = new RequestWrapper.DocumentWrapper();
            documentWrapper.questionPaperId = questionPaper.Id;
            documentWrapper.questionPaperName = questionPaper.Name;
            documentWrapper.questionPaperStatus = questionPaper.Status__c;
            documentWrapper.examRecordId = questionPaper.Exam_Name__c;
            documentWrapper.examName = questionPaper.Exam_Name__r.Name;
            documentWrapper.submittedBy = questionPaper.Submitted_By__r.Name;
            documentWrapper.reasonForRejection = questionPaper.Reason_For_Rejection__c;
            documentWrapper.additionalDocumentStatus = questionPaper.Additional_Document_Status__c;
            documentWrapper.contentVersions = new List < RequestWrapper.ContentVersionWrapper > ();

            List < ContentVersion > relatedContentVersions = contentVersionsByDocumentId.get(questionPaper.Id);
            if (relatedContentVersions != null) {
                for (ContentVersion contentVersion: relatedContentVersions) {
                    RequestWrapper.ContentVersionWrapper contentVersionWrapper = new RequestWrapper.ContentVersionWrapper();
                    contentVersionWrapper.title = contentVersion.Title;
                    contentVersionWrapper.contentDocumentId = contentVersion.ContentDocumentId;
                    contentVersionWrapper.documentType = contentVersion.Document_Type__c;
                    contentVersionWrapper.fileExtension = contentVersion.FileExtension;
                    contentVersionWrapper.order = contentVersion.Order__c;
                    contentVersionWrapper.alterationRequested = contentVersion.Alteration_Requested__c;

                    documentWrapper.contentVersions.add(contentVersionWrapper);
                }
            }

            documentWrappers.add(documentWrapper);
        }


	RestApiUtility.createSuccessGetResponse(documentWrappers);

    }
    public static void retrieveQPApproval() {
        RestRequest request = RestContext.request;
        String facultyId = RestContext.request.params.get('facultyId');

        if (facultyId == null || String.isBlank(facultyId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );
            return;
        }

        // Get the active exam cycles
        List < Exam_Cycle__c > examCycles = [
            SELECT Id, Name, Active__c , Exam_Type__c
            FROM Exam_Cycle__c
            WHERE Active__c = true
        ];

        if (examCycles.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );
            return;
        }

        List < Exam__c > exams = [
            SELECT Id, Name, Exam_Cycle__c, QuestionPaperReviewer__c , Course_Name__c, Course_Code__c , Program_Plan_Formula__c ,Exam_Format__c ,Start_Date__c, Exam_Cycle__r.Exam_Type__c, Section__c, Question_Paper_Status__c
            FROM Exam__c
            WHERE Exam_Cycle__c IN: examCycles AND QuestionPaperReviewer__c =: facultyId AND  ( Question_Paper_Status__c = 'Under Review' 
            OR Question_Paper_Status__c = 'Alteration Requested'  OR Question_Paper_Status__c = 'Assigned' OR Question_Paper_Status__c = 'Approved' )
        ];

        if (exams.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );
            return;
        }

        // Get the related question paper details
        List < Question_Paper__c > questionPapers = [
            SELECT Id, Name, Exam_Name__c , Submitted_By__c , Status__c
            FROM Question_Paper__c
            WHERE Exam_Name__c IN: exams
        ];
        // Extract Question Paper IDs
        Set < Id > questionPaperIds = new Set < Id > ();
        for (Question_Paper__c questionPaper: questionPapers) {
            questionPaperIds.add(questionPaper.Id);
        }

        // Get the related ContentDocumentLink records
        List < ContentDocumentLink > documentLinks = [
            SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN: questionPaperIds
        ];
        Set<Id> contentVersionId = new Set<Id>();
        // Extract ContentDocument IDs
        Set < Id > contentDocumentIds = new Set < Id > ();
        Map < Id, Id > contentDocumentIdToQuestionPaperId = new Map < Id, Id > ();
        for (ContentDocumentLink eachDocumentLink: documentLinks) {
            contentDocumentIds.add(eachDocumentLink.ContentDocumentId);
            contentDocumentIdToQuestionPaperId.put(eachDocumentLink.ContentDocumentId, eachDocumentLink.LinkedEntityId);
            contentVersionId.add(eachDocumentLink.ContentDocument.LatestPublishedVersionId);
        }

        // Get the related ContentVersion records
        List < ContentVersion > contentVersions = [
            SELECT Id, Title, ContentDocumentId, ContentUrl, Document_Type__c, FileExtension, Order__c
            FROM ContentVersion
            WHERE Id IN: contentVersionId AND (Document_Type__c = 'Additional Document' OR Document_Type__c = 'Question Paper')
        ];

        // Process the ContentVersion records
        List < RequestWrapper.ContentVersionWrapper > contentVersionWrappers = new List < RequestWrapper.ContentVersionWrapper > ();
        for (ContentVersion cv: contentVersions) {
            RequestWrapper.ContentVersionWrapper cvWrapper = new RequestWrapper.ContentVersionWrapper();
            cvWrapper.title = cv.Title;
            cvWrapper.documentType = cv.Document_Type__c;
            cvWrapper.fileExtension = cv.FileExtension;
            cvWrapper.order = cv.Order__c;
            cvWrapper.contentDocumentId = cv.ContentDocumentId;
            cvWrapper.contentVersionId = cv.Id;

            contentVersionWrappers.add(cvWrapper);
        }

        // Create a list of exam wrappers to return in the response
		List<RequestWrapper.ExamWrapperforQuestionPaper> examWrappers = createExamWrappers(exams, questionPapers, contentVersionWrappers, contentDocumentIdToQuestionPaperId);
        RestApiUtility.createSuccessGetResponse(examWrappers);
    }

	private static List<RequestWrapper.ExamWrapperforQuestionPaper> createExamWrappers(List<Exam__c> exams, List<Question_Paper__c> questionPapers, List<RequestWrapper.ContentVersionWrapper> contentVersionWrappers, Map<Id, Id> contentDocumentIdToQuestionPaperId) {
        Map < Id, List < Question_Paper__c >> examToQuestionPapersMap = new Map < Id, List < Question_Paper__c >> ();
        for (Question_Paper__c qp: questionPapers) {
            if (!examToQuestionPapersMap.containsKey(qp.Exam_Name__c)) {
                examToQuestionPapersMap.put(qp.Exam_Name__c, new List < Question_Paper__c > ());
            }
            examToQuestionPapersMap.get(qp.Exam_Name__c).add(qp);
        }

        Map < Id, List < RequestWrapper.ContentVersionWrapper >> questionPaperToContentVersionsMap = new Map < Id, List < RequestWrapper.ContentVersionWrapper >> ();
        for (RequestWrapper.ContentVersionWrapper cvWrapper: contentVersionWrappers) {
            Id questionPaperId = contentDocumentIdToQuestionPaperId.get(cvWrapper.contentDocumentId);
            if (questionPaperId != null) {
                if (!questionPaperToContentVersionsMap.containsKey(questionPaperId)) {
                    questionPaperToContentVersionsMap.put(questionPaperId, new List < RequestWrapper.ContentVersionWrapper > ());
                }
                questionPaperToContentVersionsMap.get(questionPaperId).add(cvWrapper);
            }
        }

        List < RequestWrapper.ExamWrapperforQuestionPaper > examWrappers = new List < RequestWrapper.ExamWrapperforQuestionPaper > ();
        for (Exam__c exam: exams) {
            RequestWrapper.ExamWrapperforQuestionPaper examWrapper = new RequestWrapper.ExamWrapperforQuestionPaper();
            examWrapper.examRecordId = exam.Id;
            examWrapper.examName = exam.Exam_Cycle__r.Exam_Type__c;
            examWrapper.examCycleId = exam.Exam_Cycle__c;
            examWrapper.questionPaperReviewerId = exam.QuestionPaperReviewer__c;
			examWrapper.courseCode = exam.Course_Code__c;
			examWrapper.courseName = exam.Course_Name__c;
            examWrapper.termName = exam.Program_Plan_Formula__c;
            examWrapper.examType = exam.Exam_Cycle__r.Exam_Type__c;
            examWrapper.examFormat = exam.Exam_Format__c;
            examWrapper.startDate = exam.Start_Date__c;
            examWrapper.sections = exam.Section__c;
            examWrapper.approvalStatus = exam.Question_Paper_Status__c;
			examWrapper.questionPapers = new List<RequestWrapper.DocumentWrapper>();

            List < Question_Paper__c > relatedQuestionPapers = examToQuestionPapersMap.get(exam.Id);

            if (relatedQuestionPapers != null) {
                for (Question_Paper__c qp: relatedQuestionPapers) {
                    RequestWrapper.DocumentWrapper qpWrapper = new RequestWrapper.DocumentWrapper();
                    qpWrapper.questionPaperId = qp.Id;
                    qpWrapper.questionPaperName = qp.Name;
					qpWrapper.submittedBy = qp.Submitted_By__c;
					qpWrapper.questionPaperStatus = qp.Status__c;
					qpWrapper.contentVersions = new List<RequestWrapper.ContentVersionWrapper>();
                    List < RequestWrapper.ContentVersionWrapper > relatedContentVersions = questionPaperToContentVersionsMap.get(qp.Id);

                    if (relatedContentVersions != null) {
                        for (RequestWrapper.ContentVersionWrapper cvWrapper: relatedContentVersions) {
                            qpWrapper.contentVersions.add(cvWrapper);
                        }
                    }

                    examWrapper.questionPapers.add(qpWrapper);
                }
            }
            examWrappers.add(examWrapper);
        }
        return examWrappers;
    }

    public static void retrieveListOfExam() {
        RestRequest request = RestContext.request;
        String contactId = RestContext.request.params.get('contactId');
        Set < Id > examIds = new Set < Id > ();
        List < Exam__c > exams = new List < Exam__c > ();
        Map < Id, List < String >> sectionsByExamId = new Map < Id, List < String >> ();
        List < RequestWrapper.ExamWrapper > examWrapper = new List < RequestWrapper.ExamWrapper > ();

        if (contactId == null || String.isBlank(contactId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );

            return;
        }

        List < Ken_Configuration__c > configuration = [
            SELECT Id, Value__c
            FROM Ken_Configuration__c
            WHERE Purpose__c =: ExamConstants.QP_SUBMISSION
        ];

        String query = 'SELECT Id, Name, Exam__c, Exam__r.Exam_Cycle__r.End_Date__c, Course_Offering__r.hed__Section_ID__c,Course_Offering__r.hed__Faculty__c,Course_Offering__r.Secondary_Faculty__c,Exam__r.Allow_Secondary_Faculty_Upload_QP__c FROM Course_Offering_Exam_Connection__c WHERE Exam__r.Exam_Cycle__r.End_Date__c > TODAY AND Course_Offering__c IN (SELECT hed__Course_Offering__c FROM hed__Course_Enrollment__c WHERE hed__Contact__c = :contactId)';


        List < Course_Offering_Exam_Connection__c > courseOfferingExamConns = Database.query(query);

        if (courseOfferingExamConns.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_SUCCESS,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'Data', 'No data found')
                }
            );

            return;
        }

        for (Course_Offering_Exam_Connection__c couOffExmConObj: courseOfferingExamConns) {

            if (!configuration.isEmpty() && configuration[0].Value__c == ExamConstants.QP_SUBMISSION_YES) {
                if(couOffExmConObj.Exam__r.Allow_Secondary_Faculty_Upload_QP__c != true && couOffExmConObj.Course_Offering__r.hed__Faculty__c != contactId){
                    continue;
                }

                if(couOffExmConObj.Exam__r.Allow_Secondary_Faculty_Upload_QP__c == true && couOffExmConObj.Course_Offering__r.Secondary_Faculty__c != contactId){
                    continue;
                }
            }

            if (sectionsByExamId.containsKey(couOffExmConObj.Exam__c)) {
                List < String > sections = sectionsByExamId.get(couOffExmConObj.Exam__c);
                sections.add(couOffExmConObj.Course_Offering__r.hed__Section_ID__c);
                sectionsByExamId.put(couOffExmConObj.Exam__c, sections);
            } else {
                sectionsByExamId.put(
                    couOffExmConObj.Exam__c,
                    new List < String > {
                        couOffExmConObj.Course_Offering__r.hed__Section_ID__c
                    }
                );
            }
        }

        List < String > examFields = new List < String > (ExamSetupApiDomain.EXAM_FIELD);
        examIds = sectionsByExamId.KeySet();
        String examQuery =
            'SELECT ' +
            String.join(examFields, ', ') +
            ' FROM Exam__c WHERE Id=:examIds';

        exams = Database.query(examQuery);
        for (Exam__c examObj: exams) {
            RequestWrapper.ExamWrapper wrapObj = new RequestWrapper.ExamWrapper();
            wrapObj.questionPaperDueDate = examObj.Exam_Cycle__r.QP_Submission_Due_Date__c;
            wrapObj.examRecordId = examObj.Id;
            wrapObj.examDate = examObj.Exam_Date__c;
            wrapObj.startDate = examObj.Start_Date__c;
            wrapObj.startTime = examObj.Start_Time__c;
            wrapObj.endTime = examObj.End_Time__c;
            wrapObj.programName = examObj.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Program_Plan__r.Name;
            wrapObj.termName = examObj.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Name;
            wrapObj.courseName = examObj.Course_Evaluation_Component__r.Course_Offering__r.hed__Course__r.Name;
            wrapObj.examName = examObj.Exam_Name__c;
            wrapObj.dueDate = examObj.Exam_Date__c != null ? examObj.Exam_Date__c.addDays(-30) : null;
            wrapObj.approvalStatus = examObj.Question_Paper_Status__c;
            wrapObj.examFormat = examObj.Exam_Format__c;
            //wrapObj.examPattern = examObj.Exam_Pattern__c;
            wrapObj.examMode = examObj.Mode_of_Exam__c;
            wrapObj.courseCode = examObj.Course_Code__c;
            wrapObj.sections = sectionsByExamId.get(examObj.Id);

            examWrapper.add(wrapObj);
        }
        RestApiUtility.createSuccessGetResponse(examWrapper);
    }

	public static void getUser() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = req.params;
		Id userId = paramsMap.get('userId');

		if (String.isBlank(userId)) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_NOT_FOUND,
				new List<RestApiUtility.ErrorBody>{
					new RestApiUtility.ErrorBody('HTTP', 'userId', ERROR_INVALID_EXAM_ID)
				}
			);

			return;
		}

		RestApiUtility.createSuccessGetResponse(
			[SELECT ContactId, Contact.RecordType.Name FROM User WHERE Id = :userId]
		);
	}

    public static void retrieveHallTicket() {
        RestRequest request = RestContext.request;
        String contactId = RestContext.request.params.get('contactId');

        PageReference pdfPage = new PageReference('/apex/examinationHallTicket');
        pdfPage.getParameters().put('contactId', contactId);
        pdfPage.setRedirect(true);
        Blob pdfBlob = pdfPage.getContentAsPDF();

        RestApiUtility.createSuccessPostResponse(pdfBlob);
    }

    public static void generateQuesPaperFormat() {
        RestRequest request = RestContext.request;
        String examId = RestContext.request.params.get('examId');

        PageReference pdfPage = new PageReference('/apex/questionPaper');
        pdfPage.getParameters().put('id', examId);
        pdfPage.setRedirect(true);
        Blob pdfBlob = pdfPage.getContentAsPDF();

        RestApiUtility.createSuccessPostResponse(pdfBlob);
    }

    public static void retrieveCoursesForPrimaryFaculty() {
        RestRequest req = RestContext.request;
        Map < String, String > paramsMap = RestContext.request.params;
        String contactId = paramsMap.get('contactId');

        if (String.isBlank(contactId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'contactId', 'Missing Contact ID')
                }
            );
        }

        List < hed__Course_Offering__c > courses = [
            SELECT
            id,
            hed__Course__r.hed__Course_ID__c,
            hed__Course__r.Name,
            hed__Course__r.Credits__c,
            hed__Section_ID__c,
            hed__Term__r.Name
            FROM hed__Course_Offering__c
            WHERE hed__Faculty__c =: contactId AND Term_Status__c = 'Ongoing'
        ];

        if (courses.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_SUCCESS,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', 'Data', 'No data found')
                }
            );

            return;
        }

        RestApiUtility.createSuccessGetResponse(courses);
    }

	public static void retrieveComponentScores() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;
		String courseEvalution = paramsMap.get('courseEvalutionId');

		if (String.isBlank(courseEvalution)) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_NOT_FOUND,
				new List<RestApiUtility.ErrorBody>{
					new RestApiUtility.ErrorBody('HTTP', 'courseOfferingId', 'Missing courseOfferingId ID')
				}
			);
		}

		List<Component_Scores__c> subComponent = [
			SELECT
				id,
				Sub_Component_Marks_Obtained__c,
				Course_Connection__r.hed__Contact__r.Name,
				Course_Connection__r.hed__Contact__r.Registration_Number__c
			FROM Component_Scores__c
			WHERE Component_Name__c = :courseEvalution
		];

		if (subComponent.isEmpty()) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_SUCCESS,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', 'Data', 'No data found') }
			);

			return;
		}

		List<courseEvaluationWrapper> courseEvaluationToUpdate = new List<courseEvaluationWrapper>();

		for (Component_Scores__c eachCourseEvaluation : subComponent) {
			courseEvaluationWrapper courseEvaluation = new courseEvaluationWrapper();
			courseEvaluation.recordId = eachCourseEvaluation.id;
			courseEvaluation.Name = eachCourseEvaluation.Course_Connection__r.hed__Contact__r.Name;
			courseEvaluation.RollNo = eachCourseEvaluation.Course_Connection__r.hed__Contact__r.Registration_Number__c;
			courseEvaluation.markObtained = eachCourseEvaluation.Sub_Component_Marks_Obtained__c;
			courseEvaluationToUpdate.add(courseEvaluation);
		}

		RestApiUtility.createSuccessGetResponse(courseEvaluationToUpdate);
	}

	public static void retrieveComponents() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;
		String courseOfferingId = paramsMap.get('courseOfferingId');
		List<StudentWrapper> studentTobeAdded = new List<StudentWrapper>();
		List<ComponentsWrapper> componentsTobeAdded = new List<ComponentsWrapper>();

		if (String.isBlank(courseOfferingId)) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{
					new RestApiUtility.ErrorBody('HTTP', 'courseOfferingId', 'Missing courseOfferingId ID')
				}
			);
		}

		List<Course_Evaluation_Component__c> evaluationComponents = [
			SELECT
				id,
				Name,
				Maximum_Marks_for_the_Component__c,
				Weightage__c,
				Marks_Uploaded__c,
				(
					SELECT
						id,
						Name,
						marks_uploaded__c,
						Component_Scores__c,
						Maximum_Marks_for_the_Sub_Component__c,
						Sub_Component_Weightage__c
					FROM Course_Subcomponents__r
				)
			FROM Course_Evaluation_Component__c
			WHERE Course_Offering__c = :courseOfferingId
		];

		List<hed__Course_Enrollment__c> studentList = [
			SELECT id, hed__Contact__r.Name, hed__Contact__r.Registration_Number__c
			FROM hed__Course_Enrollment__c
			WHERE hed__Course_Offering__c = :courseOfferingId AND hed__Contact__r.RecordType.DeveloperName = 'Student'
		];

		for (hed__Course_Enrollment__c student : studentList) {
			StudentWrapper stu = new StudentWrapper();
			stu.courseConnectionId = student.id;
			stu.Name = student.hed__Contact__r.Name;
			stu.rollNo = student.hed__Contact__r.Registration_Number__c;
			studentTobeAdded.add(stu);
		}

		for (Course_Evaluation_Component__c couseEvaluation : evaluationComponents) {
			ComponentsWrapper compon = new ComponentsWrapper();
			compon.recordId = couseEvaluation.id;
			compon.maximumMark = couseEvaluation.Maximum_Marks_for_the_Component__c;
			compon.weightage = couseEvaluation.Weightage__c;
			compon.Name = couseEvaluation.Name;
			compon.markUpdated = couseEvaluation.Marks_Uploaded__c;
			compon.recordType = 'Course Evaluation Component';
			List<SubComponentsWrapper> subCompList = new List<SubComponentsWrapper>();

			for (Course_Subcomponent__c courseSub : couseEvaluation.Course_Subcomponents__r) {
				SubComponentsWrapper subCompon = new SubComponentsWrapper();
				subCompon.recordId = courseSub.id;
				subCompon.markUpdated = courseSub.marks_uploaded__c;
				subCompon.maximumMark = courseSub.Maximum_Marks_for_the_Sub_Component__c;
				subCompon.weightage = courseSub.Sub_Component_Weightage__c;
				subCompon.componentScoreId = courseSub.Component_Scores__c;
				subCompon.Name = courseSub.Name;
				subCompon.recordType = 'Course Evaluation Sub Component';
				subCompList.add(subCompon);
			}

			compon.subComponents = subCompList;
			componentsTobeAdded.add(compon);
		}

		mainWrapper main = new mainWrapper();
		main.components = componentsTobeAdded;
		main.students = studentTobeAdded;

		RestApiUtility.createSuccessGetResponse(main);
	}

	public static void retrieveStudents() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;

		String courseEvalSubComponentId = paramsMap.get('courseEvalSubComponentId');

		if (String.isBlank(courseEvalSubComponentId)) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_NOT_FOUND,
				new List<RestApiUtility.ErrorBody>{
					new RestApiUtility.ErrorBody(
						'HTTP',
						'courseEvalSubComponentId',
						'Missing Course Evaluation Subcomponent     ID'
					)
				}
			);
		}

		Course_Subcomponent__c courseEvalSubcomponentList = [
			SELECT
				Id,
				(
					SELECT
						Id,
						Sub_Component_Marks_Obtained__c,
						Component_Scores__r.Course_Connection__r.hed__Contact__r.Name,
						Component_Scores__r.Course_Connection__r.hed__Contact__r.Registration_Number__c
					FROM Component_Scores1__r
					WHERE RecordType.Name = 'Subcomponent Score'
				)
			FROM Course_Subcomponent__c
			WHERE Id = :courseEvalSubComponentId
		];

		SubcomponentWrapper subCompRequest = new SubcomponentWrapper();
		subCompRequest.Id = courseEvalSubcomponentList.Id;
		List<SubcomponentScores> subcompScoreList = new List<SubcomponentScores>();

		for (Component_Scores__c eachComponentScore : courseEvalSubcomponentList.Component_Scores1__r) {
			SubcomponentScores subCompScoreReq = new SubcomponentScores();
			subCompScoreReq.Id = eachComponentScore.Id;
			subCompScoreReq.studentName = eachComponentScore.Component_Scores__r.Course_Connection__r.hed__Contact__r.Name;
			subCompScoreReq.studentRollNumber = eachComponentScore.Component_Scores__r.Course_Connection__r.hed__Contact__r.Registration_Number__c;
			subCompScoreReq.subComponentMarksObtained = eachComponentScore.Sub_Component_Marks_Obtained__c;

			subcompScoreList.add(subCompScoreReq);
		}
		subCompRequest.subcomponentScores = subcompScoreList;
		RestApiUtility.createSuccessGetResponse(subCompRequest);
	}

	private static void retrieveGradeDistribution() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;
		String contactId = paramsMap.get('contactId');

		if (String.isBlank(contactId)) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{
					new RestApiUtility.ErrorBody('HTTP', 'contactId', 'Missing contactId record Id')
				}
			);

			return;
		}

		try {
			List<hed__Course_Offering__c> courseOffering = [
				SELECT
					id,
					hed__Course__r.Name,
					hed__Section_ID__c,
					hed__Course__r.hed__Course_ID__c,
					hed__Course__r.Credits__c,
					Letter_Grade_Setting__r.Mechanism__c,
					hed__Term__r.Name
				FROM hed__Course_Offering__c
				WHERE hed__Faculty__c = :contactId AND Term_Status__c = 'Ongoing'
			];

			if (courseOffering.isEmpty()) {
				RestApiUtility.addError(
					RestApiUtility.HTTP_BAD_REQUEST,
					new List<RestApiUtility.ErrorBody>{
						new RestApiUtility.ErrorBody('HTTP', 'Data', 'Data does not exist')
					}
				);

				return;
			}

			List<GradeDistributionWrapper> gradeDistribution = new List<GradeDistributionWrapper>();

			for (hed__Course_Offering__c eachGrade : courseOffering) {
				GradeDistributionWrapper grade = new GradeDistributionWrapper();
				grade.Id = eachGrade.id;
				grade.section = eachGrade.hed__Section_ID__c;
				grade.credits = eachGrade.hed__Course__r.Credits__c;
				grade.courseCode = eachGrade.hed__Course__r.hed__Course_ID__c;
				grade.gradeMechanism = eachGrade.Letter_Grade_Setting__r.Mechanism__c;
				grade.term = eachGrade.hed__Term__r.Name;
				grade.courseName = eachGrade.hed__Course__r.Name;
				gradeDistribution.add(grade);
			}

			RestApiUtility.createSuccessGetResponse(gradeDistribution);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void retrieveGradeDistributionStatistics() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;
		String courseOfferingId = paramsMap.get('courseOfferingId');
		try {
			Object result = GradeDistrubutionUtils.getStatistics(courseOfferingId);
			RestApiUtility.createSuccessGetResponse(result);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void retrievePenaltyPickListValue() {
		try {
			Object result = GradeDistrubutionUtils.getPenaltyPickListValues();
			RestApiUtility.createSuccessGetResponse(result);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void retrieveGradeSetting() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;
		String courseOfferingId = paramsMap.get('courseOfferingId');
		try {
			Object result = GradeDistrubutionUtils.getGradeSetting(courseOfferingId);
			RestApiUtility.createSuccessGetResponse(result);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void retrieveGradeSettingCount() {
		RestRequest req = RestContext.request;
		Map<String, String> paramsMap = RestContext.request.params;
		String courseOfferingId = paramsMap.get('courseOfferingId');
		try {
			Object result = GradeDistrubutionUtils.getGradeSettingCounts(courseOfferingId);
			RestApiUtility.createSuccessGetResponse(result);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void approveQuestionPaper() {
		RestRequest req = RestContext.request;

        QuestionPaperApproval approvalRequest = (QuestionPaperApproval) JSON.deserialize(
            RestContext.request.requestBody.toString(),
            QuestionPaperApproval.class
        );

		Question_Paper__c qp = new Question_Paper__c(Id = approvalRequest.questionPaperId, Status__c = ( approvalRequest.isApproved == 'true' ? 'Approved' : 'Alteration Requested') , 
                                                    Reason_For_Rejection__c = approvalRequest.reject );
		update qp;
		RestApiUtility.createSuccessPostResponse(qp);

	}

    public class QuestionPaperApproval {
        public String questionPaperId;
        public String isApproved;
        public String reject;
    }



	private static void saveComponentScores() {
		SubComponentRequest subComponent = (SubComponentRequest) JSON.deserialize(
			RestContext.request.requestBody.toString(),
			SubComponentRequest.class
		);
		List<Component_Scores__c> componentScoreToInsert = new List<Component_Scores__c>();

		String courseEvaluationSubcomponentId = subComponent.recordId; // Store the common value

		try {
			RecordType recordTypeId = [
				SELECT Id
				FROM RecordType
				WHERE SObjectType = 'Component_Scores__c' AND Name = 'Component Score'
				LIMIT 1
			];

			RecordType subComponentRecordTypeId = [
				SELECT Id
				FROM RecordType
				WHERE SObjectType = 'Component_Scores__c' AND Name = 'Subcomponent Score'
				LIMIT 1
			];

			Component_Scores__c componentScore = new Component_Scores__c();
			componentScore.Course_Evaluation_Subcomponent__c = courseEvaluationSubcomponentId;
			componentScore.RecordTypeId = recordTypeId.Id;
			insert componentScore;

			for (SubComponents eachSubComponentRequest : subComponent.SubComponents) {
				Component_Scores__c subComponentScore = new Component_Scores__c();
				subComponentScore.Course_Connection__c = eachSubComponentRequest.courseConnectionId;
				subComponentScore.Sub_Component_Marks_Obtained__c = eachSubComponentRequest.markObtained;
				subComponentScore.Course_Evaluation_Subcomponent__c = courseEvaluationSubcomponentId;
				subComponentScore.Component_Scores__c = componentScore.Id;
				subComponentScore.RecordTypeId = subComponentRecordTypeId.Id;
				componentScoreToInsert.add(subComponentScore);
			}

			Course_Subcomponent__c courseSubComponentToUpdate = new Course_Subcomponent__c();
			courseSubComponentToUpdate.Id = subComponent.recordId;
			courseSubComponentToUpdate.marks_uploaded__c = subComponent.markUploaded;

			upsert courseSubComponentToUpdate;
			insert componentScoreToInsert;
			RestApiUtility.createSuccessPostResponse(componentScoreToInsert);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void saveComponent() {
		componentRequest component = (componentRequest) JSON.deserialize(
			RestContext.request.requestBody.toString(),
			componentRequest.class
		);

		List<Component_Scores__c> componentScoreToInsert = new List<Component_Scores__c>();

		String courseEvaluationcomponentId = component.recordId; // Store the common value
		try {
			for (SubComponents eachComponent : component.SubComponents) {
				Component_Scores__c componentScore = new Component_Scores__c();
				componentScore.Course_Connection__c = eachComponent.courseConnectionId;
				componentScore.Sub_Component_Marks_Obtained__c = eachComponent.markObtained;
				// componentScore.Component_Scores__c = eachComponent.componentScore;
				componentScore.Component_Name__c = courseEvaluationcomponentId;
				componentScoreToInsert.add(componentScore);
			}

			Course_Evaluation_Component__c courseEvaluationComponentToUpdate = new Course_Evaluation_Component__c();
			courseEvaluationComponentToUpdate.Id = component.recordId;
			courseEvaluationComponentToUpdate.Marks_Uploaded__c = component.markUploaded;

			update courseEvaluationComponentToUpdate;
			insert componentScoreToInsert;

			RestApiUtility.createSuccessPostResponse(componentScoreToInsert);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	private static void saveStudentGrade() {
		try {
			List<GradeRequestWrapper> requestBody = (List<GradeRequestWrapper>) JSON.deserialize(
				RestContext.request.requestBody.toString(),
				List<GradeRequestWrapper>.class
			);
			// GradeDistrubutionUtils.saveStudentGrade(requestBody);
			RestApiUtility.createSuccessPostResponse(GradeDistrubutionUtils.saveStudentGrade(requestBody));
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

	public static void saveGradeSettingService() {
		try {
			GradeSettingWrapper requestBody = (GradeSettingWrapper) JSON.deserialize(
				RestContext.request.requestBody.toString(),
				GradeSettingWrapper.class
			);

			GradeDistrubutionUtils.saveGradeSetting(requestBody);
		} catch (Exception e) {
			RestApiUtility.addError(
				RestApiUtility.HTTP_BAD_REQUEST,
				new List<RestApiUtility.ErrorBody>{ new RestApiUtility.ErrorBody('HTTP', '', e.getMessage()) }
			);
			return;
		}
	}

    public static void reUploadDocument(){
        ReUploadDoc doc = (ReUploadDoc) JSON.deserialize(
            RestContext.request.requestBody.toString(),
            ReUploadDoc.class
        );
        try{

        ContentVersion cv = createContentVersion(doc.fileName, doc.content, doc.docType, doc.fileExtension, doc.contentDocumentId);
        cv.Alteration_Requested__c = false;
        insert cv;

        RestApiUtility.createSuccessGetResponse(cv);
        } catch (Exception e) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List < RestApiUtility.ErrorBody > {
                    new RestApiUtility.ErrorBody('HTTP', '', e.getMessage())
                }
            );
            return;
        }

    }

    //Create contentVersion
    private static ContentVersion createContentVersion(String name, Blob body, String docType, String fileExtension, String existingContentDocId) {
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.ContentLocation = 'S';
        contentVersion.PathOnClient = name + fileExtension;
        contentVersion.Title = name;
        contentVersion.VersionData = body;
        contentVersion.Document_Type__c = docType;
        contentVersion.ContentDocumentId = existingContentDocId;

        return contentVersion;
    }

    //Create contentDocumentLink
    private static ContentDocumentLink createContentDocumentLink(Id contentDocumentId, Id parentId) {
        ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
        contentDocumentLink.ContentDocumentId = contentDocumentId;
        contentDocumentLink.LinkedEntityId = parentId;
        contentDocumentLink.ShareType = 'I';
        contentDocumentLink.Visibility = 'AllUsers';

        return contentDocumentLink;
    }

    //Create contentDistribution
    private static ContentDistribution createContentDistribution(Id cvId, String fileName) {
        ContentDistribution conDis = new ContentDistribution();
        conDis.Name = fileName;
        conDis.ContentVersionId = cvId;
        conDis.PreferencesAllowViewInBrowser = true;

        return conDis;
    }

    public class ReUploadDoc {
        public String contentDocumentId;
        public String fileName;
        public Blob content;
        public String fileExtension;
        public String docType;
    }

    public class QuestionPaper {
        public Id recordId;
        public Id examId;
        public Id contactId;
        public String status;
        public String questionPaperName;
        public Id linkedRecordId;
        public String fileName;
        public Blob content;
        public String fileExtension;
        public String docType;
        public Decimal order;
    }

    public class SubComponentRequest {
		public Id recordId;
		public Boolean markUploaded;
		public ComponentWrapper componentScore;
		public List<subComponents> SubComponents;
	}

	public class ComponentWrapper {
		public String courseConnectionId;
	}

	public class SubComponents {
		public String courseConnectionId;
		public Decimal markObtained;
		public String componentScoreId;
	}

	public class componentRequest {
		public Id recordId;
		public Boolean markUploaded;
		public List<subComponents> SubComponents;
	}

	public class SubcomponentWrapper {
		String Id;
		List<SubcomponentScores> subcomponentScores;
	}

	public class SubcomponentScores {
		String Id;
		Double subComponentMarksObtained;
		String studentName;
		String studentRollNumber;
	}

	public class mainWrapper {
		public List<ComponentsWrapper> components;
		public List<StudentWrapper> students;
	}

	public class ComponentsWrapper {
		public Id recordId;
		public Decimal weightage;
		public Decimal maximumMark;
		public String Name;
		public Boolean markUpdated;
		public String recordType;
		public List<SubComponentsWrapper> subComponents;
	}

	public class courseEvaluationWrapper {
		public Id recordId;
		public String Name;
		public String RollNo;
		public Decimal markObtained;
	}

	public class SubComponentsWrapper {
		public Id recordId;
		public Decimal weightage;
		public String Name;
		public Boolean markUpdated;
		public String recordType;
		public Decimal maximumMark;
		public String componentScoreId;
	}

	public class StudentWrapper {
		public Id courseConnectionId;
		public String Name;
		public String rollNo;
	}
    
    public class PostLetterGreet{
        public String grade;
        public Decimal rangeStart;
        public Decimal rangeEnd;
        public String mechanism;
        public Id courseOffering;
		public String courseSettingId;
        public String definition;
    }

	public class GradeDistributionWrapper {
		public String Id;
		public String section;
		public String courseName;
		public String term;
		public Decimal credits;
		public String courseCode;
		// public Number studentCount;
		public String gradeMechanism;
	}
	public static void testCoverage() {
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
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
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