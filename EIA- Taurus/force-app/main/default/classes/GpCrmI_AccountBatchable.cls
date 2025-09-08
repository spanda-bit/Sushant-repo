public class GpCrmI_AccountBatchable implements Database.Batchable<sObject>{
    
    private List<Id> ids;
    
    private GpCrmI_AccountBatchable(List<Id> ids){
        this.ids = ids;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM Account WHERE Id IN :ids]);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accounts){
        List<Id> ids = new List<Id>();
        for(Account account : accounts){
            ids.add(account.id);
        }
        GpCrmI_AccountHelper.syncUpByIds(ids);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('all given accounts synced.');
    }
    
    public static void run(List<Id> ids){
        if(System.isBatch() || System.isFuture() || System.isQueueable() || System.isScheduled()){
            // A batch, future, etc cannot call another batch in salesforce so execute it synchronously even with the
            // risk of CPU limit.
            GpCrmI_Logger.warning('running account sync up synchronously for '+ids.size()+' accounts','Account', 'GpCrmI_AccountBatchable');
            GpCrmI_AccountHelper.syncUpByIds(ids);
        }else{
            GpCrmI_AccountBatchable batch = new GpCrmI_AccountBatchable(ids);
            Database.executebatch(batch, 10);
        }

    }
    
}