/**
* AdvisoryBillingBatchBillable - Batchable class to process Advisory Billing records based on their billable status.
* This class retrieves records from the 'Advisory_Billing__c' object and updates them if they meet certain criteria.
* 
* Author: Jay Ashra
*/
public class AdvisoryBillingBatchBillable implements Database.Batchable<SObject>, Database.Stateful {
    
    Integer totalRecordCount = 0;
    Integer failRecordCount = 0;
    
    /**
    * Start method to provide the query locator for record retrieval.
    * This method retrieves records from the 'Advisory_Billing__c' object records where it will bring the records based on the currentDate
    * @param BC Batchable context
    * @return Database.QueryLocator for the records to process
    */
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // Get the current date in GMT-8 timezone
        Date currentDate = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
        
        String query = 'SELECT Id, Billable_Until_Tenth__c, Billable_for_Current_Month__c, Billed__c, Billable_Date__c FROM Advisory_Billing__c ';
        
        if(currentDate.day() == 1){
            //Set the varibales for previous month records. 
            Date previousMonthStartDate = currentDate.addMonths(-1);
            Date previousMonthEndDate = currentDate.addDays(-1);
            query += 'WHERE (Billable_Date__c >= :previousMonthStartDate AND Billable_Date__c <= :previousMonthEndDate AND Billed__c != true) ';
            
            //Set the varibales for current month records.
            Date currentMonthEndDate = currentDate.addMonths(1).addDays(-1);
            query += 'OR (Billable_Date__c >= :currentDate AND Billable_Date__c <= :currentMonthEndDate)';
        }
        else if(currentDate.day() == 11){
            //Bring the records whose billable until tenth is set as true.
            query += ' WHERE Billable_Until_Tenth__c = true';
        }
        return Database.getQueryLocator(query);
    }
    
    /**
    * Executes the main processing logic for the AdvisoryBillingBatchBillable batch job.
    * This method iterates through the scope of records, evaluates their billable status, and updates them accordingly.
    * If it is the 1st of the month, it checks if the record is billable for the current month or until the tenth(for previous month records).
    * If it is the 11th of the month, it resets the 'Billable_Until_Tenth__c' flag for records where it is currently set.
    *
    * @param BC Batchable context
    * @param scope List of Advisory_Billing__c records to process
    */
    
    public void execute(Database.BatchableContext BC, List<Advisory_Billing__c> scope) {
        // Create a set to hold records that need updating
        List<Advisory_Billing__c> recordsToUpdate = new List<Advisory_Billing__c>();
        // Get the current date in GMT-8 timezone
        Date currentDate = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
        String updatedBatchTimeString = 'Updated by AdvisoryBillingBatchBillable - '+ AdvisoryTimezoneConverter.convertToGMTMinus8();
        //Flag for the 1st of the month.
        Boolean flag = false;
        // Iterate through the scope of records
        for (Advisory_Billing__c record : scope) {
            if( currentDate.day() == 1){
                flag = false;
                // In the following code, two functions are called using a single boolean variable and bitwise OR (|) operator.
                // If either function returns true/false, the next function is called. If both functions return false, the variable is set to false.
                // If the second function also returns true, the variable is set to true.
                flag = AdvisoryBillingBillableHandler.handleBillableForCurrentMonth(record, currentDate) | AdvisoryBillingBillableHandler.handleBillableUntilTenth(record, currentDate);
                if(flag){
                    record.Updated_By_Batch__c = updatedBatchTimeString;
                    recordsToUpdate.add(record);
                }
            }
            else if( currentDate.day() == 11 && record.Billable_Until_Tenth__c){
                // Reset the Billable_Until_Tenth__c flag if it's the 11th of the month and the flag is true
                record.Billable_Until_Tenth__c = false;
                record.Updated_By_Batch__c = updatedBatchTimeString;
                recordsToUpdate.add(record);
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
                                                                                  Error_Message__c= 'AdvisoryBillingBatchBillable -The following error has occurred. \n' + err.getStatusCode() + ': ' + err.getMessage(),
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
                System.debug('An error occurred: '+e.getMessage());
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
            mail.subject = 'Urgent: AdvisoryBillingBatchBillable Batch Process Failure Notification';
            mail.plainTextBody = 'Hi Team, \n\n'+
                                 'This is to inform you that the recent batch process, "AdvisoryBillingBatchBillable" encountered errors and failed to update records. \n\n'+
                                 'Batch Name: AdvisoryBillingBatchBillable \n'+ 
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
}