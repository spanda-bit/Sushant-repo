// Created by Andres Canavesi on 2024/06/26
// 
// SCM-645
// Bo_ArchiveTasksBatchable.runForPrior2023(20);
// Bo_ArchiveTasksBatchable.runForLastYear(20);
// where "20" represents the number of big objects to be created
// 
// Becnhmark: 100k records took 30 min to run (create big objects and delete the tasks)
// 
// SELECT Original_Id__c FROM Task_Backup__b 
// SELECT count(id) FROM Task WHERE  Owner.IsActive = true AND CALENDAR_YEAR(CreatedDate) < 2023 AND Owner.Profile.Name != 'Sales' AND IsDeleted = false
// SELECT count(id) FROM Task WHERE  owner.IsActive = false AND  IsArchived = true AND  CreatedDate < LAST_N_DAYS:365 AND IsDeleted = false
public class Bo_ArchiveTasksBatchable implements Database.Batchable<sObject>, Database.Stateful{
    private String query;
    private Integer limitRecords;
    private Integer bigObjectsCreated;
    private Integer bigObjectsCreationFailed;
    private Integer tasksDeleted;
    private Integer tasksDeletionFailed;
    private Integer tasksProcessed;
    private static final Integer BATCH_SIZE = 500;
    
    public Bo_ArchiveTasksBatchable(String query, Integer limitRecords){
        this.query = query;
        this.limitRecords = limitRecords;
        this.bigObjectsCreated = 0;
        this.tasksProcessed = 0;
        this.tasksDeleted = 0;
        this.tasksDeletionFailed = 0;
        this.bigObjectsCreationFailed = 0;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(this.query);
    }
    
    public void execute(Database.BatchableContext bc, List<Task > records){
        createBigObjects(records);
        
    } 
    
    public void finish(Database.BatchableContext bc){
        String message = 'Big objects created: '+this.bigObjectsCreated+' | Big objects creation failed: '+this.bigObjectsCreationFailed;
        message += ' | Tasks processed: '+this.tasksProcessed+' | Tasks deleted: '+this.tasksDeleted+' | Tasks deletion failed: '+this.tasksDeletionFailed;
        message += ' | Query: '+this.query;
        System.debug(message);
        GpCrmI_Logger.warning(message, 'Task', 'Bo_ArchiveTasksBatchable');
    }
    
    
    public static void runForPrior2023(Integer limitRecords){
        String query = Bo_ArchiveTasksBatchable.getQueryPrior2023(limitRecords);
        Bo_ArchiveTasksBatchable batch = new Bo_ArchiveTasksBatchable(query, limitRecords);
        Id batchId = Database.executebatch(batch, BATCH_SIZE);
    }
    
    public static void runForLastYear(Integer limitRecords){
        String query = Bo_ArchiveTasksBatchable.getQueryLastYear(limitRecords);
        Bo_ArchiveTasksBatchable batch = new Bo_ArchiveTasksBatchable(query, limitRecords);
        Id batchId = Database.executebatch(batch, BATCH_SIZE);
    }
    
