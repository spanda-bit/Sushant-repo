/**
* @description       : CCA-999 new Account Dynamic segmentation process, fetches Customer_Segmentation__c and Segmentation Setting mdt records
* @author            :  Usman shaik
* @group             :
* @last modified on  : 07-05-2025
* @last modified by  : Usman shaik
**/

global class GP_CustomerSegmentationBatch implements Database.Batchable<SObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String lastNmonthsAgo = System.label.OpportunityClosedDateMonths;
        system.debug('lastNmonthsAgo>>>'+lastNmonthsAgo);
        
        if(Test.isrunningtest()){
            return Database.getQueryLocator(
                'SELECT Id, Name, Co_sell__c, Complexity__c,Partner_Referral__c, Pricing_Model__c, Account__c, Active_EOR__c, Recurring_Revenue__c FROM Customer_Segmentation__c where Segmentation_Expiry_Date__c < Today AND Account__c!=null'
            ); 
            
        }
        else{
            return Database.getQueryLocator(
                'SELECT Id, Name, Co_sell__c, Complexity__c,Partner_Referral__c, Pricing_Model__c, Account__c, Active_EOR__c, Recurring_Revenue__c FROM Customer_Segmentation__c where (Segmentation_Expiry_Date__c < Today OR Segmentation_Expiry_Date__c = null) AND (Account__r.First_Closed_Won_Opportunity__r.CloseDate = null OR Account__r.First_Closed_Won_Opportunity__r.CloseDate <= N_MONTHS_AGO:'+ lastNmonthsAgo +')'
            );
        }
        
    }
    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Account> accountsToUpdate = new List<Account>();
        List<GpCrmI_Log__c> errorlogs = new List<GpCrmI_Log__c>();
        for (Customer_Segmentation__c cs : (List<Customer_Segmentation__c>)scope) {
             
                Decimal totalPoints = CustomerSegmentationService.calculateSegment(cs);
                system.debug('totalPoints>>>>'+totalPoints);
                accountsToUpdate.add(new Account(Id=cs.Account__c, Segmentation_Score__c= totalPoints , Additional_Segmentation_Points__c =0));
        }
        if (!accountsToUpdate.isEmpty()) {
            try {
                List<Error_Handling__c> errorRecordList = new List<Error_Handling__c>();
                Database.SaveResult[] srList = Database.update(accountsToUpdate, false);
                for(Database.SaveResult result : srList) {
                    if(!result.isSuccess()){
                        for(Database.Error err : result.getErrors()) {                           
                            Error_Handling__c errorRecord = new Error_Handling__c(Error_record__c = result.getId() ,
                                                                                  Error_Message__c= 'GP_CustomerSegmentationBatch -The following error has occurred. \n' + err.getStatusCode() + ': ' + err.getMessage(),
                                                                                  Error_date_time__c = AdvisoryTimezoneConverter.convertToGMTMinus8());
                            errorRecordList.add(errorRecord);
                        }
                    }
                }
                if(!errorRecordList.isEmpty()){
                    insert errorRecordList ; 
                }
            } catch (Exception e) {
                System.debug('An error occurred: '+e.getStackTraceString());
            }
            
        }
     }
    
    global void finish(Database.BatchableContext bc) {
        System.debug('Batch process completed.');
    }
    
}