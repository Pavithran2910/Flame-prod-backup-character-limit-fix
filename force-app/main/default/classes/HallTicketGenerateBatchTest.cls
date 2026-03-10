@isTest
public class HallTicketGenerateBatchTest {
    
    static testMethod void testHallTicketGenerateBatch() {
        
        Contact con = new Contact(LastName = 'Faculty', Email = 'faculty@gmail.com');
        insert con;

        Account acc = new Account(Name = 'Institute');
        insert acc;

        hed__Program_Plan__c prgPlan = new hed__Program_Plan__c(
            Name = 'Program plan',
            hed__Account__c = acc.Id,
            hed__Start_Date__c = Date.today(),
            hed__End_Date__c = Date.today() + 15,
            hed__Status__c = 'Current',
            Batch__c = '2023'
        );
        insert prgPlan;

        hed__Term__c term = new hed__Term__c(
            hed__Account__c = acc.Id,
            Program_Plan__c = prgPlan.Id,
            hed__Start_Date__c = Date.today(),
            hed__End_Date__c = Date.today() + 15,
            Name = 'term'
        );
        insert term;
        
        hed__Course__c course = new hed__Course__c(
            hed__Account__c = acc.Id,
            Name = 'Course Name',
            hed__Credit_Hours__c = 12
        );
        insert course;
        
        hed__Program_Enrollment__c programEnrollment = new hed__Program_Enrollment__c(
            hed__Contact__c = con.id,
            Term__c = term.id
		);
        insert programEnrollment;

		rio_ed__PE_Pathway_Status__c pathway = new rio_ed__PE_Pathway_Status__c(
            rio_ed__Program_Enrollment__c = programEnrollment.Id,
            rio_ed__Term__c = term.Id
        );
        insert pathway;
        
        List<String> pathways = new List<String>{pathway.Id};
            HallTicketGenerateBatch batch = new HallTicketGenerateBatch(pathways, 'ExamName');
        Database.executeBatch(batch);
    }
}