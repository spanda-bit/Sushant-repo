public with sharing class AdvisoryBillingTriggerHandler {
    
    /**
     * Returns the current date in the GMT-8 timezone.
     */
    private static Date getTheGMTMinus8Date() {
        return AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
    }

    /**
     * Marks Billable for Current Month as true/false and Marks Billable Until Tenth true/false depending on the current GMT -8:00 date and the Billable Date Field.
     * @param newRecordList - This will hold Trigger.new value meaning list of Advisory Billing record that got created or updated.
     * @param oldMap - This will hold prior list of Advisory Billing records that got updated it will give null when the record is created.
     * @param isNew - This will be set to true if the records is created and False on update. 
     */
    public static void recordHandler(List<Advisory_Billing__c> newRecordList, Map<Id,Advisory_Billing__c> oldMap, Boolean isNew){
        
        Date currentDate = getTheGMTMinus8Date();

        for( Advisory_Billing__c newRecord : newRecordList ){
            
            if(isNew || oldMap.get(newRecord.Id).Billable_Date__c != newRecord.Billable_Date__c){
                
                AdvisoryBillingBillableHandler.handleBillableForCurrentMonth(newRecord, currentDate);
                AdvisoryBillingBillableHandler.handleBillableUntilTenth(newRecord, currentDate);
                if(!isNew)
                    System.debug('currntDate: '+currentDate+' Oldate: '+oldMap.get(newRecord.Id).Billable_Date__c+' newdate: '+newRecord.Billable_Date__c+' Billable: '+newRecord.Billable_for_Current_Month__c+' Until 10th'+newRecord.Billable_Until_Tenth__c);
            }

            if(!isNew && oldMap.get(newRecord.Id).Billed__c != newRecord.Billed__c && newRecord.Billed__c){
                AdvisoryBillingBillableHandler.handleBillableUntilTenth(newRecord, currentDate);
            }
        }
    }
}