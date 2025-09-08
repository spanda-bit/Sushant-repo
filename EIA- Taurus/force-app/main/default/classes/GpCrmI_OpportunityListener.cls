public without sharing class GpCrmI_OpportunityListener {

     @InvocableMethod(label='GpCrmI_OpportunityListener' 
                     description='GpCrmI_OpportunityListener'
                     category='Opportunity')
    public static void syncUp(List<Id> ids){
        GpCrmI_OpportunityBatchable.run(ids);
    }
    
    // How to run:
	// List<Id> opportunities = new List<Id>();
    // opportunities.add('0065200000IfVUMAA3');
    // GpCrmI_OpportunityListener.syncUp(opportunities);
    
}