/***
 * Created By :  Purva
 * Creage Date : 26-Feb-2024
 * 
 * Description : This class is fetching the data of NPS and CSAT from Account.
 * 
 * Modification:
 *---------------------------------------------------------------------------------------------------- 
 * Purav         M-0001                             CCA-99 jira : [Survey Responses] - Customer Satisfaction Widget_Changes
 * 
 * 
 ****************************/


public with sharing class NPSCSATController {
    @AuraEnabled(cacheable=true)
    public static  Decimal getNPSRecord(string accId) {
        Account acc = [select id,Total_NPS_Calculation__c from account where id =: accId];
        return acc.Total_NPS_Calculation__c;
    
    }
    @AuraEnabled(cacheable=true)
    public static Decimal getCSATRecord(String accid) {
        Account acc = [select id,All_Time_CSAT_Percent__c from account where id =: accid];
            
        return acc.All_Time_CSAT_Percent__c;
    
    }
}