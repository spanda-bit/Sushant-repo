public with sharing class AdvisoryBillableUntil10thHandler {
    // Function to handle Advisory Services billing logic
    public static Boolean advisoryHandler(Advisory_Services__c record) {
        // Get the current date in GMT-8 timezone
        Date currentDate = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGmt();
        // Check if it's the 1st day of the month
        if (currentDate.day() <= 10) {
            record.Billable_Until_10th__c = true;
            return true;
        } 
        // Check if it's the 11th day of the month
        else if (currentDate.day() == 11) {
            record.Billable_Until_10th__c = false;
            return true;
        }
        return false;
    }
}