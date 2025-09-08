trigger CadenceStepTrigger on Cadence_Step__c (before insert, before update) {
    CadenceStepTriggerHandler handler = new CadenceStepTriggerHandler();
    if(trigger.isInsert && trigger.isBefore){
        handler.beforeInsert(Trigger.new);
    }
    else if(trigger.isUpdate && trigger.isBefore){
        handler.beforeUpdate( Trigger.new, Trigger.oldMap);
    }
                                                
}