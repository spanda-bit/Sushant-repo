/**************************************************************************
* @Name         BatchZendeskCallOutTest 
* @Author       Yuvraj 
* @Date         05/18/2023
* @Description  This class code coverage BatchZendeskCallOut apex class
**************************************************************************/
@isTest
public class BatchZendeskCallOutTest {
     @testSetup public static void setup(){
		 Zendesk_Configuration__c zendeskConfRec = New Zendesk_Configuration__c(EndPoint_Url__c ='test endpoint url',Authorization_Token__c ='test token',
                                                                                Max_Count__c = 1, name ='test');
         insert zendeskConfRec;
         
     }
    @isTest
    static void excuteBatchTest() {        
        ZendeskCallOutMock mockCls = new ZendeskCallOutMock();
        mockCls.IsSuccess = true;
        Test.setMock(HttpCalloutMock.class, mockCls);  
        Test.startTest();
        Database.executeBatch(new BatchZendeskCallOut());
        Test.stopTest();     
    }
    
    @isTest
    static void excuteBatchTest_withEndpointUrl() {
        ZendeskCallOutMock mockCls = new ZendeskCallOutMock();
        mockCls.IsSuccess = true;
        Test.setMock(HttpCalloutMock.class, mockCls);

        BatchZendeskCallOut batchJob = new BatchZendeskCallOut();
        batchJob.endPointUrl = 'https://test.zendesk.com/api/v2/tickets';
        
        Test.startTest();
        Database.executeBatch(new BatchZendeskCallOut());
        batchJob.finish(null);
        Test.stopTest();
    }
}