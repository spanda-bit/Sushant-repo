/**
* @description       :
* @author            : Maciej Konczal
* @group             :
* @last modified on  : 01-09-2025
* @last modified by  : Maciej Konczal
**/
public class AccountTriggerHandler {
    public static Boolean ACCOUNT_TRIGGER_ENABLED = true;
    @TestVisible
    private static List<String> mockExcludedCountries;
    @TestVisible
    private static List<String> mockExcludedAccountTypes;
    @TestVisible
    private static Boolean mockTriggerIsInsert = false;
    @TestVisible
    private static Boolean mockTriggerIsUpdate = false;
    private static Boolean hasAlreadyRun = false;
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
            if (Test.isRunningTest() && mockExcludedCountries != null) {
                return mockExcludedCountries;
            }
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
    
    private static List<String> excludedAccountTypes {
        get {
            if (Test.isRunningTest() && mockExcludedAccountTypes != null) {
                return mockExcludedAccountTypes;
            }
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
    
    public static void newChildAccount(List<Account> newLst) {
        for (Account item : newLst) {
            addAccLink(item);
        }
    }
    
    public static void updateChildAccount(List<Account> newLst, Map<Id, Account> oldMap) {
        //Execute only if the parent account field got changed
        for (Account newAcc : newLst) {
            Account oldAcc = oldMap.get(newAcc.Id);
            
            if (newAcc.ParentId != oldAcc.ParentId) {
                if (oldAcc.ParentId == null && newAcc.ParentId != null) {
                    /* Condition:	Old parent Id was empty and New parent Id is not empty.
* Status:		Account got related to a new parent account.
* Action(s):	Add new account link into parent account child _accounts field.
* */
                    addAccLink(newAcc);
                } else if (newAcc.ParentId == null && oldAcc.ParentId != null) {
                    /* Condition:	New parent Id is empty and Old parent Id was not empty.
* Status:		Account got parent account removed.
* Action(s):	Remove account link from old parent account child _accounts field.
* */
                    removeAccLink(oldAcc);
                } else if (oldAcc.ParentId != null && newAcc.ParentId != null) {
                    /* Condition:	Neither Old nor New parent Id are empty.
* Status:		Account got related to a different parent account.
* Action(s):	Add new account link into parent account child _accounts field.
* 				Remove account link from old parent account child _accounts field.
* */
                    addAccLink(newAcc);
                    removeAccLink(oldAcc);
                }
            }
        }
    }
    
    public static void addAccLink(Account newAcc) {
        String parentAccId = newAcc.ParentId;
        
        if (parentAccId != null) {
            Account parentAcc = [SELECT Name, Child_Accounts__c FROM Account WHERE Id = :parentAccId];
            String childUrl =
                URL.getSalesforceBaseUrl().toExternalForm() +
                '/lightning/r/Account/' +
                newAcc.Id +
                '/view';
            String newChildLink = '<a href="' + childUrl + '" title="' + newAcc.Id + '">' + newAcc.Name + '</a><br/>\n';
            if (parentAcc.Child_Accounts__c == null) {
                parentAcc.Child_Accounts__c = newChildLink;
            } else {
                parentAcc.Child_Accounts__c += newChildLink;
            }
            update parentAcc;
        }
    }
    
    public static void removeAccLink(Account oldAcc) {
        String parentAccId = oldAcc.ParentId;
        
        if (parentAccId != null) {
            String accId = oldAcc.Id;
            Account parentAcc = [SELECT Name, Child_Accounts__c FROM Account WHERE Id = :parentAccId];
            String childAcc = parentAcc.Child_Accounts__c;
            String[] childAccList = childAcc.split('\n');
            Integer indx = 0;
            
            for (Integer i = 0; i < childAccList.size(); i++) {
                Boolean flag = childAccList[i].contains(accId);
                if (flag) {
                    indx = i;
                    break;
                }
            }
            
            childAccList.remove(indx);
            childAcc = String.join(childAccList, ',');
            
            parentAcc.Child_Accounts__c = childAcc;
            update parentAcc;
        }
    }
    /*
    * Auther: Harpreet Singh
    * Description: This validateAddress method is used to validate the address of the Account
    * Date: 15-07-2025
    * Jira: https://globalization-partners.atlassian.net/browse/EIA-7171
    */
    public static void validateAddress(List<Account> newAccountList, Map<Id, Account> oldAccountMap) {
        if (hasAlreadyRun) {
            return; // stop recursion
        }
        hasAlreadyRun = true;
        system.debug('validateAccountAddress ----'+ newAccountList);
        Map<Id,AddressValidationService.AddressValidationWrapper> fialedRecordsMap = AddressValidationService.validatesObjectAddress(newAccountList, oldAccountMap, 'Account', Trigger.isUpdate, Trigger.isInsert);
        List<Account> accountListToUpdate = new List<Account>();
        system.debug('fialedRecordsMap-- '+fialedRecordsMap);
        
        if(fialedRecordsMap != null){
            for(Account accountRecord :newAccountList){
                //show hard validation message on UI if address is invalid
                if(fialedRecordsMap.containsKey(accountRecord.Id) && fialedRecordsMap.get(accountRecord.Id).isValid == false && fialedRecordsMap.get(accountRecord.Id).showSoftWarning == false){
                    system.debug('fialedRecordsMap'+fialedRecordsMap.get(accountRecord.Id));
                    String errorMessage = fialedRecordsMap.get(accountRecord.Id).errorMessage;
                    if(fialedRecordsMap.get(accountRecord.Id).field == AddressValidationService.sObjectAddressFieldMap.get('state')){
                        errorMessage= 'BillingState is not valid. Allowed States: Please visit '+System.URL.getSalesforceBaseUrl().toExternalForm()+'/lightning/r/'+AddressValidationService.sObjectCountryCodeCountryNameMap.get(accountRecord.BillingCountryCode).Id+'/related/States__r/view';
                        system.debug('errorMessage '+errorMessage);
                        accountRecord.addError(errorMessage);
                    }
                    else{
                        accountRecord.addError(fialedRecordsMap.get(accountRecord.Id).field,fialedRecordsMap.get(accountRecord.Id).errorMessage);
                    }
                }
                //show warning message on UI if address is invalid
                else if(fialedRecordsMap.containsKey(accountRecord.Id) && fialedRecordsMap.get(accountRecord.Id).isValid == false && fialedRecordsMap.get(accountRecord.Id).showSoftWarning == true){
                    String errorMessage = fialedRecordsMap.get(accountRecord.Id).errorMessage;
                    if(fialedRecordsMap.get(accountRecord.Id).field == AddressValidationService.sObjectAddressFieldMap.get('state')){
                        errorMessage+= '\nAllowed States: '+AddressValidationService.stateCodeStateNameMap.values();
                    } 
                    if(Trigger.isBefore){
                        accountRecord.isSoftAddressValidation__c = true;
                        accountRecord.softWarningMessage__c = errorMessage;
                    }
                    else{
                        Account accountToUpdate = new Account(
                            Id = accountRecord.Id,
                            isSoftAddressValidation__c = true,
                            softWarningMessage__c = errorMessage
                        );                    
                        accountListToUpdate.add(accountToUpdate);
                    }
                }
                else{
                    //hide the warning message on UI if address is valid
                    if(Trigger.isBefore){
                        accountRecord.isSoftAddressValidation__c = false;
                    }
                    else{
                        Account accountToUpdate = new Account(
                            Id = accountRecord.Id,
                            isSoftAddressValidation__c = false
                        );   
                        accountListToUpdate.add(accountToUpdate);
                    }
                }
            }
        }
        if(!accountListToUpdate.isEmpty()){
            UPDATE accountListToUpdate;
        }
    }
    //filter account list and return account list on which address change needs to be validated
    public static List<Account> filterRecordsOnUpdateValidateAddress(List<Account> newAccs, Map<Id, Account> oldMap) {
        system.debug('filterRecordsOnUpdateValidateAddress');
        Map<Id, Account> res = new Map<Id, Account>();
        Set<SObjectField> fieldsToTrack = new Set<SObjectField>{
            Account.BillingCity,
                Account.BillingStreet,
                Account.BillingCountry,
                Account.BillingState,
                Account.BillingPostalCode
                };
                    
                    for (Account acc : newAccs) {
                        Account oldAcc = oldMap.get(acc.Id);
                        for (SObjectField field : fieldsToTrack) {
                            if (isFieldValueChanged(acc, oldMap.get(acc.Id), field) && !res.containsKey(acc.Id)) {
                                res.put(acc.Id, acc);
                            }
                        }
                    }
        
        return res.values();
    }
    
    public static void validateAddress(List<Account> newAccs) {
        validateAddress(newAccs, false);
    }
    
    public static void validateAddress(List<Account> newAccs, Boolean isTriggerContext) {
        system.debug('validateAddress ');
        system.debug('excludedAccountTypes '+excludedAccountTypes);
        List<Account> billingAddressValidation = new List<Account>();
        //check account type is allowed to validate billing address
        Set<String> billingCountries = new Set<String>();
        for (Account acc : newAccs) {
            if (!excludedAccountTypes.contains(acc.Type) && String.isNotBlank(acc.BillingCountry)) {
                billingCountries.add(acc.BillingCountry);
            }
        }
        system.debug('billingCountries '+billingCountries);
        if (billingCountries.isEmpty()) {
            return;
        }
        //get countries data based on billingCountries
        Set<Id> countriesInScope = new Set<Id>();
        Map<String, Country__c> countries = new Map<String, Country__c>();
        for (Country__c c : [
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
            EnableValidtionBeforeUpdate__c
            FROM Country__c
            WHERE Name IN :billingCountries AND ISO_2_Code__c != NULL // ISO_2_Code__c not required
        ]) {
            countries.put(c.Name, c);
            countriesInScope.add(c.Id);
        }
        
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
            if(!missingBillingCountries.isEmpty())
                getAlternativeCountry(missingBillingCountries, countries, countriesInScope);
        }
        System.debug('alternate countries-- '+countries.keySet().size());
        //get states data based on country
        Map<Id, List<State__c>> statesByCountryId = getStates(countriesInScope);
        System.debug('countries states-- '+statesByCountryId.keySet().size());
        
        for (Account acc : newAccs) {
            Country__c country = countries.get(acc.BillingCountry);
            if (
                country != null &&
                (!isTriggerContext ||
                 (country.EnableValidtionBeforeInsert__c && Trigger.isInsert) ||
                 (country.EnableValidtionBeforeUpdate__c && Trigger.isUpdate)) &&
                !excludedCountries.contains(country.ISO_2_Code__c) &&
                (country.IsZipCodeMandatory__c ||
                 country.IsStateMandatory__c ||
                 country.IsStreetMandatory__c ||
                 country.AllowOnlyListedStates__c ||
                 country.ValidateZipCode__c ||
                 country.IsCityMandatory__c)
            ) {
                validateBillingAddress(
                    acc,
                    country,
                    statesByCountryId.get(country.Id) == null ? new List<State__c>() : statesByCountryId.get(country.Id)
                );
            }
        }
    }
    //get states of country
    private static Map<Id, List<State__c>> getStates(Set<Id> countriesInScope){
        Map<Id, List<State__c>> statesByCountryId = new Map<Id, List<State__c>>();
        for (State__c s : [
            SELECT Name, FullISOCode__c, Country__c FROM State__c
            WHERE Country__c IN :countriesInScope AND IsObsolete__c = FALSE ]) {
                if (!statesByCountryId.containsKey(s.Country__c)) {
                    statesByCountryId.put(s.Country__c, new List<State__c>());
                }
                statesByCountryId.get(s.Country__c).add(s);
            }
        return statesByCountryId;
    }
    //get alternative country if country is not in the list
    private static void getAlternativeCountry(Set<String> missingBillingCountries, Map<String, Country__c> countries, Set<Id> countriesInScope){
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
    public static void validateBillingAddress(Account acc, Country__c country, List<State__c> states) {
        system.debug('validateBillingAddress');
        //validate Account's State
        validateState(acc, country, states);
        //validate Account's Postal Code
        validateZipPostalCode(acc, country);
        //validate Account's Billing City
        if (country.IsCityMandatory__c) {
            if (String.isBlank(acc.BillingCity)) {
                acc.BillingCity.addError(Label.Billing_City_Is_Required);
            }
        }
        //validate Account's Billing Street
        if (country.IsStreetMandatory__c) {
            if (String.isBlank(acc.BillingStreet)) {
                acc.BillingStreet.addError(Label.Billing_Street_Is_Required);
            }
        }
        //log errors
        if (acc.hasErrors()) {
            GpCrmI_Logger.infoEvent(
                getAddressValidationMessage(acc.getErrors(), acc),
                'Account',
                acc.Id,
                'address_validation'
            );
        }
    }
    private static void validateZipPostalCode(Account acc, Country__c country){
        system.debug('country.IsZipCodeMandatory__c '+country.IsZipCodeMandatory__c);
        system.debug('acc.BillingPostalCode '+acc.BillingPostalCode);
        if (country.IsZipCodeMandatory__c) {
            if (String.isBlank(acc.BillingPostalCode)) {
                acc.BillingPostalCode.addError(Label.Billing_Zip_Is_Required);
            }
        }
        system.debug('country.ValidateZipCode__c '+country.ValidateZipCode__c);
        system.debug('country.ZipCodeRegExp__c '+country.ZipCodeRegExp__c);
        if (
            String.isNotBlank(acc.BillingPostalCode) &&
            country.ValidateZipCode__c &&
            String.isNotBlank(country.ZipCodeRegExp__c)
        ) {
            Pattern p = Pattern.compile(country.ZipCodeRegExp__c);
            Matcher m = p.matcher(acc.BillingPostalCode);
            system.debug(' Matcher country '+m);
            if (!m.matches()) {
                system.debug('country.ZipCodeFailMessage__c  '+country.ZipCodeFailMessage__c);
                acc.BillingPostalCode.addError(country.ZipCodeFailMessage__c);
            }
        }
    }
    private static void validateState(Account acc, Country__c country, List<State__c> states){
        if (country.IsStateMandatory__c) {
            if (String.isBlank(acc.BillingState)) {
                acc.BillingState.addError(Label.Billing_State_Is_Required);
            }
        }
        if (String.isNotBlank(acc.BillingState) && country.AllowOnlyListedStates__c) {
            // if does not match any state by name or iso code
            Boolean isValidState = false;
            for (State__c state : states) {
                if (
                    state.Name.equalsIgnoreCase(acc.BillingState) ||
                    (String.isNotBlank(state.FullISOCode__c) &&
                     state.FullISOCode__c.equalsIgnoreCase(acc.BillingStateCode))
                ) {
                    isValidState = true;
                }
            }
            if (!isValidState) {
                acc.BillingState.addError(Label.Invalid_Billing_State);
            }
        }
    }
    private static String getAddressValidationMessage(List<Database.Error> errors, Account acc) {
        String message = 'User: ' + UserInfo.getUserId() + ', DT: ' + System.now();
        for (Database.Error err : errors) {
            message += '\n' + err.getMessage();
        }
        message +=
            '\nNEW DATA - city:' +
            acc.BillingCity +
            ', street:' +
            acc.BillingStreet +
            ', country:' +
            acc.BillingCountry +
            ', state:' +
            acc.BillingState +
            ', postal code:' +
            acc.BillingPostalCode;
        return message;
    }
    
    private static Boolean isFieldValueChanged(Account newRecord, Account oldRecord, SObjectField field) {
        return newRecord.get(field) != oldRecord.get(field);
    }
}