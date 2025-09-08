@isTest(IsParallel=true)
public class CostOfComplianceVFControllerTest {
	@IsTest
    static void getPdfContentTest() {
       Country__c country = new Country__c(Name = 'Brazil', Local_Currency__c = 'USD');
        insert country;
        
        Account acc = new Account(Name = 'Acc1',
                                  Top_Level_Industry__c = 'Consumer Products', 
                                  Industry = 'Administration of Human Resource Programs',
                                  BillingCity = 'New York',
                                  BillingState = 'New York',
                                  BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                                  BillingCountry = 'United States',
                                  Other_Competitor__c = 'Another competitor',
                                  CurrencyIsoCode = 'USD');
        insert acc;
            
        Contact con = new Contact(LastName = 'Test Contact ',
                                      Email = 'test@test.com',
                                      MailingCountry = 'United States',
                                  	  MailingState = 'Texas',
									AccountId = acc.Id);
        insert con;
        
        Task t = new Task(OwnerId = UserInfo.getUserId(),
                         Subject = country.Name+' - Customer Country Cost Request',
                         Status = 'Not Started',
                         Priority = 'Normal',
                         Related_To__c = acc.Id,
                         WhatId = acc.Id);
        insert t;
        
        test.startTest();
        CostOfComplianceVFController cocVFCtrlr = new CostOfComplianceVFController();
        CostOfComplianceVFController.getPdfContent(t.Id, country.Id, con.Id, 'New');

        test.stopTest();
        
    }
}