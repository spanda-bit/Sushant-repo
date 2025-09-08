/**
The CostOfComplianceTemplateController class is responsible for managing the cost of compliance template.
It provides methods to retrieve mandatory and add-on country costs based on specific fees.
*/
public without sharing class CostOfComplianceTemplateController {
    
    public Id recId { get; set; }
    public String recName { get; set; }
    public Id contactRecordId { get; set; }
    public Boolean checkVisa{ get;set;}
    
    /**
    Default constructor for the CostOfComplianceTemplateController class.
    */
    public CostOfComplianceTemplateController(){ 
        checkVisa=false;
    }
    
    /**
    Retrieves the list of country-specific fees.
    @return The list of country-specific fees.
    */
   public List<Country_Specific_Fee__c> countrySpecificFeeList{
        get{
            if(countrySpecificFeeList == null){
                countrySpecificFeeList = [Select Name, 
                                          Product__r.Name, 
                                          Country__r.Name, 
                                          Fee_Type__c, 
                                          Country__r.Local_Currency__c, 
                                          Local_Currency_Amount__c, 
                                          GP_External_Notes__c, 
                                          GP_External_Fee_Details_Formula__c,
                                          Percentage_Price__c, 
                                          Include_in_Mandatory_Compliance_Costs__c, 
                                          Include_in_Add_On_Compliance_Costs__c,
                                          (Select id, CurrencyIsoCode, List_Price__c from Country_Prices__r) 
                                          from Country_Specific_Fee__c where Country__c =: recId and Is_Active__c = true];
            }
            return countrySpecificFeeList;
        }
        private set;
    }
    
    /**

    Retrieves the list of mandatory country costs as a list of CountryCostWrapper objects.
    @return The list of mandatory country costs.
    */
    public List<CountryCostWrapper> getCountryCostMandatoryWrapper() {
        List<CountryCostWrapper> mandatoryCountryCostList = new List<CountryCostWrapper>();
        CountryCostWrapper ccw;
       	Contact contactObj = [Select Id,AccountId from Contact where Id =:contactRecordId ];
    	Account accountObj = [Select Id,Current_Opportunity_Name__r.CurrencyIsoCode,CurrencyIsoCode from Account where Id =: contactObj.AccountId];
        
        For(Country_Specific_Fee__c csf: countrySpecificFeeList){
            if(csf.Include_in_Mandatory_Compliance_Costs__c){
                    ccw = new CountryCostWrapper();
                    ccw.item = csf.Name;
                    ccw.notes = csf.GP_External_Fee_Details_Formula__c;
                    if(csf.Name.contains('Visa')){
                        checkVisa=true;
                    }
                    if(csf.Fee_Type__c == 'Percentage'){
                        ccw.cost = String.valueOf(csf.Percentage_Price__c+' %');
                    }
                    if(csf.Fee_Type__c == 'Local Currency'){
                        ccw.cost = String.valueOf(csf.Country__r.Local_Currency__c+' '+csf.Local_Currency_Amount__c);
                    }
                    if(csf.Fee_Type__c == 'Fixed'){
                        For(Country_Price__c cp : csf.Country_Prices__r){
                            if(cp.CurrencyIsoCode == accountObj.Current_Opportunity_Name__r.CurrencyIsoCode){
                                ccw.cost = cp.CurrencyIsoCode +' '+cp.List_Price__c;
                                break;
                            }
                        }
                        
                    }
                    if(csf.Fee_Type__c == 'Payroll Note'){
                        ccw.cost = 'See Notes ';
                    }
                    mandatoryCountryCostList.add(ccw);
            }
        }
        return mandatoryCountryCostList;
    }
    
    /**
    Retrieves the list of add-on country costs as a list of CountryCostWrapper objects.
    @return The list of add-on country costs.
    */
   	public List<CountryCostWrapper> getCountryCostAddOnWrapper() {
        List<CountryCostWrapper> addOnCountryCostList = new List<CountryCostWrapper>();
        CountryCostWrapper ccw;
        Contact contactObj = [Select Id,AccountId from Contact where Id =:contactRecordId ];
        Account accountObj = [Select Id,Current_Opportunity_Name__r.CurrencyIsoCode,CurrencyIsoCode from Account where Id =: contactObj.AccountId];

        For(Country_Specific_Fee__c csf: countrySpecificFeeList){
            if(csf.Include_in_Add_On_Compliance_Costs__c){
                    ccw = new CountryCostWrapper();
                    ccw.item = csf.Name;
                    ccw.notes = csf.GP_External_Fee_Details_Formula__c;
                	if(csf.Name.contains('Visa')){
                        checkVisa=true;
                    }
                    if(csf.Fee_Type__c == 'Fixed'){
                        For(Country_Price__c cp : csf.Country_Prices__r){
                            if(cp.CurrencyIsoCode == accountObj.Current_Opportunity_Name__r.CurrencyIsoCode){
                                ccw.cost = cp.CurrencyIsoCode +' '+cp.List_Price__c;
                                break;
                            }
                        }
                    }
                    addOnCountryCostList.add(ccw);
                
            }
        }
        return addOnCountryCostList;
    }
    
    /**
    Wrapper class to hold country cost information.
    */
    public class CountryCostWrapper{
        public String item{get;set;}
        public String cost{get;set;}
        public String notes{get;set;}
    }
}