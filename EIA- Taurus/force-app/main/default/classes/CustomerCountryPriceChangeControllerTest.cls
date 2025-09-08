/*
    * @description : CustomerCountryPriceChange test class
    * Jira Ticket : https://globalization-partners.atlassian.net/browse/EIA-5286
    * @author : Harpreet Singh
    * @date : 30-07-2024
*/
@isTest
public class CustomerCountryPriceChangeControllerTest {
    /*
    * @description : Prepare Test data
    */
    @testSetup
    public static void setupMethod(){
        Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Prime', true);
        Date today = Date.today();
        Date effectiveDate = Date.newInstance(today.year(), today.month()+1, 1);
        Product2 testMeridianCoreProduct = TestDataFactory.createProduct('Meridian Core G-P Management Fee','MERIDIAN_PRIME',acc.CurrencyIsoCode,true);
        Country_Price_Override__c countryPriceOverridTest = new Country_Price_Override__c(
            Name = 'Test',
            Type__c  = 'Absolute',
            Percentage_Price__c = 1,
            Effective_Date__c = effectiveDate,
            Product__c = testMeridianCoreProduct.Id
        );
        INSERT countryPriceOverridTest;
    }
    /*
    * @description : Use test data created in setup method and test CustomerCountryPriceChangeController apex
    */
    @isTest
    public static void linkDataTest(){
        Test.StartTest();
        Account acc = [SELECT Id,Type from Account limit 1];
        Country_Price_Override__c countryPriceOverridTest = [SELECT Id FROM Country_Price_Override__c limit 1];
        CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper wrap = new CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper();
        wrap.AccountIds = new List<String>{acc.Id};
        wrap.CountryPriceOverrideId = countryPriceOverridTest.Id;
		CustomerCountryPriceChangeController.linkData(wrap);
        Test.StopTest();
    }
    /*
    * @description : Use test data created in setup method and test CustomerCountryPriceChangeBatch apex with non client account
    */
    @isTest
    public static void linkDataTestProspectAccount(){
        Test.StartTest();
        Account acc = [SELECT Id,Type from Account limit 1];
        Country_Price_Override__c countryPriceOverridTest = [SELECT Id FROM Country_Price_Override__c limit 1];
        CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper wrap = new CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper();
        wrap.AccountIds = new List<String>{acc.Id};
        wrap.CountryPriceOverrideId = countryPriceOverridTest.Id;
		//call batch apex
        Database.executeBatch(new CustomerCountryPriceChangeBatch(wrap),1);
        Test.StopTest();
		System.assertEquals(1,CustomerCountryPriceChangeBatch.nonClientAccountList.size());
        
    }
    /*
    * @description : Use test data created in setup method and test CustomerCountryPriceChangeBatch apex with non client account
    */
    @isTest
    public static void linkDataTestClientAccount(){
        Test.StartTest();
        Account acc = [SELECT Id,Type from Account limit 1];
        acc.Type = 'Client';
        UPDATE acc;
        Country_Price_Override__c countryPriceOverridTest = [SELECT Id FROM Country_Price_Override__c limit 1];
        CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper wrap = new CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper();
        wrap.AccountIds = new List<String>{acc.Id};
        wrap.CountryPriceOverrideId = countryPriceOverridTest.Id;
		//call batch apex
        Database.executeBatch(new CustomerCountryPriceChangeBatch(wrap),1);
        Test.StopTest();
        List<Customer_Country_Price_Change__c> countomerCountryPriceChangeList = [SELECT Id FROM Customer_Country_Price_Change__c WHERE Accounts__c = :acc.Id and Country_Price_Override__c = :countryPriceOverridTest.Id];
        System.assertEquals(1,countomerCountryPriceChangeList.size());
        
    }
    /*
    * @description : Use test data created in setup method and test CustomerCountryPriceChangeBatch apex error handling
    */
    @isTest
    public static void linkDataTestErrorHandling(){
        Test.StartTest();
        Account acc = [SELECT Id,Type from Account limit 1];
        acc.Type = 'Client';
        UPDATE acc;
        CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper wrap = new CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper();
        wrap.AccountIds = new List<String>{acc.Id};
        //call batch apex
        Database.executeBatch(new CustomerCountryPriceChangeBatch(wrap),1);
        Test.StopTest();
        System.assertEquals(1,CustomerCountryPriceChangeBatch.unSuccessfullRecords.size());
        
    }
}