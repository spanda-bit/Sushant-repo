public class AdvisoryCaseHoursHandler {
    /**
     * This method updates a custom field on the 'Advisory_Services__c' records
     * based on the total of a specified source field from related 'Case' records.
     *
     * @param advisoryServiceIdsToUpdate A set of 'Advisory_Services__c' record IDs to be updated.
     * @param hoursField The hours field in the 'Case' object whose hours value will be aggregated.
     * @param minsField The mins field in the 'Case' object whose mins value will be aggregated.
     * @param targetHoursField The target hours field in the 'Advisory_Services__c' object where the calculated value for hours will be stored.
     * @param targetMinsField The target mins field in the 'Advisory_Services__c' object where the calculated value for mins will be stored.
     * 
     */
    public static void updateAdvisoryServiceField(Set<Id> advisoryServiceIdsToUpdate, String hoursField, String minsField, String targetHoursField, String targetMinsField) {
        List<Advisory_Services__c> advisoryServiceToUpdate = new List<Advisory_Services__c>();

        // Build the dynamic SOQL query
        String dynamicQuery = 'SELECT Advisory_Service__c, SUM('+ hoursField +') totalHours, SUM('+ minsField +') totalMins FROM Case WHERE Advisory_Service__c IN :advisoryServiceIdsToUpdate GROUP BY Advisory_Service__c';

        // Execute the dynamic query
        Map<Id, Decimal> advisoryServiceToHours = new Map<Id, Decimal>();
        for (AggregateResult result : Database.query(dynamicQuery)) {
            Id advisoryServiceId = (Id)result.get('Advisory_Service__c');
            Decimal totalHours = (Decimal)result.get('totalHours');
            Decimal totalMins = (Decimal)result.get('totalMins');

            if(totalMins > 45){
                totalHours += Math.floor(totalMins/60);
                totalMins = Math.mod((Integer)totalMins, 60); 
            }
            
            System.debug('AdvisoryId'+advisoryServiceId+'Total Billed Hours:'+totalHours+' SourceField: '+hoursField+' TargetField: '+targetHoursField);

            // Create an updated Advisory_Services__c record with the calculated field value
            Advisory_Services__c updatedAdvisoryService = new Advisory_Services__c(Id = advisoryServiceId);
            updatedAdvisoryService.put(targetHoursField, totalHours);
            updatedAdvisoryService.put(targetMinsField, totalMins);
            
            // Add the updated record to the list for update
            advisoryServiceToUpdate.add(updatedAdvisoryService);
            advisoryServiceToHours.put(advisoryServiceId, totalHours);
        }

        //We need the below loop if all the cases has been deleted and there is no case linked to the Advisory Service 
        for(Id advisoryServiceId : advisoryServiceIdsToUpdate){
            System.debug('Traget Field: '+targetHoursField);
            if(!advisoryServiceToHours.containsKey(advisoryServiceId)){
                    Advisory_Services__c updatedAdvisoryService = new Advisory_Services__c(Id = advisoryServiceId);
                    updatedAdvisoryService.put(targetHoursField, 0);
                    updatedAdvisoryService.put(targetMinsField,0);
                    advisoryServiceToUpdate.add(updatedAdvisoryService);
            }
        }
        // Update the Advisory_Services__c records with the calculated field value
        if (!advisoryServiceToUpdate.isEmpty()) {
            update advisoryServiceToUpdate;
        }
    }

    /**
     * This method updates the 'Advisory_Current_Month_Billable_Hours__c' and 'Advisory_Current_Month_Billable_Minutes__c' field on the 'Advisory_Services__c' records
     * based on the total billable and billable minutes hours of related 'Case' records.
     *
     * @param advisoryServiceIdsToUpdate A set of 'Advisory_Services__c' record IDs to be updated.
     */
    public static void updateAdvisoryServiceBillableHrs(Set<Id> advisoryServiceIdsToUpdate) {
        updateAdvisoryServiceField(advisoryServiceIdsToUpdate, 'Current_Month_Billable_Hours__c', 'Current_Month_Billable_Minutes__c', 'Advisory_Current_Month_Billable_Hours__c', 'Advisory_Current_Month_Billable_Minutes__c');
    }

    /**
     * This method updates the 'Advisory_Total_Billed_Hours__c' and 'Advisory_Total_Billed_Minutes__c' field on the 'Advisory_Services__c' records
     * based on the billed hours and total billed mintues of related 'Case' records.
     *
     * @param advisoryServiceIdsToUpdate A set of 'Advisory_Services__c' record IDs to be updated.
     */
    public static void updateAdvisoryServiceBilledHrs(Set<Id> advisoryServiceIdsToUpdate) {
        updateAdvisoryServiceField(advisoryServiceIdsToUpdate, 'Total_Billed_Hours__c', 'Total_Billed_Minutes__c', 'Advisory_Total_Billed_Hours__c', 'Advisory_Total_Billed_Minutes__c');
    }

     /**
     * This method updates the 'Advisory_Previous_Month_Billable_Hours__c' and 'Advisory_Previous_Month_Billable_Minutes__c' field on the 'Advisory_Services__c' records
     * based on the total previous billable and total previous billable minutes hours of related 'Case' records.
     *
     * @param advisoryServiceIdsToUpdate A set of 'Advisory_Services__c' record IDs to be updated.
     */
    public static void updateAdvisoryServicePreBillableHrs(Set<Id> advisoryServiceIdsToUpdate) {
        updateAdvisoryServiceField(advisoryServiceIdsToUpdate, 'Previous_Month_Billable_Hours__c', 'Previous_Month_Billable_Minutes__c', 'Advisory_Previous_Month_Billable_Hours__c', 'Advisory_Previous_Month_Billable_Minutes__c');
    }
    
}