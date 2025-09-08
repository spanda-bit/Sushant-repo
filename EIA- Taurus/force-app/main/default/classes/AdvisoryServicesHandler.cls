public with sharing class AdvisoryServicesHandler {

    /**
     * Returns the current date in the GMT-8 timezone.
     */
    public static Date getTheGMTMinus8Date() {
        return AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
    }

    /**
     * Calculates and returns the month of service based on the contracted start date.
     */
    public static Integer getMonthOfService(Date contractedDate) {
        Integer currentMonth = getTheGMTMinus8Date().month();
        Integer contractedDateMonth = contractedDate.month();
        Integer monthOfService = 1;

        // Calculate the month of service until it matches the current month.
        while (currentMonth != contractedDateMonth) {
            contractedDateMonth = contractedDate.addMonths(monthOfService).month();
            monthOfService++;
        }

        return monthOfService;
    }

    /**
     * Handles the Entity Setup and validation of Advisory_Services__c records.
     *
     * @param newAdvisoryServiceRecord New Advisory_Services__c record.
     * @param oldAdvisoryServiceRecord Old Advisory_Services__c record.
     */
    public static void entitySetupHandler(Advisory_Services__c newAdvisoryServiceRecord, Advisory_Services__c oldAdvisoryServiceRecord) {
        if (!isValidActivation(newAdvisoryServiceRecord)) {
            return;
        }

        Integer monthOfService = getMonthOfService(newAdvisoryServiceRecord.Contract_Start_Date__c);
        
        if (newAdvisoryServiceRecord.Month_of_Service__c == 0) {
            initializeFirstMonth(newAdvisoryServiceRecord, monthOfService);
        } else {
            updateSubsequentMonths(newAdvisoryServiceRecord, oldAdvisoryServiceRecord, monthOfService);
        }
    }


    /**
     * Validates if the record is eligible for activation.
     *
     * @param record Advisory_Services__c record to validate.
     * @return True if the record is eligible for activation; otherwise, false.
     */
    private static Boolean isValidActivation(Advisory_Services__c record) {
        return record.Status__c == 'Active' && record.Contract_Start_Date__c != null;
    }

    /**
     * Initializes the first month of service.
     *
     * @param record         Advisory_Services__c record.
     * @param monthOfService Calculated month of service based on the contract start date.
     */
    private static void initializeFirstMonth(Advisory_Services__c record, Integer monthOfService) {
        // Check if the monthOfService == 1, indicating the Contract_Start_Date__c and the current GMT -8 Month are the same.
        if (monthOfService == 1) {
            // Set the month of service and billing ratio for the first month.
            record.Month_of_Service__c = monthOfService;
            record.Monthly_Billing_Ratio__c = 40;
        } else {
            // Add an error if the start date doesn't match the current month.
            record.Contract_Start_Date__c.addError('The start date in the contract doesn\'t match the current month in the GMT -8 timezone.');
        }
    }

    /**
     * Updates subsequent months of service.
     *
     * @param newRecord      New Advisory_Services__c record.
     * @param oldRecord      Old Advisory_Services__c record.
     * @param monthOfService Calculated month of service based on the contract start date.
     */
    private static void updateSubsequentMonths(Advisory_Services__c newRecord, Advisory_Services__c oldRecord, Integer monthOfService
    ) {
        if (newRecord.Monthly_Billing_Ratio__c != oldRecord.Monthly_Billing_Ratio__c) {
            // Mark the billing ratio as user-adjusted.
            newRecord.User_Adjusted_Billing_Ratio__c = true;
        }
        // Check if the month of service has changed.
        else if (newRecord.Month_of_Service__c != oldRecord.Month_of_Service__c) {
            // Check if the Month_of_Service__c matches the calculated month of service.
            if (newRecord.Month_of_Service__c == monthOfService) {
                // Handle the billing ratio for subsequent months.
                handleBillingRatio(newRecord);
            } else {
                // Add an error if Month_of_Service__c doesn't match monthOfService.
                newRecord.Month_of_Service__c.addError('The Contracted Start Date and the Month of Service are not in sync');
            }
        }

        // Update Billed Ratio based on changes in advisory hours or minutes.
        if (hasAdvisoryHoursOrMinutesChanged(newRecord, oldRecord) || hasAdvisoryMarkedBilled(newRecord, oldRecord)) {
            newRecord.Billed_Ratio__c += newRecord.Monthly_Billing_Ratio__c;
        }
    }

    /**
     * Handles the calculation of Monthly_Billing_Ratio__c.
     *
     * @param record Advisory_Services__c record.
     */
    private static void handleBillingRatio(Advisory_Services__c record) {
        // Check if the billing ratio hasn't been manually adjusted by the user.
        if (!record.User_Adjusted_Billing_Ratio__c) {
            // Calculate the Monthly_Billing_Ratio__c based on specific conditions.
            if (record.Month_of_Service__c >= 2 && record.Month_of_Service__c <= 5) {
                record.Monthly_Billing_Ratio__c = 15;
            }
            else if(record.Month_of_Service__c > 5){
                record.Monthly_Billing_Ratio__c = null;
            }
        } else {
            // If the user has manually adjusted the billing ratio, leave it unchanged.
            record.Monthly_Billing_Ratio__c = null;
        }
    }

    /**
     * Checks if advisory hours or minutes have changed.
     *
     * @param newRecord New Advisory_Services__c record.
     * @param oldRecord Old Advisory_Services__c record.
     * @return True if advisory hours or minutes have changed; otherwise, false.
     */
    private static Boolean hasAdvisoryHoursOrMinutesChanged(Advisory_Services__c newRecord, Advisory_Services__c oldRecord) {
        return (
            !newRecord.Billed__c &&
            ( newRecord.Advisory_Total_Billed_Hours__c != oldRecord.Advisory_Total_Billed_Hours__c ||
            newRecord.Advisory_Total_Billed_Minutes__c != oldRecord.Advisory_Total_Billed_Minutes__c )
        );
    }

    /**
     * Checks if advisory service got marked as billed.
     *
     * @param newRecord New Advisory_Services__c record.
     * @param oldRecord Old Advisory_Services__c record.
     * @return True if advisory service got marked as billed.
     */
    private static Boolean hasAdvisoryMarkedBilled(Advisory_Services__c newRecord, Advisory_Services__c oldRecord) {
        return ( newRecord.Billed__c && oldRecord.Billed__c != newRecord.Billed__c );
    }

    /**
     * Validates if the current date is on or before the 10th day of the month,
     * and checks if the Contract Start Date is not null and on or before the 10th day of the month.
     * @param newRecord The Advisory Services record to be validated.
     * @return True if conditions are met, otherwise false.
     */
    private static Boolean validateDateforBillableUntil10th(Advisory_Services__c newRecord) {
        Date currentDate = getTheGMTMinus8Date();
        return (currentDate.day() <= 10 && newRecord.Contract_Start_Date__c != null && newRecord.Contract_Start_Date__c.day() <= 10);
    }

    /**
     * Checks if the status was updated from 'Not Started' to 'Active'.
     * @param newRecord The updated Advisory Services record.
     * @param oldRecord The old Advisory Services record.
     * @return True if the status was updated as specified, otherwise false.
     */
    private static Boolean checkIfStatusWasUpdated(Advisory_Services__c newRecord, Advisory_Services__c oldRecord) {
        return (oldRecord.Status__c == 'Not Started' && newRecord.Status__c == 'Active');
    }

    /**
     * Validates if the previous month's billable hours and minutes are null.
     * @param newRecord The Advisory Services record to be validated.
     * @return True if both billable hours and minutes are null, otherwise false.
     */
    private static Boolean validatePreviousMonthHoursMinutes(Advisory_Services__c newRecord) {
        return (
                (newRecord.Advisory_Previous_Month_Billable_Hours__c == null || newRecord.Advisory_Previous_Month_Billable_Hours__c == 0) && 
                (newRecord.Advisory_Previous_Month_Billable_Minutes__c == null || newRecord.Advisory_Previous_Month_Billable_Minutes__c == 0)
                );   
    }

    /**
     * Updates the 'Billable Until 10th' field based on specific conditions.
     * @param newRecord The updated Advisory Services record.
     * @param oldRecord The old Advisory Services record.
     */
    private static void updateBillableUntil10th(Advisory_Services__c newRecord, Advisory_Services__c oldRecord){
        if((validateDateforBillableUntil10th(newRecord)) && (checkIfStatusWasUpdated(newRecord, oldRecord)) && (validatePreviousMonthHoursMinutes(newRecord)) && (newRecord.Advisory_Pricing_Model__c != 'Hourly T&M' && newRecord.Name.indexOf('Fixed Priced Documents') != 0 )){
            newRecord.Billable_Until_10th__c = true;
        }
    }

    
    /**
     * Handles the update of Advisory Services records.
     * @param updatedRecords Updated Advisory_Services__c record.
     * @param oldMap Holds the old values of the Advisory_Services__c record that got updated.
     */
    public static void advisoryServiceUpdate(List<Advisory_Services__c> updatedRecords, Map<Id, Advisory_Services__c> oldMap) {
   
        for (Advisory_Services__c updatedRecord : updatedRecords) {
            //Check the Product just got activated then make sure it's Billable_Until_10th is set to true if it follows under correct date.
            updateBillableUntil10th(updatedRecord, oldMap.get(updatedRecord.Id));
            
            // Check if the product is Entity Setup and has the beginning substring.
            if (updatedRecord.Name.indexOf('Entity Setup') == 0 && updatedRecord.Contract_Start_Date__c != null) {
                entitySetupHandler(updatedRecord, oldMap.get(updatedRecord.Id));
                if(updatedRecord.Monthly_Billing_Ratio__c == null){
                    updatedRecord.Fixed_Monthly_Fee__c = null;
                }else if(updatedRecord.Monthly_Billing_Ratio__c != oldMap.get(updatedRecord.Id).Monthly_Billing_Ratio__c){
                    updatedRecord.Fixed_Monthly_Fee__c = updatedRecord.Total_Fee__c * (updatedRecord.Monthly_Billing_Ratio__c/100);
                }
            }
        }
    }
}