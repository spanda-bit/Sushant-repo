global class DevOps_TaskDeletionScheduler implements Schedulable{
    global void execute(SchedulableContext sc) {
        String objName = 'Task';
        String condition = 'isOutreachJunkTask__c = true AND CreatedDate < LAST_N_MONTHS:6';
        String dateSuffix = Date.today().month().toString()+'-'+Date.today().year().toString();
        String processName = 'JunkTaskDeletion_'+dateSuffix;
        Integer batchSize = 500;
        DevOps_RecordDeletionBatch batch = new DevOps_RecordDeletionBatch(objName, condition, processName); 
        Database.executeBatch(batch, batchSize);
    }
}