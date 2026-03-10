@isTest
private class RequestWrapperTest {

    @testSetup
    static void setup() {
        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Program Plan with related Terms
        hed__Term__c term1 = new hed__Term__c(Name = 'Term 1',hed__Account__c= acc.Id);
        insert term1;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Program A');
        programPlan.rio_ed__Next_Starting_Term__c = term1.Id;
        insert programPlan;

        // Create Course
        hed__Course__c course = new hed__Course__c(Name = 'Physics',hed__Account__c=acc.Id,hed__Course_ID__c = '102');
        insert course;

        // Create Course Offering
        hed__Course_Offering__c offering = new hed__Course_Offering__c(
            hed__Course__c = course.Id,
            hed__Section_ID__c = 'Sec A',
			hed__Term__c = term1.Id
        );
        insert offering;

        // Create Contact
        Contact contact = new Contact(LastName = 'Student One', Email = 'student@example.com');
        insert contact;

        // Create Program Enrollment
        hed__Program_Enrollment__c enrollment = new hed__Program_Enrollment__c(
            hed__Contact__c = contact.Id,
            hed__Program_Plan__c = programPlan.Id
        );
        insert enrollment;

        // Create Course Connection
        hed__Course_Enrollment__c connection = new hed__Course_Enrollment__c(
            hed__Contact__c = contact.Id,
            hed__Program_Enrollment__c = enrollment.Id
        );
        insert connection;

		Exam_Cycle__c examCycle = new Exam_Cycle__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.Today().addDays(3),
            Term__c = term1.Id,
			Evaluation_Due_Date__c = Date.today().addDays(1)
        );
        insert examCycle;

