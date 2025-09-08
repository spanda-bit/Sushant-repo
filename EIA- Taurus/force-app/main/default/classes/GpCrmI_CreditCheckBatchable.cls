public class GpCrmI_CreditCheckBatchable implements Database.Batchable<sObject>{
    private List<Id> ids;
    
    public GpCrmI_CreditCheckBatchable(List<Id> ids){
        this.ids = ids;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Name, AccountId, Account.Name, DNBI__DnB_Status__c
                                         FROM Opportunity 
                                         WHERE Id IN :ids]);
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> opportunities){
        GpCrmI_CreditCheckHelper.syncUpCreditCheck(opportunities);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('all given opportunities for credit check synced.');
    }
    
    public static void run(List<Id> ids){
        GpCrmI_CreditCheckBatchable batch = new GpCrmI_CreditCheckBatchable(ids);
        Id batchId = Database.executebatch(batch, 100);
    }
    
}