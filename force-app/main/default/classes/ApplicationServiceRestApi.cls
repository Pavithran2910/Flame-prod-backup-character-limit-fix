/**
* @description       :
* @author            : ChangeMeIn@UserSettingsUnder.SFDoc
* @group             :
* @last modified on  : 02-29-2024
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@RestResource(urlMapping='/portal/*')
global class ApplicationServiceRestApi {
    private static final String URL_BASE = '/portal/';
    private static final String URL_SAVE = 'save';
    private static final Integer HTTP_SUCCESS = 200;
    private static final Integer HTTP_NOT_FOUND = 404;
    
    private static final String URL_DELETE = 'delete';
    private static final String ERROR_INVALID_APPLICANT_ID = 'Missing applicant Id.';
    
    @HttpPost
    global static void doPost() {
        String requestURI = RestContext.request.requestURI;
        requestURI = requestURI.replace(URL_BASE, '');
        String[] urlParts = requestURI.split('/');
        
        if (urlParts[0] != URL_SAVE) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                        }
            );
            
            return;
        }
        
        if (RestContext.request.requestBody.size() == 0) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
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
        
        ApplicationRequest applicationRequest = (ApplicationRequest) JSON.deserialize(
            RestContext.request.requestBody.toString(),
            ApplicationRequest.class
        );
        
        Savepoint sp = Database.SetSavePoint();
        
        // Saving applicant
        Contact applicantContact;
        if (applicationRequest.applicant != null) {
            applicantContact = applicationRequest.applicant;
            
            Id recordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
                .get('FU-Applicant')
                .getRecordTypeId();
            
            Id FUSIPrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
                .get('FUSIP-Applicant')
                .getRecordTypeId();  
            Id FILrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
                .get('FIL-Applicant')
                .getRecordTypeId(); 
            String accountName = '';          
            List<Contact> conList = [SELECT Id, Name, RecordTypeId FROM Contact WHERE Id =:applicantContact.Id];
            if(conList.isEmpty()){
                if(applicantContact.Program_Interested_In__c == 'FLAME Investment Lab (FIL)'){
                    accountName = 'FIL APPLICANT';
                    applicantContact.RecordTypeId = FILrecordTypeId;
                    
                }
                else if (applicantContact.Program_Interested_In__c == 'Summer Immersion Program'){
                    accountName = 'Applicants Summer Immersion Program';
                    applicantContact.RecordTypeId = FUSIPrecordTypeId;
                }
                Account acc = [SELECT ID FROM Account WHERE Name =: accountName];
                applicantContact.AccountId = acc.ID;
                
            }
            //applicantContact.RecordTypeId = applicantContact.RecordTypeId != null ? applicantContact.RecordTypeId : recordTypeId;
            
            Database.UpsertResult contactUpsertResult = Database.upsert(applicantContact, false);
            
            if (!contactUpsertResult.isSuccess()) {
                List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
                errors.add(getErrorBody('Applicant', contactUpsertResult));
                
                return;
            }
        }
        
        // Saving application
        Id applicationId;
        if (applicationRequest.application != null) {
            applicationId = saveApplicationRecord(applicationRequest, applicantContact);
            if (applicationId == null) {
                Database.rollback(sp);
                return;
            }
        }
        
        if (
            applicationRequest.applicationPrograms != null &&
            applicationRequest.applicationPrograms.size() > 0
        ) {
            if (!saveApplicationProgramRecord(applicationRequest, applicationId)) {
                Database.rollback(sp);
                return;
            }
        }
        
        if (
            applicationRequest.applicantRelations != null &&
            applicationRequest.applicantRelations.size() > 0
        ) {
            if (!saveApplicantRelationsRecord(applicationRequest, applicationId)) {
                Database.rollback(sp);
                return;
            }
        }
        
        // Saving address
        if (applicationRequest.addresses != null && applicationRequest.addresses.size() > 0) {
            if (!saveAddressRecords(applicationRequest, applicationId)) {
                Database.rollback(sp);
                return;
            }
        }
        
        // Saving education history
        if (
            applicationRequest.educationHistories != null &&
            applicationRequest.educationHistories.size() > 0
        ) {
            if (!saveEducationHistories(applicationRequest, applicationId)) {
                Database.rollback(sp);
                return;
            }
        }
        
        // Saving work experience
        if (
            applicationRequest.workExperiences != null &&
            applicationRequest.workExperiences.size() > 0
        ) {
            if (!saveWorkExperiences(applicationRequest, applicationId)) {
                Database.rollback(sp);
                return;
            }
        }
        
        // Saving attachments
        if (applicationRequest.attachments != null && applicationRequest.attachments.size() > 0) {
            if (!saveAttachments(applicationRequest, applicationId)) {
                Database.rollback(sp);
                return;
            }
        }
        
        ApplicationPostResult successResult = new ApplicationPostResult();
        successResult.success = true;
        successResult.contactId = applicantContact != null ? applicantContact.Id : null;
        successResult.applicationId = applicationId;
        successResult.contactEmail = applicantContact != null ? applicantContact.Email : null;
        if (applicationRequest.application != null) {
            String applicationIdForData = applicationId != null
                ? applicationId
                : applicationRequest.application.Id;
            successResult.data = applicationIdForData != null
                ? fetchApplication(applicationIdForData)
                : null;
        }
        RestContext.response.addHeader('Content-Type', 'application/json');
        RestContext.response.statusCode = RestApiUtility.HTTP_SUCCESS;
        RestContext.response.responseBody = Blob.valueOf(JSON.serialize(successResult));
    }
    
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
        
        if (urlParts[0] + '/' + urlParts[1] == 'retrieve/forms') {
            retrieveAvailableForms();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/form') {
            retrieveParticularForm();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/applications') {
            retrieveAllApplications();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/application') {
            retrieveApplication();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/oldApplication') {
            retrieveOldApplication();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/notifications') {
            retrieveNotifications();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/renderingdetails') {
            retrieveRenderingDetails();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/document') {
            retrieveContentVersion();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/allofferletters') {
            retrieveAllOfferletters();
        } else if (urlParts[0] + '/' + urlParts[1] == 'retrieve/documentstatus') {
            retrieveDocumentStatus();
        }
        else {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                        }
            );
        }
    }
    
    @HttpDelete
    global static void doDelete() {
        Map<String, String> objectNameByIdentifier = new Map<String, String>{
            'applicant' => 'Contact',
                'applicantRelations' => 'hed__Relationship__c',
                'addresses' => 'hed__Address__c',
                'educationHistories' => 'hed__Education_History__c',
                'workExperiences' => 'Work_Experience__c',
                'entranceExams' => 'Entrance_Exam__c',
                'englishTests' => 'Entrance_Exam__c',
                'certifications' => 'Additional_Certification__c',
                'application' => 'hed__Application__c',
                'languages' => 'Language__c',
                'task' => 'Task',
                'subjectMarks' => 'Key_Value_Metadata__c'
                };
                    
                    String requestURI = RestContext.request.requestURI;
        requestURI = requestURI.replace(URL_BASE, '');
        String[] urlParts = requestURI.split('/');
        
        if (urlParts[0] != URL_DELETE) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'URL', RestApiUtility.ERROR_URL_INVALID)
                        }
            );
            return;
        }
        
        String type = RestContext.request.params.get('type');
        List<String> recordIds = RestContext.request.params.get('recordIds') != null
            ? RestContext.request.params.get('recordIds').split(',')
            : new List<String>();	
        /*if (RestContext.request.requestBody.size() == 0) {
RestApiUtility.addError(
RestApiUtility.HTTP_BAD_REQUEST,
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

DeleteRequest request = (DeleteRequest) JSON.deserialize(
RestContext.request.requestBody.toString(),
DeleteRequest.class
);

List<String> recordIds = request.recordIds;*/
        
        if (type == 'applicantRelations') {
            List<hed__Relationship__c> relations = [
                SELECT Id, hed__RelatedContact__c
                FROM hed__Relationship__c
                WHERE Id IN :recordIds
            ];
            
            List<Id> relatedContactIds = new List<Id>();
            for (hed__Relationship__c r : relations) {
                relatedContactIds.add(r.hed__RelatedContact__c);
            }
            
            delete relations;
            delete [SELECT Id FROM Contact WHERE Id IN :relatedContactIds];
        } else {
            String objectType = objectNameByIdentifier.get(type);
            delete Database.query('SELECT Id FROM ' + objectType + ' WHERE Id IN :recordIds');
        }
        
        RestApiUtility.ApiResponse successResult = new RestApiUtility.ApiResponse();
        successResult.success = true;
        RestContext.response.statusCode = RestApiUtility.HTTP_SUCCESS;
        RestContext.response.responseBody = Blob.valueOf(JSON.serialize(successResult));
    }
    @Testvisible
    private static Id saveApplicationRecord(
        ApplicationRequest applicationRequest,
        Contact applicant
    ) {
        hed__Application__c applicationRecord = applicationRequest.application;
        system.debug('applicationRecor==d=>'+applicationRecord);
        
        if (applicationRecord != null && String.isBlank(applicationRecord.hed__Applicant__c) && applicant != null) {
            applicationRecord.hed__Applicant__c = applicant.Id;
        }
        else if (
            String.isBlank(applicationRecord.hed__Applicant__c) &&
            applicant == null &&
            applicationRecord.Id == null && applicationRecord==null
        ) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Application',
                        'applicantId',
                        'Missing applicant record Id'
                    )
                        }
            );
            return null;
        }
        system.debug(applicationRecord.Bank_Branch__c);
        Database.UpsertResult applicationUpsertResult = Database.upsert(applicationRecord, false);
        
        if (!applicationUpsertResult.isSuccess()) {
            List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
            errors.add(getErrorBody('Application', applicationUpsertResult));
            
            if (errors.size() > 0) {
                RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
                return null;
            }
        }
        
        return applicationRecord.Id;
    }
    @Testvisible
    private static Boolean saveApplicationProgramRecord(
        ApplicationRequest applicationRequest,
        Id applicationId
    ) {
        set<Id> appProgramIds = new set<Id>();
        List<Application_Program__c> applicationPrograms = applicationRequest.applicationPrograms;
        
        for (Application_Program__c program : applicationPrograms) {
            if(program.Id != null){
                appProgramIds.add(program.Id);
            }
            if (
                String.isBlank(program.Id) &&
                String.isBlank(program.Application__c) &&
                applicationId != null
            ) {
                program.Application__c = applicationId;
            }
            //if(program.Program_Plan__c!= null){
            program.Program_Plan__c = program.Program_Plan__c;
            //}
            
            if (String.isBlank(program.Application__c) && program.Id == null) {
                String targetField = 'hed__Application__c';
                
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Address',
                            targetField,
                            'Missing ' + targetField
                        )
                            }
                );
                return false;
            }
        }
        List<Application_Program__c> appProgramsTobeDeleted = [SELECT Id, Name FROM Application_Program__c WHERE ID NOT IN :appProgramIds AND Application__c =:applicationId];
        if(!appProgramsTobeDeleted.isEmpty()){
            delete appProgramsTobeDeleted;
        }
        
        List<Database.UpsertResult> programUpsertResult = Database.upsert(
            applicationPrograms,
            false
        );
        
        List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
        for (Database.UpsertResult result : programUpsertResult) {
            if (!result.isSuccess()) {
                errors.add(getErrorBody('Application Program', result));
            }
        }
        
        if (errors.size() > 0) {
            RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
            return false;
        }
        
        return true;
    }
    @Testvisible
    private static Boolean saveApplicantRelationsRecord(
        ApplicationRequest applicationRequest,
        Id applicationId
    ) {
        List<Contact> applicantRelations = applicationRequest.applicantRelations;
        List<Contact> nonEmptyApplicantRelations = new List<Contact>();
        for (Contact relation : applicantRelations) {
            if (relation != null && (relation.FirstName != null || relation.LastName != null)) {
                nonEmptyApplicantRelations.add(relation);
            }
        }
        
        for (Contact relation : nonEmptyApplicantRelations) {
            if (
                String.isBlank(relation.Id) &&
                String.isBlank(relation.Application__c) &&
                applicationId != null
            ) {
                relation.Application__c = applicationId;
            }
            relation.recordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
                .get('Relationship')
                .getRecordTypeId();
            if (String.isBlank(relation.Application__c) && relation.Id == null) {
                String targetField = 'hed__Application__c';
                
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Relation',
                            targetField,
                            'Missing ' + targetField
                        )
                            }
                );
                
                return false;
            }
        }
        
        List<Database.UpsertResult> addressUpsertResult = Database.upsert(
            nonEmptyApplicantRelations,
            false
        );
        
        List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
        for (Database.UpsertResult result : addressUpsertResult) {
            if (!result.isSuccess()) {
                errors.add(getErrorBody('Address', result));
            }
        }
        
        if (errors.size() > 0) {
            RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
            return false;
        }
        
        return true;
    }
    @Testvisible
    private static Boolean saveAddressRecords(
        ApplicationRequest applicationRequest,
        Id applicationId
    ) {
        List<hed__Address__c> addresses = applicationRequest.addresses;
        
        for (hed__Address__c address : addresses) {
            if (
                String.isBlank(address.Id) &&
                String.isBlank(address.Application__c) &&
                applicationId != null
            ) {
                address.Application__c = applicationId;
            }
            
            if (String.isBlank(address.Application__c) && address.Id == null) {
                String targetField = 'hed__Application__c';
                
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Address',
                            targetField,
                            'Missing ' + targetField
                        )
                            }
                );
                return false;
            }
        }
        system.debug('addresses-->'+addresses);
        List<Database.UpsertResult> addressUpsertResult = Database.upsert(addresses, false);
        
        List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
        for (Database.UpsertResult result : addressUpsertResult) {
            if (!result.isSuccess()) {
                errors.add(getErrorBody('Address', result));
            }
        }
        
        if (errors.size() > 0) {
            RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
            return false;
        }
        
        return true;
    }
    @Testvisible
    private static Boolean saveEducationHistories(
        ApplicationRequest applicationRequest,
        Id applicationId
    ) {
        List<hed__Education_History__c> histories = applicationRequest.educationHistories;
        
        for (hed__Education_History__c history : histories) {
            if (
                String.isBlank(history.Id) &&
                String.isBlank(history.Application__c) &&
                String.isNotBlank(applicationId)
            ) {
                history.Application__c = applicationId;
            }
            
            if (String.isBlank(history.Application__c) && history.Id == null) {
                String targetField = 'Application__c';
                
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Education History',
                            targetField,
                            'Missing ' + targetField
                        )
                            }
                );
                return false;
            }
        }
        
        List<Database.UpsertResult> educationUpsertResult = Database.upsert(histories, false);
        
        List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
        for (Database.UpsertResult result : educationUpsertResult) {
            if (!result.isSuccess()) {
                errors.add(getErrorBody('Education History', result));
            }
        }
        
        if (errors.size() > 0) {
            RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
            return false;
        }
        return true;
    }
    @Testvisible
    private static Boolean saveWorkExperiences(
        ApplicationRequest applicationRequest,
        Id applicationId
    ) {
        List<Work_Experience__c> workExperienceRecords = applicationRequest.workExperiences;
        
        for (Work_Experience__c record : workExperienceRecords) {
            if (String.isBlank(record.Id) && String.isNotBlank(applicationId)) {
                record.Application__c = applicationId;
            }
            
            if ((String.isBlank(record.Application__c)) && record.Id == null) {
                String targetField = 'Application__c';
                
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Work Experience',
                            targetField,
                            'Missing ' + targetField
                        )
                            }
                );
                return false;
            }
        }
        
        List<Database.UpsertResult> experienceUpsertResult = Database.upsert(
            workExperienceRecords,
            false
        );
        
        List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
        for (Database.UpsertResult result : experienceUpsertResult) {
            if (!result.isSuccess()) {
                errors.add(getErrorBody('Work Experience', result));
            }
        }
        
        if (errors.size() > 0) {
            RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
            return false;
        }
        
        return true;
    }
    @Testvisible
    private static Boolean saveAttachments(
        ApplicationRequest applicationRequest,
        Id applicationId
    ) {
        System.debug('inside save attach---');
        List<ApplicationRequest.AttachmentWrapper> attachmentWrappers = applicationRequest.attachments;
        List<ContentVersion> attachmentRecords = new List<ContentVersion>();
        List<ContentDocumentLink> documentLink = new List<ContentDocumentLink>();
        List<Document_Checklist__c> documentChecklistsToUpdate = new List<Document_Checklist__c>();
        
        String appId = String.isNotBlank(applicationId)
            ? applicationId
            : attachmentWrappers[0].parentId;
        
        Map<String, Document_Checklist__c> checklistByType = new Map<String, Document_Checklist__c>();
        for (Document_Checklist__c checklist : [
            SELECT Id, Submitted_File_Id__c, Submitted_File_Name__c, Document_Type__c, File_Type__c,Status__c
            FROM Document_Checklist__c
            WHERE Application__c = :appId
        ]) {
            checklistByType.put(checklist.Document_Type__c, checklist);
        }
        
        System.debug('checklistByType:::' + checklistByType);
        
        for (ApplicationRequest.AttachmentWrapper wrapper : attachmentWrappers) {
            if (String.isBlank(wrapper.parentId) && String.isNotBlank(applicationId)) {
                wrapper.parentId = appId;
            }
            
            if (String.isBlank(wrapper.parentId)) {
                RestApiUtility.addError(
                    RestApiUtility.HTTP_BAD_REQUEST,
                    new List<RestApiUtility.ErrorBody>{
                        new RestApiUtility.ErrorBody(
                            'Attachment',
                            'applicationId',
                            'Missing application record Id'
                        )
                            }
                );
                return false;
            }
            
            ContentVersion v = wrapper.getRecord();
            attachmentRecords.add(v);
        }
        
        List<Database.UpsertResult> attachmentUpsertResult = Database.upsert(
            attachmentRecords,
            false
        );
        
        Set<Id> versionIds = new Set<Id>();
        for (ContentVersion c : attachmentRecords) {
            if (c.Id != null) {
                versionIds.add(c.Id);
            }
        }
        
        List<ContentVersion> savedAttachment = [
            SELECT Id, Title, ContentDocumentId, MIME_Type__c, PathOnClient
            FROM ContentVersion
            WHERE Id IN :versionIds
        ];
        
        List<RestApiUtility.ErrorBody> errors = new List<RestApiUtility.ErrorBody>();
        for (Integer i = 0; i < attachmentUpsertResult.size(); i++) {
            if (!attachmentUpsertResult[i].isSuccess()) {
                errors.add(getErrorBody('Attachment', attachmentUpsertResult[i]));
            } else {
                ContentDocumentLink contentlink = new ContentDocumentLink();
                contentlink.LinkedEntityId = attachmentWrappers[i].parentId;
                contentlink.contentdocumentid = savedAttachment[i].ContentDocumentId;
                contentlink.ShareType = 'V';
                documentLink.add(contentlink);
                
                System.debug('savedAttachment[i].Title:::' + savedAttachment[i].Title);
                Integer underscoreIndex = savedAttachment[i].Title.indexOf('_');
                String title = underscoreIndex != -1 ? savedAttachment[i].Title.substring(underscoreIndex + 1) : savedAttachment[i].Title;
      			System.debug('title is :::' + title);
                System.debug('checklistByType.get(savedAttachment[i].Title:::' + checklistByType.get(title));
                
                //if(checklistByType.get(savedAttachment[i].Title) == null) continue;
                if(checklistByType.get(title) == null) continue;
                //Document_Checklist__c checklist = checklistByType.get(savedAttachment[i].Title);
                Document_Checklist__c checklist = checklistByType.get(title);
                system.debug('checklist==>'+checklist);
                system.debug('savedAttachment[i].Id==>'+savedAttachment[i].Id);
                checklist.Submitted_File_Id__c = savedAttachment[i].Id;
                checklist.Submitted_File_Name__c = savedAttachment[i].PathOnClient;
                checklist.File_Type__c = savedAttachment[i].MIME_Type__c;
                checklist.Status__c = 'Pending Review';
                system.debug('checklist==>'+checklist);
                documentChecklistsToUpdate.add(checklist);
            }
        }
        
        insert documentLink;
        update documentChecklistsToUpdate;
        
        if (errors.size() > 0) {
            RestApiUtility.addError(RestApiUtility.HTTP_BAD_REQUEST, errors);
            return false;
        }
        
        return true;
    }
    @Testvisible
    private static void retrieveDocumentStatus() {
        RestRequest request = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String applicantid = paramsMap.get('applicantid');
        
        if (String.isBlank(applicantid)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody(
                        'Attachment',
                        'applicationId',
                        'Missing application record Id'
                    )
                        }
            );
            return ;
        }
        
        List<ApplicationResponse.DocumentStatus> responseWrappers = new List<ApplicationResponse.DocumentStatus>();
        Map<String, Object> returnMap = new Map<String, Object>();
        Set<String> docChecklistParentIds = new Set<String>();
        Set<String> applicationStatuses = new Set<String>();
        Map<String, List<Document_Checklist__c>> docChecklistsByParentId = new Map<String, List<Document_Checklist__c>>();
        
        List<hed__Application__c> applications = [
            SELECT
            Id,
            Name,
            k42_Academic_Application__c,k42_Academic_Application__r.Form_Title__c,
            hed__Application_Status__c,
            hed__Applying_To__r.Name
            FROM hed__Application__c
            WHERE hed__Applicant__c = :applicantid
        ];
        
        for (hed__Application__c application : applications) {
            docChecklistParentIds.add(application.Id);
        }
        
        List<Document_Checklist__c> docChecklists = [
            SELECT
            Id,
            Application__c,
            Document_Type__c,
            Document_Requirement__c,
            Expiry_Date__c,
            Status__c,
            Submitted_File_Name__c,
            Submitted_File_Id__c,
            Submitted_File_Type__c,Document_Checklist__r.Document_Template_Id__c,
            Application_Status__c,Reject_Reason__c
            FROM Document_Checklist__c
            WHERE Application__c != NULL AND Application__c IN :docChecklistParentIds
        ];
        
        for (Document_Checklist__c docChecklist : docChecklists) {
            if (docChecklist.Application__c != null) {
                if (!docChecklistsByParentId.containsKey(docChecklist.Application__c)) {
                    docChecklistsByParentId.put(
                        docChecklist.Application__c,
                        new List<Document_Checklist__c>()
                    );
                }
                docChecklistsByParentId.get(docChecklist.Application__c).add(docChecklist);
            }
        }
        
        for (hed__Application__c app : applications) {
            Set<String> applicationSpecificDocumentTypes = new Set<String>();
            ApplicationResponse.DocumentStatus documentSatus = new ApplicationResponse.DocumentStatus();
            documentSatus.applicationId = app.Id;
            documentSatus.applicationName = app.Name;
            documentSatus.applicationProgramName = app.k42_Academic_Application__r.Form_Title__c;
            documentSatus.applicationStatus = app.hed__Application_Status__c;
            documentSatus.documents = new List<ApplicationResponse.DocumentWrapper>();
            documentSatus.applicationCheckList = new List<ApplicationResponse.DocumentChecklistWrapper>();
            
            if (docChecklistsByParentId.containsKey(app.Id)) {
                for (Document_Checklist__c docChecklist : docChecklistsByParentId.get(app.Id)) {
                    if (docChecklist.Status__c == 'Not Uploaded' || docChecklist.Status__c == 'Rejected') {
                        documentSatus.applicationCheckList.add(
                            new ApplicationResponse.DocumentChecklistWrapper(docChecklist)
                        );
                    } else {
                        documentSatus.documents.add(
                            new ApplicationResponse.DocumentWrapper(docChecklist)
                        );
                    }
                }
            }
            
            responseWrappers.add(documentSatus);
        }
        
        createSuccessGetResponse(responseWrappers);
    }
    
    public static void retrieveAllApplications() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String contactId = paramsMap.get('applicantid');
        
        if (String.isBlank(contactId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'applicantid', ERROR_INVALID_APPLICANT_ID)
                        }
            );
            
            return;
        }
        
        String query =
            'Select hed__Application_Status__c,Application_Number__c,Department__c, Sub_Status__c, Current_Step__c,(SELECT Id, Program_Plan__c,Program_Plan__r.Batch__c,Program_Plan__r.Intake__c, Program_Plan__r.hed__Account__r.Name FROM Application_Programs__r), Are_You_A_FU_Student__c, Applied_Programs__c, Name, k42_Academic_Application__r.Form_Title__c,k42_Academic_Application__r.Is_Active__c, k42_Academic_Application__r.Instructions__c, k42_Academic_Application__r.Declaration__c, k42_Academic_Application__r.Total_Steps__c, hed__Applicant__c, k42_Academic_Application__r.End_Date__c, k42_Academic_Application__r.Intake__c ' +
            'From hed__Application__c Where hed__Applicant__c =:contactId';
        
        List<hed__Application__c> allApps = Database.query(query);
        
        RestApiUtility.createSuccessGetResponse(allApps);
    }
    @Testvisible
    private static void retrieveOldApplication() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String applicationId = paramsMap.get('applicationid');
        
        hed__Application__c app = [
            SELECT k42_Academic_Application__r.Department__c, hed__Applicant__c
            FROM hed__Application__c
            WHERE Id = :applicationId
        ];
        
        List<hed__Application__c> apps = [
            SELECT Id
            FROM hed__Application__c
            WHERE
            hed__Applicant__c = :app.hed__Applicant__c
            AND k42_Academic_Application__r.Department__c = :app.k42_Academic_Application__r.Department__c
            AND hed__Application_Status__c != 'Application Incomplete'
            ORDER BY createdDate DESC
        ];
        
        if (apps.isEmpty()) {
            RestApiUtility.createSuccessGetResponse(null);
            return;
        }
        
        Map<String, Object> returnMap = fetchApplication(apps[0].Id);
        hed__Application__c fetchedApp = (hed__Application__c) returnMap.get('application');
        //fetchedApp.field = null;
        fetchedApp.Cheque_Number__c  = null;
        fetchedApp.Cheque_Drawn_On__c   = null;
        fetchedApp.Cheque_Received__c   = null;
        fetchedApp.Cheque_Date__c   = null;
        fetchedApp.Cheque_Status__c   = null;
        fetchedApp.Id = applicationId;
        fetchedApp.Current_Step__c = '0';
        fetchedApp.hed__Application_Status__c = 'Application Incomplete';
        returnMap.put('application', fetchedApp);
        
        RestApiUtility.createSuccessGetResponse(returnMap);
    }
    @Testvisible
    private static void retrieveApplication() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String applicationId = paramsMap.get('applicationid');
        
        if (String.isBlank(applicationid)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'applicationid', 'Missing application Id.')
                        }
            );
            
            return;
        }
        
        Map<String, Object> returnMap = fetchApplication(applicationId);
        RestApiUtility.createSuccessGetResponse(returnMap);
    }
    @Testvisible
    private static void retrieveNotifications() {
        RestRequest request = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String applicantid = paramsMap.get('applicantid');
        
        if (String.isBlank(applicantid)) {
            RestApiUtility.addError(
                HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'applicantid', 'Missing applicant Id.')
                        }
            );
            
            return;
        }
        
        List<ApplicationResponse.NotificationWrapper> responseWrappers = new List<ApplicationResponse.NotificationWrapper>();
        
        List<String> allFields = new List<String>(ApplicationPortalDomain.FIELDS_NOTIFICATION);
        Set<Id> applicationIds = new Set<Id>();
        
        String query =
            'SELECT ' +
            String.join(allFields, ', ') +
            ' FROM Notification__c WHERE Active__c = True AND (Applicant__c = :applicantid OR Operation__c = \'default\') ORDER BY Priority__c';
        
        for (Notification__c n : Database.query(query)) {
            if (
                (n.Application__c != null && !applicationIds.contains(n.Application__c)) ||
                (n.Operation__c == 'default')
            ) {
                if (n.Operation__c != 'default') {
                    applicationIds.add(n.Application__c);
                }
                
                responseWrappers.add(new ApplicationResponse.NotificationWrapper(n));
            }
        }
        
        createSuccessGetResponse(responseWrappers);
    }
    
    public static void retrieveContentVersion() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String documentId = paramsMap.get('docid');
        
        if (String.isBlank(documentId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'docid', 'Missing document Id.')
                        }
            );
            
            return;
        }
        
        List<ContentVersion> documents = [
            SELECT VersionData
            FROM ContentVersion
            WHERE Id = :documentId
        ];
        
        if (documents.isEmpty()) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_BAD_REQUEST,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'Query Param', 'Document does not exist')
                        }
            );
            
            return;
        }
        system.debug('documents[0].VersionData-->'+documents[0].VersionData);
        RestApiUtility.createSuccessGetResponse(documents[0].VersionData);
    }
    @Testvisible
    private static Map<String, Object> fetchApplication(String applicationId) {
        Map<String, Object> returnMap = new Map<String, Object>();
        
        List<String> allFields = FieldSetSelector.getFieldsFromFieldSet(
            hed__Application__c.getSObjectType()
        );
        
        // Retrieve application
        String query =
            'SELECT ' +
            String.join(allFields, ', ') +
            ',hed__Applicant__c,hed__Applicant__r.Phone, hed__Applicant__r.Salutation,k42_Academic_Application__r.Declaration__c, hed__Applicant__r.Email,hed__Applicant__r.Qualification_Others__c,hed__Applicant__r.LinkedIn_Profile__c,  hed__Applicant__r.FirstName,hed__Applicant__r.Middle_Name__c,hed__Applicant__r.Total_Family_Income__c, hed__Applicant__r.LastName,hed__Applicant__r.hed__Preferred_Email__c, hed__Applicant__r.Aadhaar_Number__c,hed__Applicant__r.hed__Gender__c,hed__Applicant__r.Twitter_Handle__c,hed__Applicant__r.hed__AlternateEmail__c, hed__Applicant__r.Professional_Email__c, hed__Applicant__r.Graduation_University__c ,hed__Applicant__r.Qualification_Country__c , hed__Applicant__r.Highest_Qualification__c,hed__Applicant__r.Birthdate,(SELECT Id, Program_Plan__c, Program_Plan__r.Name, Program_Plan__r.Batch__c,Program_Plan__r.Intake__c, Program_Plan__r.hed__Account__r.Name FROM Application_Programs__r) From hed__Application__c Where Id =:applicationId';
        
        List<hed__Application__c> allApps = Database.query(query);
        
        hed__Application__c app = allApps[0];
        returnMap.put('application', app);
        returnMap.put('applicationPrograms', app.Application_Programs__r);
        returnMap.put('applicant', app.hed__Applicant__r);
        
        // Retrieve relationships
        allFields = FieldSetSelector.getFieldsFromFieldSet(Contact.getSObjectType());
        query =
            'SELECT ' +
            String.join(allFields, ', ') +
            ' FROM Contact WHERE Application__c = :applicationId';
        returnMap.put('applicantRelations', Database.query(query));
        
        // Retrieve education history
        allFields = FieldSetSelector.getFieldsFromFieldSet(
            hed__Education_History__c.getSObjectType()
        );
        query =
            'SELECT ' +
            String.join(allFields, ', ') +
            ' FROM hed__Education_History__c WHERE Application__c = :applicationId';
        returnMap.put('educationHistories', Database.query(query));
        
        // Retrieve work experience
        allFields = FieldSetSelector.getFieldsFromFieldSet(Work_Experience__c.getSObjectType());
        query =
            'SELECT ' +
            String.join(allFields, ', ') +
            ' FROM Work_Experience__c WHERE Application__c = :applicationId';
        returnMap.put('workExperiences', Database.query(query));
        
        // Retrieve addresses
        query = 'SELECT Id, hed__Address_Type__c, hed__MailingCity__c,hed__MailingStreet2__c,hed__MailingPostalCode__c, hed__MailingCountry__c, hed__MailingState__c, hed__MailingStreet__c,Is_Current_Address_Same_As_Permanent__c FROM hed__Address__c WHERE Application__c = :applicationId';
        returnMap.put('addresses', Database.query(query));
        
        // Retrieve attachments
        List<Document_Checklist__c> documents = [
            SELECT
            Id,
            Document_Type__c,
            Document_Requirement__c,
            Template__c,
            Submitted_File_Id__c,
            Submitted_File_Name__c,Document_Checklist__c,Document_Checklist__r.Template__c,Document_Checklist__r.Document_Template_Id__c,
            Status__c,Application_Status__c ,
            File_Type__c
            FROM Document_Checklist__c 
            WHERE Application__c = :applicationId AND (Application_Status__c  = 'Application Incomplete' OR Application_Status__c  = 'Application Completed')
        ];
        returnMap.put('attachments', documents);
        
        return returnMap;
    }
    @Testvisible
    private static void retrieveAllOfferletters() {
        RestRequest req = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String contactId = paramsMap.get('applicantid');
        
        List<String> allFields = FieldSetSelector.getFieldsFromFieldSet(
            hed__Application__c.getSObjectType()
        );
        
        String query =
            'Select k42_Academic_Application__r.Form_Title__c, ' +
            String.join(allFields, ', ') +
            ' From hed__Application__c Where hed__Applicant__c =:contactId';
        
        List<hed__Application__c> allApps = Database.query(query);
        Map<Id, hed__Application__c> allRelatedApplications = new Map<Id, hed__Application__c>(
            allApps
        );
        List<String> appIds = new List<String>();
        for (Id appRec : allRelatedApplications.keySet()) {
            appIds.add(appRec);
        }
        List<ApplicationToOfferLeterWrapper> attchmentWrappers = new List<ApplicationToOfferLeterWrapper>();
        
        Map<Id, List<ContentVersion>> recordIdToContentListMap = getContentVersionListBasedOnRecordIds(
            appIds
        );
        
        for (Id appId : recordIdToContentListMap.keySet()) {
            List<ContentVersion> relatedCV = recordIdToContentListMap.get(appId);
            for (ContentVersion v : relatedCV) {
                if (v.Title.contains('Offer_Letter')) {
                    attchmentWrappers.add(
                        new ApplicationToOfferLeterWrapper(allRelatedApplications.get(appId), v)
                    );
                }
            }
        }
        Map<String, Object> returnMap = new Map<String, Object>();
        returnMap.put('attachments', attchmentWrappers);
        
        RestApiUtility.createSuccessGetResponse(returnMap);
    }
    
    public static Map<Id, List<ContentVersion>> getContentVersionListBasedOnRecordIds(
        List<String> recordIds
    ) {
        List<ContentDocumentLink> contentLink = [
            SELECT Id, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :recordIds
        ];
        
        List<String> contentdocIdList = new List<String>();
        Map<Id, Id> conDocToLinkedId = new Map<Id, Id>();
        
        for (ContentDocumentLink con : contentLink) {
            contentdocIdList.add(con.ContentDocumentId);
            conDocToLinkedId.put(con.ContentDocumentId, con.LinkedEntityId);
        }
        Map<Id, List<ContentVersion>> recordIdToContentListMap = new Map<Id, List<ContentVersion>>();
        List<ContentVersion> contentVersionList = [
            SELECT Id, Title, PathOnClient, Status__c, VersionData, ContentDocumentId, MIME_Type__c
            FROM ContentVersion
            WHERE ContentDocumentId IN :contentdocIdList
            ORDER BY CreatedDate DESC
        ];
        for (ContentVersion cv : contentVersionList) {
            if (conDocToLinkedId.containsKey(cv.ContentDocumentId)) {
                Id linkedIdVal = conDocToLinkedId.get(cv.ContentDocumentId);
                if (!recordIdToContentListMap.containsKey(linkedIdVal)) {
                    recordIdToContentListMap.put(linkedIdVal, new List<ContentVersion>{ cv });
                }
            }
        }
        return recordIdToContentListMap;
    }
    @Testvisible
    private static void retrieveAvailableForms() {
        List<ApplicationRequest.ApplicationForm> responseWrappers = new List<ApplicationRequest.ApplicationForm>();
        Map<String, Object> returnMap = new Map<String, Object>();
        Map<String, String> paramsMap = RestContext.request.params;
        //String applicantEmail = paramsMap.get('applicantemail');
        string applicantEmail = [SELECT Id, Name, Email FROM Contact WHERE Id = :paramsMap.get('applicantid') LIMIT 1].Email;
        responseWrappers = getApplicationForms('',applicantEmail);
        
        RestApiUtility.createSuccessGetResponse(responseWrappers);
    }
    @Testvisible
    private static void retrieveParticularForm() {
        List<ApplicationRequest.ApplicationForm> responseWrappers = new List<ApplicationRequest.ApplicationForm>();
        
        Map<String, String> paramsMap = RestContext.request.params;
        String formId = paramsMap.get('formid');
        
        if (String.isBlank(formId)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'formid', 'Missing form Id.')
                        }
            );
            
            return;
        }
        
        responseWrappers = getApplicationForms(formId,'');
        
        ApplicationRequest.ApplicationForm responseWrapper = responseWrappers.size() > 0
            ? responseWrappers[0]
            : null;
        RestApiUtility.createSuccessGetResponse(responseWrapper);
    }
    @Testvisible
    private static List<ApplicationRequest.ApplicationForm> getApplicationForms(String formId,string applicantEmail) {
        List<ApplicationRequest.ApplicationForm> responseWrappers = new List<ApplicationRequest.ApplicationForm>();
        
        List<String> allFields = FieldSetSelector.getFieldsFromFieldSet(
            k42_Academic_Applications__c.getSObjectType()
        );
        
        String query =
            'SELECT Id, Name, Form_Title__c, Intake__c, Department__c, End_Date__c,No_of_Applications__c, Is_Active__c, Max_Program_Selection__c,Instructions__c,Declaration__c, Program_Selection_Criteria__c, Start_Date__c, RecordType.Name,Additional_Access_Email_IDs__c, ' +
            '(SELECT Id, Program_Plan__r.Name,Program_Plan__r.hed__Start_Date__c ,Program_Plan__r.hed__End_Date__c, Program_Plan__r.hed__Account__r.Name,Program_Plan__r.Batch__c,Program_Plan__r.Intake__c,Program_Plan__r.hed__Account__r.Parent.Name,Program_Plan__r.hed__Account__r.ParentId, Program_Plan__r.hed__Account__r.Basket__c FROM Application_Form_Programs__r)' +
            (String.isNotBlank(formId) ? ', Form_Metadata__c ' : '') +
            ' FROM k42_Academic_Applications__c ';
        
        if (String.isNotBlank(formId)) {
            query += 'WHERE Id = :formId';
            //} ) {
            //query += ' WHERE Additional_Access_Email_IDs__c LIKE \'%' + applicantEmail + '%\'';
        } else if (String.isBlank(applicantEmail)){
            query+= 'WHERE End_Date__c >= TODAY AND is_Active__c  = true';
        }
        query += ' ORDER BY Start_Date__c ASC';
        
        List<k42_Academic_Applications__c> applicationForms = Database.query(query);
        
        for (k42_Academic_Applications__c form : applicationForms) {
            ApplicationRequest.ApplicationForm appForm = new ApplicationRequest.ApplicationForm(
                form
            );
            
            if (String.isNotBlank(formId)) {
                appForm.formMetadata = form.Form_Metadata__c;
                responseWrappers.add(appForm);
            }else if(applicantEmail != null && form.Additional_Access_Email_IDs__c != null){
                if(form.Additional_Access_Email_IDs__c.contains(applicantEmail)){
                    responseWrappers.add(appForm);  
                }
            }
            else if(form.End_Date__c >= system.TODAY() && form.is_Active__c  == true){
                responseWrappers.add(appForm);
            }
            
        }
        
        return responseWrappers;
    }
    @Testvisible
    private static void retrieveRenderingDetails() {
        RestRequest request = RestContext.request;
        Map<String, String> paramsMap = RestContext.request.params;
        String applicantid = paramsMap.get('applicantid');
        
        if (String.isBlank(applicantid)) {
            RestApiUtility.addError(
                RestApiUtility.HTTP_NOT_FOUND,
                new List<RestApiUtility.ErrorBody>{
                    new RestApiUtility.ErrorBody('HTTP', 'formid', 'Missing form Id.')
                        }
            );
            
            return;
        }
        
        PortalRenderingDetails responseWrapper = new PortalRenderingDetails();
        List<hed__Application__c> applications = [
            SELECT
            Id,
            hed__Application_Status__c,
            Sub_Status__c,Department__c,
            (SELECT Id FROM Document_Checklists__r),
            (SELECT Id FROM Fee_Assignments__r)
            FROM hed__Application__c
            WHERE hed__Applicant__c = :applicantid
        ];
        if (applications.isEmpty()) {
            RestApiUtility.createSuccessGetResponse(responseWrapper);
            
            return;
        }
        for (hed__Application__c app : applications) {
            if (!app.Document_Checklists__r.isEmpty()) {
                responseWrapper.renderDocuments = 'true';
            }
            
            if (!app.Fee_Assignments__r.isEmpty() && app.Sub_Status__c == 'Shortlisted' && app.Department__c != 'FLAME Investment Lab') {
                responseWrapper.renderFeePayment = 'true';
            }
            
            if (app.hed__Application_Status__c == 'Offer Letter') {
                responseWrapper.renderOfferLetter = 'true';
            }
            if (app.hed__Application_Status__c == 'Withdrawal') {
                responseWrapper.renderWithdrawal = 'true';
            }
        }
        RestApiUtility.createSuccessGetResponse(responseWrapper);
    }
    
    private static RestApiUtility.ErrorBody getErrorBody(
        String targetObject,
        Database.UpsertResult result
    ) {
        return new RestApiUtility.ErrorBody(
            targetObject,
            String.join(result.getErrors()[0].getFields(), ', '),
            result.getErrors()[0].getMessage()
        );
    }
    
    public class ApplicationPostResult extends RestApiUtility.ApiResponse {
        public String applicationId;
        public String contactId;
        public String contactEmail;
        public Map<String, Object> data;
    }
    public static void createSuccessGetResponse(List<Object> responseWrapper) {
        Map<String, Object> returnMap = new Map<String, Object>();
        returnMap.put('data', responseWrapper);
        returnMap.put('success', true);
        RestContext.response.addHeader('Content-Type', 'application/json');
        RestContext.response.statusCode = HTTP_SUCCESS;
        RestContext.response.responseBody = Blob.valueOf(JSON.serialize(returnMap));
    }
    
    public virtual class ApplicationResult {
        public Boolean success;
        public List<ErrorBody> errorMessages;
    }
    
    public class ApplicationGetResponse extends RestApiUtility.ApiResponse {
        public String data;
    }
    
    public class ErrorBody {
        public String targetObject;
        public String targetField;
        public String errorMessage;
        
        public ErrorBody(String targetObject, String targetField, String errorMessage) {
            this.targetObject = targetObject;
            this.targetField = targetField;
            this.errorMessage = errorMessage;
        }
    }
    
    public class DeleteRequest {
        public String type{get;set;}
        public List<String> recordIds{get;set;}
    }
    
    public class PortalRenderingDetails {
        public String renderApplications{get;set;}
        public String renderFeePayment{get;set;}
        public String renderOfferLetter{get;set;}
        public String renderQuestionnaire{get;set;}
        public String renderDocuments{get;set;}
        public String renderInterview{get;set;}
        public String renderWithdrawal{get;set;}
    }
    
    
    public class ApplicationToOfferLeterWrapper {
        public ApplicationRequest.AttachmentWrapper attachment{get;set;}
        public hed__Application__c application{get;set;}
        public ApplicationToOfferLeterWrapper(ContentVersion c) {
        }
        public ApplicationToOfferLeterWrapper(hed__Application__c application, ContentVersion c) {
            this.attachment = new ApplicationRequest.AttachmentWrapper(c);
            this.application = application;
        }
    }
    
    public static void testCoverage(){}
}