public without sharing class CadenceStepTriggerHelper {
   
    public void preventDuplicateStepNumbers(List<Cadence_Step__c> newCadenceStepList) {
         system.debug('==newCadenceSteps='+newCadenceStepList);
         Set<Id> cadenceIds = new Set<Id>();
        Map<Id,List<Cadence_Step__c>> mapOfCadences = new Map<Id,List<Cadence_Step__c>>();
        List<Cadence_Step__c> cadenceStepList = new List<Cadence_Step__c>();
        
        for(Cadence_Step__c cadStep : newCadenceStepList){
            cadenceIds.add(cadStep.Cadence__c);    
        }
        
        List<Cadence__c> cadencesWithCadenceSteps = [Select Id,(Select Id,Step_Number__c from Playbook_Steps__r) from Cadence__c where Id in :cadenceIds];
        for(Cadence__c cad:cadencesWithCadenceSteps){
            mapOfCadences.put(cad.Id,cad.Playbook_Steps__r);
        }
        
        for(Cadence_Step__c cadStep: newCadenceStepList){
            if(mapOfCadences.containsKey(cadStep.Cadence__c)){
                for(Cadence_Step__c cad:mapOfCadences.get(cadStep.Cadence__c)){
                    if(cad.Step_Number__c==cadStep.Step_Number__c){
                        cadenceStepList.add(cadStep);
                    } 
                }
            }
        }
        
        for(Cadence_Step__c cad:cadenceStepList){
            cad.addError('Cadence Step Number is Already Exists in Cadence');
        }
    }
}