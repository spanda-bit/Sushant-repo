trigger UserTrigger on User (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    if(trigger.isInsert){
        /*if(trigger.isBefore){changes related to EIA-3559
            UserTriggerHandler.beforeInsert(trigger.new,'insert');
        }*/
        if(trigger.isAfter){
            UserTriggerHandler.addPermissionSet(trigger.new);
        }
    }
    /*else if (trigger.isUpdate) {
        if(trigger.isBefore){
            UserTriggerHandler.beforeUpdate(trigger.new, trigger.oldMap,'update');/*changes related to EIA-3559
        }
    }*/
}