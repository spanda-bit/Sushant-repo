public with sharing class GpCrmI_DiscountTierListener {
    @InvocableMethod(
        label='GpCrmI_DiscountTierListener'
        description='GpCrmI_DiscountTierListener'
        category='SBQQ__DiscountTier__c'
    )
    public static void syncUp(List<Id> recordIds) {
        Set<Id> schedulesIds = getScheduleIds(recordIds);
        syncUpBySchedulesIds(schedulesIds);
    }
    
    private static Set<Id> getScheduleIds(List<Id> recordIds) {
        Set<Id> schedulesIds = new Set<Id>();
        for (SBQQ__DiscountTier__c s : [SELECT SBQQ__Schedule__r.Id
                                        FROM SBQQ__DiscountTier__c
                                        WHERE Id IN :recordIds]) {
                                            schedulesIds.add(s.SBQQ__Schedule__r.Id);
                                        }
        return schedulesIds;
    }
    
    private static List<Id> getContractedPriceIds(Set<Id> schedulesIds) {
        Set<Id> ids = new Set<Id>();
        for (SBQQ__ContractedPrice__c cp : [SELECT Id
                                            FROM SBQQ__ContractedPrice__c
                                            WHERE SBQQ__DiscountSchedule__r.Id IN :schedulesIds
                                            AND SBQQ__Account__r.GPP_Client_Id__c != null]) {
                                                ids.add(cp.Id);
                                            }
        return new List<Id>(ids);
    }
    
    public static void syncUpBySchedulesIds(Set<Id> schedulesIds) {
        List<Id> ids = getContractedPriceIds(schedulesIds);
        GpCrmI_ContractedPricesBatchable.syncUp(ids);
    }
}