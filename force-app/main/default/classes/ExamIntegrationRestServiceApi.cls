/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-14-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@RestResource(urlMapping='/exam/*')
global without sharing class ExamIntegrationRestServiceApi {
	private static final String URL_BASE = '/exam/';
	public static final String URL_DELETE = 'delete';

	@httpPost
	global static void doPost() {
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

        if (urlParts[0] + '/' + urlParts[1] == 'create/components') {
            createEvaluationComponent();
        } else if (urlParts[0] == 'delete') {
            doDelete();
        } else if (urlParts[0] + '/' +  urlParts[1] == 'create/componentScore'){
            createComponentScore();
        } else if (urlParts[0] + '/' + urlParts[1] == 'update/courseConnection'){
            updateCourseConnection();
        } else if (urlParts[0] + '/' + urlParts[1] == 'create/letterGrade'){
            createLetterGradeSetting();
        }
    }

    public static void createLetterGradeSetting(){
        List<LetterGradeSetting> letterGradeSettings = (List<LetterGradeSetting>) JSON.deserialize(RestContext.request.requestBody.toString(), List<LetterGradeSetting>.class);

        List<Letter_Grade_Setting__c> letterGradeSettingToUpdate = new List<Letter_Grade_Setting__c>();
        List<Letter_Grading__c> letterGradeRangeToUpdate = new List<Letter_Grading__c>();

        try{
            for (LetterGradeSetting eachLetterGradeSetting:letterGradeSettings){
            
                Letter_Grade_Setting__c letterGradeSettingRecord = eachLetterGradeSetting.getRecord();
				letterGradeSettingRecord.Mechanism__c = 'Relative';

                //Get all the lettergrade setting that realted to the course offering and active state
                if(String.isNotBlank(letterGradeSettingRecord.Course_Offering__c)){
                    List<Letter_Grade_Setting__c> activesetting =[
                        SELECT id, Is_Active__c FROM Letter_Grade_Setting__c WHERE
                        Is_Active__c = True AND Course_Offering__c =: letterGradeSettingRecord.Course_Offering__c
                    ];

                    //Deactive the existing ones
                    if(!activesetting.isEmpty()){
                         for (Letter_Grade_Setting__c oldSetting : activeSetting) {
                         oldSetting.Is_Active__c = false;
                      }
                      Update activesetting;
                    }
                }

				if (letterGradeSettingRecord.Id == null){
					insert letterGradeSettingRecord;
				}
                letterGradeSettingToUpdate.add(letterGradeSettingRecord);

                if (eachLetterGradeSetting.letterGradeRanges == null || eachLetterGradeSetting.letterGradeRanges.isEmpty())
                    continue;
                
                for (LetterGradeRange eachRange:eachLetterGradeSetting.letterGradeRanges){
                    Letter_Grading__c letterGradeRecord = eachRange.getRecord();
                    letterGradeRecord.Letter_Grade_Setting__c = letterGradeSettingRecord.id;
                    letterGradeRangeToUpdate.add(letterGradeRecord);
                }
            }

            upsert letterGradeSettingToUpdate;
            if (!letterGradeRangeToUpdate.isEmpty())
                upsert letterGradeRangeToUpdate;

                //Prepare Response 
                Map<Id,List<Letter_Grading__c>> letterGradeId = new Map<Id,List<Letter_Grading__c>> ();
                for (Letter_Grading__c eachGrade:letterGradeRangeToUpdate){
                    if (!letterGradeId.containsKey(eachGrade.Letter_Grade_Setting__c)){
                        letterGradeId.put(
                            eachGrade.Letter_Grade_Setting__c,
                            new List<Letter_Grading__c>()
                        );
                    }
                    letterGradeId.get(eachGrade.Letter_Grade_Setting__c).add(eachGrade);
                    
                }
                List<LetterGradeSetting> letterGradeToReturn = new List<LetterGradeSetting>();
                    for (Letter_Grade_Setting__c letterGrade:letterGradeSettingToUpdate){
                        letterGradeToReturn.add(new LetterGradeSetting(letterGrade,letterGradeId.get(letterGrade.Id)));
                    }
                
                RestApiUtility.createSuccessPostResponse(letterGradeToReturn);
        }catch(DmlException e){
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Component Score',
                        e.getDmlFieldNames(0) != null && !e.getDmlFieldNames(0).isEmpty()
                            ? e.getDmlFieldNames(0)[0]
                            : '',
                        e.getDmlMessage(0)
                    )
                }
            );
        }
    }

	public static void createEvaluationComponent() {
		RestResponse res = RestContext.response;
		System.debug('res '+res);
		System.debug('res==> '+RestContext.request.requestBody.toString());
		List<Component> components = (List<Component>) JSON.deserialize(
			RestContext.request.requestBody.toString(),
			List<Component>.class
		);

        List<Course_Evaluation_Component__c> componentsToUpsert = new List<Course_Evaluation_Component__c>();
        List<Course_Subcomponent__c> subcomponentsToUpsert = new List<Course_Subcomponent__c>();

        try {
            for (Component component : components) {
                Course_Evaluation_Component__c componentRecord = component.getRecord();
                componentsToUpsert.add(componentRecord);

                if (component.subcomponents == null || component.subcomponents.isEmpty())
                    continue;

                for (SubComponent subcomponent : component.subcomponents) {
                    Course_Subcomponent__c subcomponentRecord = subcomponent.getRecord();
                    subcomponentRecord.Course_Evaluation_Component__r = componentRecord;
                    subcomponentsToUpsert.add(subcomponentRecord);
                }
            }

            upsert componentsToUpsert;

            for (Course_Subcomponent__c subcomponent : subcomponentsToUpsert) {
                subcomponent.Course_Evaluation_Component__c = subcomponent.Course_Evaluation_Component__r.Id;
            }

            if (!subcomponentsToUpsert.isEmpty())
                upsert subcomponentsToUpsert;

            // Prepare response
            Map<Id, List<Course_Subcomponent__c>> subcomponentsByComponentId = new Map<Id, List<Course_Subcomponent__c>>();
            for (Course_Subcomponent__c subcomponent : subcomponentsToUpsert) {
                if (!subcomponentsByComponentId.containsKey(subcomponent.Course_Evaluation_Component__c)) {
                    subcomponentsByComponentId.put(
                        subcomponent.Course_Evaluation_Component__c,
                        new List<Course_Subcomponent__c>()
                    );
                }

                subcomponentsByComponentId.get(subcomponent.Course_Evaluation_Component__c).add(subcomponent);
            }

            List<Component> componentsToReturn = new List<Component>();
            for (Course_Evaluation_Component__c component : componentsToUpsert) {
                componentsToReturn.add(new Component(component, subcomponentsByComponentId.get(component.Id)));
            }

            RestApiUtility.createSuccessPostResponse(componentsToReturn);
        } catch (DmlException e) {
            System.debug(e.getLineNumber()+'with error '+e.getmessage());
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Component',
                        e.getDmlFieldNames(0) != null && !e.getDmlFieldNames(0).isEmpty()
                            ? e.getDmlFieldNames(0)[0]
                            : '',
                        e.getDmlMessage(0)
                    )
                }
            );
        }
    }

    public static void updateCourseConnection(){
        List<CourseConnection> courseConnection = (List<CourseConnection>) JSON.deserialize(RestContext.request.requestBody.toString(), List<CourseConnection>.class);

        Map<String, Id> enrollmentIdMap = new Map<String, Id>();


        for (CourseConnection connection : courseConnection) {

            Map<String, String> queryParams = extractQueryParams(connection.rcMoodleEnrollmentId);

            if (!queryParams.containsKey('id') || !queryParams.containsKey('course')) {
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Course Connection',
                            '',
                            'Both "id" and "course" parameters are required in the rcMoodleEnrollmentId.'
                        )
                    }
                );
                return;
            }
    
            String enrollmentId = queryParams.get('id') + '&' + queryParams.get('course');
            enrollmentIdMap.put(enrollmentId, null);
        }

        List<hed__Course_Enrollment__c> courseEnrollments = [
            SELECT Id, RC_Moodle_Enrollment_Id__c
            FROM hed__Course_Enrollment__c
            WHERE RC_Moodle_Enrollment_Id__c LIKE :enrollmentIdMap.keySet()
        ];

        for (hed__Course_Enrollment__c enrollment : courseEnrollments) {
            enrollmentIdMap.put(enrollment.RC_Moodle_Enrollment_Id__c, enrollment.Id);
        }

        try{
            List<hed__Course_Enrollment__c> courseConnectionToUpdate = new List<hed__Course_Enrollment__c>();
            for (CourseConnection eachCourseConnection:courseConnection){
				hed__Course_Enrollment__c courseConnectionRecord = eachCourseConnection.getRecord();

                Map<String, String> queryParams = extractQueryParams(eachCourseConnection.rcMoodleEnrollmentId);

            String enrollmentId = queryParams.get('id') + '&' + queryParams.get('course');

                courseConnectionRecord.Id = enrollmentIdMap.get(enrollmentId);
                courseConnectionToUpdate.add(courseConnectionRecord);
            }
            upsert courseConnectionToUpdate;
            RestApiUtility.createSuccessPostResponse(CourseConnection);
        }catch(Exception e){
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Course Connection',
                        e.getDmlFieldNames(0) != null && !e.getDmlFieldNames(0).isEmpty()
                            ? e.getDmlFieldNames(0)[0]
                            : '',
                        e.getDmlMessage(0)
                    )
                }
            );
        }
    }


    private static Map<String, String> extractQueryParams(String rcMoodleEnrollmentId) {
        Map<String, String> queryParams = new Map<String, String>();
     
    
        for (String param : rcMoodleEnrollmentId.split('&')) {
            List<String> keyValue = param.split('=');
            if (keyValue.size() == 2) {
                queryParams.put(keyValue[0], keyValue[1]);
            }
        }
    
        return queryParams;
    }

    public static void createComponentScore(){
        List<ComponentScore> componentScores = (List<ComponentScore>) JSON.deserialize(RestContext.request.requestBody.toString(), List<ComponentScore>.class);

        List<Component_Scores__c> componentScoreToUpdate = new List<Component_Scores__c>();
        List<Component_Scores__c> subComponentScoreToUpdate = new List<Component_Scores__c>();

        try{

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

            for (ComponentScore componentScore:componentScores){
                Component_Scores__c componentScoreRecord = componentScore.getRecord();
                String connectionId = findCourseConnectionId(componentScore.rcMoodleEnrollmentId);
                componentScoreRecord.Course_Connection__c = connectionId;

                if (componentScoreRecord.Id == null) {
                    insert componentScoreRecord;
                }

                componentScoreRecord.RecordTypeId = recordTypeId.Id;
                componentScoreToUpdate.add(componentScoreRecord);

				if (componentScore.subComponentScores == null || componentScore.subComponentScores.isEmpty())
                    continue;

                for (SubComponentScore subCompScore:componentScore.subComponentScores){
                    Component_Scores__c subComponentRecord = subCompScore.getRecord();
                    
                    subComponentRecord.Course_Connection__c = connectionId;
                    
                    subComponentRecord.recordTypeId = subComponentRecordTypeId.Id;
                    subComponentRecord.Component_Scores__c = componentScoreRecord.Id;
                    subComponentScoreToUpdate.add(subComponentRecord);
                    
                }
            }
            upsert componentScoreToUpdate;


            if (!subComponentScoreToUpdate.isEmpty())
                upsert subComponentScoreToUpdate;

            //Prepare Response 
            Map<Id,List<Component_Scores__c>> subComponentScoreId = new Map<Id,List<Component_Scores__c>> ();
            for (Component_Scores__c subComponentScore:subComponentScoreToUpdate){
                if (!subComponentScoreId.containsKey(subComponentScore.Component_Scores__c)){
                    subComponentScoreId.put(
                        subComponentScore.Component_Scores__c,
                        new List<Component_Scores__c>()
                    );
                }
                subComponentScoreId.get(subComponentScore.Component_Scores__c).add(subComponentScore);
                
            }
            List<ComponentScore> componentScoreToReturn = new List<ComponentScore>();
                for (Component_Scores__c com:componentScoreToUpdate){
                    componentScoreToReturn.add(new ComponentScore(com,subComponentScoreId.get(com.Id)));
                }
            
            RestApiUtility.createSuccessPostResponse(componentScoreToReturn);
        }catch(DmlException e){
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Component Score',
                        e.getDmlFieldNames(0) != null && !e.getDmlFieldNames(0).isEmpty()
                            ? e.getDmlFieldNames(0)[0]
                            : '',
                        e.getDmlMessage(0)
                    )
                }
            );
        }
    }


    private static Id findCourseConnectionId(String enrollmentId) {
    
        enrollmentId = '%' + enrollmentId + '%';
    
        List<hed__Course_Enrollment__c> courseConnections = [
            SELECT Id
            FROM hed__Course_Enrollment__c
            WHERE RC_Moodle_Enrollment_Id__c LIKE :enrollmentId
            LIMIT 1
        ];
    
        return !courseConnections.isEmpty() ? courseConnections[0].Id : null;
    }
    
    

    @HTTPDelete
    global static void doDelete() {
    
        Map<String, String> objectNameByIdentifier = new Map<String, String>{
            'courseSubComponent' => 'Course_Subcomponent__c',
            'letterGrading' => 'Letter_Grading__c',
            'courseEvaluationComponent' => 'Course_Evaluation_Component__c'
        };
    
        String requestURI = RestContext.request.requestURI.replace(URL_BASE, '');
        String[] urlParts = requestURI.split('/');
    
        if (urlParts.isEmpty() || urlParts[0] != URL_DELETE) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                }
            );
            return;
        }
    
        if (RestContext.request.requestBody == null ||
            RestContext.request.requestBody.size() == 0) {
    
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'Request Body', 'Provide valid request body')
                }
            );
            return;
        }
    
        DeleteRequest request = (DeleteRequest) JSON.deserialize(
            RestContext.request.requestBody.toString(),
            DeleteRequest.class
        );
    
        String objectType = objectNameByIdentifier.get(request.type);
    
        if (String.isBlank(objectType)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('Delete', 'type', 'Invalid delete type provided')
                }
            );
            return;
        }
    
        if (request.recordIds == null || request.recordIds.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('Delete', 'recordIds', 'Provide at least one record id')
                }
            );
            return;
        }
    
        List<Id> recordIds = new List<Id>();
        for (String rid : request.recordIds) {
            if (String.isNotBlank(rid)) {
                recordIds.add((Id)rid);
            }
        }
    
        List<SObject> recordsToDelete = Database.query(
            'SELECT Id FROM ' + objectType + ' WHERE Id IN :recordIds'
        );
    
        if (recordsToDelete.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Delete',
                        'recordIds',
                        'No records found to delete for the given Id(s)'
                    )
                }
            );
            return;
        }
    
        try {
            delete recordsToDelete;
    
            RestApiUtility.ApiResponse successResult = new RestApiUtility.ApiResponse();
            successResult.success = true;
    
            RestContext.response.statusCode = RestApiUtility.HTTP_SUCCESS;
            RestContext.response.responseBody =
                Blob.valueOf(JSON.serialize(successResult));
    
        } catch (DmlException e) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Delete',
                        e.getDmlFieldNames(0) != null && !e.getDmlFieldNames(0).isEmpty()
                            ? e.getDmlFieldNames(0)[0]
                            : '',
                        e.getDmlMessage(0)
                    )
                }
            );
        }
    }




  

    public class Component {
		public String aggregationType;
		public String componentId; // Required for update
		public String componentName;
		public String courseOfferingId;
		public Boolean examRequired;
		public Decimal maximumMarks;
		public Decimal weightage;
		public String examName;
		public String examFormat;
        public String examPattern;
        public String toBePlanned;
        public Decimal examDurationInMin;
		public String remarks;
        public Decimal DroptheLowest;
		public List<Subcomponent> subcomponents;

		public Component() {
		}

        public Component(Course_Evaluation_Component__c component, List<Course_Subcomponent__c> subcomponents) {
            this.aggregationType = component.Aggregation_Type_for_subcomponents__c;
            this.componentId = component.Id;
            this.componentName = component.Name;
            this.courseOfferingId = component.Course_Offering__c;
            this.examRequired = component.Exam_Required__c;
            this.maximumMarks = component.Maximum_Marks_for_the_Component__c;
            this.weightage = component.Weightage__c;
            this.examName = component.Exam_Name__c;
			this.examFormat = component.Exam_Format__c;
            this.examPattern = component.Exam_Pattern__c;
            this.toBePlanned = component.To_Be_Planned__c;
            this.examDurationInMin = component.Exam_Duration__c;
            this.remarks = component.Remarks__c;
			this.DroptheLowest = component.Drop_the_Lowest__c;

            if (subcomponents == null)
                return;

            this.subcomponents = new List<Subcomponent>();
            for (Course_Subcomponent__c subcomponent : subcomponents) {
                this.subcomponents.add(new Subcomponent(subcomponent));
            }
        }

        public Course_Evaluation_Component__c getRecord() {
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c();
            if (String.isNotBlank(this.aggregationType))
                component.Aggregation_Type_for_subcomponents__c = this.aggregationType;
            component.Id = this.componentId;
            if (String.isNotBlank(this.componentName))
                component.Name = this.componentName;
            if (String.isNotBlank(this.courseOfferingId))
                component.Course_Offering__c = this.courseOfferingId;
            if (this.examRequired != null)
                component.Exam_Required__c = this.examRequired;
            if (this.maximumMarks != null)
                component.Maximum_Marks_for_the_Component__c = this.maximumMarks;
            if (this.weightage != null)
                component.Weightage__c = this.weightage;
            if (this.examName != null)
                component.Exam_Name__c = this.examName;
				if (this.examFormat != null) {
					component.Exam_Format__c = this.examFormat;
				}
			if (this.examPattern != null)
                component.Exam_Pattern__c = this.examPattern;
            if (this.toBePlanned != null)
                component.To_Be_Planned__c  = this.toBePlanned;
            if (this.examDurationInMin != null)
                component.Exam_Duration__c  = this.examDurationInMin;
            if (this.remarks != null)
                component.Remarks__c  = this.remarks;
            if (this.DroptheLowest != null)
    			component.Drop_the_Lowest__c = this.DroptheLowest;
            return component;
        }
    }

    public class Subcomponent {
        public Decimal maximumMarks;
        public String subcomponentName;
        public String subcomponentId; // Required for update
        public Decimal weightage;

        public Subcomponent() {
        }

        public Subcomponent(Course_Subcomponent__c subcomponent) {
            this.maximumMarks = subcomponent.Maximum_Marks_for_the_Sub_Component__c;
            this.subcomponentName = subcomponent.Name;
            this.subcomponentId = subcomponent.Id;
            this.weightage = subcomponent.Sub_Component_Weightage__c;
        }

        public Course_Subcomponent__c getRecord() {
            Course_Subcomponent__c subcomponent = new Course_Subcomponent__c();
            if (this.maximumMarks != null)
                subcomponent.Maximum_Marks_for_the_Sub_Component__c = this.maximumMarks;
            if (this.subcomponentName != null)
                subcomponent.Name = this.subcomponentName;
            if (this.subcomponentId != null)
                subcomponent.Id = this.subcomponentId;
            if (this.weightage != null)
                subcomponent.Sub_Component_Weightage__c = this.weightage;

            return subcomponent;
        }
    }

    public class DeleteRequest {
        public String type;
        public List<String> recordIds;
    }

    public class ComponentScore{
        public String componentScoreId;
        public Decimal markObtained;
        public String rcMoodleEnrollmentId;
        public String courseComponentId;
        public List<SubComponentScore> subComponentScores;

        public ComponentScore(){
        }

        public ComponentScore(Component_Scores__c componentScore,List<Component_Scores__c> subComponentScores){
            this.componentScoreId= componentScore.Id;
            this.courseComponentId = componentScore.Component_Name__c;
            this.markObtained= componentScore.Marks_Obtained__c;

            if (subComponentScores == null)
                return;
            
            this.subComponentScores = new List<SubComponentScore>();
            for(Component_Scores__c subComponentScore:subComponentScores){
                this.subComponentScores.add(new SubComponentScore(subComponentScore));
            }
        }

        public Component_Scores__c getRecord(){
            Component_Scores__c componentScore = new Component_Scores__c();
            if (String.isNotBlank(this.componentScoreId))
                componentScore.Id = this.componentScoreId;
            if (String.isNotBlank(this.courseComponentId))
                componentScore.Component_Name__c = this.courseComponentId;
            if (this.markObtained != null)
                componentScore.Marks_Obtained__c = this.markObtained;
          
            return componentScore;
            
        }

    }

    public class SubComponentScore{
        public String subComponentScoreId;
        public String courseEvaluationSubComponent;
        public Decimal SubComponentMarkObtained;
        
        public SubComponentScore(){

        }

        public SubComponentScore(Component_Scores__c subComponetScore){
             this.subComponentScoreId = subComponetScore.Id;
            this.courseEvaluationSubComponent=subComponetScore.Course_Evaluation_Subcomponent__c;
            this.SubComponentMarkObtained = subComponetScore.Sub_Component_Marks_Obtained__c;
        }

        public Component_Scores__c getRecord(){
            Component_Scores__c subComponentScore = new Component_Scores__c();
            if (this.subComponentScoreId !=null)
                subComponentScore.Id= this.subComponentScoreId;
            if (this.courseEvaluationSubComponent !=null)
                subComponentScore.Course_Evaluation_Subcomponent__c = this.courseEvaluationSubComponent;
            if (this.SubComponentMarkObtained !=null)
                subComponentScore.Sub_Component_Marks_Obtained__c = this.SubComponentMarkObtained;

            return subComponentScore;
        }
    }



    public class LetterGradeSetting{
        public String letterGradeId;
        public String letterGradeName;
        public String courseOfferingId;
        public List<LetterGradeRange> letterGradeRanges;

        public LetterGradeSetting(){
        }

        public LetterGradeSetting(Letter_Grade_Setting__c letterGradeSetting,List<Letter_Grading__c> letterGradeRanges){
            this.letterGradeId= letterGradeSetting.Id;
            this.letterGradeName = letterGradeSetting.Name;
            this.courseOfferingId = letterGradeSetting.Course_Offering__c;
            if (letterGradeRanges == null)
                return;
            
            this.letterGradeRanges = new List<LetterGradeRange>();
            for(Letter_Grading__c eachRange:letterGradeRanges){
                this.letterGradeRanges.add(new LetterGradeRange(eachRange));
            }
        }

        public Letter_Grade_Setting__c getRecord(){
            Letter_Grade_Setting__c letterGradeSetting = new Letter_Grade_Setting__c();
            if (String.isNotBlank(this.letterGradeId))
                letterGradeSetting.Id = this.LetterGradeId;
            if (String.isNotBlank(this.letterGradeName))
                letterGradeSetting.Name = this.letterGradeName;
            if (String.isNotBlank(this.courseOfferingId))
                letterGradeSetting.Course_Offering__c= this.courseOfferingId;

            return letterGradeSetting;
            
        }

    }

    public class LetterGradeRange{
        public Decimal gradeStartRange;
        public Decimal gradeEndRange;
        public Decimal gradePoint;
        public String grade;
		public String letterGradeRangeId;

        public LetterGradeRange(){
        }

        public LetterGradeRange(Letter_Grading__c letterGrade){
            this.gradeStartRange= letterGrade.Range_Start__c;
            this.gradeEndRange = letterGrade.Range_End__c;
            this.gradePoint= letterGrade.Grade_Point__c;
            this.grade = letterGrade.Letter_Grade__c;
			this.letterGradeRangeId= letterGrade.Id;
        }

        public Letter_Grading__c getRecord(){
            Letter_Grading__c letterGrade = new Letter_Grading__c();
            if (this.gradeStartRange !=null)
                letterGrade.Range_Start__c = this.gradeStartRange;
            if (this.gradeEndRange !=null)
                letterGrade.Range_End__c = this.gradeEndRange;
            if (this.gradePoint !=null)
                letterGrade.Grade_Point__c = this.gradePoint;
            if (this.grade!=null)
                letterGrade.Letter_Grade__c = this.grade;
			if (this.letterGradeRangeId !=null)
			    letterGrade.Id = this.letterGradeRangeId;

            return letterGrade;
            
        }
    }


	public class CourseConnection{
        public Decimal compositeScore;
        public String finalGrade;
        public String rcMoodleEnrollmentId;
        
        public CourseConnection(){

        }

        public CourseConnection(hed__Course_Enrollment__c courseCon){
            this.compositeScore=courseCon.Component_Final_Score__c;
            this.finalGrade = courseCon.rio_ed__Grade_Value__c;
         
        }

        public hed__Course_Enrollment__c getRecord(){
            hed__Course_Enrollment__c courseCon = new hed__Course_Enrollment__c();
            if (this.compositeScore !=null)
			courseCon.Component_Final_Score__c = this.compositeScore;
            if (this.finalGrade !=null)
			courseCon.rio_ed__Grade_Value__c = this.finalGrade;
        

            return courseCon;
        }
    }
    
    
}