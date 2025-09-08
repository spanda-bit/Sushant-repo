/*
* Auther: Harpreet Singh
* Description: 
- This class is used to validate the address of the sObjects, it use AddressValidationConstants to get sobject Address fields
- Triggress: before/after Update, after Insert
- For soft validation pass inInsert as True and isUpdate as false
- For hard validation pass inInsert as False and isUpdate as True
* Date: 15-07-2025
* Jira: https://globalization-partners.atlassian.net/browse/EIA-7171
*/
public with sharing class AddressValidationService {
    public static Map<String,String> sObjectAddressFieldMap = new Map<String,String>();
    //public static String sObjectAddressWarningField = '';
    public static String sObjectName = '';
    public static Boolean isSoftValidation = false;
    public static Set<Id> softMessagesObjectIdSet = new Set<Id>();
    public static Boolean isUpdate = false;
    public static Boolean isInsert = false;
    public static Set<String> missingBillingCountriesISOCode = new Set<String>();
    public static Map<String,Country__c> sObjectCountryCodeCountryNameMap = new Map<String,Country__c>();
    public static Map<String,String> stateCodeStateNameMap = new Map<String,String>();
    public class AddressValidationWrapper {
        public String recordId;
        public Boolean isValid;
        public String errorMessage;
        public String field;
        public Boolean showSoftWarning;
    }
    private static Map<String, CountrySetting__mdt> countrySettings {
        get {
            if (countrySettings == null) {
                countrySettings = CountrySetting__mdt.getAll();
            }
            return countrySettings;
        }
        private set;
    }
    private static List<String> excludedCountries {
        get {
            if (excludedCountries == null) {
                excludedCountries = new List<String>();
                CountrySetting__mdt excludedCountriesSetting = countrySettings.get('Excluded_Countries');
                if (excludedCountriesSetting != null && String.isNotBlank(excludedCountriesSetting.Value__c)) {
                    excludedCountries.addAll(excludedCountriesSetting.Value__c.split(','));
                }
            }
            return excludedCountries;
        }
        private set;
    }
    
    public static List<String> excludedAccountTypes {
        get {
            if (excludedAccountTypes == null) {
                excludedAccountTypes = new List<String>();
                CountrySetting__mdt excludedAccountTypesSetting = countrySettings.get('Excluded_Account_Types');
                if (excludedAccountTypesSetting != null && String.isNotBlank(excludedAccountTypesSetting.Value__c)) {
                    excludedAccountTypes.addAll(excludedAccountTypesSetting.Value__c.split(','));
                }
            }
            return excludedAccountTypes;
        }
        private set;
    }
    public static Map<Id,AddressValidationWrapper> validatesObjectAddress(List<Account> sObjectNewList, Map<Id,SObject> sObjectOldMap, String objectName, Boolean is_Update, Boolean is_Insert) {
        Map<Id,AddressValidationWrapper> addressValidationWrapperMap = new Map<Id,AddressValidationWrapper>();
        //get address fields
        sObjectAddressFieldMap = AddressValidationConstants.sObjectNameAndAddressFieldsMap.get(objectName);
        //sObjectAddressWarningField = AddressValidationConstants.sObjectNameAndAddressSoftWarningField.get(objectName);
        sObjectName = objectName;
        isUpdate = is_Update;
        isInsert = is_Insert;
        //isSoftValidation = isInsert ? true : false; // in case of update we want to show hard validation messages
        system.debug(sObjectAddressFieldMap);
        //system.debug(sObjectAddressWarningField);
        if(isInsert){
            for (sObject sObjectRecord : sObjectNewList) {
                softMessagesObjectIdSet.add(sObjectRecord.Id);//sObjects to show soft warning
            }
        }
        //get filtered sObject list
        List<Account> filteredsObjectList = isUpdate ? AddressValidationHelper.filterRecordsOnUpdateValidateAddress(sObjectNewList, sObjectOldMap) : sObjectNewList;
        //validate adddress on filtered sObject list
        if(!filteredsObjectList.isEmpty()) {
            //validate address and hard stop validation on filtered sObject list
            addressValidationWrapperMap = validateAddress(filteredsObjectList, isUpdate, isInsert);
        }            
        
        System.debug('addressValidationWrapperMap ' + addressValidationWrapperMap);
        return addressValidationWrapperMap;
    }
    
    
    public static Map<Id,AddressValidationWrapper> validateAddress(List<Account> sObjectList, Boolean isUpdate, Boolean isInsert) {
        Map<Id,AddressValidationWrapper> addressValidationWrapperMap = new Map<Id,AddressValidationWrapper>();
        system.debug('validateAddress '+sObjectList);
        system.debug('excludedAccountTypes '+excludedAccountTypes);
        List<sObject> billingAddressValidation = new List<sObject>();
        //get countries from sObject List
        Set<String> billingCountries = AddressValidationHelper.getCountries(sObjectList);
        
        system.debug('billingCountries '+billingCountries);
        system.debug('missingBillingCountriesISOCode '+missingBillingCountriesISOCode);
        if (billingCountries.isEmpty() && missingBillingCountriesISOCode.isEmpty()) {
            return null;
        }
        //get countries data based on billingCountries
        Set<Id> countriesInScope = new Set<Id>();
        Map<String, Country__c> countries = new Map<String, Country__c>();
        //get country records
        AddressValidationHelper.getCountryRecord(billingCountries, countries, countriesInScope);
        
        system.debug('countries '+countries);
        System.debug('countries-- '+countries.keySet().size());
        //if no country data found for any of the account's billing country, check with Alternative Country Name
        if (billingCountries.size() != countries.size()) {
            Set<String> missingBillingCountries = new Set<String>();
            for (String country : billingCountries) {
                if (!countries.containsKey(country)) {
                    missingBillingCountries.add(country);
                }
            }
            if(!missingBillingCountries.isEmpty()){
                AddressValidationHelper.getAlternativeCountry(missingBillingCountries, countries, countriesInScope);
            }
        }
        System.debug('alternate countries-- '+countries.keySet().size());
        //get states data based on country
        Map<Id, List<State__c>> statesByCountryId = AddressValidationHelper.getStates(countriesInScope);
        System.debug('countries states-- '+statesByCountryId.keySet());
        addressValidationWrapperMap = validateAddressPerRecord(sObjectList, countries, statesByCountryId);
        return addressValidationWrapperMap;
    }
    //validate address
    private static Map<Id,AddressValidationWrapper> validateAddressPerRecord(List<sObject> sObjectList, Map<String, Country__c> countries,Map<Id, List<State__c>> statesByCountryId){
        Map<Id,AddressValidationWrapper> addressValidationWrapperMap = new Map<Id,AddressValidationWrapper>();
        system.debug('validateAddressPerRecord '+sObjectList);
        system.debug('validateAddressPerRecord '+countries);
        for (sObject sObjecrRecord : sObjectList) {
            Country__c country = countries.get((String)sObjecrRecord.get(sObjectAddressFieldMap.get('country'))) != null ? countries.get((String)sObjecrRecord.get(sObjectAddressFieldMap.get('country'))) : countries.get((String)sObjecrRecord.get(sObjectAddressFieldMap.get('countryCode')));
            system.debug('validateAddressPerRecord country--> '+country);
            system.debug('validateAddressPerRecord EVBI--> '+country.EnableValidtionBeforeInsert__c +' '+ isInsert);
            system.debug('validateAddressPerRecord EVBU--> '+country.EnableValidtionBeforeUpdate__c +' '+ isUpdate);
            system.debug('validateAddressPerRecord Country Value--> '+(String)sObjecrRecord.get(sObjectAddressFieldMap.get('country')));
            system.debug('validateAddressPerRecord Country Code--> '+(String)sObjecrRecord.get(sObjectAddressFieldMap.get('countryCode')));
            system.debug('validateAddressPerRecord .. '+excludedCountries.contains(country.ISO_2_Code__c));
            if (country != null &&
                (
                    (country.EnableValidtionBeforeInsert__c && isInsert) ||
                    (country.EnableValidtionBeforeUpdate__c && isUpdate)) &&
                !excludedCountries.contains(country.ISO_2_Code__c)
               ) {
                   AddressValidationWrapper wrapper = validateBillingAddress(
                       sObjecrRecord,
                       country,
                       statesByCountryId.get(country.Id) == null ? new List<State__c>() : statesByCountryId.get(country.Id)
                   );
                   addressValidationWrapperMap.put(sObjecrRecord.Id, wrapper);
               }
        }
        return addressValidationWrapperMap;
    }
    
    public static AddressValidationWrapper validateBillingAddress(sObject sObjectRecord, Country__c country, List<State__c> states) {
        AddressValidationWrapper wrapper = new AddressValidationWrapper();
        wrapper.isValid = true;
        system.debug('validateBillingAddress');
        //validate sObject's State
        wrapper = validateState(sObjectRecord, country, states);
        system.debug('wrapper '+wrapper);
        if(!wrapper.isValid){
            return wrapper;
        }
        //validate sObject's Postal Code
        wrapper = validateZipPostalCode(sObjectRecord, country);
        if(!wrapper.isValid){
            return wrapper;
        }
        //validate sObject's Billing City
        if (country.IsCityMandatory__c) {
            if (String.isBlank((String)sObjectRecord.get(sObjectAddressFieldMap.get('city')))) {
                prepareWrapperError(
                    wrapper,
                    sObjectRecord,
                    (String)sObjectAddressFieldMap.get('city'),Label.Billing_City_Is_Required);
                //sObjectRecord.get(sObjectAddressFieldMap.get('city')).addError(Label.Billing_City_Is_Required);
            }
            if(!wrapper.isValid){
                return wrapper;
            }
        }
        //validate sObject's Billing Street
        if (country.IsStreetMandatory__c) {
            if (String.isBlank((String)sObjectRecord.get(sObjectAddressFieldMap.get('street')))) {
                prepareWrapperError(
                    wrapper,
                    sObjectRecord,
                    (String)sObjectAddressFieldMap.get('street'),Label.Billing_Street_Is_Required);
                //sObjectRecord.get(sObjectAddressFieldMap.get('street')).addError(Label.Billing_Street_Is_Required);
            }
            if(!wrapper.isValid){
                return wrapper;
            }
        }
        //log errors
        if (sObjectRecord.hasErrors()) {
            GpCrmI_Logger.infoEvent(
                getAddressValidationMessage(sObjectRecord.getErrors(), sObjectRecord),
                sObjectName,
                sObjectRecord.Id,
                'address_validation'
            );
        }
        return wrapper;
    }
    private static AddressValidationWrapper validateZipPostalCode(sObject sObjectRecord, Country__c country){
        AddressValidationWrapper wrapper = new AddressValidationWrapper();
        wrapper.isValid = true;
        if (country.IsZipCodeMandatory__c) {
            if (String.isBlank((String)sObjectRecord.get(sObjectAddressFieldMap.get('postalCode')))) {
                String errorMessage = country.ZipCodeFailMessage__c != null ? country.ZipCodeFailMessage__c : Label.Billing_Zip_Is_Required;
                prepareWrapperError(
                    wrapper,
                    sObjectRecord, 
                    (String)sObjectAddressFieldMap.get('postalCode'),errorMessage);
                //sObjectRecord.get(sObjectAddressFieldMap.get('postalCode')).addError(Label.Billing_Zip_Is_Required);
            }
        }
        if (String.isNotBlank((String)sObjectRecord.get(sObjectAddressFieldMap.get('postalCode'))) &&
            !country.is_No_Postal_Code__c && //validate zip code allways if country have zip code system
            String.isNotBlank(country.ZipCodeRegExp__c)
        ) {
            Pattern p = Pattern.compile(country.ZipCodeRegExp__c);
            Matcher m = p.matcher((String)sObjectRecord.get(sObjectAddressFieldMap.get('postalCode')));
            if (!m.matches()) {
                prepareWrapperError(
                    wrapper,
                    sObjectRecord,
                    (String)sObjectAddressFieldMap.get('postalCode'), country.ZipCodeFailMessage__c != null ? country.ZipCodeFailMessage__c : Label.Billing_Zip_Is_Required);
                //sObjectRecord.get(sObjectAddressFieldMap.get('postalCode')).addError(country.ZipCodeFailMessage__c);
            }
        }
        return wrapper;
    }
    private static AddressValidationWrapper validateState(sObject sObjectRecord, Country__c country, List<State__c> states){
        AddressValidationWrapper wrapper = new AddressValidationWrapper();
        wrapper.isValid = true;
        system.debug('validateState sObjectRecord stateCode--> '+(String)sObjectRecord.get(sObjectAddressFieldMap.get('stateCode')));
        system.debug('validateState stateCodeStateNameMap--> '+stateCodeStateNameMap);
        system.debug('validateState sObjectRecord--> '+sObjectRecord);
        if (country.IsStateMandatory__c) {
            if (String.isBlank((String)sObjectRecord.get(sObjectAddressFieldMap.get('state')))) {
                prepareWrapperError(
                    wrapper,
                    sObjectRecord,
                    (String)sObjectAddressFieldMap.get('state'),Label.Billing_State_Is_Required);
                //sObjectRecord.get(sObjectAddressFieldMap.get('state')).addError(Label.Billing_State_Is_Required);
            }
        }
        //validate state if not blank
        if (String.isNotBlank((String)sObjectRecord.get(sObjectAddressFieldMap.get('state'))) && country.AllowOnlyListedStates__c) {
            // if does not match any state by name or iso code
            Boolean isValidState = false;
            for (State__c state : states) {
                if (
                    state.Name.equalsIgnoreCase((String)sObjectRecord.get(sObjectAddressFieldMap.get('state'))) ||
                    (String.isNotBlank(state.FullISOCode__c) &&
                     state.FullISOCode__c.equalsIgnoreCase((String)sObjectRecord.get(sObjectAddressFieldMap.get('stateCode'))))
                ) {
                    isValidState = true;
                }
            }
            if (!isValidState) {
                prepareWrapperError(
                    wrapper,
                    sObjectRecord,
                    (String)sObjectAddressFieldMap.get('state'),Label.Invalid_Billing_State);
                //sObjectRecord.get(sObjectAddressFieldMap.get('state')).addError(Label.Invalid_Billing_State);
            }
        }
        system.debug('state validation--> '+wrapper);
        return wrapper;
    }
    
    private static String getAddressValidationMessage(List<Database.Error> errors, sObject sObjectRecord) {
        String message = 'User: ' + UserInfo.getUserId() + ', DT: ' + System.now();
        for (Database.Error err : errors) {
            message += '\n' + err.getMessage();
        }
        message +=
            '\nNEW DATA - city:' +
            (String)sObjectRecord.get(sObjectAddressFieldMap.get('city')) +
            ', street:' +
            sObjectRecord.get(sObjectAddressFieldMap.get('street')) +
            ', country:' +
            sObjectRecord.get(sObjectAddressFieldMap.get('country')) +
            ', state:' +
            sObjectRecord.get(sObjectAddressFieldMap.get('state')) +
            ', postal code:' +
            sObjectRecord.get(sObjectAddressFieldMap.get('postalCode'));
        return message;
    }
    private static void prepareWrapperError(AddressValidationWrapper wrapper, sObject sObjectRecord, String field, String message){
        wrapper.recordId = sObjectRecord.Id;
        wrapper.errorMessage = message;
        wrapper.isValid = false;
        wrapper.field = field;
        //showSoftWarning = false means show hard error
        wrapper.showSoftWarning = !softMessagesObjectIdSet.isEmpty() ? softMessagesObjectIdSet.contains(sObjectRecord.Id) ? true : false : false;
    }
}