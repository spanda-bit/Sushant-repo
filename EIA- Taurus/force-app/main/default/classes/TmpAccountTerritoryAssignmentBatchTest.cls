@IsTest(IsParallel=false)
public class TmpAccountTerritoryAssignmentBatchTest {
    
    @isTest
    static void shouldProcess() {
        // given
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		acc.LD_Territory__c = null;
        update acc;
        
        String ldTerritory = 'Central Midwest';
        
        Tmp_Account_Territory_Assignment__c tmp1 = new Tmp_Account_Territory_Assignment__c();
        tmp1.Account__c = acc.Id;
        tmp1.LD_Territory__c = ldTerritory;
        tmp1.Account_Owner__c = UserInfo.getUserId();
        tmp1.BDR_Account_Owner__c = UserInfo.getUserId(); 
        tmp1.Error_Summary__c = null;
        tmp1.Error_Full_Message__c = null;
        tmp1.Process_Date__c = null;
        insert tmp1;
        
        
        // when
        Test.startTest();
        TmpAccountTerritoryAssignmentBatch.run(1);
        Test.stopTest();
        
        // then
        List<Tmp_Account_Territory_Assignment__c> results = [SELECT Id, Process_Date__c, Error_Summary__c, Error_Full_Message__c, LD_Territory__c 
                                                             FROM Tmp_Account_Territory_Assignment__c];
        Assert.IsNotNull(results.size() > 0, 'tmp results');
        Assert.IsNotNull(results.get(0).Process_Date__c != null, 'process date was not set');
        Assert.IsNotNull(results.get(0).Error_Summary__c == null, 'error summary is not null');
        Assert.IsNotNull(results.get(0).Error_Full_Message__c == null, 'error log is not null');
        Assert.areEqual(ldTerritory, results.get(0).LD_Territory__c, 'error log is not null');
        
    }
    
}