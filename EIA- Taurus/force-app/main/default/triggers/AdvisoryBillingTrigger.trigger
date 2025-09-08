trigger AdvisoryBillingTrigger on Advisory_Billing__c (before insert, before update) {
 
    AdvisoryBillingTriggerHandler.recordHandler(Trigger.new, Trigger.oldMap, Trigger.isInsert);
}