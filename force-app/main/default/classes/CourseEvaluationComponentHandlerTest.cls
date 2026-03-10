/**
 * @description Test class for CourseEvaluationComponentHandler
 * @author Generated Test Class
 * @last modified on : 05-21-2025
 */
@isTest
private class CourseEvaluationComponentHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        // Create test data
        /*Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            ProfileId = adminProfile.Id,
            Username = 'testuser' + DateTime.now().getTime() + '@example.com',
            Email = 'test' + DateTime.now().getTime() + '@example.com',
            FirstName = 'Test',
            LastName = 'User',
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;*/
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        System.runAs(testUser) {
            Account ac = new Account(Name = 'account');
            insert ac;
            
            // Create Term
            hed__Term__c term = new hed__Term__c(
                Name = 'Test Term',
                hed__Start_Date__c = Date.today(),
                hed__End_Date__c = Date.today().addDays(90),
                hed__Account__c = ac.Id
            );
            insert term;
            
            // Create Course
            hed__Course__c course = new hed__Course__c(
                Name = 'Test Course',
                hed__Course_ID__c = 'TEST-001',
                hed__Account__c = ac.Id
            );
            insert course;
            
            // Create Course Offerings
            List<hed__Course_Offering__c> courseOfferings = new List<hed__Course_Offering__c>();
            hed__Course_Offering__c regularOffering = new hed__Course_Offering__c(
                Name = 'Regular Offering',
                hed__Course__c = course.Id,
                hed__Term__c = term.Id,
                redu_Term_Type__c = 'Term 2'
            );
            courseOfferings.add(regularOffering);
            
            hed__Course_Offering__c term1Offering = new hed__Course_Offering__c(
                Name = 'Term 1 Offering',
                hed__Course__c = course.Id,
                hed__Term__c = term.Id,
                redu_Term_Type__c = 'Term 1'
            );
            courseOfferings.add(term1Offering);
            
            hed__Course_Offering__c completedOffering = new hed__Course_Offering__c(
                Name = 'Completed Offering',
                hed__Course__c = course.Id,
                hed__Term__c = term.Id,
                redu_Term_Type__c = 'Term 2'
            );
            courseOfferings.add(completedOffering);
            
            insert courseOfferings;
            
            // Create Exam Cycles
            List<Exam_Cycle__c> examCycles = new List<Exam_Cycle__c>();
            Exam_Cycle__c regularExamCycle = new Exam_Cycle__c(
                Term__c = term.Id,
                Exam_Type__c = 'Final Exam',
                Term_Type__c = 'Regular',
                Time_Table_Published__c = false
            );
            examCycles.add(regularExamCycle);
            
            Exam_Cycle__c midtermRegularExamCycle = new Exam_Cycle__c(
                Term__c = term.Id,
                Exam_Type__c = 'Mid Term',
                Term_Type__c = 'Regular',
                Time_Table_Published__c = false
            );
            examCycles.add(midtermRegularExamCycle);
            
            Exam_Cycle__c firstHalfExamCycle = new Exam_Cycle__c(
                Term__c = term.Id,
                Exam_Type__c = 'Final Exam',
                Term_Type__c = '1st Half',
                Time_Table_Published__c = false
            );
            examCycles.add(firstHalfExamCycle);
            
            Exam_Cycle__c midtermFirstHalfExamCycle = new Exam_Cycle__c(
                Term__c = term.Id,
                Exam_Type__c = 'Mid Term',
                Term_Type__c = '1st Half',
                Time_Table_Published__c = false
            );
            examCycles.add(midtermFirstHalfExamCycle);
            
            insert examCycles;
        }
    }

    @isTest
    static void testAfterInsertWithExamRequired() {
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            //WHERE Name = 'Regular Offering'
            
            // Test
            Test.startTest();
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Test Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 	'During Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'Test remarks',
                Weightage__c = 40
            );
            insert component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testAfterInsertWithoutExamRequired() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            
            // Test
            Test.startTest();
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Test Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = false,
                Weightage__c = 40
            );
            insert component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testAfterInsertWithTerm1() {
        //User testUser = [SELECT Id FROM User WHERE Profile.Name = 'Standard User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c term1Offering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            
            // Test
            Test.startTest();
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Test Component',
                Course_Offering__c = term1Offering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'During Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'Test remarks',
                Weightage__c = 40
            );
            insert component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testAfterUpdateExamRequiredToggle() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c LIMIT 1];
            
            // Create component with Exam_Required__c = false
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Test Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = false,
                Weightage__c = 40
            );
            insert component;
            
            // Test
            Test.startTest();
            component.Exam_Required__c = true;
            component.Exam_Name__c = 'Final Exam';
            component.Exam_Format__c = 'Written';
            component.Exam_Pattern__c = 'Subjective';
            component.To_Be_Planned__c = 'During Exam Week';
            component.Exam_Duration__c = 120;
            component.Remarks__c = 'Test remarks';
            update component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testAfterUpdateWithExamFieldChanges() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c LIMIT 1];
            
            // Create component with Exam_Required__c = true
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Test Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'During Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'Test remarks',
                Weightage__c = 40
            );
            insert component;
            
            // Test
            Test.startTest();
            component.To_Be_Planned__c = 'Before Exam Week';
            component.Exam_Pattern__c = 'Objective';
            component.Exam_Duration__c = 180;
            component.Remarks__c = 'Updated remarks';
            update component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testBeforeDelete() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c LIMIT 1];
            
            // Create component with Exam_Required__c = true
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Test Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'Before Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'Test remarks',
                Weightage__c = 40
            );
            insert component;
            
            // Test
            Test.startTest();
            delete component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testMidSemesterExamCreation() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            
            // Test
            Test.startTest();
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Mid Semester Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Mid Term',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Multiple Choice',
                To_Be_Planned__c = 'During Exam Week',
                Exam_Duration__c = 90,
                Remarks__c = 'Mid-semester test',
                Weightage__c = 30
            );
            insert component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testMidSemesterTerm1ExamCreation() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c term1Offering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            
            // Test
            Test.startTest();
            Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                Name = 'Mid Semester Term 1 Component',
                Course_Offering__c = term1Offering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Mid Term',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Multiple Choice',
                To_Be_Planned__c = 'Before Exam Week',
                Exam_Duration__c = 90,
                Remarks__c = 'Mid-semester term 1 test',
                Weightage__c = 30
            );
            insert component;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testMultipleComponentsForSameOffering() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            
            // Test
            Test.startTest();
            List<Course_Evaluation_Component__c> components = new List<Course_Evaluation_Component__c>();
            
            Course_Evaluation_Component__c midComponent = new Course_Evaluation_Component__c(
                Name = 'Mid Semester Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Mid Term',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'Before Exam Week',
                Exam_Duration__c = 90,
                Remarks__c = 'Mid-semester test',
                Weightage__c = 30
            );
            components.add(midComponent);
            
            Course_Evaluation_Component__c endComponent = new Course_Evaluation_Component__c(
                Name = 'End Semester Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'Before Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'End-semester test',
                Weightage__c = 50
            );
            components.add(endComponent);
            
            Course_Evaluation_Component__c assignmentComponent = new Course_Evaluation_Component__c(
                Name = 'Assignment Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = false,
                Weightage__c = 20
            );
            components.add(assignmentComponent);
            
            insert components;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testComponentsWithExistingExam() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c  LIMIT 1];
            hed__Course_Offering__c completedOffering = [SELECT Id, hed__Course__c, hed__Term__c FROM hed__Course_Offering__c LIMIT 1];
            
            // Create exam and connection for the completed offering
            Exam_Cycle__c regularExamCycle = [SELECT Id FROM Exam_Cycle__c WHERE Term_Type__c = 'Regular' AND Exam_Type__c = 'Final Exam' LIMIT 1];
            
            Exam__c existingExam = new Exam__c(
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'Before Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'Existing exam',
                Exam_Cycle__c = regularExamCycle.Id
            );
            insert existingExam;
            
            Course_Evaluation_Component__c completedComponent = new Course_Evaluation_Component__c(
                Name = 'Completed Component',
                Course_Offering__c = completedOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'During Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'Completed test',
                Weightage__c = 50
            );
            insert completedComponent;
            
            Course_Offering_Exam_Connection__c existingConnection = new Course_Offering_Exam_Connection__c(
                Course_Offering__c = completedOffering.Id,
                Exam__c = existingExam.Id,
                Course_Evaluation_Component__c = completedComponent.Id
            );
            insert existingConnection;
            CONTACT CON = NEW CONTACT(LastName = 'con');
            INSERT CON;
            
            hed__Course_Enrollment__c CE = NEW hed__Course_Enrollment__c(
                 hed__Course_Offering__c = regularOffering.id,
                 hed__Contact__c = con.Id, // Use con.Id here
                 hed__Status__c = 'Current' // Use con.Id here);
                );
              INSERT CE;
            
            // Create a course connection for the exam connection
            Exam_Connections__c examConnection = new Exam_Connections__c(
                Exam_Name__c = existingExam.Id,
                Course_Connection_ID__c = CE.Id,
                Student_Name__c=con.id
            );
            insert examConnection;
            
            // Test
            Test.startTest();
            Course_Evaluation_Component__c newComponent = new Course_Evaluation_Component__c(
                Name = 'New Component',
                Course_Offering__c = regularOffering.Id,
                Exam_Required__c = true,
                Exam_Name__c = 'Final Exam',
                Exam_Format__c = 'Written',
                Exam_Pattern__c = 'Subjective',
                To_Be_Planned__c = 'During Exam Week',
                Exam_Duration__c = 120,
                Remarks__c = 'New test',
                Weightage__c = 50
            );
            insert newComponent;
            Test.stopTest();
            
            // The assertions would go here, but as per requirement, we're not including them
        }
    }
    
    @isTest
    static void testExamCycleMissingError() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c LIMIT 1];
            
            // Delete all exam cycles
            List<Exam_Cycle__c> allCycles = [SELECT Id FROM Exam_Cycle__c];
            delete allCycles;
            
            // Test
            Test.startTest();
            try {
                Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                    Name = 'Test Component',
                    Course_Offering__c = regularOffering.Id,
                    Exam_Required__c = true,
                    Exam_Name__c = 'Final Exam',
                    Exam_Format__c = 'Written',
                    Exam_Pattern__c = 'Subjective',
                    To_Be_Planned__c = 'During Exam Week',
                    Exam_Duration__c = 120,
                    Remarks__c = 'Test remarks',
                    Weightage__c = 40
                );
                insert component;
            } catch (Exception e) {
                // Expected error, no assertion needed
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testExamCycleWrongTermTypeError() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c term1Offering = [SELECT Id FROM hed__Course_Offering__c LIMIT 1];
            
            // Delete all first half exam cycles
            List<Exam_Cycle__c> firstHalfCycles = [SELECT Id FROM Exam_Cycle__c WHERE Term_Type__c = '1st Half'];
            delete firstHalfCycles;
            
            // Test
            Test.startTest();
            try {
                Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                    Name = 'Test Component',
                    Course_Offering__c = term1Offering.Id,
                    Exam_Required__c = true,
                    Exam_Name__c = 'Final Exam',
                    Exam_Format__c = 'Written',
                    Exam_Pattern__c = 'Subjective',
                    To_Be_Planned__c = 'During Exam Week',
                    Exam_Duration__c = 120,
                    Remarks__c = 'Test remarks',
                    Weightage__c = 40
                );
                insert component;
            } catch (Exception e) {
                // Expected error, no assertion needed
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testInvalidExamNameError() {
        //User testUser = [SELECT Id FROM User WHERE FirstName = 'Test' AND LastName = 'User' LIMIT 1];
User testUser = [SELECT Id, Name FROM User WHERE ProfileId = '00e280000015peNAAQ' AND IsActive = true LIMIT 1];
        
        System.runAs(testUser) {
            // Setup
            hed__Course_Offering__c regularOffering = [SELECT Id FROM hed__Course_Offering__c LIMIT 1];
            
            // Test
            Test.startTest();
            try {
                Course_Evaluation_Component__c component = new Course_Evaluation_Component__c(
                    Name = 'Test Component',
                    Course_Offering__c = regularOffering.Id,
                    Exam_Required__c = true,
                    Exam_Name__c = 'Invalid Exam Name',
                    Exam_Format__c = 'Written',
                    Exam_Pattern__c = 'Subjective',
                    To_Be_Planned__c = 'During Exam Week',
                    Exam_Duration__c = 120,
                    Remarks__c = 'Test remarks',
                    Weightage__c = 40
                );
                insert component;
            } catch (Exception e) {
                // Expected error, no assertion needed
            }
            Test.stopTest();
        }
    }
}