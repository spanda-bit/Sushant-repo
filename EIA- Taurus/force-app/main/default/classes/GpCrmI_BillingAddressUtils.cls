// test 3
public class GpCrmI_BillingAddressUtils { 

    
    public static String getBillingPostalCodeFromIsoCode(String currencyIsoCode){
        String value;
        switch on currencyIsoCode{
            when 'USD'{
                value = '33401';  
            }
            when 'AUD'{
                value = '2000';
            }
            when 'CAD'{
                value = 'M9V 2X5';  
            }
            when 'GBP'{
                value = 'TR2 4WP';
            }
            when 'EUR'{
                value = 'H91 H6KX';
            }
            when 'SGD'{
                value = '069546';
            }
            when else {
                value = 'abc';  
            }
        }
        return value;
    }
    
    public static String getBillingStreetFromIsoCode(String currencyIsoCode){
        String value;
        switch on currencyIsoCode{
            when 'USD'{
                value = '4026 Holt Street';  
            }
            when 'AUD'{
                value = 'Level 6, 341 George Street';
            }
            when 'CAD'{
                value = '3464 Islington Ave';  
            }
            when 'GBP'{
                value = '28 Glandovey Terrace';
            }
            when 'EUR'{
                value = '27 Abbeygate Street Upper';
            }
            when 'SGD'{
                value = 'Cecil Street';
            }
            when else {
                value = 'abc';  
            }
        }
        return value;
    } 
    
    public static String getBillingCityFromIsoCode(String currencyIsoCode){
        String name;
        switch on currencyIsoCode{
            when 'USD'{
                name = 'West Palm Beach';  
            }
            when 'CAD' {
                name = 'Toronto';
            }
            when 'AUD' {
                name = 'Sydney';
            }
            when 'EUR' {
                name = 'Galway';
            }
            when 'GBP' {
                name = 'Trelassick';
            } 
            when 'SGD' {
                name = 'Singapore';
            }
            when else {
                name = 'Boston';  
            }
        }
        return name;
    }  
    
    
    public static String getContractingregionFromIsoCode(String currencyIsoCode){
        String name;
        switch on currencyIsoCode{
            when 'USD'{
                name = 'Americas';  
            } 
            when 'CAD' {
                name = 'Americas';
            }
            when 'AUD' {
                name = 'APAC';
            }
            when 'EUR' {
                name = 'EMEA';
            }
            when 'GBP' {
                name = 'EMEA';
            }
            when 'SGD' {
                name = 'APAC';
            }
            when else {
                name = 'Americas';  
            }
        }
        return name;
    }  
    
    public static String getBillingCountryFromIsoCode(String currencyIsoCode){
        String name;
        switch on currencyIsoCode{
            when 'USD'{
                name = 'United States';  
            } 
            when 'CAD' {
                name = 'Canada';
            }
            when 'AUD' {
                name = 'Australia';
            }
            when 'EUR' {
                name = 'Ireland';
            }
            when 'GBP' {
                name = 'United Kingdom';
            }
            when 'SGD' {
                name = 'Singapore';
            }
            when else {
                name = 'United States';  
            }
        }
        return name;
    }   
    
    public static String getBillingCountryCodeFromIsoCode(String currencyIsoCode){
        String name;
        switch on currencyIsoCode{
            when 'USD'{
                name = 'US';  
            } 
            when 'CAD' {
                name = 'CA';
            }
            when 'AUD' {
                name = 'AU';
            }
            when 'EUR' {
                name = 'IE';
            }
            when 'GBP' {
                name = 'GB';
            }
            when 'SGD' {
                name = 'SG';
            }
            when else {
                name = 'US';  
            }
        }
        return name;
    }  
    
    public static String getBillingStateFromIsoCode(String currencyIsoCode){
        String name;
        switch on currencyIsoCode{
            when 'USD'{
                name = 'Florida';  
            }
            when 'AUD'{
                name = 'New South Wales';
            }
            when 'CAD'{
                name = 'Ontario';  
            }
            when 'GBP'{
                name = null; // no state for United Kindom
            }
            when 'EUR'{
                name = null; // no state for Ireland
            }
            when 'SGD'{
                name = null; // no state for Singapore
            }
            when else {
                name = 'New York';  
            }
        }
        return name;
    }  
    
    // EIA-5003 there are some countries with different names in Salesforce and GPP
    // this method returns the name in GPP by the name in Salesforce
    public static String getCountryNameForGPP(String countryNameInSalesforce){
        List<Country__c> countryFound = [SELECT GPP_Friendly_Name__c FROM Country__c WHERE Name =: countryNameInSalesforce LIMIT 1];
        if(countryFound.size() > 0){
            String countryNameInGPP = countryFound[0].GPP_Friendly_Name__c;
            return countryNameInGPP;
        }
        return null;
    }
    
    // EIA-5003 there are some provinces with different names in Salesforce and GPP
    // this method returns dynamically the name in GPP by the name in Salesforce
    public static String getDynProvinceNameForGPP(String provinceNameInSalesforce){
        List<Province__c> provinceFound = [SELECT GPP_Friendly_Name__c FROM Province__c WHERE Name =: provinceNameInSalesforce LIMIT 1];
        if(provinceFound.size() > 0){
            String provinceNameInGPP = provinceFound[0].GPP_Friendly_Name__c;
            return provinceNameInGPP;
        }
        return null;
    }
    
    public static String getCountryNameByIsoCode(String isoCode){
        if(isoCode == null) return null;
        Schema.DescribeFieldResult fieldResult = User.Countrycode.getDescribe();
        List<Schema.PicklistEntry> pickListValues = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListEntry : pickListValues){
            // pickListEntry.getLabel() returns the country name
            // pickListEntry.getValue() returns the country code
            if(pickListEntry.getValue().toLowerCase() == isoCode.toLowerCase()){
                String name =  getCountryNameForGPP(pickListEntry.getLabel());
                if(name != null) return name;
                else pickListEntry.getLabel();
           
            }
        }
        return null;
    }
}