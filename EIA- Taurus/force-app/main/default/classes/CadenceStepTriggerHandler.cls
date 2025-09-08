public without sharing class CadenceStepTriggerHandler{
     CadenceStepTriggerHelper helper = new CadenceStepTriggerHelper();
    
    public void beforeInsert(List<Cadence_Step__c> newCadenceSteps) {
        system.debug('==newCadenceSteps='+newCadenceSteps);
        helper.preventDuplicateStepNumbers(newCadenceSteps);
    }
    public void beforeUpdate(List<Cadence_Step__c> newCadenceSteps , Map<Id, Cadence_Step__c> oldMapOfCadenceSteps) {
         system.debug('==newCadenceSteps='+newCadenceSteps);
         system.debug('==oldMapOfCadenceSteps='+oldMapOfCadenceSteps);
        List<Cadence_Step__c> updatedCadenceSteps  = new List<Cadence_Step__c>();
        for(Cadence_Step__c cadStep : newCadenceSteps){
            if(oldMapOfCadenceSteps != null && cadStep.Step_Number__c != oldMapOfCadenceSteps.get(cadStep.id).Step_Number__c){
                updatedCadenceSteps.add(cadStep);
            }
        }
        if(updatedCadenceSteps.size() > 0){
            helper.preventDuplicateStepNumbers(updatedCadenceSteps);
        }
    }
    
}