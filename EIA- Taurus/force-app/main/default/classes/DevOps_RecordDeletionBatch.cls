public class DevOps_RecordDeletionBatch implements Database.Batchable<sObject>{
    public String objName;
    public String processName;
    public String query;
    // needs to remain private so the whitelist can't be manipulated from calling the script
    private List<String> objWhiteList = new List<String>{'sixsense__X6sense_Lead_Scores__c','Task'};

    public DevOps_RecordDeletionBatch(String objName, String whereCondition, String processName){
        this.objName = objName;
        this.processName = processName;
        this.query = 'SELECT Id FROM '+objName+' WHERE '+whereCondition;
    }
    // query records based on the passed object & where condition
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator(query);
    }
    // delete results in batches & create error logs
    public void execute(Database.BatchableContext bc, List<sObject> records){
        // prevent the deletion from running if the user is not assigned to the permission set
        if(!FeatureManagement.checkPermission('RecordDeletionBatch')){
            System.abortJob(bc.getJobId());
            throw new appException('Access restricted - you do not have permission to run this operation.');
        }
        // prevent the deletion from running if the passed object is not whitelisted
        else if(!objWhiteList.contains(objName)){
            System.abortJob(bc.getJobId());
            throw new appException('Object not whitelisted - batch job was aborted.');
        }
        else{
            Database.DeleteResult[] deleteResults = Database.delete(records, false);
            if(!deleteResults.isEmpty()){
                GpCrmI_Logger.saveLogs(deleteResults, objName, processName);
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){}

    public class appException extends Exception {}

}