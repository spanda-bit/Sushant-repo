public class UpdateAccountCheckboxBatch implements Database.Batchable<sObject> {
    
    private String query;
    
    public UpdateAccountCheckboxBatch(String query) {
        this.query = query;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {       
       return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Account> scope) {
        List<Account> updateAcc = new List<Account>();
        for(Account acc : scope) {
            if(acc.Zendesk_Last_Sync_DateTime__c == null || acc.Zendesk_Last_Sync_DateTime__c < acc.LastModifiedDate){
                acc.Zendesk_Daily_Sync_24_hrs__c = !acc.Zendesk_Daily_Sync_24_hrs__c;
                acc.Zendesk_Last_Sync_DateTime__c = system.now().addSeconds(60);
                updateAcc.add(acc);
            }
        }
        update updateAcc;
    }
 
    public void finish(Database.BatchableContext BC) {
    }
}