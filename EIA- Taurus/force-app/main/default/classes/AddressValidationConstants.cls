/*
 * Auther: Harpreet Singh
 * Description: This class is used to store the constant values like sObject Name and address fields in the sObjects
 * Date: 15-07-2025
 * Jira: https://globalization-partners.atlassian.net/browse/EIA-7171
 */

public with sharing class AddressValidationConstants {
    //sObject API name and address fields
    public static Map<String,Map<String,String>> sObjectNameAndAddressFieldsMap = new Map<String,Map<String,String>>{
        'Account' => new Map<String,String>{
            'street' => 'BillingStreet',
            'city' =>'BillingCity',
            'state' => 'BillingState',
            'postalCode' => 'BillingPostalCode',
            'country' => 'BillingCountry',
            'countryCode' => 'BillingCountryCode',
            'stateCode' => 'BillingStateCode'    
        },
        'Contact' => new Map<String,String>{
            'street' => 'MailingStreet',
            'city' =>'MailingCity',
            'state' => 'MailingState',
            'postalCode' => 'MailingPostalCode',
            'country' => 'MailingCountry',
            'countryCode' => 'MailingCountryCode',
            'stateCode' => 'MailingStateCode'
        },
        'Lead' => new Map<String,String>{
            'street' => 'Street',
            'city' =>'City',
            'state' => 'State',
            'postalCode' => 'PostalCode',
            'country' => 'Country',
            'countryCode' => 'CountryCode',
            'stateCode' => 'StateCode'
        }
    };
    // public static Map<String,String> sObjectNameAndAddressSoftWarningField = new Map<String,String>{
    //     'Account' => 'Address_Warning__c',
    //     'Contact' => 'Address_Warning__c',
    //     'Lead' => 'Address_Warning__c'
    // };
}