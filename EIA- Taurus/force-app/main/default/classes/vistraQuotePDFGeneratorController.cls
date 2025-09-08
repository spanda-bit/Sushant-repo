public class vistraQuotePDFGeneratorController {
    public final Map<String, String> currencySymbols = new Map<String, String>{
        	'AUD' => 'A$',
            'CAD' => 'CA$',
            'CNY' => '¥',
            'EUR' => '€',
            'USD' => '$',
            'GBP' => '£',
            'SGD' => 'S$'
            };
    public String currencySymbol {get; private set;}
    public Map<String,String> countrySpecificFootnotesMap{get; private set;}
    public class outputJSONWrapper{
        public String country {get; private set;}
        public String payrollMonths {get; private set;}
        public Integer quantity {get; private set;}
        public String averageMonthlyCompensation {get; private set;}
        public String monthlyCostCompliantEmployment {get; private set;}
        public String monthlyFees {get; private set;}
        public String totalMonthlyCost {get; private set;}
        public String expectedAnualCost {get; private set;}
        public String eebRate {get; private set;}
        public String localLevyRate {get; private set;}
        public String averageBenefitsCost {get; private set;}
        public String currencySymbols {get; private set;}
    }
    public class countrySpecificFootnotesWrapper{
        public String country {get; private set;}
        public String subPoint {get; private set;}
    }
    public List<outputJSONWrapper> Output_Details_JSON { get; private set; }
    public List<countrySpecificFootnotesWrapper> countrySpecificFootnotes { get; private set; }
    
    public vistraQuotePDFGeneratorController(ApexPages.StandardController sc) {
        // Important: request the field before retrieving the record
        sc.addFields(new List<String>{ 'Output_Details_JSON__c','CPQ_Quote__c','Billing_Currency__c' });
        
        // Now safe to get record
        Quote_Summary__c qs = (Quote_Summary__c) sc.getRecord();
        String jsonStr = qs.Output_Details_JSON__c;
        
        if (!String.isBlank(jsonStr)) {
            Output_Details_JSON = (List<OutputJSONWrapper>) JSON.deserialize(jsonStr, List<OutputJSONWrapper>.class);
            currencySymbol = currencySymbols.get(qs.Billing_Currency__c);
        } else {
            Output_Details_JSON = new List<OutputJSONWrapper>();
        }
        getCountrySpecificFootnotes(qs.CPQ_Quote__c);
    }
    //get Country Specific Footnotes
    public void getCountrySpecificFootnotes(Id quoteId){
        List<SBQQ__QuoteLine__c> quoteLineList = [SELECT id,GP_Country__c FROM SBQQ__QuoteLine__c 
                                                  WHERE SBQQ__Quote__c =: quoteId AND GP_Country__c != NULL];
        Set<Id> countryIds = new Set<Id>();
        if(!quoteLineList.isEmpty()){
            for(SBQQ__QuoteLine__c quoteLineRecord : quoteLineList){
                countryIds.add(quoteLineRecord.GP_Country__c);
            }
            
        }
        List<Country_Specific_Fee__c> countrySpecificFeeList = new List<Country_Specific_Fee__c>();
        if(!countryIds.isEmpty()){
        countrySpecificFeeList = [SELECT Country__r.Name,GP_External_Fee_Details_Formula__c 
                                                                     FROM Country_Specific_Fee__c WHERE Country__c IN :countryIds AND
                                                                     Include_in_Proposal_Footnotes__c = TRUE];
        }
        if(!countrySpecificFeeList.isEmpty()){
            countrySpecificFootnotes = new List<countrySpecificFootnotesWrapper>();            
            for(Country_Specific_Fee__c countrySpecificFeeRecord : countrySpecificFeeList){
                countrySpecificFootnotesWrapper countrySpecificFootnotesWrap = new countrySpecificFootnotesWrapper();
                countrySpecificFootnotesWrap.country = countrySpecificFeeRecord.Country__r.Name;
                countrySpecificFootnotesWrap.subPoint = countrySpecificFeeRecord.GP_External_Fee_Details_Formula__c;
                countrySpecificFootnotes.add(countrySpecificFootnotesWrap);
            }
        }
    }
}