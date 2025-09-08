@isTest
public class DevOps_RecordDeletionBatchTest {
    
    private static List<sixsense__X6sense_Lead_Scores__c> leadScores;
    private static List<Account> accs;
    private static User unauthorizedUser;
    private static User authorizedUser;

    @TestSetup
    static void createTestData(){
        List<sixsense__X6sense_Lead_Scores__c> ssLeadScores = new List<sixsense__X6sense_Lead_Scores__c>();
        for(Integer i=0; i<10; i++){
            sixsense__X6sense_Lead_Scores__c ls = new sixsense__X6sense_Lead_Scores__c(
                sixsense__Company_ID__c = 'abcdegfh123'+i,
                sixsense__LeadProductKey__c = 'abcdegfh123'+i,
                CurrencyIsoCode = 'USD'
            );
            ssLeadScores.add(ls);
        }
        insert ssLeadScores;

        List<Account> accs = new List<Account>();
        for(Integer i=0; i<10; i++){
            Account a = TestDataFactory.createAccount('USD', 'Standard', false);
            accs.add(a);
        }
        insert accs;
        

        List<User> users = new List<User>();
        User u1 = TestDataFactory.createUserByProfile('System Administrator', false);
        u1.LastName = 'unauthorized';
        users.add(u1);

        User u2 = TestDataFactory.createUserByProfile('System Administrator', false);
        u2.UserName = 'admin_test_gp_8231@test.com';
        u2.Alias = 'auth';
        u2.LastName = 'authorized';
        u2.Email = 'admin@test.com';
        users.add(u2);
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert users;
            User u = [SELECT Id FROM User WHERE LastName = 'authorized'];
            PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Admin_Record_Deletion_Batch_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id);
        }
    }

    private static void retrieveTestData(){
        leadScores = [SELECT Id, CurrencyIsoCode FROM sixsense__X6sense_Lead_Scores__c];
        accs = [SELECT Id FROM Account];
        unauthorizedUser = [SELECT Id FROM User WHERE LastName = 'unauthorized'];
        authorizedUser = [SELECT Id FROM User WHERE LastName = 'authorized'];
    }

    @isTest
    static void test_bulkDeleteRecordsSuccess(){
        retrieveTestData();
        // ensuring the test user has the necessary permissions
        System.runAs(authorizedUser) {
            System.assertEquals(true, FeatureManagement.checkPermission('RecordDeletionBatch'), 'The test user should have the correct custom permission assigned');
        }
        // changing the currency on one score that will be excluded from deletion criteria
        sixsense__X6sense_Lead_Scores__c a = leadScores[0];
        a.CurrencyIsoCode = 'GBP';
        update a;
        // delete all lead scores where the currency is NOT GBP
        String objName = 'sixsense__X6sense_Lead_Scores__c';
        String condition = 'CurrencyIsoCode != \'GBP\'';
        String processName = 'Test Batch';
        Integer batchSize = 10;
        Test.startTest();
        System.runAs(authorizedUser) {
            DevOps_RecordDeletionBatch batch = new DevOps_RecordDeletionBatch(objName,condition,processName);
            Database.executeBatch(batch,batchSize);
        }
        Test.stopTest();

        // expecting all lead scores except 1 to be deleted, expecting the surviving one to have GBP currency
        List<sixsense__X6sense_Lead_Scores__c> survivingLeadScores = [SELECT Id, CurrencyIsoCode FROM sixsense__X6sense_Lead_Scores__c];
        System.assertEquals(1, survivingLeadScores.size(), 'Only one lead score should survive');
        System.assertEquals('GBP', survivingLeadScores[0].CurrencyIsoCode, 'The surviving lead score should match the excluded currency criteria.');
    }

    @isTest
    static void test_bulkDeleteRecordsUnauthorizedUser(){
        retrieveTestData();
        // ensuring the test user is missing the necessary permissions
        System.runAs(unauthorizedUser) {
            System.assertEquals(false, FeatureManagement.checkPermission('RecordDeletionBatch'),'The test user should NOT have the correct custom permission assigned');
        }
        
        // attempting to delete all lead scores created today
        String objName = 'sixsense__X6sense_Lead_Scores__c';
        String condition = 'CreatedDate = TODAY';
        String processName = 'Test Batch';
        Integer batchSize = 10;
        Boolean exceptionCaught = false;
       
        System.runAs(unauthorizedUser) {
            try{
                Test.startTest();
                DevOps_RecordDeletionBatch batch = new DevOps_RecordDeletionBatch(objName,condition,processName);
                Database.executeBatch(batch,batchSize);
                Test.stopTest();
            } catch(DevOps_RecordDeletionBatch.appException e){
                exceptionCaught = true;
            }
        }
       
        //expecting to hit a custom exception for user access denied, expecting all lead scores to survive
        List<sixsense__X6sense_Lead_Scores__c> survivingLeadScores = [SELECT Id, CurrencyIsoCode FROM sixsense__X6sense_Lead_Scores__c];
        System.assertEquals(true,exceptionCaught, 'The user should have been denied access to delete lead scores.');
        System.assertEquals(leadScores.size(), survivingLeadScores.size(), 'All lead scores should survive');
        
    }

    @isTest
    static void test_bulkDeleteRecordsUnauthorizedObject(){
        retrieveTestData();
        // ensuring the test user has the necessary permissions
        System.runAs(authorizedUser) {
            System.assertEquals(true, FeatureManagement.checkPermission('RecordDeletionBatch'), 'The test user should have the correct custom permission assigned');
        }
        
        // attempting to delete all accounts created today
        String objName = 'Account';
        String condition = 'CreatedDate = TODAY';
        String processName = 'Test Batch';
        Integer batchSize = 10;
        Boolean exceptionCaught = false;
       
        System.runAs(authorizedUser) {
            try{
                Test.startTest();
                DevOps_RecordDeletionBatch batch = new DevOps_RecordDeletionBatch(objName,condition,processName);
                Database.executeBatch(batch,batchSize);
                Test.stopTest();
            } catch(DevOps_RecordDeletionBatch.appException e){
                exceptionCaught = true;
            }
        }

        //expecting to hit a custom exception for object access denied, expecting all accounts to survive
        List<Account> survivingAccounts = [SELECT Id FROM Account];
        System.assertEquals(true,exceptionCaught, 'The user should have been denied access to delete accounts.');
        System.assertEquals(accs.size(), survivingAccounts.size(), 'All accounts should survive');
        
    }

    @isTest
    static void test_6SenseLeadScoreScheduler(){
        Test.startTest();
        DevOps_LeadScoreDeletionScheduler lsdScheduler = new DevOps_LeadScoreDeletionScheduler();   
        String chron = '0 0 23 * * ?';        
        System.schedule('Test Sched', chron, lsdScheduler);
        Test.stopTest();
    }

    @isTest
    static void test_TaskScheduler(){
        Test.startTest();
        DevOps_TaskDeletionScheduler taskScheduler = new DevOps_TaskDeletionScheduler();   
        String chron = '0 0 23 * * ?';        
        System.schedule('Test Sched', chron, taskScheduler);
        Test.stopTest();
    }

}