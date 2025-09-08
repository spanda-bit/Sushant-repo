/**
 * @File Name : EmployerBurdenHelper.cls
 * @Description : Helper class for the Employer Burden Calculator LWC.
 * Provides methods to fetch data like currency, countries,
 * calculation components, and sub-territories.
 * @Author : Your Name
 * @Last Modified By : Your Name
 * @Last Modified On : May 9, 2025
 * @Modification Log :
 *==============================================================================
 * Ver | Date | Author | Modification
 *==============================================================================
 * 1.0 | May 9, 2025 | Your Name | Initial Version
 **/

public with sharing class EmployerBurdenHelper {

    /**
     * @AuraEnabled
     * Retrieves the local currency code associated with an Employer Burden Calculation.
     * @param calculationId The Id of the Employer_Burden_Calculation__c record.
     * @return The currency code string, or null if not found.
     */
    @AuraEnabled(cacheable=true) // Making it cacheable as it's read-only data
    public static String getCurrencyFromCalculation(Id calculationId) {
        if (calculationId == null) {
            return null;
        }

        try {
            // Query the Employer Burden Calculation and its related Country's Local Currency
            Employer_Burden_Calculation__c ebc = [
                SELECT Id, Country__r.Local_Currency__c
                FROM Employer_Burden_Calculation__c
                WHERE Id = :calculationId
                LIMIT 1
            ];

            if (ebc != null && ebc.Country__r != null) {
                return ebc.Country__r.Local_Currency__c;
            }

        } catch (QueryException e) {
            System.debug('Error fetching currency for calculation ' + calculationId + ': ' + e.getMessage());
            // Log the error or handle it as needed
            throw new AuraHandledException('Error fetching currency: ' + e.getMessage());
        } catch (Exception e) {
             System.debug('An unexpected error occurred while fetching currency: ' + e.getMessage());
             throw new AuraHandledException('An unexpected error occurred.');
        }

        return null; // Return null if no currency is found
    }

    /**
     * @AuraEnabled
     * Retrieves a list of countries to populate a picklist.
     * Returns data in a format suitable for LWC combobox options ({label, value}).
     * @return A list of maps, each representing a country option.
     */
    @AuraEnabled(cacheable=true) // Making it cacheable as it's read-only data
    public static List<Map<String, Object>> getCountryOptions() {
        List<Map<String, Object>> options = new List<Map<String, Object>>();

        try {
            // Query all active countries
            List<Country__c> countries = [
                SELECT Id, Name
                FROM Country__c
               // WHERE Is_Active__c = TRUE  Assuming an 'Is_Active__c' field
                ORDER BY Name
            ];

            // Format data for LWC combobox options
            for (Country__c country : countries) {
                Map<String, Object> option = new Map<String, Object>();
                option.put('label', country.Name);
                option.put('value', country.Id); // Using Id as the value
                options.add(option);
            }

        } catch (QueryException e) {
            System.debug('Error fetching country options: ' + e.getMessage());
            // Log the error or handle it as needed
            throw new AuraHandledException('Error loading countries: ' + e.getMessage());
        } catch (Exception e) {
             System.debug('An unexpected error occurred while fetching country options: ' + e.getMessage());
             throw new AuraHandledException('An unexpected error occurred.');
        }

        return options;
    }

    /**
     * @AuraEnabled
     * Retrieves Calculation_Component__c records associated with an Employer Burden Calculation.
     * Used to display the calculated components in the LWC datatable.
     * @param calculationId The Id of the Employer_Burden_Calculation__c record.
     * @return A list of Calculation_Component__c records.
     */
    @AuraEnabled(cacheable=true) // Making it cacheable as it's read-only data
    public static List<Calculation_Component__c> getCalculationComponents(Id calculationId) {
        List<Calculation_Component__c> components = new List<Calculation_Component__c>();

        if (calculationId == null) {
            return components;
        }

        try {
            // Query Calculation Components related to the given Employer Burden Calculation
            components = [
                SELECT Id, Name, Rate__c, Applicable_Income__c, Cost__c, of_Annual_Income__c, Note__c,
                       Employer_Burden_Component__c, Employer_Burden_Calculation__c
                FROM Calculation_Component__c
                WHERE Employer_Burden_Calculation__c = :calculationId
                ORDER BY Name // Or a relevant sequence field if available
            ];

        } catch (QueryException e) {
            System.debug('Error fetching calculation components for calculation ' + calculationId + ': ' + e.getMessage());
            // Log the error or handle it as needed
            throw new AuraHandledException('Error loading calculation components: ' + e.getMessage());
        } catch (Exception e) {
             System.debug('An unexpected error occurred while fetching calculation components: ' + e.getMessage());
             throw new AuraHandledException('An unexpected error occurred.');
        }

        return components;
    }

@AuraEnabled(cacheable=true)
public static List<String> getSubTerritoriesByCountry(String country) {
    // Query the records
    List<Employer_Burden_Sub_Territory__c> territories = [SELECT Name FROM Employer_Burden_Sub_Territory__c WHERE Country__c = :country];

    // Create a new list to hold just the names (Strings)
    List<String> territoryNames = new List<String>();

    // Iterate through the queried records and add the Name to the new list
    for (Employer_Burden_Sub_Territory__c territory : territories) {
        territoryNames.add(territory.Name);
    }

    // Return the list of names
    return territoryNames;
}


    /**
     * @AuraEnabled
     * Retrieves relevant Employer_Burden_Sub_Territory__c data.
     * This implementation assumes sub-territories might be related to the Calculation's Country.
     * You might need to adjust the query based on your specific data model.
     * @param calculationId The Id of the Employer_Burden_Calculation__c record.
     * @return A list of Employer_Burden_Sub_Territory__c records (or relevant data).
     */
    @AuraEnabled(cacheable=true) // Making it cacheable as it's read-only data
    public static List<Employer_Burden_Sub_Territory__c> getSubTerritories(Id calculationId) {
        List<Employer_Burden_Sub_Territory__c> subTerritories = new List<Employer_Burden_Sub_Territory__c>();

        if (calculationId == null) {
            return subTerritories;
        }

        try {
             // First, get the Country from the Employer Burden Calculation
            Employer_Burden_Calculation__c ebc = [
                SELECT Id, Country__c
                FROM Employer_Burden_Calculation__c
                WHERE Id = :calculationId
                LIMIT 1
            ];

            if (ebc != null && ebc.Country__c != null) {
                // Query Sub Territories related to the Calculation's Country
                subTerritories = [
                    SELECT Id, Name, /*Rate__c, Minimum_Income_Threshold__c, Maximum_Income_Threshold__c,*/
                           Country__c
                    FROM Employer_Burden_Sub_Territory__c
                    WHERE Country__c = :ebc.Country__c
                    ORDER BY Name // Or a relevant sequence field
                ];
            }


        } catch (QueryException e) {
            System.debug('Error fetching sub territories for calculation ' + calculationId + ': ' + e.getMessage());
            // Log the error or handle it as needed
            throw new AuraHandledException('Error loading sub territories: ' + e.getMessage());
        } catch (Exception e) {
             System.debug('An unexpected error occurred while fetching sub territories: ' + e.getMessage());
             throw new AuraHandledException('An unexpected error occurred.');
        }

        return subTerritories;
    }
}