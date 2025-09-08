//trigger just passes parameters to handler
trigger cpqQuoteTrigger on SBQQ__Quote__c (after delete, after insert, after undelete, after update, before delete, before insert, before update) {
    	
    
    
    objectTriggerHandler.MainEntry ('CPQ Quote', trigger.isBefore, trigger.isDelete, trigger.isAfter, trigger.isInsert, trigger.isUpdate, trigger.isExecuting,
    trigger.new, trigger.newMap, trigger.old, trigger.oldMap);

}