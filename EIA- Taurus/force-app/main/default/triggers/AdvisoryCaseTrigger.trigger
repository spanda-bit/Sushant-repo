trigger AdvisoryCaseTrigger on Case (after update, after delete) {
   
    if(Trigger.isUpdate){
        AdvisoryCaseHandler.caseUpdate(Trigger.new, Trigger.oldMap);
    }
    else if(Trigger.isDelete){
        AdvisoryCaseHandler.caseDelete(Trigger.old);
    }
    
}