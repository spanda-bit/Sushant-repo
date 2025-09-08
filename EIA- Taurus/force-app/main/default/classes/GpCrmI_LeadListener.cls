public without sharing class GpCrmI_LeadListener {
    @InvocableMethod(label='GpCrmI_LeadListener' 
                     description='GpCrmI_LeadListener'
                     category='Lead')
    public static void syncUp(List<Id> ids){
        System.debug('leads ids '+ids);
        GpCrmI_LeadBatchable.run(ids);
    }
}