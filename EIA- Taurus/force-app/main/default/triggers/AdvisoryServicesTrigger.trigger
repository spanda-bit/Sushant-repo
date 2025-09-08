trigger AdvisoryServicesTrigger on Advisory_Services__c (before update) {
    
    if(Trigger.isUpdate){
        AdvisoryServicesHandler.advisoryServiceUpdate(Trigger.new, Trigger.oldMap);
    }
}