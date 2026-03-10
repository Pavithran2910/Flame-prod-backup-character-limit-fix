@isTest
public class ApplicationProgramTriggerHandler_Test {
    @isTest
    static void testAfterInsert() {	
	
        eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;
        
        Contact testContact = new Contact(
        	LastName = 'testContact'
        );
        insert testContact;

		Id recId = Schema.SObjectType.hed__Application__c.getRecordTypeInfosByName()
        .get('Non Core')
        .getRecordTypeId();

        k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;


        hed__Application__c app = new hed__Application__c(
			RecordTypeId = recId,
            hed__Applicant__c = testContact.Id,
            hed__Application_Status__c = 'New',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        // Create and insert a test Application_Program__c record
        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c = 'Application Completed'
        );

        Test.startTest();
        insert testAppProgram;
        Test.stopTest();
    }

    @isTest
    static void testAfterUpdate() {
        eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;
        
		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

		Contact con = new Contact(LastName='test');
		insert con;	

        hed__Application__c app = new hed__Application__c(
          //  Name = 'Test Application',
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'New',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        Seat_Allocation__c seatAllocation = new Seat_Allocation__c(
            Program_Plan__c = programPlan.Id,
            Filled_Seats__c = 0,
            Provisional_Seats_Allotted__c = 0
        );
        insert seatAllocation;

        // Create and insert a test Application_Program__c record
        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c = 'Application Completed'
        );
        insert testAppProgram;

        Test.startTest();
        // Simulate an update operation
        testAppProgram.Application_Status__c = 'Selection Status';
        testAppProgram.Sub_Status__c = 'Rejected';
        update testAppProgram;

        testAppProgram.Application_Status__c = 'Withdrawal';
        update testAppProgram;

        testAppProgram.Application_Status__c = 'Selection Status';
        update testAppProgram;
        Test.stopTest();
    }

    @isTest
    static void testAfterDelete() {
        eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;
        
        Contact testContact = new Contact(
        	LastName = 'testContact'
        );
        insert testContact;

		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

        hed__Application__c app = new hed__Application__c(
           	hed__Applicant__c = testContact.Id,
            hed__Application_Status__c = 'New',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        // Create and insert a test Application_Program__c record
        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id
        );
        insert testAppProgram;

        Test.startTest();
        delete testAppProgram;
        Test.stopTest();
    }

    @isTest
    static void testUpdateSeatAllocation_Selected() {
         eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;
        
		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;
		Contact con = new Contact(LastName='test');
		insert con;	

        hed__Application__c app = new hed__Application__c(
           // Name = 'Test Application',
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'New',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

		hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        // Create a test Application_Program__c record
        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c = 'Selection Status',
            Sub_Status__c = 'Shortlisted'
        );

        Test.startTest();
        insert testAppProgram;
        Test.stopTest();
    }

    @isTest
    static void testUpdateSeatAllocation_Rejected() {
        // Similar setup as above, but simulate rejection
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        Seat_Allocation__c seatAllocation = new Seat_Allocation__c(
            Program_Plan__c = programPlan.Id,
            Filled_Seats__c = 0,
            Provisional_Seats_Allotted__c = 1
        );
        insert seatAllocation;

        eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;

		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

		Contact con = new Contact(LastName='test');
		insert con;	

        hed__Application__c app = new hed__Application__c(
            //Name = 'Test Application',
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'New',
			Department__c = 'dept',
            k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c = 'Selection Status',
            Sub_Status__c = 'Rejected'
        );

        Test.startTest();
        insert testAppProgram;
        Test.stopTest();
    }

    @isTest
    static void testUpdateSeatAllocation_Enrolled() {
        // Similar setup as above, but simulate enrollment
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        Seat_Allocation__c seatAllocation = new Seat_Allocation__c(
            Program_Plan__c = programPlan.Id,
            Filled_Seats__c = 0,
            Provisional_Seats_Allotted__c = 1
        );
        insert seatAllocation;

                eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;
		
		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

		Contact con = new Contact(LastName='test');
		insert con;	

        hed__Application__c app = new hed__Application__c(
           // Name = 'Test Application',
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'New',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c = 'Selection Status'
        );

        Test.startTest();
        insert testAppProgram;
        testAppProgram.Application_Status__c = 'Enrolled';
        update testAppProgram;
        Test.stopTest();
    }

