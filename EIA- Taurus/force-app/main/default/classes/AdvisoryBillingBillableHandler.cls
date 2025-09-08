/**
 * AdvisoryBillingBillableHandler - A class to handle billable logic for Advisory Billing records.
 * This class contains methods to determine if a record is billable for the previous month record or until the tenth of the next month.
 * 
 * Author: Jay Ashra
 */
public with sharing class AdvisoryBillingBillableHandler {

    /**
     * Determines if the Advisory Billing record is billable for the previous month record.
     * 
     * @param record The Advisory Billing record to check.
     * @param currentDate The current date for comparison.
     * @return True if the record is billable for the previous month record is modified; otherwise, false.
     */
    public static Boolean handleBillableForCurrentMonth(Advisory_Billing__c record, Date currentDate){
        // Check if the Billable_Date__c is in the previous month record
        if(!record.Billed__c && record.Billable_Date__c.monthsBetween(currentDate) == 0) {
            // Set the Billable_for_Current_Month__c field and return true
            record.Billable_for_Current_Month__c = true;
            return true;
        }
        else if(record.Billable_for_Current_Month__c){
            // If the record was previously marked as billable, reset the field and return true
            record.Billable_for_Current_Month__c = false;
            return true;
        }
        // Return false if the billable for the previous month record is not modified
        return false;
    }

    /**
     * Determines if the Advisory Billing record is billable until the tenth for the previous month record.
     * 
     * @param record The Advisory Billing record to check.
     * @param currentDate The current date for comparison.
     * @return True if the record is billable until the tenth for the previous month record is modified; otherwise, false.
     */
    public static Boolean handleBillableUntilTenth(Advisory_Billing__c record, Date currentDate) {

        // Check if the record is not billed, and the Billable_Date__c is in the previous month
        if( !record.Billed__c && record.Billable_Date__c.monthsBetween(currentDate) == 1 && currentDate.day() <= 10) {
            // Set the Billable_Until_Tenth__c field and return true
            record.Billable_Until_Tenth__c = true;
            return true;
        }
        else if(record.Billable_Until_Tenth__c){
            // If the record was previously marked as billable until the tenth, reset the field and return true
             record.Billable_Until_Tenth__c = false;
             return true;
        }
         // Return false if the record billable until the tenth for the previous month record is not modified
        return false;
    }
}