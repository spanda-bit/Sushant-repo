/*
 * Auther: Harpreet Singh
 * Description: 
    - This class is helper class of AddressValidationService
 * Date: 15-07-2025
 * Jira: https://globalization-partners.atlassian.net/browse/EIA-7171
 */
public inherited sharing class AddressValidationHelper {
//get country records
    public static void getCountryRecord(Set<String> billingCountries, Map<String, Country__c> countries,Set<Id> countriesInScope){
        for (Country__c countryRecrod : [
            SELECT
            Name,
            ISO_2_Code__c,
            ZipCodeFailMessage__c,
            IsZipCodeMandatory__c,
            IsStateMandatory__c,
            IsCityMandatory__c,
            IsStreetMandatory__c,
            ZipCodeRegExp__c,
            ValidateZipCode__c,
            AllowOnlyListedStates__c,
            EnableValidtionBeforeInsert__c,
            EnableValidtionBeforeUpdate__c,
            is_No_Postal_Code__c
            FROM Country__c
            WHERE (Name IN :billingCountries OR ISO_2_Code__c IN :AddressValidationService.missingBillingCountriesISOCode) AND ISO_2_Code__c != NULL // ISO_2_Code__c not required
        ]) {
            countries.put(countryRecrod.Name, countryRecrod);
            countriesInScope.add(countryRecrod.Id);
            AddressValidationService.sObjectCountryCodeCountryNameMap.put(countryRecrod.ISO_2_Code__c,countryRecrod);
        }
    }
    //get alternative country if country is not in the list
    public static void getAlternativeCountry(Set<String> missingBillingCountries, Map<String, Country__c> countries, Set<Id> countriesInScope){
        //get AlternativeCountry records
        for (AlternativeCountry__c ac : [ 
            SELECT Name, OriginalCountry__r.Name, OriginalCountry__r.ISO_2_Code__c,
            OriginalCountry__r.ZipCodeFailMessage__c, OriginalCountry__r.IsZipCodeMandatory__c, OriginalCountry__r.IsStateMandatory__c, 
            OriginalCountry__r.IsStreetMandatory__c, OriginalCountry__r.IsCityMandatory__c, OriginalCountry__r.ZipCodeRegExp__c,
            OriginalCountry__r.ValidateZipCode__c, OriginalCountry__r.AllowOnlyListedStates__c, OriginalCountry__r.EnableValidtionBeforeInsert__c,
            OriginalCountry__r.EnableValidtionBeforeUpdate__c FROM AlternativeCountry__c 
            WHERE Name IN :missingBillingCountries AND IsObsolete__c = FALSE ]) {
                countries.put(ac.Name, ac.OriginalCountry__r);
                countriesInScope.add(ac.OriginalCountry__c);
            }
    }
    //get countires data from sObject
    public static Set<String> getCountries(List<sObject> sObjectList){
        Set<String> billingCountries = new Set<String>();
        //if sObject is Account then validate Address for allowed Account Types
        if(AddressValidationService.sObjectName == 'Account'){
            for (sObject sObjecrRecord : sObjectList) {
                Account accountRecord = (Account)sObjecrRecord;
                if (!AddressValidationService.excludedAccountTypes.contains(accountRecord.Type) && String.isNotBlank((String)accountRecord.get(AddressValidationService.sObjectAddressFieldMap.get('country')))) {
                    billingCountries.add((String)accountRecord.get(AddressValidationService.sObjectAddressFieldMap.get('country')));
                }//if country is blank then add missing billing country as pr country code
                else if(!AddressValidationService.excludedAccountTypes.contains(accountRecord.Type) && String.isNotBlank((String)accountRecord.get(AddressValidationService.sObjectAddressFieldMap.get('countryCode')))){
                    AddressValidationService.missingBillingCountriesISOCode.add((String)accountRecord.get(AddressValidationService.sObjectAddressFieldMap.get('countryCode')));
                }
            }
        }
        else{
            for (sObject sObjecrRecord : sObjectList) {
                billingCountries.add((String)sObjecrRecord.get(AddressValidationService.sObjectAddressFieldMap.get('country')));
            }
        }
        return billingCountries;
    }
    //get states of country
    public static Map<Id, List<State__c>> getStates(Set<Id> countriesInScope){
        Map<Id, List<State__c>> statesByCountryId = new Map<Id, List<State__c>>();
        for (State__c stateRecord : [SELECT Name,Code__c, FullISOCode__c, Country__c FROM State__c
            WHERE Country__c IN :countriesInScope AND IsObsolete__c = FALSE ]) {
                AddressValidationService.stateCodeStateNameMap.put(stateRecord.Code__c,stateRecord.Name);
                if (!statesByCountryId.containsKey(stateRecord.Country__c)) {
                    statesByCountryId.put(stateRecord.Country__c, new List<State__c>());
                }
                statesByCountryId.get(stateRecord.Country__c).add(stateRecord);
            }
        return statesByCountryId;
    }
    //filter sObject list and return sObject list on which address change needs to be validated
    public static List<sObject> filterRecordsOnUpdateValidateAddress(List<sObject> newsObjectList, Map<Id, sObject> sObjectOldMap) {
        system.debug('filterRecordsOnUpdateValidateAddress');
        Map<Id, SObject> filteredRecordMap = new Map<Id, SObject>();
                    
        for (sObject sObjectRecord : newsObjectList) {
            sObject oldsObjectRecord = sObjectOldMap.get(sObjectRecord.Id);
            for (String field : AddressValidationService.sObjectAddressFieldMap.values()) {
                if (isFieldValueChanged(sObjectRecord, sObjectOldMap.get(sObjectRecord.Id), field) && !filteredRecordMap.containsKey(sObjectRecord.Id)) {
                    filteredRecordMap.put(sObjectRecord.Id, sObjectRecord);
                }
            }
            if(!filteredRecordMap.containsKey(sObjectRecord.Id)){
                filteredRecordMap.put(sObjectRecord.Id, sObjectRecord);
                AddressValidationService.softMessagesObjectIdSet.add(sObjectRecord.Id);//sObjects to show soft warning
            }
        }        
        return filteredRecordMap.values();
    }
    //check address field is changed or not
    private static Boolean isFieldValueChanged(sObject newRecord, sObject oldRecord, String field) {
        return (String)newRecord.get(field) != (String)oldRecord.get(field);
    }
    
    public static void setupSObjectList(List<sObject> sObjectList){
        for (sObject sObjectRecord : sObjectList) {
            String fieldvalue =  (String)sObjectRecord.get(AddressValidationService.sObjectAddressFieldMap.get('countryCode'));
            system.debug('fieldvalue--> '+fieldvalue);
            sObjectRecord.put(AddressValidationService.sObjectAddressFieldMap.get('country'),AddressValidationService.sObjectCountryCodeCountryNameMap.get(fieldvalue).Name);
        }
    }
}