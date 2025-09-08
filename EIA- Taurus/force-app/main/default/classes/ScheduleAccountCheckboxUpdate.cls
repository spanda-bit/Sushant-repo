public class ScheduleAccountCheckboxUpdate implements Schedulable {
    public void execute(SchedulableContext SC) {
        DateTime lastModifiedDateToAccount = Date.today() -1;
        String query = 'SELECT Id, Zendesk_Daily_Sync_24_hrs__c,Zendesk_Last_Sync_DateTime__c,LastModifiedDate FROM Account WHERE BillingCountry != null AND LastModifiedDate >= '+lastModifiedDateToAccount.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        UpdateAccountCheckboxBatch batchObj = new UpdateAccountCheckboxBatch(query);
        Database.executeBatch(batchObj,100);
    }
}