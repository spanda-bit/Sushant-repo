public with sharing class AdvisoryCaseHandler {
    
    private static final Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Advisory_Case').getRecordTypeId();
    private static Set<Id> adServiceToUpdateBillableHrs = new Set<Id>();
    private static Set<Id> adServiceToUpdateBilledHrs = new Set<Id>();
    private static Set<Id> adServiceToUpdatePreBillableHrs = new Set<Id>();

    private static void updateAdvisoryServiceRecords(){
        if(!adServiceToUpdateBillableHrs.isEmpty())
            AdvisoryCaseHoursHandler.updateAdvisoryServiceBillableHrs(adServiceToUpdateBillableHrs);
        if (!adServiceToUpdateBilledHrs.isEmpty())
            AdvisoryCaseHoursHandler.updateAdvisoryServiceBilledHrs(adServiceToUpdateBilledHrs);
        if(!adServiceToUpdatePreBillableHrs.isEmpty())
            AdvisoryCaseHoursHandler.updateAdvisoryServicePreBillableHrs(adServiceToUpdatePreBillableHrs);
    }

    public static void caseUpdate(List<Case> newRecords, Map<Id,Case> oldMap){
        
        for (Case caseRecord : newRecords) {
            if(caseRecord.RecordTypeId == recordTypeId){
                    
                //Check if Current Month Billable Hours or Current Month Billable Minutes got updated
                if(caseRecord.Current_Month_Billable_Hours__c != oldMap.get(caseRecord.Id).Current_Month_Billable_Hours__c || caseRecord.Current_Month_Billable_Minutes__c != oldMap.get(caseRecord.Id).Current_Month_Billable_Minutes__c)
                    adServiceToUpdateBillableHrs.add(caseRecord.Advisory_Service__c);
                
                //Check if Total Billed Hours or Total Billed Minutes got updated.
                if(caseRecord.Total_Billed_Hours__c != oldMap.get(caseRecord.Id).Total_Billed_Hours__c || caseRecord.Total_Billed_Minutes__c != oldMap.get(caseRecord.Id).Total_Billed_Minutes__c)
                    adServiceToUpdateBilledHrs.add(caseRecord.Advisory_Service__c);
                
                //Check if Previous Month Billable Hours or Previous Month Billable Minutes got updated
                if(caseRecord.Previous_Month_Billable_Hours__c != oldMap.get(caseRecord.Id).Previous_Month_Billable_Hours__c || caseRecord.Previous_Month_Billable_Minutes__c != oldMap.get(caseRecord.Id).Previous_Month_Billable_Minutes__c)
                    adServiceToUpdatePreBillableHrs.add(caseRecord.Advisory_Service__c);
            }
        }

        updateAdvisoryServiceRecords();
    }

    public static void caseDelete(List<Case> newOrOldRecords){
        
        for (Case caseRecord : newOrOldRecords) {
            System.debug('Record Type: '+(caseRecord.RecordTypeId == recordTypeId));
            if(caseRecord.RecordTypeId == recordTypeId){
                adServiceToUpdateBillableHrs.add(caseRecord.Advisory_Service__c);
                adServiceToUpdateBilledHrs.add(caseRecord.Advisory_Service__c);
                adServiceToUpdatePreBillableHrs.add(caseRecord.Advisory_Service__c);
            }
        }
        updateAdvisoryServiceRecords();
    }
}