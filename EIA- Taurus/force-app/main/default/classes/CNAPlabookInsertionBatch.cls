global class CNAPlabookInsertionBatch implements Database.Batchable<SObject> {
    public  string TestclasaccountIds{get;set;}
    // Start method to query Accounts
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        List<String>  accIdstobeinsertCM = new List<String>();
        
       list<CNA_Playbook_Insertion__mdt> lstOfMeta = [SELECT Id, Account_Ids_from_Excel__c  FROM CNA_Playbook_Insertion__mdt order by Sequence_Number__c];
        for(CNA_Playbook_Insertion__mdt cpimdt : lstOfMeta){
            
            if(cpimdt.Account_Ids_from_Excel__c !=null){
                List<String> splitedIds = cpimdt.Account_Ids_from_Excel__c.split(',');
                 //accIdstobeinsertCM.add(cpimdt.Account_Ids_from_Excel__c.split(','));
                 //accIdstobeinsertCM.addAll(splitedIds);
                 accIdstobeinsertCM=cpimdt.Account_Ids_from_Excel__c.split(',');
            
        }
        }
        system.debug('accIdstobeinsertCM size>>>>>>>>>'+accIdstobeinsertCM.size());
        system.debug('accIdstobeinsertCM>>>>>>>>>'+accIdstobeinsertCM);
        String query='SELECT Id, Name FROM Account WHERE Id IN:'+accIdstobeinsertCM;
        system.debug('query>>>>>>>>>'+query);
        if(Test.isrunningtest()){
        return Database.getQueryLocator([SELECT Id, Name FROM Account WHERE Id =: TestclasaccountIds]);
 
        }
        else{
            return Database.getQueryLocator([SELECT Id, Name FROM Account WHERE Id IN:accIdstobeinsertCM]);
        }
        
        
    }

    // Execute method to create child records
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        List<Cadence_Member__c > CNAToInsert = new List<Cadence_Member__c >();
        Cadence__c cd= [Select id from Cadence__c where Name = 'CNA Playbook'];
        for (Account acc : scope) {
            // Create a CNA Playbook for each Account
            Cadence_Member__c  CNA = new Cadence_Member__c ();
            CNA.Account__c = acc.Id; // Link to the Account
            CNA.Cadence__c =cd.Id;
            CNAToInsert.add(CNA);
        }
        
        // Insert all the CNA Playbook
        if (!CNAToInsert.isEmpty()) {
            try {
                insert CNAToInsert;
            } catch (DmlException e) {
                // Handle exceptions
                System.debug('Error inserting CNA Playbook: ' + e.getMessage());
            }
        }
    }

    // Finish method (optional)
    global void finish(Database.BatchableContext BC) {
        // Optional: Send an email or perform other actions after batch processing
        System.debug('Batch process completed.');
    }
}