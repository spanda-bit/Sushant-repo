public without sharing class GpCrmI_CreditCheckListener {
    
    @InvocableMethod(label='GpCrmI_CreditCheckListener' 
                     description='GpCrmI_CreditCheckListener'
                     category='Opportunity')
    public static void syncUp(List<Id> ids){
        // Calling as batchable throws this error in prod:
        // Error Occurred: An Apex error occurred: System.AsyncException: 
        // Database.executeBatch cannot be called from a batch start, batch execute, or future method.
        // GpCrmI_CreditCheckBatchable.run(ids); 
        // For now we make a sync call instead of async
        List<Opportunity> records = [SELECT Id, Name, AccountId, Account.Name, DNBI__DnB_Status__c
                                     FROM Opportunity 
                                     WHERE Id IN :ids];
        GpCrmI_CreditCheckHelper.syncUpCreditCheck(records);
    }
}