// IMPORTANT: do not forget to imlement "Database.Stateful" to count the records properly and iterate over all the big objects
public class Bo_CountTasksBatchable implements Database.Batchable<sObject>, Database.Stateful {
    
    private String key;
    private Integer recordsCount;
    private Integer batchCount;
    private static Integer BATCH_SIZE = 1000;
    
    public Bo_CountTasksBatchable(String keyParam, Integer recordsCount) {
        this.key = keyParam;
        this.recordsCount = recordsCount;
        this.batchCount = 1;
    }
    
    public Iterable<SObject> start(Database.BatchableContext bc) {
        return [SELECT Id, Original_Id__c, CreatedDate FROM Task_Archive__b WHERE Original_Id__c > :this.key LIMIT 49999];            
    }
    
    // Batches of records tend to execute in the order in which they’re received from the start method. However, 
    // the order in which batches of records execute depends on various factors. The order of execution isn’t guaranteed.
    public void execute(Database.BatchableContext bc, List<Task_Archive__b> records){
        countRecords(records);
        
    } 
    
    public void countRecords(List<Task_Archive__b> records){
        this.key = records.get(records.size() -1).Original_Id__c;
        
        this.recordsCount = this.recordsCount + records.size();
        this.batchCount++;
        System.debug('batch for key: '+key+' records: '+this.recordsCount+' batch count: '+this.batchCount);
    }
    
    public void finish(Database.BatchableContext bc){
        List<Task_Archive__b> records = [SELECT Id, Original_Id__c FROM Task_Archive__b WHERE Original_Id__c > :this.key LIMIT 1];
        if(records.size() > 0 ){
            run(this.key, this.recordsCount);
        }else{
            System.debug('all records processed. Record count: '+this.recordsCount+ ' batch count: '+this.batchCount);
        }
    }
    
    private static void run(String key, Integer recordsCount){
        System.debug('**** records count so far: '+recordsCount+' last key: '+key);
        Bo_CountTasksBatchable batch = new Bo_CountTasksBatchable(key, recordsCount);
        Id batchId = Database.executebatch(batch, BATCH_SIZE);
    }
    
    // Bo_CountTasksBatchable.run();
    public static void run(){
        run('0', 0);
    }
}