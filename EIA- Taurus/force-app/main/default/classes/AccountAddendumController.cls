public class AccountAddendumController {
	
    @AuraEnabled
    public static List<Pricebook2> getActivePriceBooks(){
        String pricebookSpecificationLabel = Label.Pricebook_Specification_Year;
        if(pricebookSpecificationLabel.contains(',')){
            List<String> pricebookSpecificationYearList = pricebookSpecificationLabel.split(',');
            String query = 'Select ID, Name,IsActive FROM Pricebook2 WHERE IsActive = TRUE AND (';
            for(String eachYear : pricebookSpecificationYearList){
                //string tempInput = '%' + eachYear + '%';
                String tempInput='\'%' + String.escapeSingleQuotes(eachYear.trim()) + '%\'';
                query += 'Name LIKE '+tempInput+ ' OR ' ;
            }
            query  = query.removeEnd(' OR ');
            query += ')';
            system.debug(query);
            return Database.query(query);
        }else{
            string tempInput = '%' + pricebookSpecificationLabel + '%';
            return [Select ID, Name,IsActive FROM Pricebook2 WHERE IsActive = TRUE AND Name LIKE :tempInput];
        }    
    }
    
    @AuraEnabled
    public static List<Product2> getActiveProducts(string pricebookId){
        Set<id> productIds = new Set<Id>();
        for(PricebookEntry eachPBE : [Select Id, Product2Id ,Pricebook2Id FROM PricebookEntry WHERE Pricebook2Id =: pricebookId]){
            productIds.add(eachPBE.Product2Id);
        }
        return [Select Id,Name,ProductCode FROM Product2 WHERE Id IN : productIds AND Pricing_Model__c = 'Standard' AND Country_Product__c = true AND IsActive = True ORDER BY Name];
    }
    
    /*@AuraEnabled //Need to be remove
    public static List<Product2> getNullProducts(string pricebookId){
        Set<id> productIds = new Set<Id>();
        for(PricebookEntry eachPBE : [Select Id, Product2Id ,Pricebook2Id FROM PricebookEntry WHERE Pricebook2Id =: pricebookId ]){
            productIds.add(eachPBE.Product2Id);
        }
        system.debug('@@'+[Select Id,Name,ProductCode FROM Product2 WHERE Id IN : productIds]);
        return [Select Id,Name,ProductCode FROM Product2 WHERE Id IN : productIds AND Pricing_Model__c = Null ORDER BY Name];
    }*/
    
    @AuraEnabled //Saving Product Specification and Product PriceBook Specification
    public static void savePPSRecords(List<Product2> products,string pricebook,String acctId){
        List<Product_Specification__c> productSpecificationsToInsert = new List<Product_Specification__c>();
        List<Product_Specification__c> productSpecificationsToUpdate = new List<Product_Specification__c>();
        List<Product_Pricebook_Specification__c> productPricebookSpecToInsert = new List<Product_Pricebook_Specification__c>();
        Map<String,Id> productNameToProductSpecificationMap = new Map<String,Id>();
        List<Product_Pricebook_Specification__c> productPricebookSpecificationToInsert = new List<Product_Pricebook_Specification__c>();
        for(Product2 eachProduct : [Select Id , Name, IsActive FROM Product2 WHERE ID IN: products]){
            Product_Specification__c newProdSpecification = new Product_Specification__c();
            newProdSpecification.Account__c = acctId;
            newProdSpecification.Is_Active__c  = eachProduct.IsActive;
            newProdSpecification.Name = eachProduct.Name;
            newProdSpecification.Product__c = eachProduct.Id;
            //newProdSpecification.Is_Latest__c = true;
            productSpecificationsToInsert.add(newProdSpecification);
        }
        /*for(Product_Specification__c eachProductSpecification : [Select Id,Is_Latest__c FROM Product_Specification__c WHERE Product__c NOT IN: products AND Account__c =: acctId]){
            eachProductSpecification.Is_Latest__c = false;
            productSpecificationsToUpdate.add(eachProductSpecification);
        }*/
        if(!productSpecificationsToUpdate.isEmpty()){
            update productSpecificationsToUpdate;
        }
        if(!productSpecificationsToInsert.isEmpty()){
            insert productSpecificationsToInsert;
            for(Product_Specification__c eachProductSpecification : productSpecificationsToInsert){
                productNameToProductSpecificationMap.put(eachProductSpecification.Name,eachProductSpecification.id);
            }
    	}
        
        List<PricebookEntry> pbeList = [Select id,X1_time_3rd_party_fees_for_pension_pl__c, X13th_14th_Month_Addendum_Notes__c, X13th_Month_Addendum_Notes__c, X13th_Month_Payment_Notes__c,
                                        Accruing_statutory_severance__c, Additional_Month_Payment__c, CurrencyIsoCode, Disability_Insurance_Per_Professional__c,
                                        Employment_Pass_if_applicable__c, Employment_Pass_Per_Dependent__c, Estimated_Provident_Fund_Contribution__c, Estimated_Social_Charges__c, Footnote__c,
                                        Foreign_Worker_EPI__c, If_required_Arabic_Translation_E_M_BC__c, Issuance_of_req_letters_and_or_NOC_s__c, Mandatory_Financial_Reserve_Accrual__c,
                                        Mandatory_Medical_Insurance__c, Mandatory_Pension_Contribution__c, Markup_on_Expenses__c, Markup_on_Expenses_amount__c, Markup_On_Expenses_Notes__c,
                                        Minimum_Monthly_Service_Fee__c, Monthly_Currency_Fee__c, Monthly_Fee_Standard__c, Monthly_Fee_Variable__c, Monthly_Service_Fee__c, Name, Pricebook2Id,
                                        Recruiting_Fee_Per_Professional__c, Renewal_every_2_years__c, Renewal_every_2_years_Per_Dependent__c, Setup_Fee_Addendum_Notes__c,
                                        Setup_Fee_per_Additional_Professional__c, Severance_Addendum_Notes__c, Social_Charges_Addendum_Notes__c, Social_Charges_Notes__c,
                                        Stat_Employer_Healthcare_Contrib__c, Statutory_Pre_Employment_Medical_Check__c, Statutory_Severance_Notes__c, Statutory_Transient_Bonus__c,
                                        Statutory_Unemployment_Fund_CTS__c, Statutory_Vacation_Allowance__c, Statutory_Vacation_Bonus__c, UAE_Office_Space_Fee__c, Unique_Identifier__c, 
                                        Vacation_Pay__c, VAT_GST__c, Visa_Fee_for_Spouse_Dependents__c, Visa_Fee_per_Prof_including_G_L_Fees__c, Visa_Fee_Ren_per_Prof_incl_G_L_Fees__c,
                                        Visa_Renwl_Fee_for_Spouse_Dependents__c ,Product2.Name,Pricebook2.Name FROM PriceBookEntry
                                        WHERE Product2Id IN:products AND Pricebook2Id =: pricebook ];
        if(!pbeList.isEmpty()){
        for(PricebookEntry eachPBE : pbeList){
            Product_Pricebook_Specification__c eachProductPriceBookSpecification = new Product_Pricebook_Specification__c ();
            eachProductPriceBookSpecification.Product_Specification__c  = productNameToProductSpecificationMap.get(eachPBE.Product2.Name);
            eachProductPriceBookSpecification.X1_time_3rd_party_Fees_for_Pension_Plan__c = eachPBE.X1_time_3rd_party_fees_for_pension_pl__c ;
            eachProductPriceBookSpecification.Accruing_statutory_severance__c = eachPBE.Accruing_statutory_severance__c;
            eachProductPriceBookSpecification.Additional_Month_Payment__c = eachPBE.Additional_Month_Payment__c;
            //eachProductPriceBookSpecification.Annual_tax_filing_fee_per_Professional__c = eachPBE.Annual_tax_filing_fee_per_Professional__c;
            //eachProductPriceBookSpecification.Business_travel_insurance_per_year__c = eachPBE.Business_travel_insurance_per_year__c;
            eachProductPriceBookSpecification.CurrencyIsoCode = eachPBE.CurrencyIsoCode;
            eachProductPriceBookSpecification.Disability_Insurance_Per_Professional__c = eachPBE.Disability_Insurance_Per_Professional__c;
            eachProductPriceBookSpecification.Employment_Pass_Per_Dependent__c = eachPBE.Employment_Pass_Per_Dependent__c;
            eachProductPriceBookSpecification.Employment_Pass_Per_Prof_if_applicable__c = eachPBE.Employment_Pass_if_applicable__c ;
            eachProductPriceBookSpecification.Estimated_Provident_Fund_Contribution__c = eachPBE.Estimated_Provident_Fund_Contribution__c;
            //eachProductPriceBookSpecification.Estimated_Social_Charge_on_Top__c = eachPBE.Estimated_Social_Charge_on_Top__c;
            eachProductPriceBookSpecification.Estimated_Social_Charges__c = eachPBE.Estimated_Social_Charges__c;
            eachProductPriceBookSpecification.Footnote__c = eachPBE.Footnote__c;
            eachProductPriceBookSpecification.Foreign_Worker_EPI__c = eachPBE.Foreign_Worker_EPI__c;
            eachProductPriceBookSpecification.If_required_Arabic_Translation_E_M_BC__c = eachPBE.If_required_Arabic_Translation_E_M_BC__c;
            eachProductPriceBookSpecification.Issuance_of_req_letters_and_or_NOC_s__c  = eachPBE.Issuance_of_req_letters_and_or_NOC_s__c;
            eachProductPriceBookSpecification.Mandatory_Financial_Reserve_Accrual__c = eachPBE.Mandatory_Financial_Reserve_Accrual__c;
            eachProductPriceBookSpecification.Mandatory_Medical_Insurance__c = eachPBE.Mandatory_Medical_Insurance__c;
            eachProductPriceBookSpecification.Mandatory_Pension_Contribution__c = eachPBE.Mandatory_Pension_Contribution__c;
            eachProductPriceBookSpecification.Markup_on_Expenses__c = eachPBE.Markup_on_Expenses__c;
            eachProductPriceBookSpecification.Markup_on_Expenses_amount__c = eachPBE.Markup_on_Expenses_amount__c;
            eachProductPriceBookSpecification.Markup_On_Expenses_Notes__c = eachPBE.Markup_On_Expenses_Notes__c;
            eachProductPriceBookSpecification.Minimum_Monthly_Service_Fee__c = eachPBE.Minimum_Monthly_Service_Fee__c;
            eachProductPriceBookSpecification.Monthly_Currency_Fee__c = eachPBE.Monthly_Currency_Fee__c;
            eachProductPriceBookSpecification.Monthly_Fee_Standard__c = eachPBE.Monthly_Fee_Standard__c;
            eachProductPriceBookSpecification.Monthly_Fee_Variable__c = eachPBE.Monthly_Fee_Variable__c;
            eachProductPriceBookSpecification.Monthly_Service_Fee__c = eachPBE.Monthly_Service_Fee__c;
            eachProductPriceBookSpecification.Name = eachPBE.Pricebook2.Name +'-'+eachPBE.Product2.Name;
            eachProductPriceBookSpecification.Recruiting_Fee_Per_Professional__c = eachPBE.Recruiting_Fee_Per_Professional__c;
            eachProductPriceBookSpecification.Renewal_every_2_years__c = eachPBE.Renewal_every_2_years__c;
            eachProductPriceBookSpecification.Renewal_every_2_years_Per_Dependent__c = eachPBE.Renewal_every_2_years_Per_Dependent__c;
            eachProductPriceBookSpecification.Setup_Fee_Addendum_Notes__c = eachPBE.Setup_Fee_Addendum_Notes__c;
            eachProductPriceBookSpecification.Setup_Fee_per_Additional_Professional__c = eachPBE.Setup_Fee_per_Additional_Professional__c;
            eachProductPriceBookSpecification.Severance_Addendum_Notes__c = eachPBE.Severance_Addendum_Notes__c;
            eachProductPriceBookSpecification.Social_Charges_Addendum_Notes__c = eachPBE.Social_Charges_Addendum_Notes__c;
            eachProductPriceBookSpecification.Social_Charges_Notes__c = eachPBE.Social_Charges_Notes__c;
            eachProductPriceBookSpecification.Stat_Employer_Healthcare_Contrib__c = eachPBE.Stat_Employer_Healthcare_Contrib__c;
            eachProductPriceBookSpecification.Statutory_Pre_Employment_Medical_Check__c = eachPBE.Statutory_Pre_Employment_Medical_Check__c;
            eachProductPriceBookSpecification.Statutory_Severance_Notes__c = eachPBE.Statutory_Severance_Notes__c;
            eachProductPriceBookSpecification.Statutory_Transient_Bonus__c = eachPBE.Statutory_Transient_Bonus__c;
            eachProductPriceBookSpecification.Statutory_Unemployment_Fund_CTS__c = eachPBE.Statutory_Unemployment_Fund_CTS__c;
            eachProductPriceBookSpecification.Statutory_Vacation_Allowance__c = eachPBE.Statutory_Vacation_Allowance__c;
            eachProductPriceBookSpecification.Statutory_Vacation_Bonus__c = eachPBE.Statutory_Vacation_Bonus__c;
            eachProductPriceBookSpecification.UAE_Office_Space_Fee__c = eachPBE.UAE_Office_Space_Fee__c;
            eachProductPriceBookSpecification.Unique_Identifier__c = eachPBE.Unique_Identifier__c;
            eachProductPriceBookSpecification.Vacation_Pay__c = eachPBE.Vacation_Pay__c;
            eachProductPriceBookSpecification.Visa_Fee_for_Spouse_Dependents__c = eachPBE.Visa_Fee_for_Spouse_Dependents__c;
            eachProductPriceBookSpecification.Visa_Fee_per_Prof_including_G_L_Fees__c = eachPBE.Visa_Fee_per_Prof_including_G_L_Fees__c;
            eachProductPriceBookSpecification.Visa_Fee_Ren_per_Prof_incl_G_L_Fees__c = eachPBE.Visa_Fee_Ren_per_Prof_incl_G_L_Fees__c;
            eachProductPriceBookSpecification.Visa_Renwl_Fee_for_Spouse_Dependents__c = eachPBE.Visa_Renwl_Fee_for_Spouse_Dependents__c;
            eachProductPriceBookSpecification.X13th_14th_Month_Addendum_Notes__c = eachPBE.X13th_14th_Month_Addendum_Notes__c;
            eachProductPriceBookSpecification.X13th_Month_Addendum_Notes__c = eachPBE.X13th_Month_Addendum_Notes__c;
            eachProductPriceBookSpecification.X13th_Month_Payment_Notes__c = eachPBE.X13th_Month_Payment_Notes__c;
            eachProductPriceBookSpecification.Estimated_Employer_Burden__c = eachPBE.Estimated_Social_Charges__c ;
            eachProductPriceBookSpecification.Indirect_Tax__c = eachPBE.VAT_GST__c; 
            productPricebookSpecificationToInsert.add(eachProductPriceBookSpecification);           
        }
        }
        //List<Product_Specification__c> productSpecificationList = [Select Id, FROM Product_Specification__c WHERE Account__c =: acctId];
        if(!productPricebookSpecificationToInsert.isEmpty()){
        	insert productPricebookSpecificationToInsert;
        }
        Account acctRec = new Account();
        acctRec.Id = acctId;
        acctRec.Account_Addendum_Proposal_Status__c = 'Ready To Send';
        update acctRec;
    }
}