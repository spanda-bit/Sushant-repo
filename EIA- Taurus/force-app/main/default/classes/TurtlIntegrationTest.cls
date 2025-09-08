@isTest(IsParallel=true)
public class TurtlIntegrationTest {

    @testSetup static void setupTestData() {
        Knowledge__kav k = new Knowledge__kav();
        k.Title = 'Test-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss');
        k.UrlName = 'Test-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss');
        k.trt_Generated_Benefits_Document_ID__c = 'Test-ID-' + DateTime.now().format('yyyyMMddHHmmss');
        insert k;
        
        insert new Knowledge__kav(Title = 'Tes1-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),UrlName = 'Test1-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),trt_Generated_Benefits_Document_ID__c = 'Test-ID-' + DateTime.now().format('yyyyMMddHHmmss'),trt_Benefits_Document_Type__c = 'Benefits at a Glance');
        insert new Knowledge__kav(Title = 'Test2-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),UrlName = 'Test2-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),trt_Generated_Benefits_Document_ID__c = 'Test-ID-' + DateTime.now().format('yyyyMMddHHmmss'),trt_Benefits_Document_Type__c = 'Customer Comparison');
        insert new Knowledge__kav(Title = 'Test3-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),UrlName = 'Test3-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),trt_Generated_Benefits_Document_ID__c = 'Test-ID-' + DateTime.now().format('yyyyMMddHHmmss'),trt_Benefits_Document_Type__c = 'Professional Plan');
        
    }

    @isTest static void testSendTurtlToExternalServiceBenefit() {
        // Query the record from the test environment
        Knowledge__kav record = [SELECT Id, trt_Generated_Benefits_Document_ID__c, trt_Benefits_Document_Type__c FROM Knowledge__kav where trt_Benefits_Document_Type__c = 'Benefits at a Glance' LIMIT 1];

        // Mock the http callout
        Test.setMock(HttpCalloutMock.class, new TurtlHttpMockSendToExternalService());
       
        Test.startTest();
        List<String> results = TurtlSendIntegrationAction.sendTurtlToExternalService(new List<Id> {record.Id});
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should have one result');
        System.assertEquals('Success', results[0], 'Result should be Success');
    }
    
    @isTest static void testSendTurtlToExternalServiceCustomer() {
        // Query the record from the test environment
        Knowledge__kav record = [SELECT Id, trt_Generated_Benefits_Document_ID__c, trt_Benefits_Document_Type__c FROM Knowledge__kav where trt_Benefits_Document_Type__c = 'Customer Comparison' LIMIT 1];

        // Mock the http callout
        Test.setMock(HttpCalloutMock.class, new TurtlHttpMockSendToExternalService());

        Test.startTest();
        List<String> results = TurtlSendIntegrationAction.sendTurtlToExternalService(new List<Id> {record.Id});
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should have one result');
        System.assertEquals('Success', results[0], 'Result should be Success');
    }
    
    @isTest static void testSendTurtlToExternalServiceProfessional() {
        // Query the record from the test environment
        Knowledge__kav record = [SELECT Id, trt_Generated_Benefits_Document_ID__c, trt_Benefits_Document_Type__c FROM Knowledge__kav where trt_Benefits_Document_Type__c = 'Professional Plan' LIMIT 1];

        // Mock the http callout
        Test.setMock(HttpCalloutMock.class, new TurtlHttpMockSendToExternalService());

        Test.startTest();
        List<String> results = TurtlSendIntegrationAction.sendTurtlToExternalService(new List<Id> {record.Id});
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should have one result');
        System.assertEquals('Success', results[0], 'Result should be Success');
    }
	
    @isTest static void testUpdateTurtlInExternalService() {
        // Query the record from the test environment
        Knowledge__kav record = [SELECT Id, trt_Generated_Benefits_Document_ID__c, trt_Benefits_Document_Type__c FROM Knowledge__kav where trt_Benefits_Document_Type__c = 'Professional Plan' LIMIT 1];

        // Mock the http callout
        Test.setMock(HttpCalloutMock.class, new TurtlHttpMockUpdateInExternalService());

        Test.startTest();
        List<String> results = TurtUpdatelIntegrationAction.updateTurtlInExternalService(new List<Id> {record.Id});
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should have one result');
        System.assertEquals('Success', results[0], 'Result should be Success');
    }
}