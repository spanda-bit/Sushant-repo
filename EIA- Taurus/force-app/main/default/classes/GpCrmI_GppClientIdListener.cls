public without sharing class GpCrmI_GppClientIdListener {
    
    /**
     * Test manually as:
     * GpCrmI_GppClientIdListener.syncUp(new List<Id>{'001Dy00000yQLGWIA4'});
     */
    
    @InvocableMethod(label='GpCrmI_GppClientIdListener' 
                     description='GpCrmI_GppClientIdListener'
                     category='Account')
    public static void syncUp(List<Id> accountIds){
        // Sync up for Self Serve
        GpCrmI_OpportunityHelper.syncUpContractorOnly(accountIds);
   		
        /*
		Generate a new CrmIntegrationDto (payloadType='ContractedPrice') for each account whose ClientId has
		been updated. 
		*/ 
        for(Id accId: accountIds){
        	GpCrmI_ContractedPriceHelper.createContractedPriceDtoByAccountId(accId);
        }
    }
}