public class GpCrmI_OpportunityHelper {
    
    public static void syncUpByIds(List<Id> ids){
        if(!Test.isRunningTest()){
            // EIA-5142 NG-74110
            // delay the sync up a few seconds to let other flows to finish
            // this allows the sync up to get the most fresh data
            GpCrmI_TestUtils.sleep(10);
        }
        List<Opportunity> oppties = getOpportunities(ids);
        syncUp(oppties);
    }
    
    public static void syncUp(List<Opportunity> opportunities){
        
        List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
        List<Opportunity> opportunitiesToSave = new List<Opportunity>();
        List<Account> accountsToSave = new List<Account>();
        List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>(); 
        for(Opportunity opportunity: opportunities){
            // create a DTO to trigger the sync up
            System.debug('syncing up the opportunity: ' + opportunity.Id);
            String error = '';
            String payload = null;
            try{
                // since NG-57563 we are sending type "salesforceOpportunityNoSyncUp" for those we don't want to process
                // but we want to log in the Abstraction Layer
                String payloadType = shouldSyncUp(opportunity) ? 'salesforceOpportunityUpdated' :'salesforceOpportunityNoSyncUp';
                payload = generateJson(opportunity); 
                CrmIntegrationDto__c dto = new CrmIntegrationDto__c(OpportunityId__c = opportunity.Id, AccountId__c=opportunity.AccountId, 
                                                                    Payload__c=payload, PayloadType__c=payloadType);
                dtos.add(dto);
            }catch(Exception e){
                error = e.getMessage();
                if(error == null) error = 'unexpected error';
                GpCrmI_Log__c log = GpCrmI_Logger.error(error, 'Opportunity', 'GpCrmI_OpportunityHelper',  opportunity.Id, false);
                logs.add(log);
            }
            
            // update the latest synced date for the opportunity
            Opportunity opportunityToSave = new Opportunity(Id = opportunity.Id, 
                                                            GPP_Last_Sent_Date__c = DateTime.now(),
                                                            GPP_Last_Sync_Up_Date__c = DateTime.now(),
                                                            GPP_Sync_Up_Summary_Error_Message__c = error.abbreviate(250),
                                                            GP_Sync_Up_Error_Message__c  = error);
            opportunitiesToSave.add(opportunityToSave);
            
            // update the latest synced date for the account
            Account accountToSave = new Account(Id = opportunity.AccountId, GPP_Last_Sent_Date__c = DateTime.now(), 
                                                GPP_Last_Sync_Up_Error_Message__c  = '',
                                                GPP_Sync_Up_Summary_Error_Message__c = '');
            accountsToSave.add(accountToSave);
        }   
        insert dtos;
        insert logs;
        
        // update the records this way to avoid a fail on the DTO creation when upating the acc and the oppty sync up date
        List<Database.SaveResult> sr = Database.update(opportunitiesToSave, false);
        GpCrmI_Logger.saveLogs(sr, 'Opportunity', 'GpCrmI_OpportunityHelper');
        
        sr = Database.update(accountsToSave, false);
        GpCrmI_Logger.saveLogs(sr, 'Account', 'GpCrmI_OpportunityHelper');
    }
    