    @isTest
    static void testUpdateSeatAllocation_Withdrawn() {
        // Similar setup as above, but simulate withdrawal
        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        Seat_Allocation__c seatAllocation = new Seat_Allocation__c(
            Program_Plan__c = programPlan.Id,
            Filled_Seats__c = 1,
            Provisional_Seats_Allotted__c = 0
        );
        insert seatAllocation;

                eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;
	
		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

		Contact con = new Contact(LastName='test',Email='test@gmail.com');
		insert con;	

        hed__Application__c app = new hed__Application__c(
          //  Name = 'Test Application',
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'Withdrawal',
			Department__c = 'dept',
			Sub_Status__c = 'In progress',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id,
            Application_Status__c = 'Enrolled'
        );

        Test.startTest();
        insert testAppProgram;
        testAppProgram.Application_Status__c = 'Withdrawal';
        update testAppProgram;
        //ApplicationProgramTriggerHandler.sendEmailOnWithdrawalApp(new List<hed__Application__c>{app});
        Test.stopTest();
    }

    @isTest
    static void testUpdateAppliedProgramsOnApplicationAfterDelete() {

        eMpwer__Country_Master__c masterCountry = new eMpwer__Country_Master__c(Name = 'India');
        insert masterCountry;
        
        eMpwer__State_Master__c stateMaster = new eMpwer__State_Master__c(eMpwer__Country__c = masterCountry.Id);
        insert stateMaster;
        
        eMpwer__Company_Master__c masterCompany = new eMpwer__Company_Master__c(
            eMpwer__Address__c = 'fake company, fake street, fake city', 
            eMpwer__City__c = 'Bangalore',
            eMpwer__Company_Code__c = 'cmpnyCode',
            eMpwer__Corporate_Identity_Number_CIN__c = 'CINnumber',
            eMpwer__Country__c = masterCountry.Id,
            eMpwer__Incorporation_Date__c = Date.newInstance(2023, 4, 22),
            eMpwer__PAN__c = 'PANNUMBER123',
            eMpwer__State__c = stateMaster.Id,
            eMpwer__TAN__c = 'TAN123'
        );
        insert masterCompany;
        
        eMpwer__Applicant__c applicant = new eMpwer__Applicant__c(
            Name = 'Test Applicant',
            eMpwer__Gender__c = 'Male',
            eMpwer__Last_Name__c = 'LastName',
            eMpwer__Mobile__c = '12345678',
            eMpwer__Record_Date_of_Birth__c = Date.newInstance(2000, 1, 1),
            eMpwer__Salutation__c = 'Mr.',
            eMpwer__Company__c = masterCompany.Id
        );
        insert applicant;

		k42_Academic_Applications__c academicApp = new k42_Academic_Applications__c(
            Form_Title__c = 'Test Form',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Intake__c = 'Fall 2025'
        );
        insert academicApp;

		Contact con = new Contact(LastName='test');
		insert con;	

        hed__Application__c app = new hed__Application__c(
            hed__Applicant__c = con.Id,
            hed__Application_Status__c = 'New',
            Applied_Programs__c = 'Program A;Program B',
			Department__c = 'dept',
			k42_Academic_Application__c = academicApp.Id
        );
        insert app;

        hed__Program_Plan__c programPlan = new hed__Program_Plan__c(Name = 'Test Program Plan');
        insert programPlan;

        Application_Program__c testAppProgram = new Application_Program__c(
            Application__c = app.Id,
            Program_Plan__c = programPlan.Id
        );
        insert testAppProgram;

        Test.startTest();
        delete testAppProgram;
        Test.stopTest();
    }
}