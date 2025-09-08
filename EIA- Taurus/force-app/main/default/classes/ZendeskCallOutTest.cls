/**************************************************************************
* @Name         ZendeskCallOutTest 
* @Author       Yuvraj 
* @Date         05/18/2023
* @Description  This class code coverage ZendeskCallOut apex class
**************************************************************************/
@isTest(IsParallel=true)
public class ZendeskCallOutTest {
    
    @isTest
    static void doCallOutTestSuccess() {        
        ZendeskCallOutMock mockCls = new ZendeskCallOutMock();
        mockCls.IsSuccess = true;
        Test.setMock(HttpCalloutMock.class, mockCls);  
        Test.startTest();
        ZendeskCallOut.doCallOut('','',1);
        Test.stopTest();
        List<User_Segment__c> upsertUserSegLst = [SELECT Id FROM User_Segment__c];
        system.assertEquals(7, upsertUserSegLst.size());
    }
    
    @isTest
    static void doCallOutTestFail() {        
        ZendeskCallOutMock mockCls = new ZendeskCallOutMock();
        mockCls.IsSuccess = false;
        Test.setMock(HttpCalloutMock.class, mockCls);  
        Test.startTest();
        ZendeskCallOut.doCallOut('','',1);
        Test.stopTest();
        List<User_Segment__c> upsertUserSegLst = [SELECT Id FROM User_Segment__c];
        system.assertEquals(0, upsertUserSegLst.size());
    }
}