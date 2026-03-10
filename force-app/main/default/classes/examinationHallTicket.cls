/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 11-30-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public class examinationHallTicket {
	public Contact con { get; set; }
	public hed__Program_Enrollment__c progEnroll { get; set; }
	public Exam_Connections__c examConn { get; set; }
	public Exam__c ex { get; set; }
	public String timeValue { get; set; }
	public String dateValue { get; set; }
	public String cycle { get; set; }
	public String term { get; set; }
    public String url {get; set;}
	public List<Exam_Connections__c> examConnectionList { get; set; }
    public List<rio_ed__PE_Pathway_Status__c> semester{get; set;}

	public examinationHallTicket(ApexPages.StandardController controller) {
		String contactId = ApexPages.currentPage().getParameters().get('contactId');

		examConnectionList = [
			SELECT
				Id,
				Exam_Type__c,
				Student_Name__r.Name,
            	Student_Name__r.Contact_Photo_Url__c,
				Student_Roll_Number__c,
				Exam_Name__r.Exam_Date__c,
				Exam_Name__r.Start_Date__c,
            	Exam_Name__r.End_Time__c,
				Exam_Name__r.Start_Time__c,
				Exam_Name__r.Mode_of_Exam__c,
				Exam_Name__r.Exam_Format__c,
				Exam_Name__r.Course_Evaluation_Component__r.Course_Offering__r.Academic_Year__c,
				Exam_Name__r.Duration__c,
				Exam_Name__r.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Program_Plan__r.Batch__c,
				Exam_Name__r.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Name,
				Exam_Name__r.Course_Evaluation_Component__r.Course_Offering__r.hed__Course__r.redu_Transcript_Course_Name__c,
				Exam_Name__r.Exam_Name__c,
            	Course_Connection_ID__r.hed__Program_Enrollment__r.hed__Account__r.Name,
            	Course_Connection_ID__r.hed__Program_Enrollment__r.hed__Program_Plan__r.Name,
            	Course_Connection_ID__r.hed__Course_Offering__r.hed__Course__r.Name,
				Eligibility_Status__c,
				Exam_Name__r.Course_Code__c,
				Student_Name__r.CVUE_Student_Number__c,
				Exam_Name__r.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Program_Plan__r.hed__Start_Date__c,
				Exam_Name__r.Course_Evaluation_Component__r.Course_Offering__r.hed__Term__r.Program_Plan__r.hed__End_Date__c,
				Facility_Booking__r.FacilityID__r.Name,
				Exam_Name__r.Exam_Cycle__r.Start_Date__c,
            	Facility_Booking__r.Start_Date_and_Time__c,
            	Facility_Booking__r.End_Date_and_Time__c
			FROM Exam_Connections__c
			WHERE
				Student_Name__r.Id = :contactId
				AND Exam_Name__r.Is_Published__c = TRUE
				AND Exam_Name__r.Exam_Cycle__r.Start_Date__c < YESTERDAY 
				AND Exam_Name__r.Exam_Cycle__r.End_Date__c > TOMORROW
				AND (  Eligibility__c = 'Eligible' OR Eligibility_Status__c = 'Eligible' )
		];
        
        if(!examConnectionList.isEmpty()){
        semester = [
            SELECT 
            	rio_ed__My_Term__c,rio_ed__Term__r.redu_Transcript_Year__c,Ken_Term__c,redu_Term_Number_Transcript__c
            FROM rio_ed__PE_Pathway_Status__c
            WHERE
            	rio_ed__Program_Enrollment__c =: examConnectionList[0].Course_Connection_ID__r.hed__Program_Enrollment__c
        ];
        
        url = examConnectionList[0].Student_Name__r.Contact_Photo_Url__c;
        }
	}

}