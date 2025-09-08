@IsTest(IsParallel=true)
public class Bo_ArchiveTasksBatchableTest {
    
    @TestSetup
    static void setUp() {
        Country__c country = TestDataFactory.createCountry(True);
        //Create Account
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.BillingCountry = 'United States';
        insert acc;
        
        //Create Tasks
        List<Task> taskList = new List<Task>();
        while (taskList.size() < 10){
            Task task1 = new Task();
            task1.ActivityDate = Date.newInstance(2024,6,18);
            task1.CallDisposition = 'Succesfull';
            task1.CallDurationInSeconds = 140;
            task1.Description = 'this task should not be deleted';
            task1.Integrated_App_Source__c = 'Outreach';
            task1.OwnerId = UserInfo.getUserId();
            task1.Priority = 'High';
            task1.Related_To__c = acc.Id;
            task1.Status = 'Completed';
            task1.Subject = 'abc';
            task1.Tasksubtype = 'Task';
            task1.Type = 'Call';
            task1.WhatId = acc.Id;
            taskList.add(task1);
        }
        insert taskList;
    }
    
    @IsTest
    static void shouldExecuteTheBatchPrior2023() {
        // given
        // the tasks
        
        // when
        Test.startTest();
        Bo_ArchiveTasksBatchable.runForPrior2023(10);
        Test.stopTest();
        
        // then
        // we cannot assert that big objects were inserted due to Salesforce limitations
        
        
    }
    
    @IsTest
    static void shouldExecuteTheBatchLastYear() {
        // given
        // the tasks
        
        // when
        Test.startTest();
        Bo_ArchiveTasksBatchable.runForLastYear(10);
        Test.stopTest();
        
        // then
        // we cannot assert that big objects were inserted due to Salesforce limitations
        
        
    }
    
    @IsTest
    static void shouldInsertTaskBackupBigObjects() {
        // given
        List<Task> records = [SELECT Id, Subject, AccountId, Status, ActivityDate,CallDisposition,CallDurationInSeconds,CallType,CompletedDateTime,
                              CreatedById,CreatedDate,Description,Integrated_App_Source__c,LastModifiedById,LastModifiedDate,OwnerId,
                              Priority,RecordTypeId,Related_To__c,Task_Source__c,TaskSubtype,Type,WhatId,WhoId,
                              Gong__Associated_Accounts__c,Gong__Associated_Opportunities__c,Gong__Call_Outcome__c,Gong__Gong_Participants_Emails__c
                              FROM Task];
        
        // when
        Bo_ArchiveTasksBatchable batch = new Bo_ArchiveTasksBatchable('dummy query',10);
        batch.createBigObjects(records);
        
        // then
        // we cannot assert that big objects were inserted due to Salesforce limitations
    }
    
    @IsTest
    static void shouldDeleteTasks() {
        // given
        List<Task> records = [SELECT Id, Subject, AccountId, Status, ActivityDate,CallDisposition,CallDurationInSeconds,CallType,CompletedDateTime,
                              CreatedById,CreatedDate,Description,Integrated_App_Source__c,LastModifiedById,LastModifiedDate,OwnerId,
                              Priority,RecordTypeId,Related_To__c,Task_Source__c,TaskSubtype,Type,WhatId,WhoId,
                              Gong__Associated_Accounts__c,Gong__Associated_Opportunities__c,Gong__Call_Outcome__c,Gong__Gong_Participants_Emails__c
                              FROM Task];
        
        List<Database.SaveResult> saveResults = new List<Database.SaveResult>();
        Database.SaveResult saveResult1 = (Database.SaveResult) JSON.deserialize('{"success":false,"errors":[{"message":"error message","statusCode":"DUPLICATES_DETECTED"}]}', Database.SaveResult.class);
        Database.SaveResult saveResult2 = (Database.SaveResult) JSON.deserialize('{"success":true}', Database.SaveResult.class);
        
        saveResults.add(saveResult1);
        saveResults.add(saveResult2);
        
        // when
        Bo_ArchiveTasksBatchable batch = new Bo_ArchiveTasksBatchable('dummy query',10);
        batch.deleteTasks(records, saveResults);
        
        // then
        // we cannot assert that big objects were inserted due to Salesforce limitations
    }
    
}