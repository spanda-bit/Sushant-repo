public class GpCrmI_DESDataViewerController {
    
    @AuraEnabled
    public static List<DES_Meeting__c> doGetMeetings(String recordId){ 
        return [SELECT Id, Contact_Info__c, Date__c, Meeting_Link__c, Status__c, Type__c, Google_Calendar_Link__c,
                ICal_Calendar_Link__c, Office_365_Calendar_Link__c, Outlook_Calendar_Link__c, Yahoo_Calendar_Link__c
                FROM DES_Meeting__c WHERE Parent_Lead__c = :recordId];
    }
    
    @AuraEnabled
    public static List<DES_Lead_Question__c> doGetQuestions(String recordId){ 
        return [SELECT Id, Lead_Intent_Answer__c, Lead_Intent_Question__c
                FROM DES_Lead_Question__c WHERE Parent_Lead__c = :recordId];
    }
    
    @AuraEnabled
    public static List<DES_Proposal__c> doGetProposals(String recordId){ 
        return [SELECT Id, Name, Price_Value__c, Order__c, Subtitle__c, Description__c, CurrencyIsoCode 
                FROM DES_Proposal__c WHERE Lead__c  = :recordId];
    }

    @AuraEnabled
    public static List<DES_Lead__c> doGetDesLeads(String recordId){
        return [SELECT Id, Name, DES_Id__c, Is_Test__c
        FROM DES_Lead__c WHERE Lead__c  = :recordId];
    }
    
}