    private static String generateJson(Opportunity opportunity){
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeStringField('salesforceOpportunityId', opportunity.Id);
        gen.writeStringField('salesforceOpportunityName', opportunity.Name);
        
        String opportunityType;
        if(opportunity.Type == 'New Business'){
            opportunityType = 'NEW_BUSINESS';
        } else if(opportunity.Type == 'Existing Business'){
            opportunityType = 'EXISTING_BUSINESS';
        }
        
        if(opportunityType != null) gen.writeStringField('opportunityType', opportunityType);
        if(opportunity.CloseDate != null) gen.writeDateField('closeDate', opportunity.CloseDate);
        
        if(opportunity.Partner2__c != null){
            gen.writeStringField('partnersReferralSalesforceId', opportunity.Partner2__c);
            if(opportunity.Partner2__r.Name != null){
                gen.writeStringField('partnersReferralName', opportunity.Partner2__r.Name);    
                gen.writeStringField('partnersReferralNameSource', 'Opportunity\'s Partner Referral field');    
            } 
        } 
        
        if(opportunity.Any_specific_terms__c != null){
            gen.writeStringField('anySpecificTerms', opportunity.Any_specific_terms__c);
            gen.writeStringField('anySpecificTermsSource', 'Opportunity\'s Any specific terms field');
        } 
        
        // EIA-4288 Add Pricebook field values in the payload if the client is not Meridian.       
        /*if(opportunity.Pricing_Model__c != null && opportunity.Pricing_Model__c.toLowerCase().startsWith('meridian') && opportunity.Pricebook2Id != null){
gen.writeStringField('priceBookExternalId', opportunity.Pricebook2Id); 
if(opportunity.Pricebook2.Name != null) {
gen.writeStringField('priceBookName', opportunity.Pricebook2.Name);
gen.writeStringField('priceBookNameSource', 'Pricebook from the Opportunity');
}
}
*/
        
        String leadSource = opportunity.GPP_ADP_Lead_Source__c;
        if(leadSource != null && leadSource != 'No Value'){
            gen.writeStringField('adpLeadSource', leadSource);
            gen.writeStringField('adpLeadSourceSource', 'GPP_ADP_Lead_Source__c field from the Opportunity');
        }
        if(opportunity.LeadSource != null) {
            gen.writeStringField('leadSource', opportunity.LeadSource); 
            gen.writeStringField('leadSourceSource', 'LeadSource field from the Opportunity'); 
        }
        
        if(opportunity.Customer_Company_Admin__c != null){
            gen.writeStringField('customerCompanyAdminId', opportunity.Customer_Company_Admin__c);
            gen.writeStringField('customerCompanyAdminIdSource', 'Customer_Company_Admin__c field from the Opportunity');
            
            if(opportunity.Customer_Company_Admin__c !=null && opportunity.Customer_Company_Admin__r.FirstName != null) {
                gen.writeStringField('customerCompanyAdminFirstName', opportunity.Customer_Company_Admin__r.FirstName);
                gen.writeStringField('customerCompanyAdminFirstNameSource', 'Customer_Company_Admin__r.FirstName field from the Opportunity');
            }
            if(opportunity.Customer_Company_Admin__c !=null && opportunity.Customer_Company_Admin__r.LastName != null) {
                gen.writeStringField('customerCompanyAdminLastName', opportunity.Customer_Company_Admin__r.LastName);
                gen.writeStringField('customerCompanyAdminLastNameSource', 'Customer_Company_Admin__r.LastName field from the Opportunity');
            }
            if(opportunity.Customer_Company_Admin__c !=null && opportunity.Customer_Company_Admin__r.Email != null) {
                gen.writeStringField('customerCompanyAdminEmail', opportunity.Customer_Company_Admin__r.Email);
                gen.writeStringField('customerCompanyAdminEmailSource', 'Customer_Company_Admin__r.Email field from the Opportunity');
                
                // backward compatibility
                gen.writeStringField('companyAdminEmail', opportunity.Customer_Company_Admin__r.Email); 
            }
            if(opportunity.Customer_Company_Admin__c !=null && opportunity.Customer_Company_Admin__r.Phone != null) {
                gen.writeStringField('customerCompanyAdminBusinessPhone', opportunity.Customer_Company_Admin__r.Phone);        
                gen.writeStringField('customerCompanyAdminBusinessPhoneSource', 'Customer_Company_Admin__r.Phone field from the Opportunity');   
                
                // backward compatibility
                gen.writeStringField('companyAdminBusinessPhone', opportunity.Customer_Company_Admin__r.Phone);        
            }
            if(opportunity.Customer_Company_Admin__c !=null && opportunity.Customer_Company_Admin__r.Mobile_Phone__c != null) {
                gen.writeStringField('customerCompanyAdminMobilePhone', opportunity.Customer_Company_Admin__r.Mobile_Phone__c);
                gen.writeStringField('customerCompanyAdminMobilePhoneSource', 'Customer_Company_Admin__r.Mobile_Phone__c field from the Opportunity');
                
                // backward compatibility
                gen.writeStringField('companyAdminMobilePhone', opportunity.Customer_Company_Admin__r.Mobile_Phone__c);
            }
            
        } 
        
        GpCrmI_QuoteHelper.appendJson(gen, opportunity.Id, opportunity.Account.Pricing_Model__c);
        
        GpCrmI_AccountHelper.appendJson(gen, GpCrmI_AccountHelper.getAccount(opportunity.AccountId));
        
        gen.writeStringField('operation', 'CREATE');
        gen.writeStringField('processSource', 'SALESFORCE_OPPORTUNITY_CLOSED_WON');
        
        gen.writeEndObject();
        return gen.getAsString();
        
    }
    
