/*****************
@Author : Usman shaik
@Createddate : 15-9-2024
@params : none 
@Describsion : This apex class handles the customer adoption paths on account layout 
**********************/

public without sharing class CnaAdoptionController {

    @AuraEnabled(cacheable=true)
    public static Customer_Adoption__c getRelatedCnaRecord(Id accId) {
        system.debug('accountId>>>>>>'+accId);
        List<Customer_Adoption__c> results =[SELECT Id,CSM_Owner__c,OwnerId,Account__r.GPP_Client_Id__c,Expected_CSM_Adoption_Successful_date_up__c,Current_Stage_Length__c,Due_Date__c,
                                             SE_Confirmed_Access_to_GPP__c,SE_Confirmed_Banking_Details__c,SE_GMP_Call_Scheduled__c,SE_Internal_Handoff_Complete__c,Stage__c,If_Partner_Opp_Included_Partner_on_GMP__c,Customer_Engaged__c,
                                             Re_assignment_Note__c,Added_to_GPP__c,Adoption_Successful_date__c,Has_professional_to_add__c,CSM_Adoption_Status__c,Account__r.Active_EOR__c,Re_Engagement_Status__c,Delayed_Adoption_Status__c
                                             ,Reengagement_Reason__c,Reengagement_Attempt__c,Previous_Stage__c,Notes__c,Delay_Reason__c,Follow_up_Count__c,Delayed_Adoption_Notes__c,Re_Engagement_Notes__c,SE_Re_Engagement_Notes_by_CSM__c,Delayed_Adoption_Notes_by_CSM__c
                                             FROM Customer_Adoption__c 
                                             WHERE Account__c = :accId 
                                             ORDER BY createddate DESC 
                                             LIMIT 1];
        system.debug('cnaAdoptionlist>>>>>>'+results);
        
        Customer_Adoption__c cnaAdoptionlist = null;
        if(results.size() > 0 ){
            cnaAdoptionlist = results.get(0);
        }
        
        
        return cnaAdoptionlist; 
        
    }
    @AuraEnabled(cacheable=true)
    public static list<CNA_Stage_Fields__mdt> getStageFieldsLoad(String stageName) {
        system.debug('stageName>>>>>>'+stageName);
        list<CNA_Stage_Fields__mdt> cnaAdoptionFieldlist=[SELECT Field_API_Name__c,IsMandatory__c,Order_Number__c,Is_Read_Only__c
                                                          FROM CNA_Stage_Fields__mdt WHERE Stage_Name__c = :stageName AND SObject_Name__c = 'Customer_Adoption__c' AND Display_on_UI__c = true order by Order_Number__c];
        system.debug('cnaAdoptionFieldlist>>>>>>'+cnaAdoptionFieldlist);
        
        return cnaAdoptionFieldlist;
        
    }

    // The below mdt should be updated based on the picklist values on customer adoption stage fields as per business needs
    @AuraEnabled(cacheable=true)
    public static list<Customer_Adoption_Stage__mdt> getStageNames() {
        
        List<Customer_Adoption_Stage__mdt> lstOfcustomerAdoptionStages=[ SELECT Id, DeveloperName, MasterLabel, Stage_Order__c, Stage_Name__c FROM Customer_Adoption_Stage__mdt order by Stage_Order__c];
        system.debug('lstOfcustomerAdoptionStages>>>>>>'+lstOfcustomerAdoptionStages);
        
        return lstOfcustomerAdoptionStages; 
        
    }
     
}