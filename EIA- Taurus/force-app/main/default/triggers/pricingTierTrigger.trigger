//trigger just passes parameters to handler
trigger pricingTierTrigger on Pricing_Tier__c (after delete, after insert, after undelete, after update, before delete, before insert, before update) {
    	
    
    
    objectTriggerHandler.MainEntry ('Pricing Tier', trigger.isBefore, trigger.isDelete, trigger.isAfter, trigger.isInsert, trigger.isUpdate, trigger.isExecuting,
    trigger.new, trigger.newMap, trigger.old, trigger.oldMap);

}