        // Create Exam
         Exam__c exam = new Exam__c(
			Exam_Name__c = 	'Final Exam',
			Exam_Format__c	= 'Written',
			Exam_Cycle__c = examCycle.Id,
            Exam_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0),
            Question_Paper_Status__c = 'Submitted'
		);
        insert exam;

        // Create Facility
        hed__Facility__c facility = new hed__Facility__c(Name = 'Lab A',hed__Account__c = acc.Id);
        insert facility;

        // Create Facility Booking
        Facility_Booking__c booking = new Facility_Booking__c(
            Exam__c = exam.Id,
            FacilityID__c = facility.Id,
            Start_Date_and_Time__c = DateTime.now(),
            End_Date_and_Time__c = DateTime.now().addHours(2),
            Number_Of_Invigilators_Required__c = 2,
            Inter_Candidate_Spacing__c = 1.5,
			Number_Of_Student_To_Be_Booked__c = 0
        );
        insert booking;

        // Create Exam Connection
        Exam_Connections__c examConn = new Exam_Connections__c(
            Student_Name__c = contact.Id,
            Course_Connection_ID__c = connection.Id,
            Facility_Booking__c = booking.Id
        );
        insert examConn;

        // Create Evaluation
        Evaluation__c eval = new Evaluation__c(
            Exam_ID__c = exam.Id,
            Contact__c = contact.Id,
            Course_Offering__c = offering.Id,
            Reason_For_Rejection__c = 'None',
			Required_Days_for_Evaluation__c = '5'
        );
        insert eval;
    }

    @isTest
    static void testWrappers() {
        List<Exam_Connections__c> examConnections = [
            SELECT Id, Student_Name__r.Id, Student_Name__r.Name, Student_Roll_Number__c,
                   Course_Connection_ID__c
            FROM Exam_Connections__c
        ];
        List<RequestWrapper.ExamWrapper> examWrappers = new List<RequestWrapper.ExamWrapper>{
            new RequestWrapper.ExamWrapper()
        };

        // ExamConnectionsWrapper
        for (Exam_Connections__c e : examConnections) {
            RequestWrapper.ExamConnectionsWrapper wrapper = new RequestWrapper.ExamConnectionsWrapper(e);
            wrapper.courseConnectionId = e.Course_Connection_ID__c;
            wrapper.seatNumber = 12;
            wrapper.getRecord();
        }

        // FacilityBookingWrapper
        Facility_Booking__c booking = [SELECT Id, Exam__c, FacilityID__c, Start_Date_and_Time__c, End_Date_and_Time__c,
                                       Number_Of_Invigilators_Required__c, Inter_Candidate_Spacing__c FROM Facility_Booking__c LIMIT 1];
        RequestWrapper.FacilityBookingWrapper fbWrapper = new RequestWrapper.FacilityBookingWrapper();
        fbWrapper.facilityBookingRecordId = booking.Id;
        fbWrapper.bookedStartDateTime = booking.Start_Date_and_Time__c;
        fbWrapper.bookedEndDateTime = booking.End_Date_and_Time__c;
        fbWrapper.examId = booking.Exam__c;
        fbWrapper.facilityId = booking.FacilityID__c;
        fbWrapper.noOfInvigilators = booking.Number_Of_Invigilators_Required__c;
        fbWrapper.intercandidateSpacing = booking.Inter_Candidate_Spacing__c;
        fbWrapper.getRecord();

        // EvaluatorWrapper
        Evaluation__c eval = [SELECT Id, Exam_ID__c, Contact__r.Name, Contact__r.Email, Contact__c,
                              Course_Offering__c, Course_Offering__r.hed__Section_ID__c,
                              Evaluator_Acceptance_Status__c, Reason_For_Rejection__c FROM Evaluation__c LIMIT 1];
        RequestWrapper.EvaluatorWrapper evalWrapper = new RequestWrapper.EvaluatorWrapper(eval);
        evalWrapper.getRecord();

        // CourseWrapper
        hed__Course_Offering__c offering = [SELECT Id, hed__Course__r.Name, hed__Section_ID__c FROM hed__Course_Offering__c LIMIT 1];
        new RequestWrapper.CourseWrapper(offering);

        // TermWrapper
        hed__Term__c term = [SELECT Id, Name FROM hed__Term__c LIMIT 1];
        new RequestWrapper.TermWrapper(term);

        // BatchWrapper
        hed__Program_Plan__c plan = [SELECT Id, Name FROM hed__Program_Plan__c LIMIT 1];
        new RequestWrapper.BatchWrapper(plan, new List<hed__Term__c>{ term });

        // AccountWrapper
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        new RequestWrapper.AccountWrapper(acc, new List<hed__Program_Plan__c>{ plan });

        // SectionsWrapper
        RequestWrapper.SectionsWrapper sectionWrapper = new RequestWrapper.SectionsWrapper();
        sectionWrapper.courseOfferingId = offering.Id;
        sectionWrapper.section = offering.hed__Section_ID__c;
        sectionWrapper.courseOfferingExamConnectionId = null;

        // FacilitiesWrapper
        RequestWrapper.FacilitiesWrapper facWrap = new RequestWrapper.FacilitiesWrapper();
        facWrap.facilityId = booking.FacilityID__c;
        facWrap.facilityName = 'Lab A';
        facWrap.facilityBookingRecordId = booking.Id;
        facWrap.noOfInvigilators = 2;
        facWrap.effectiveCapacity = 20;
        facWrap.noOfColumns = 5;
        facWrap.noOfRows = 4;
        facWrap.seatsPerBench = '2';
        facWrap.chosen = true;
        facWrap.intercandidateSpacing = 1.5;

        // DocumentWrapper & ContentVersionWrapper
        RequestWrapper.ContentVersionWrapper cv = new RequestWrapper.ContentVersionWrapper();
        cv.title = 'Paper 1';
        cv.versionData = Blob.valueOf('test');
        cv.documentType = 'pdf';
        cv.fileExtension = 'pdf';
        cv.contentDocumentId = '12345';
        cv.order = 1;
        cv.contentVersionId = Id.valueOf('068000000000001');
        cv.alterationRequested = true;

        RequestWrapper.DocumentWrapper doc = new RequestWrapper.DocumentWrapper();
        doc.questionPaperId = Id.valueOf('069000000000001');
        doc.questionPaperName = 'QP1';
        doc.questionPaperStatus = 'Approved';
        doc.examName = 'Midterm';
        doc.examRecordId = examConnections[0].Id;
        doc.examStatus = 'Final';
        doc.submittedBy = 'Instructor';
        doc.reasonForRejection = '';
        doc.additionalDocumentStatus = 'Final';
        doc.contentVersions = new List<RequestWrapper.ContentVersionWrapper>{ cv };

        // ExamWrapperforQuestionPaper
        RequestWrapper.ExamWrapperforQuestionPaper qPaper = new RequestWrapper.ExamWrapperforQuestionPaper();
        qPaper.examName = 'Midterm';
        qPaper.getRecord();

        // MainWrapper
        RequestWrapper.MainWrapper mainWrapper = new RequestWrapper.MainWrapper(1, new List<RequestWrapper.FacilitiesWrapper>{ facWrap }, examConnections, examConnections);
    }
}