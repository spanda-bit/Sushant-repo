public without sharing class GpCrmI_ContractedPricesListener {
    @InvocableMethod(label='GpCrmI_ContractedPricesListener' 
                     description='GpCrmI_ContractedPricesListener'
                     category='SBQQ__ContractedPrice__c')
    public static void syncUp(List<Id> recordIds){
        // In this case we do not use Batchable to avoid overkill.
        // We do not expect here a huge collection of records. Mostly it will be only one 
        // We may implement it in case we face performance issues
        GpCrmI_ContractedPricesBatchable.syncUp(recordIds); 
    }
}