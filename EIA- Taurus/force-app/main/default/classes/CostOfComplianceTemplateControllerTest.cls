/**
This is a test class for the CostOfComplianceTemplateController class.
It contains test methods to verify the functionality of the controller.
*/

@IsTest(IsParallel=false)
private class CostOfComplianceTemplateControllerTest {
    
    /**
    Test method to validate the getCountryCostMandatoryWrapper() function.
    It verifies that the controller retrieves the correct mandatory country cost wrapper.
    */
    @IsTest
    static void testGetCountryCostMandatoryWrapper() {
        // Test data setup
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
									AccountId = acc.Id);
        insert con;
        
       Product2 testProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        
        Opportunity opp = new Opportunity(Name = 'Test Opportunity ', AccountId = acc.Id, Type = 'New Business', 
                                              Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
                                              Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
                                          		CurrencyIsoCode = 'USD',
                                              CloseDate = Date.today(), StageName = 'Proposal', 
                                              Immediate_Headcount__c = '1', Headcount__c = '4 - 9 Professionals',
                                              M_A__c = 'Yes',Provide_Supplemental_benefits__c = 'No', 
                                              NCA_Has_new_hire_candidate_been_selected__c = 'No',                                
                                              NCANeed_to_onboard_for_less_than_10_day__c = 'No',
                                              NCA_Strategic_account__c = 'No',Any_specific_discounts__c = 'No', 
                                              NCA_Notes__c = 'test', Competitors_Involved__c = 'No',
                                              Any_specific_terms__c = 'No',Are_we_recognizing_seniority__c = 'No',
                                              Are_visas_sponsorship_required__c = 'No', 
                                              NCA_Is_customer_ready_to_send_an_offer__c = 'No', 
                                              NCA_Is_new_hire_a_current_contractor__c = 'No',
                                              NCA_Is_new_hire_working_with_customer__c = 'No',
                                              Location_Customer_Company_Admin__c = 'Albania');
        
        insert opp;

        acc.Current_Opportunity_Name__c = opp.id;
        update acc;
        
        
        
        Date originalDate = Date.today(); // Replace this with your actual Date
        
        Date effectivDate = originalDate.addDays(-5);
        Date expiryDate = originalDate.addDays(5);
        List<Country_Specific_Fee__c> csfList = new List<Country_Specific_Fee__c>();
        Country_Specific_Fee__c fee1 = new Country_Specific_Fee__c(
            Name = 'Estimated Employer Burden - Local',
            Include_in_Mandatory_Compliance_Costs__c = true,
            Fee_Type__c = 'Percentage',
            Percentage_Price__c = 10,
            Country__c = country.Id,
            Effective_Date__c = effectivDate,
            Expiry_Date__c = expiryDate,
            Activate_this_record__c = true,
            Reason_for_creation_change__c = 'test',
            Mark_up__c = 0
        );
        csfList.add(fee1);
        Country_Specific_Fee__c fee2 = new Country_Specific_Fee__c(
            Name = 'Estimated Employer Burden - Local',
            Include_in_Mandatory_Compliance_Costs__c = true,
            Fee_Type__c = 'Payroll Note',
            Percentage_Price__c = 10,
            Country__c = country.Id,
            Effective_Date__c = effectivDate,
            Expiry_Date__c = expiryDate,
            Activate_this_record__c = true,
            Reason_for_creation_change__c = 'test',
            Mark_up__c = 0
        );
        csfList.add(fee2);
        Country_Specific_Fee__c fee3 = new Country_Specific_Fee__c(
            Name = 'Estimated Employer Burden - Local',
            Include_in_Mandatory_Compliance_Costs__c = true,
            Fee_Type__c = 'Fixed',
            Percentage_Price__c = 10,
            Country__c = country.Id,
            Effective_Date__c = effectivDate,
            Expiry_Date__c = expiryDate,
            Activate_this_record__c = true,
            Reason_for_creation_change__c = 'test',
            Mark_up__c = 0
        );
        csfList.add(fee3);
        
        insert csfList;
        
