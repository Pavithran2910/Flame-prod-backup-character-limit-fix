@IsTest
public class PFSOneTimePasswordServiceRestApiTest {
    @IsTest
    static void sendOtp_withWrongUrl_returnsInvalidUrlError() {
        // Arrange      
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/wrongEndPoint';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.sendOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(404, RestContext.response.statusCode);
        System.assertEquals(false, result.success);
        System.assertEquals(null, result.userId);
        System.assertEquals(null, result.userName);
        System.assertEquals(null, result.userEmail);

    }
    
    @IsTest
    static void sendOtp_withBlankContact_returnsMissingContactError() {
        // Arrange
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/send';
        request.httpMethod = 'POST';
        request.addParameter('contact', '');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.sendOtp();
        

        // Assert
        System.assertEquals(400, RestContext.response.statusCode);
    }
    
    @IsTest
    static void sendOtp_whenContactNotAvailable_returnsApplicantNotFoundError() {
        // Arrange
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/send';
        request.httpMethod = 'POST';
        request.addParameter('contact', 'testemail@email.com');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.sendOtp();
        
        
        // Assert
        System.assertEquals(400, RestContext.response.statusCode);
    }
    
    @IsTest
    static void sendOtp_success() {
        // Arrange
        Contact contact = new Contact();
        contact.LastName = 'Test';
        contact.Phone = '9999999999';
        contact.Email = 'testemail@email.com';
       // contact.User_Type__c='Student';
        insert contact;
        
        
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/send';
        request.httpMethod = 'POST';
        request.addParameter('contact', 'testemail@email.com');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpCallout());
        PFSOneTimePasswordServiceRestApi.sendOtp();
        Test.stopTest();
       
    }
    
    @IsTest
    static void verifyOtp_withWrongUrl_returnsInvalidUrlError() {
        // Arrange
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/wrongEndPoint';
        request.httpMethod = 'GET';
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.verifyOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(404, RestContext.response.statusCode);

    }

    
    @IsTest
    static void verifyOtp_withBlankContact_returnsMissingContactError() {
        // Arrange
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/verify';
        request.httpMethod = 'GET';
        request.addParameter('contact', '');
       request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.verifyOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(400, RestContext.response.statusCode);

    }
    
    @IsTest
    static void verifyOtp_whenOtpNotAvailable_returnsExpectedResponse() {
        // Arrange
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/verify';
        request.httpMethod = 'GET';
        request.addParameter('contact', 'testemail@email.com');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.verifyOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(200, RestContext.response.statusCode);

    }
    
    @IsTest
    static void verifyOtp_whenOtpExpired_returnsExpectedResponse() {
        // Arrange
        Contact contact = new Contact();
        contact.LastName = 'Test';
        contact.Phone = '9999999999';
        contact.Email = 'testemail@email.com';        
        // contact.User_Type__c='Student';
        insert contact;
        
        One_Time_Password__c otp = new One_Time_Password__c();
        otp.Applicant__c = contact.Id;
        otp.Email__c = 'testemail@email.com';
        otp.OTP__c = '12345';
        otp.Expiry__c = System.now().addDays(-1);
        insert otp;
        
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/verify';
        request.httpMethod = 'GET';
        request.addParameter('contact', 'testemail@email.com');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.verifyOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(200, RestContext.response.statusCode);

    }
    
    @IsTest
    static void verifyOtp_whenOtpMisMatched_returnsInvalidOTPError() {
        // Arrange
        Contact contact = new Contact();
        contact.LastName = 'Test';
        contact.Phone = '9999999999';
        contact.Email = 'testemail@email.com';        
        //contact.User_Type__c='Student';
        insert contact;
        
        One_Time_Password__c otp = new One_Time_Password__c();
        otp.Applicant__c = contact.Id;
        otp.Email__c = 'testemail@email.com';
        otp.OTP__c = '12345';
        otp.Expiry__c = System.now().addMinutes(10);
        insert otp;
        
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/verify';
        request.httpMethod = 'GET';
        request.addParameter('contact', 'testemail@email.com');
        request.addParameter('otpentered', '1235');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.verifyOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(200, RestContext.response.statusCode);

    }
    
    @IsTest
    static void verifyOtp_success() {
        // Arrange
        Contact contact = new Contact();
        contact.LastName = 'Test';
        contact.Phone = '9999999999';
        contact.Email = 'testemail@email.com';        

        //contact.User_Type__c='Student';
        insert contact;
        
        Contact con = new Contact();
        con.LastName='Con';
        insert con;
        
        One_Time_Password__c otp = new One_Time_Password__c();
        otp.Applicant__c = contact.Id;
        otp.Email__c = 'testemail@email.com';
        otp.OTP__c = '12345';
        otp.Expiry__c = System.now().addMinutes(10);
        insert otp;
        
        hed__Relationship__c hr = new hed__Relationship__c();
        hr.hed__Type__c = 'Child';
        hr.hed__Contact__c =contact.Id;
        hr.hed__RelatedContact__c=con.Id;
        insert hr;
        
        
        RestRequest request = new RestRequest();
        request.requestURI = '/PFSOtp/verify';
        request.httpMethod = 'GET';
        request.addParameter('contact', 'testemail@email.com');
        request.addParameter('otpentered', '12345');
        request.requestBody = Blob.valueOf('');
        RestContext.request = request;
        RestContext.response = new RestResponse();
        
        // Act
        PFSOneTimePasswordServiceRestApi.verifyOtp();
        
        PFSOneTimePasswordServiceRestApi.OtpResult result = (PFSOneTimePasswordServiceRestApi.OtpResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            PFSOneTimePasswordServiceRestApi.OtpResult.class
        );
        
        // Assert
        System.assertEquals(200, RestContext.response.statusCode);

    }
    
    //
    @IsTest
    static void checkSaveOtpInformation() {
        // Arrange
        Contact contact = new Contact();
        contact.LastName = 'Test';
        contact.phone = '9999999999';
        contact.Email = 'testemail@email.com';        
//contact.User_Type__c='Student';
        insert contact;
        
        
        One_Time_Password__c otp = new One_Time_Password__c();
        otp.Mobile_Number__c = contact.Phone;
        otp.Email__c = contact.Email;
        otp.Applicant__c = contact.Id;
        otp.OTP__c = '12345';
        otp.Expiry__c = System.now().addMinutes(10);        
        insert otp;  
        
        // Act
        Test.startTest();
        PFSOneTimePasswordServiceRestApi.saveOtpInformation(contact,'12345');
        Test.stopTest();
    }
    
    @istest
    public static void testSendEmail(){
        Contact contact = new Contact();
        contact.LastName = 'Test';
        contact.phone = '9999999999';
        contact.Email = 'testemail@email.com';
       // contact.User_Type__c='Student';
        insert contact;
        
        One_Time_Password__c otp = new One_Time_Password__c();
        otp.Mobile_Number__c = contact.Phone;
        otp.Email__c = contact.Email;
        otp.Applicant__c = contact.Id;
        otp.OTP__c = '12345';
        otp.Expiry__c = System.now().addMinutes(10);        
        insert otp; 
        
        Test.startTest();
        PFSOneTimePasswordServiceRestApi.sendEmail(contact,'12345', otp.id);
        Test.stopTest();
    }
    
    
    public class MockHttpCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {           
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":"test"}');
            res.setStatusCode(200);
            return res;
        }
    }
}