@IsTest(IsParallel=true)
public class CNAPlabookInsertionBatchTest {    
    @isTest
    static void testCNAPlabookInsertionBatch() {
        // Step 1: Create test data
        Account acc1 = TestDataFactory.createAccount('USD', 'Meridian Core', true);
       
        Cadence__c cadence = new Cadence__c(Name = 'CNA Playbook');
        insert cadence;
        
        // Step 2: Verify that the accounts and cadence are created
        System.assertNotEquals(null, acc1.Id, 'Account should have been created');
        System.assertNotEquals(null, cadence.Id, 'Cadence should have been created');

        // Step 3: Execute the batch
        Test.startTest();
        CNAPlabookInsertionBatch batch = new CNAPlabookInsertionBatch();
        batch.TestclasaccountIds = acc1.Id;
        Database.executeBatch(batch);
        Test.stopTest();

        // Step 4: Verify the results
        List<Cadence_Member__c> cadenceMembers = [SELECT Id, Account__c, Cadence__c FROM Cadence_Member__c Where Cadence__c = :cadence.Id];
        System.assertEquals(1, cadenceMembers.size(), 'There should be Cadence Members created');
        
       
    }
}