    public static void syncUpContractorOnly(List<Id> accountIds){
        List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
        for( AggregateResult  ar:[SELECT Id, AccountId, CloseDate 
                                  FROM Opportunity 
                                  WHERE AccountId IN :accountIds
                                  AND SBQQ__PrimaryQuote__r.Is_GP_Contractor_Customer__c = true
                                  AND IsWon = true
                                  AND (Account.Pricing_Model__c = 'Contractor only' OR Account.Pricing_Model__c = 'Enterprise')
                                  GROUP BY AccountId, CloseDate, Id
                                  ORDER BY CloseDate DESC]){
                                      
                                      // TODO deal with error management to update the error summary
                                      Id opptyId = (Id)ar.get('Id');
                                      Id accId = (Id)ar.get('AccountId');
                                      String payload = generateContractorOnlyJson(opptyId); 
                                      if(payload != null){
                                          CrmIntegrationDto__c dto = new CrmIntegrationDto__c(OpportunityId__c = opptyId, AccountId__c=accId, 
                                                                                              Payload__c=payload, PayloadType__c='contractorOnlySyncUp');
                                          dtos.add(dto);
                                      }
                                      
                                      
                                  }
        
        insert dtos;
    }
    
    public static String generateContractorOnlyJson(Id opportunityId){
        if(GpCrmI_QuoteHelper.getContractorInfo(opportunityId) != null){
            JSONGenerator gen = JSON.createGenerator(false);
            gen.writeStartObject();
            GpCrmI_QuoteHelper.appendContractorJson(gen, opportunityId);
            gen.writeEndObject();
            return gen.getAsString();
        }
        System.debug('No quote line with "G-P Contractor" product found for the oppty '+opportunityId);
        return null;
    }
    
    // see NG-57563
    private static Boolean shouldSyncUp(Opportunity opportunity){
        ///////////////////////
        // For now we sync up always, we don't want to enable this for now based on this comment:
        // https://globalization-partners.atlassian.net/browse/NG-57563?focusedCommentId=463440
        if(true) return true;
        /////////////////////
        if(opportunity.Pricing_Model__c == null) throw new GpCrmI_Exception('oppty pricing model is null');
        Boolean isCpq2 = opportunity.Pricing_Model__c.toLowerCase().startsWith('meridian');
        return isCpq2 || isCpq1ExistingBusinessWithContractorQuote(opportunity);
    }
    
    // see NG-57563
    public static Boolean isCpq1ExistingBusinessWithContractorQuote(Opportunity opportunity){
        
        Boolean isOpptyExistingBusiness = (opportunity.Type == 'Existing Business');
        Boolean isOpptyContractorOnly = opportunity.Pricing_Model__c == 'Contractor only';
        
        String pricingModelAccount = opportunity.Account.Pricing_Model__c; 
        Boolean isCpq1 = pricingModelAccount == 'Standard' || pricingModelAccount == 'Enterprise' || pricingModelAccount == 'Contractor only';
        
        return isOpptyExistingBusiness && isOpptyContractorOnly && isCpq1 && GpCrmI_QuoteHelper.hasOnlyGPContractorProducts(opportunity.Id);
        
    }
    
    public static List<Opportunity> getOpportunities(List<Id> ids) {
        return [
            SELECT Id, Name, Account.Name, Account.Account_Type_Defined__c, AccountId, Pricing_Model__c,
            Account.Website, CloseDate, Account.Industry, CurrencyIsoCode,
            Account.BillingStreet, Account.BillingCity, Account.BillingCountry,
            Account.BillingPostalCode, Account.BillingState, MSA_Contract_Country__c,
            Account.Proffesional_Account_Manager__r.Email, Account.Owner.Email,
            Account.Pricing_Model__c, Type, RecordType.DeveloperName, Partner2__r.Name,
            Account.Is_GP_Recruit_Customer__c, Account.Is_GP_Contractor_Customer__c,
            Account.Inactive_Cliente__c, Account.BillingCountryCode,
            Any_specific_terms__c, Pricebook2.Name, Pricebook2Id, GPP_ADP_Lead_Source__c,
            Customer_Company_Admin__r.FirstName, Customer_Company_Admin__r.LastName,
            Customer_Company_Admin__r.Email, Customer_Company_Admin__r.Phone,
            Customer_Company_Admin__r.Mobile_Phone__c, GP_Sync_Up_Error_Message__c, LeadSource, Account.GPP_Client_Id__c,
            Account.GP_Entity_Country__c, Account.Current_Contracting_Currency__c
            FROM Opportunity
            WHERE Id IN :ids
            AND (RecordType.DeveloperName = 'Main_Record_Type' OR RecordType.DeveloperName = 'Self_Serve')
        ];
    }
    
}