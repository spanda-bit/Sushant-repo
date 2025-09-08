public class AdvisoryBatchBillableUntil10th implements Database.Batchable<SObject>, Database.Stateful {
    
    Integer totalRecordCount = 0;
    Integer failRecordCount = 0;
    Boolean isFailRecordFromTestClass = false;
    
     /**
     * Start method to provide the query locator for record retrieval.
     * This method retrieves records from the 'Advisory_Services__c' object where the 'Status__c' is Active AND 'Contract_Start_Date__c' is not null and some more conditions based on the current date.
     * @param BC Batchable context
     * @return Database.QueryLocator for the records to process
     */
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // Get the current date in GMT-8 timezone
        Date currentDate = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
        System.debug('Batch Date:'+currentDate);

        String query = 'SELECT Id, Name, Billable_Until_10th__c, Month_of_Service__c, Status__c, Contract_Start_Date__c, Advisory_Pricing_Model__c FROM Advisory_Services__c WHERE Status__c != \'Closed Fully Billed\' AND Contract_Start_Date__c != null';
 		
        if(currentDate.day() == 1){
            query += ' AND Advisory_Previous_Month_Billable_Hours__c = null AND Advisory_Previous_Month_Billable_Minutes__c = null';
        }
        else if(currentDate.day() == 11){
            query += ' AND Billable_Until_10th__c = true';
        }
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Advisory_Services__c> scope) {
        // Create a set to hold records that need updating
        List<Advisory_Services__c> recordsToUpdate = new List<Advisory_Services__c>();
        // Get the current date in GMT-8 timezone
        Date currentDate = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
        String updatedBatchTimeString = 'Updated by AdvisoryBatchBillableUntil10th - '+ AdvisoryTimezoneConverter.convertToGMTMinus8();
        // Iterate through the scope of records
        for (Advisory_Services__c record : scope) {
            if(record.Status__c == 'Not Started'){
                if(currentDate.day() == 1 && record.Contract_Start_Date__c == currentDate){
                    record.Status__c = 'Active';
                    record.Updated_By_Batch__c = updatedBatchTimeString;
                    recordsToUpdate.add(record);
                }
            }
            if(record.Status__c == 'Active' && record.Advisory_Pricing_Model__c != 'Hourly T&M' && record.Name.indexOf('Fixed Priced Documents') != 0){
                if(AdvisoryBillableUntil10thHandler.advisoryHandler(record)) {
                    if(!recordsToUpdate.contains(record)){
                        if(isFailRecordFromTestClass){
                            record.Contract_Start_Date__c = null;
                        }
                        record.Updated_By_Batch__c = updatedBatchTimeString;
                        recordsToUpdate.add(record);
                    }
                }
                if(currentDate.day() == 1 && record.Month_of_Service__c >= 1){
                    record.Updated_By_Batch__c = updatedBatchTimeString;
                    //record.Month_of_Service__c = AdvisoryServicesHandler.getMonthOfService(record.Contract_Start_Date__c);
                    if(!isFailRecordFromTestClass){
                        record.Month_of_Service__c = 1 + record.Contract_Start_Date__c.monthsBetween(AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt());
                    }
                    if(!recordsToUpdate.contains(record))
                        recordsToUpdate.add(record);
                }
            }   
        }

        // Check if there are records to update and perform the updates
        if (!recordsToUpdate.isEmpty()) {
            try {
                totalRecordCount = totalRecordCount + recordsToUpdate.size();
                List<Error_Handling__c> errorRecordList = new List<Error_Handling__c>();
                Database.SaveResult[] srList = Database.update(recordsToUpdate, false);
                for(Database.SaveResult result : srList) {
                    if(!result.isSuccess()){
                        for(Database.Error err : result.getErrors()) {                           
                            Error_Handling__c errorRecord = new Error_Handling__c(Error_record__c = result.getId() ,
                                                                                  Error_Message__c= 'AdvisoryBatchBillableUntil10th -The following error has occurred. \n' + err.getStatusCode() + ': ' + err.getMessage(),
                                                                                  Error_date_time__c = AdvisoryTimezoneConverter.convertToGMTMinus8());
                            errorRecordList.add(errorRecord);
                        }
                    }
                }
                if(!errorRecordList.isEmpty()){
                    failRecordCount = failRecordCount + errorRecordList.size();
                    insert errorRecordList ; 
                }
            } catch (Exception e) {
                System.debug('An error occurred: '+e.getStackTraceString());
            }
            
        }
    }
    /**
     * Finish method for any post-processing or notifications (optional).
     * @param BC Batchable context
     */
    public void finish(Database.BatchableContext BC) {
        //send notifications.
        if(failRecordCount > 0) {
            Integer updateRec = totalRecordCount - failRecordCount;
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.toAddresses = getToAddresses();
            mail.subject = 'Urgent: AdvisoryBatchBillableUntil10th Batch Process Failure Notification';
            mail.plainTextBody = 'Hi Team, \n\n'+
                                 'This is to inform you that the recent batch process, "AdvisoryBatchBillableUntil10th" encountered errors and failed to update records. \n\n'+
                                 'Batch Name: AdvisoryBatchBillableUntil10th \n'+ 
                                 'Execution Date/Time (GMT-8): '+AdvisoryTimezoneConverter.convertToGMTMinus8()+ '\n'+
              					 'Records Failed: '+failRecordCount+ '\n'+
                                 'Records Updated: '+updateRec+ '\n\n'+
                                 'Regards, \n Salesforce Team.';
            Messaging.sendEmail(new Messaging.Email[] { mail });           
        } 
    }
    
    public List<String> getToAddresses(){
        List<String> emailList = new List<String>();
        List<User> userList = [SELECT Id, email FROM User
                               WHERE Id IN (SELECT userorgroupid FROM groupmember
                                            WHERE group.name = 'Batch Fails toAddresses')];
        if(!userList.isEmpty()){
            for(User u : userList){
                emailList.add(u.email);
            }
        }
        return emailList;
    }
    
    @TestVisible 
    private void failRecord() {
       isFailRecordFromTestClass = true;
    }    
}