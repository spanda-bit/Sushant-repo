/*
    * @description : CustomerCountryPriceChangeLWC component controlle  and call betch apex to link uploaded accounts to country price override
    * Jira Ticket : https://globalization-partners.atlassian.net/browse/EIA-5286
    * @author : Harpreet Singh
    * @date : 25-07-2024
*/
public with sharing class CustomerCountryPriceChangeController {
    /*
    * @description : method to call batch apex and pass uploaded data
    */
    @AuraEnabled
    public static void linkData(CustomerCountryPriceChangeWrapper recordList) {
        Database.executeBatch(new CustomerCountryPriceChangeBatch(recordList),1);
    }
    /*
    * @description : Wrapper class to strore uploaded data
    */
    public class CustomerCountryPriceChangeWrapper{
        @AuraEnabled public List<String> accountIds{ get; set; }
        @AuraEnabled public String countryPriceOverrideId{ get; set; }
    }
}