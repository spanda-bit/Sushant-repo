@isTest(IsParallel=true)
public class IntercomAPITest {
    private static LogHelperMock logHelperMock = new LogHelperMock();
    @isTest
    static void httpGetOk() {
        IntercomAPI intercomAPI = new IntercomAPI();
        
        HttpMockFactory mock = new HttpMockFactory(
            200,
            'OK',
            '',
            new Map<String, String>()
        );
        Test.setMock(HttpCalloutMock.class, mock);
        
        // LogHelperMock
        intercomAPI.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        Test.startTest();
        HttpResponse response = intercomAPI.httpGet('url');
        Test.stopTest();
        
        System.assertEquals(response.getStatusCode(), 200);
    }
    
    @isTest
    static void httpPutOk() {
        IntercomAPI intercomAPI = new IntercomAPI();
        
        HttpMockFactory mock = new HttpMockFactory(
            200,
            'OK',
            '',
            new Map<String, String>()
        );
        Test.setMock(HttpCalloutMock.class, mock);
        
        // LogHelperMock
        intercomAPI.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        Test.startTest();
        HttpResponse response = intercomAPI.httpPut('url', 'body');
        Test.stopTest();
        
        System.assertEquals(response.getStatusCode(), 200);
    }
    @isTest
    static void httpPostOk() {
        IntercomAPI intercomAPI = new IntercomAPI();
        
        HttpMockFactory mock = new HttpMockFactory(
            200,
            'OK',
            '',
            new Map<String, String>()
        );
        Test.setMock(HttpCalloutMock.class, mock);
        
        // LogHelperMock
        intercomAPI.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        Test.startTest();
        HttpResponse response = intercomAPI.httpPost('url', 'body');
        Test.stopTest();
        
        System.assertEquals(response.getStatusCode(), 200);
    }
     @isTest
    static void httpDeleteOk() {
        IntercomAPI intercomAPI = new IntercomAPI();
        
        HttpMockFactory mock = new HttpMockFactory(
            200,
            'OK',
            '',
            new Map<String, String>()
        );
        Test.setMock(HttpCalloutMock.class, mock);
        
        // LogHelperMock
        intercomAPI.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        Test.startTest();
        HttpResponse response = intercomAPI.httpDelete('url');
        Test.stopTest();
        
        System.assertEquals(response.getStatusCode(), 200);
    }
}