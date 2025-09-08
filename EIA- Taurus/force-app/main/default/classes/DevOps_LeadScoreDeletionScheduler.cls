global class DevOps_LeadScoreDeletionScheduler implements Schedulable{
    global void execute(SchedulableContext sc) {
        String objName = 'sixsense__X6sense_Lead_Scores__c';
        String condition = 'CreatedDate < LAST_N_DAYS:90';
        String dateSuffix = Date.today().month().toString()+'-'+Date.today().year().toString();
        String processName = '6SenseLeadScoreDeletion_'+dateSuffix;
        Integer batchSize = 500;
        DevOps_RecordDeletionBatch batch = new DevOps_RecordDeletionBatch(objName, condition, processName); 
        Database.executeBatch(batch, batchSize);
    }
}