    public void createBigObjects(List<Task > records){
        List<Task_Archive__b> bos = new List<Task_Archive__b>();
        for(Task record :records){
            Task_Archive__b bo = new Task_Archive__b();
            bo.Original_Id__c = record.Id;
            bo.Subject__c = record.Subject;
            bo.Account_Id__c = record.AccountId;
            bo.Status__c = record.Status;
            if(record.ActivityDate != null){
                bo.Activity_Date__c = Datetime.newInstance(record.ActivityDate.year(), record.ActivityDate.month(), record.ActivityDate.day()) ;                
            }
            bo.Call_Disposition__c = record.CallDisposition;
            bo.Call_Duration_In_Seconds__c = record.CallDurationInSeconds;
            bo.Call_Type__c = record.CallType;
            bo.Completed_Date_Time__c = record.CompletedDateTime;
            bo.Original_Created_By_Id__c = record.CreatedById;
            bo.Original_Created_Date__c = record.CreatedDate;
            bo.Description__c = record.Description;
            bo.Gong_Associated_Accounts__c = record.Gong__Associated_Accounts__c;
            bo.Gong_Associated_Opportunities__c = record.Gong__Associated_Opportunities__c;
            bo.Gong_Call_Outcome__c = record.Gong__Call_Outcome__c;
            bo.Gong_Gong_Participants_Emails__c = record.Gong__Gong_Participants_Emails__c;
            bo.Integrated_App_Source__c = record.Integrated_App_Source__c;
            bo.Original_Last_Modified_By_Id__c = record.LastModifiedById;
            bo.Original_Last_Modified_Date__c = record.LastModifiedDate;
            bo.Original_Owner_Id__c = record.OwnerId;
            bo.Priority__c = record.Priority;
            bo.Original_Record_Type_Id__c = record.RecordTypeId;
            bo.Related_To__c = record.Related_To__c;
            bo.Task_Source__c = record.Task_Source__c;
            bo.Task_Subtype__c = record.TaskSubtype;
            bo.Type__c = record.Type;
            bo.What_Id__c = record.WhatId;
            bo.Who_Id__c = record.WhoId;  
            
            bos.add(bo);
        }
        if(!Test.isRunningTest()){
            List<Database.SaveResult> bigObjectsSaveResults = Database.insertImmediate(bos);
            deleteTasks(records, bigObjectsSaveResults);
        }
    } 
    
    public void deleteTasks(List<Task> tasks, List<Database.SaveResult> bigObjectsSaveResults){
        this.tasksProcessed += bigObjectsSaveResults.size();
        List<Task> tasksToDelete = new List<Task>();
        for(Integer i = 0; i < bigObjectsSaveResults.size(); i++){
            Database.SaveResult result = bigObjectsSaveResults.get(i);
            Task task = tasks.get(i);
            if(result.isSuccess()){
                this.bigObjectsCreated++;
                tasksToDelete.add(task);
            }else{
                this.bigObjectsCreationFailed++;
            }
        }
        
        List<Database.DeleteResult> deleteResults = Database.delete(tasksToDelete, false);
        for(Database.DeleteResult deleteResult :deleteResults){
            if(deleteResult.isSuccess()){
                this.tasksDeleted++;
            }else{
                this.tasksDeletionFailed ++;
            }
        } 
    }
    
    public static String getTaskFields(){
        String query =  'SELECT Id, IsArchived, IsDeleted, Subject, AccountId, Status, ActivityDate,CallDisposition,CallDurationInSeconds,CallType,CompletedDateTime,';
        query +='CreatedById,CreatedDate,Description,Integrated_App_Source__c,LastModifiedById,LastModifiedDate,OwnerId,';
        query +='Priority,RecordTypeId,Related_To__c,Task_Source__c,TaskSubtype,Type,WhatId,WhoId ';
        query += ',Gong__Associated_Accounts__c,Gong__Associated_Opportunities__c,Gong__Call_Outcome__c,Gong__Gong_Participants_Emails__c';
        return query;
    }
    
    public static String getQueryPrior2023(Integer limitRecords){
        String query =  getTaskFields();
        query +=' FROM Task WHERE  Owner.IsActive = true AND CALENDAR_YEAR(CreatedDate) < 2023 AND IsDeleted = false ';
        query +=' AND Owner.Profile.Name != \'Sales\' ORDER BY CreatedDate LIMIT '+limitRecords+' ALL ROWS';
        return query;
    }
    
    public static String getQueryLastYear(Integer limitRecords){
        String query =  getTaskFields();
        query +=' FROM Task WHERE owner.IsActive = false AND  IsArchived = true AND  CreatedDate < LAST_N_DAYS:365 AND IsDeleted = false ';
        query +=' ORDER BY CreatedDate LIMIT '+limitRecords+' ALL ROWS';
        return query;
    }
}