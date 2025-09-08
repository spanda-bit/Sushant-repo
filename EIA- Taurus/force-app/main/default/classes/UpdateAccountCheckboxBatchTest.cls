@isTest(IsParallel=true)
public class UpdateAccountCheckboxBatchTest {
    
    @TestSetUp
    static void setUp(){
        Country__c country = TestDataFactory.createCountry(True);
    }
    
    @isTest
    static void excuteBtachTest(){
        
        Account acc = TestDataFactory.createAccount('Name Test ', 'USD', 'Meridian Core',false);
        insert acc;
        
        Test.startTest(); 
        String query = 'SELECT Id, Zendesk_Daily_Sync_24_hrs__c,Zendesk_Last_Sync_DateTime__c,LastModifiedDate FROM Account';
        UpdateAccountCheckboxBatch batchObj = new UpdateAccountCheckboxBatch(query);
        Id jobId = Database.executeBatch(batchObj);       
        Test.stopTest();
        Assert.IsNotNull(jobId);
        Account accRec = [SELECT Id , Zendesk_Daily_Sync_24_hrs__c FROM Account];
        system.assertEquals(accRec.Zendesk_Daily_Sync_24_hrs__c, true);
        
    }
}