        Country_Price__c countryPrice = new Country_Price__c(Country_Specific_Fee__c = fee3.id);
        countryPrice.CurrencyIsoCode = 'USD';
        countryPrice.List_Price__c = 10.0;
        // Insert the record
        insert countryPrice;
        
        CostOfComplianceTemplateController controller = new CostOfComplianceTemplateController();
        controller.recId = country.id;
        controller.contactRecordId = con.id;
        
        // Test the method
        List<CostOfComplianceTemplateController.CountryCostWrapper> wrapperList = controller.getCountryCostMandatoryWrapper();
        
        // Assert the results
        System.assertEquals(3, wrapperList.size());
        CostOfComplianceTemplateController.CountryCostWrapper wrapper = wrapperList[0];
        System.assertEquals('Estimated Employer Burden - Local', wrapper.item);
        System.assertEquals('10.00 %', wrapper.cost);
    }
    
    /**
    Test method to validate the getCountryCostAddOnWrapper() function.
    It verifies that the controller retrieves the correct add-on country cost wrapper.
    */
    @IsTest
    static void testGetCountryCostAddOnWrapper() {
        
        Country__c country = new Country__c(Name = 'Test Country', Local_Currency__c = 'USD');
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
									AccountId = acc.Id);
        insert con;
        
       Product2 testProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        
        Opportunity opp = new Opportunity(Name = 'Test Opportunity ', AccountId = acc.Id, Type = 'New Business', 
                                              Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
                                              Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
                                          		CurrencyIsoCode = 'USD',
                                              CloseDate = Date.today(), StageName = 'Proposal', 
                                              Immediate_Headcount__c = '1', Headcount__c = '4 - 9 Professionals',
                                              M_A__c = 'Yes',Provide_Supplemental_benefits__c = 'No', 
                                              NCA_Has_new_hire_candidate_been_selected__c = 'No',                                
                                              NCANeed_to_onboard_for_less_than_10_day__c = 'No',
                                              NCA_Strategic_account__c = 'No',Any_specific_discounts__c = 'No', 
                                              NCA_Notes__c = 'test', Competitors_Involved__c = 'No',
                                              Any_specific_terms__c = 'No',Are_we_recognizing_seniority__c = 'No',
                                              Are_visas_sponsorship_required__c = 'No', 
                                              NCA_Is_customer_ready_to_send_an_offer__c = 'No', 
                                              NCA_Is_new_hire_a_current_contractor__c = 'No',
                                              NCA_Is_new_hire_working_with_customer__c = 'No',
                                              Location_Customer_Company_Admin__c = 'Albania');
        
        insert opp;
        // Test data setup
        acc.Current_Opportunity_Name__c = opp.id;
        update acc;
        
        
        Date effectivDate = Date.today().addDays(-5);
        Date expiryDate = Date.today().addDays(5);
        Country_Specific_Fee__c fee = new Country_Specific_Fee__c(
            Name = 'Visa Cost - New Hire',
            Include_in_Add_On_Compliance_Costs__c = true,
            Fee_Type__c = 'Fixed',
            Country__c = country.Id,
            Effective_Date__c = effectivDate,
            Expiry_Date__c = expiryDate,
            Activate_this_record__c = true,
            Reason_for_creation_change__c = 'test',
            Mark_up__c = 0
        );
        insert fee;
        Country_Price__c countryPrice = new Country_Price__c(Country_Specific_Fee__c = fee.id);
        countryPrice.CurrencyIsoCode = 'USD';
        countryPrice.List_Price__c = 10.0;
        // Insert the record
        insert countryPrice;
        
        CostOfComplianceTemplateController controller = new CostOfComplianceTemplateController();
        controller.recId = fee.Country__c;
        controller.contactRecordId = con.id;
        
        // Test the method
        List<CostOfComplianceTemplateController.CountryCostWrapper> wrapperList = controller.getCountryCostAddOnWrapper();
        
        // Assert the results
        System.assertEquals(1, wrapperList.size());
        CostOfComplianceTemplateController.CountryCostWrapper wrapper = wrapperList[0];
        System.assertEquals('Visa Cost - New Hire', wrapper.item);
    }
}