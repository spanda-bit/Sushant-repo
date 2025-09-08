// TmpAccountTerritoryAssignmentBatch.run(1);
public class TmpAccountTerritoryAssignmentBatch implements Database.Batchable<sObject>, Database.Stateful{
    
    private Integer limitRecords;
    private static final Integer BATCH_SIZE = 100;
    
    public TmpAccountTerritoryAssignmentBatch(Integer limitRecords) {
        this.limitRecords = limitRecords;
        
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Account__c, LD_Territory__c, Account_Owner__c, BDR_Account_Owner__c, 
                                         Error_Summary__c, Error_Full_Message__c, Process_Date__c,
                                         Account__r.LD_Territory__c
                                         FROM Tmp_Account_Territory_Assignment__c 
                                         WHERE Process_Date__c = null
                                         LIMIT :this.limitRecords]);
    }
    
    public void execute(Database.BatchableContext bc, List<Tmp_Account_Territory_Assignment__c> records) {
        List<Account> accounts = new List<Account>();
        // Map key = account id
        Map<Id, Tmp_Account_Territory_Assignment__c> territoryMaps = new Map<Id, Tmp_Account_Territory_Assignment__c>();
        for(Tmp_Account_Territory_Assignment__c record :records){
            Account acc = new Account();
            acc.Id = record.Account__c;
            acc.OwnerId = record.Account_Owner__c;
            acc.LD_Territory__c = record.LD_Territory__c;
            if(record.BDR_Account_Owner__c != null) acc.BDR_Owner__c = record.BDR_Account_Owner__c;
            accounts.add(acc);
            
            territoryMaps.put(record.Account__c, record);
            
            
        }
        List<Database.SaveResult> saveResults = Database.update(accounts, false);
        GpCrmI_Logger.saveLogs(saveResults, 'Account', 'TmpAccountTerritoryAssignmentBatch');
        
        for (Database.SaveResult sr : saveResults) {
            Tmp_Account_Territory_Assignment__c territory = territoryMaps.get(sr.getId());
            if (!sr.isSuccess()) {
                territory.Error_Full_Message__c = JSON.serialize(sr.getErrors());
                territory.Error_Summary__c = territory.Error_Full_Message__c != null ? territory.Error_Full_Message__c.abbreviate(250) : 'null';
            }else {
                territory.Process_Date__c = Datetime.now();
            }
        }
        
        update records;
    }
    
    public void finish(Database.BatchableContext bc) {
        String message = 'Accounts territory process finished/ Limit: '+this.limitRecords;
        System.debug(message);
        GpCrmI_Logger.info(message, 'Account', 'TmpAccountTerritoryAssignmentBatch');
    }
    
    public static void run(Integer limitRecords) {
        TmpAccountTerritoryAssignmentBatch batch = new TmpAccountTerritoryAssignmentBatch(limitRecords);
        Id batchId = Database.executebatch(batch, BATCH_SIZE);
    }
    
    
}